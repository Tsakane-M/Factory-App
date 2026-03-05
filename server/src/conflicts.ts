import { db } from "./db";
import { EventRow } from "./models";

type WorkerState = {
  inSession: boolean;
};

type CorrectionSpec = {
  targetEventId: string;
  reason: string;
};

function getExistingCorrectionsForWorker(workerId: string): Set<string> {
  const rows: { target_event_id: string; reason: string }[] = db
    .prepare(
      "SELECT target_event_id, reason FROM events WHERE worker_id = ? AND type = 'CORRECTION'"
    )
    .all(workerId) as { target_event_id: string; reason: string }[];

  const keys: Set<string> = new Set<string>();
  for (const row of rows) {
    if (row.target_event_id && row.reason) {
      keys.add(`${row.target_event_id}:${row.reason}`);
    }
  }
  return keys;
}

export function recomputeCorrectionsForWorker(workerId: string, nowMs: number): void {
  const events: EventRow[] = db
    .prepare(
      "SELECT * FROM events WHERE worker_id = ? AND type != 'CORRECTION' ORDER BY timestamp_ms ASC, created_at_ms ASC"
    )
    .all(workerId) as EventRow[];

  const existingCorrectionKeys: Set<string> = getExistingCorrectionsForWorker(workerId);

  const state: WorkerState = {
    inSession: false,
  };

  const newCorrections: CorrectionSpec[] = [];

  for (const event of events) {
    if (event.type === "CLOCK_IN") {
      if (state.inSession) {
        newCorrections.push({
          targetEventId: event.id,
          reason: "DOUBLE_CLOCK_IN",
        });
      } else {
        state.inSession = true;
      }
    } else if (event.type === "CLOCK_OUT") {
      if (!state.inSession) {
        newCorrections.push({
          targetEventId: event.id,
          reason: "CLOCK_OUT_WITHOUT_OPEN_SESSION",
        });
      } else {
        state.inSession = false;
      }
    }
  }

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
      ?, ?, ?, ?, 'CORRECTION', ?, ?, ?, ?, ?
    )
  `
  );

  for (const spec of newCorrections) {
    const key: string = `${spec.targetEventId}:${spec.reason}`;
    if (existingCorrectionKeys.has(key)) {
      continue;
    }

    const targetRow: EventRow | undefined = events.find(
      (ev: EventRow): boolean => ev.id === spec.targetEventId
    );
    if (!targetRow) {
      continue;
    }

    const correctionId: string = `correction:${spec.targetEventId}:${spec.reason}:${nowMs}`;
    const payload = {
      targetEventId: spec.targetEventId,
      reason: spec.reason,
    };

    insertStmt.run(
      correctionId,
      targetRow.device_id,
      targetRow.worker_id,
      targetRow.job_id,
      nowMs,
      nowMs,
      JSON.stringify(payload),
      spec.targetEventId,
      spec.reason
    );
  }
}

