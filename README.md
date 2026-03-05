## Factory audit trail assignment

This repository contains a small offline‑first system for tracking which worker was on which job, on which shared device, with an immutable audit log and conflict handling.

The stack is:

- Flutter mobile app (`lib/`) for workers and supervisors.
- TypeScript + Express backend (`server/`) with a SQLite append‑only event store.

### Running the backend

1. Install Node.js and npm on your machine.
2. In a terminal at the repository root, run:

   ```bash
   cd server
   npm install
   npm run dev
   ```

3. The API will be available at `http://localhost:4000`.

### Running the Flutter app

1. Ensure Flutter is installed and `flutter doctor` passes.
2. From the repository root:

   ```bash
   flutter pub get
   flutter run
   ```

The app expects the backend at `http://localhost:4000` (see `lib/services/api_config.dart`).

### Flows to demonstrate in the screen recording

- Hardest design decision: the choice to use an append‑only event store with separate correction events, and to keep all raw conflicting events while deriving corrected sessions for supervisors.
- Where AI went wrong: show at least one place where an AI suggestion or initial implementation was incorrect (for example, a data‑model mismatch between client and server, or an invalid Flutter pattern) and the manual correction.
- Conflicting sync behaviour: record a scenario where two emulators/devices record overlapping clock‑ins for the same worker and job, then sync; in the supervisor view, show how only one session is counted while the others are still visible via correction events in the backend.

---

## Screen recording: answers to assignment questions

### 1. The hardest design decision you made and why

**Decision: offline-first with an immutable, append-only audit trail**

The hardest decision was to make the audit trail **append-only** and to treat every correction as a **new event** (including server-side `CORRECTION` events) instead of editing or deleting existing records.

**Why it was hard**

- It pushes complexity into **conflict resolution** and **reporting**: the server has to infer valid sessions from a linear event log and record anomalies as new events.
- **UX and product expectations** often assume “fix the mistake” means editing data; here we had to accept that the “source of truth” is the raw event stream and that supervisors see both what happened and how the system corrected it.
- It required clear rules for **invalid actions** (e.g. double clock-in, clock-out without clock-in, job already in use) and consistent behaviour **offline vs online** (reject locally with clear errors, then sync and let the server also record corrections).

**Why we did it anyway**

- **Auditability**: Anyone can see exactly what was recorded and when, with no hidden edits.
- **Trust**: The record stays consistent even when devices go offline, sync late, or conflict.
- **Alignment with the brief**: The spec asked for a “trustworthy” record “even when things went wrong,” which fits an immutable log plus explicit corrections better than in-place edits.

---

### 2. Where your AI tool led you somewhere wrong, and how you caught it

**What went wrong: nested routes and “push” from inside tabs**

The AI set up **EventDetailRoute**, **SessionDetailRoute**, and **SupervisorRoute** as **children of MainTabsRoute** and used `context.router.push(...)` (and later `context.router.replace(...)` for the supervisor) from screens that live inside the tab navigator.

**Observed behaviour**

- Tapping an event in the worker list did **not** open the event details screen; the user stayed on (or was sent back to) the worker tab.
- After entering the correct supervisor PIN, the user was taken to the **worker** tab instead of the **supervisor report** screen.

**Why it was wrong**

- From a screen inside the tab bar, `context.router` is the **tab router**, which only knows about the two tab routes (Worker and Supervisor PIN). It does not manage Event Detail, Session Detail, or Supervisor Report.
- Pushing or replacing with those routes in that context did not put them on the **root** stack, so the correct page never appeared on top (and the tab router could switch tabs or do nothing).

**How we caught it**

- **Manual testing**: Trying “tap event in list” and “enter correct PIN” and seeing the wrong screen (worker list / worker tab).
- **Reasoning about the stack**: Checking the route tree showed that those detail/report routes were **children of MainTabsRoute**, while the tab bar only displays two children. So the navigator receiving the push could not show those routes as full-screen pages.

**Fix**

- Move **EventDetailRoute**, **SessionDetailRoute**, and **SupervisorRoute** to **top-level** routes (siblings of `MainTabsRoute`), with root paths like `/event-detail`, `/session-detail`, `/supervisor`.
- Use **`context.router.root.push(...)`** from the worker screen (event list) and from the supervisor PIN page so that these routes are pushed on the **root** stack and appear on top of the tab bar.
- After that, tapping an event opened the event details screen, and entering the correct PIN opened the supervisor report screen, with back correctly returning to the tab bar.

---

### 3. How does the system behave when syncing conflicting events for the same worker?

**Accept everything, then correct**

- The server **does not reject** events during sync.
- Each event in the payload is inserted with **`INSERT OR IGNORE`** (id is the primary key). Duplicate ids from the same device are skipped; events from different devices with different ids are all stored.
- If two devices both send events for the same worker (e.g. two clock-ins, or clock-out then clock-in in a “wrong” order), **all of those events are accepted** and stored. No sync request fails because of “conflict.”

**Recompute corrections per worker**

- For every **worker that had at least one event in the sync**, the server runs **`recomputeCorrectionsForWorker(workerId, nowMs)`**.
- For that worker it loads **all non-CORRECTION events** in time order (`timestamp_ms`, then `created_at_ms`).
- It walks that list and simulates “in session” state:
  - **CLOCK_IN** when already in session → treated as **DOUBLE_CLOCK_IN** (invalid).
  - **CLOCK_OUT** when not in session → treated as **CLOCK_OUT_WITHOUT_OPEN_SESSION** (invalid).
- For each such invalid event it **inserts a CORRECTION event** that points to the original event (`target_event_id`) and stores a `reason` (`DOUBLE_CLOCK_IN` or `CLOCK_OUT_WITHOUT_OPEN_SESSION`). It avoids inserting the same correction twice (same target + reason).

So **conflicts for the same worker are not resolved by rejecting or overwriting**; they are resolved by **keeping all raw events** and **adding CORRECTION events** that describe what was wrong.

**Reporting: ignore corrected events**

- When building **sessions** for the supervisor report, the server uses only **non-CORRECTION** events.
- It builds an index of which event ids have at least one CORRECTION pointing at them.
- Any event that has a CORRECTION is **ignored** when building sessions: it does not start or end a session. So a double clock-in or a clock-out without a prior clock-in does not create invalid sessions; the report shows a consistent view of “who worked on what and for how long.”

**Summary**

- **Same worker, two devices (or one device offline then sync):** All events are accepted. The server then runs conflict logic **per worker** and adds **CORRECTION** events for impossible sequences (double clock-in, clock-out without open session). The audit trail stays **immutable** (no events deleted or changed); conflicts are visible as extra CORRECTION events. The **supervisor report** only uses non-corrected events, so it shows a single, consistent set of sessions per worker even when synced data was conflicting.

