import express, { Request, Response } from "express";
import cors from "cors";
import { db } from "./db";
import { EventDTO, EventRow, SessionSummary, SupervisorPinVerifyBody, SyncRequestBody } from "./models";
import { recomputeCorrectionsForWorker } from "./conflicts";
import { getSessions } from "./report";

interface JobDefinition {
  id: string;
  name: string;
  description?: string;
}

const jobs: JobDefinition[] = [
  {
    id: "JOB-ASSEMBLY-A",
    name: "Assembly Line A",
    description: "Main assembly line for product A",
  },
  {
    id: "JOB-ASSEMBLY-B",
    name: "Assembly Line B",
    description: "Secondary assembly line for product B",
  },
  {
    id: "JOB-REWORK",
    name: "Rework Station",
    description: "Rework and inspection tasks",
  },
];

const app = express();
const port: number = Number(process.env.PORT || 4000);

app.use(cors());
app.use(express.json());

app.get("/api/health", (_req: Request, res: Response): void => {
  res.json({ status: "ok" });
});

app.get("/api/jobs", (req: Request, res: Response): void => {
  sendDebugLog("jobs_endpoint_called", {
    path: req.path,
    method: req.method,
  }, "H1", "pre-fix");

  res.json({ jobs });
});

app.post("/api/sync", (req: Request, res: Response): void => {
  const body: SyncRequestBody = req.body as SyncRequestBody;

  if (!body || typeof body.deviceId !== "string" || !Array.isArray(body.events)) {
    res.status(400).json({ error: "Invalid payload" });
    return;
  }

  const nowMs: number = Date.now();

  const insertStmt = db.prepare(
    `
    INSERT OR IGNORE INTO events (
      id,
      device_id,
      worker_id,
      job_id,
      type,
      timestamp_ms,
      created_at_ms,
      payload,
      target_event_id,
      reason
    ) VALUES (
      ?, ?, ?, ?, ?, ?, ?, ?, NULL, NULL
    )
  `
  );

  const acceptedEvents: EventRow[] = [];

  const workersTouched: Set<string> = new Set<string>();

  const events: EventDTO[] = body.events;

  for (const event of events) {
    if (
      !event ||
      typeof event.id !== "string" ||
      typeof event.deviceId !== "string" ||
      typeof event.workerId !== "string" ||
      typeof event.jobId !== "string" ||
      typeof event.type !== "string" ||
      typeof event.timestampMs !== "number"
    ) {
      continue;
    }

    const payloadJson: string | null =
      event.payload !== undefined ? JSON.stringify(event.payload) : null;

    insertStmt.run(
      event.id,
      event.deviceId,
      event.workerId,
      event.jobId,
      event.type,
      event.timestampMs,
      nowMs,
      payloadJson
    );

    workersTouched.add(event.workerId);
  }

  for (const workerId of workersTouched) {
    recomputeCorrectionsForWorker(workerId, nowMs);
  }

  const deviceEvents: EventRow[] = db
    .prepare("SELECT * FROM events WHERE device_id = ? ORDER BY created_at_ms ASC")
    .all(body.deviceId) as EventRow[];

  for (const row of deviceEvents) {
    acceptedEvents.push(row);
  }

  const correctionEvents: EventRow[] = db
    .prepare("SELECT * FROM events WHERE type = 'CORRECTION' ORDER BY created_at_ms ASC")
    .all() as EventRow[];

  res.json({
    acceptedEvents,
    correctionEvents,
  });
});

app.get("/api/report/sessions", (req: Request, res: Response): void => {
  const fromParam: string | undefined = req.query.from as string | undefined;
  const toParam: string | undefined = req.query.to as string | undefined;

  const nowMs: number = Date.now();

  const fromMs: number = fromParam ? Number(fromParam) : nowMs - 24 * 60 * 60 * 1000;
  const toMs: number = toParam ? Number(toParam) : nowMs;

  const sessions: SessionSummary[] = getSessions(fromMs, toMs);
  res.json({ sessions });
});

app.post("/api/supervisor/pin/verify", (req: Request, res: Response): void => {
  const body: SupervisorPinVerifyBody = req.body as SupervisorPinVerifyBody;

  if (!body || typeof body.pin !== "string") {
    res.status(400).json({ error: "Invalid payload" });
    return;
  }

  const row: { value: string } | undefined = db
    .prepare("SELECT value FROM settings WHERE key = 'supervisor_pin'")
    .get() as { value: string } | undefined;

  let configured = false;
  let isValid = false;

  if (row && typeof row.value === "string") {
    configured = true;
    isValid = body.pin === row.value;
  }

  res.json({ valid: isValid, configured });
});

app.post("/api/supervisor/pin/set", (req: Request, res: Response): void => {
  const body: SupervisorPinVerifyBody = req.body as SupervisorPinVerifyBody;

  if (!body || typeof body.pin !== "string") {
    res.status(400).json({ error: "Invalid payload" });
    return;
  }

  const row: { value: string } | undefined = db
    .prepare("SELECT value FROM settings WHERE key = 'supervisor_pin'")
    .get() as { value: string } | undefined;

  if (row) {
    res.status(409).json({ error: "Supervisor PIN already configured" });
    return;
  }

  db.prepare(
    "INSERT INTO settings (key, value) VALUES ('supervisor_pin', ?)"
  ).run(body.pin);

  res.json({ success: true });
});

app.listen(port, (): void => {
  // eslint-disable-next-line no-console
  console.log(`Server listening on http://localhost:${port}`);

  sendDebugLog("server_listening", { port }, "H2", "pre-fix");
});

function sendDebugLog(
  message: string,
  data: unknown,
  hypothesisId: string,
  runId: string
): void {
  // #region agent log
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const anyGlobal: any = globalThis as any;
  const anyFetch: undefined | ((input: string, init?: unknown) => Promise<unknown>) =
    typeof anyGlobal.fetch === "function" ? anyGlobal.fetch.bind(anyGlobal) : undefined;

  if (!anyFetch) {
    return;
  }

  anyFetch("http://127.0.0.1:7325/ingest/bd4bb80a-9437-4ca4-b024-1ff3ec28a747", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "X-Debug-Session-Id": "c89dbe",
    },
    body: JSON.stringify({
      sessionId: "c89dbe",
      location: "server/src/index.ts",
      message,
      data,
      hypothesisId,
      runId,
      timestamp: Date.now(),
    }),
  }).catch(() => {
    // ignore logging errors
  });
  // #endregion agent log
}

