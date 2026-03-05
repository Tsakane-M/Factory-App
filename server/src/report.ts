import { db } from "./db";
import { EventRow, SessionSummary } from "./models";

interface CorrectionIndexEntry {
  [eventId: string]: string[];
}

function buildCorrectionIndex(): CorrectionIndexEntry {
  const rows: EventRow[] = db
    .prepare("SELECT * FROM events WHERE type = 'CORRECTION'")
    .all() as EventRow[];

  const index: CorrectionIndexEntry = {};
  for (const row of rows) {
    if (!row.target_event_id || !row.reason) {
      continue;
    }
    if (!index[row.target_event_id]) {
      index[row.target_event_id] = [];
    }
    index[row.target_event_id].push(row.reason);
  }
  return index;
}

export function getSessions(fromMs: number, toMs: number): SessionSummary[] {
  const correctionIndex: CorrectionIndexEntry = buildCorrectionIndex();

  const rows: EventRow[] = db
    .prepare(
      `
      SELECT * FROM events
      WHERE type != 'CORRECTION'
        AND timestamp_ms BETWEEN ? AND ?
      ORDER BY worker_id ASC, timestamp_ms ASC, created_at_ms ASC
    `
    )
    .all(fromMs, toMs) as EventRow[];

  const sessions: SessionSummary[] = [];

  let currentWorkerId: string | null = null;
  let inSession: boolean = false;
  let currentJobId: string | null = null;
  let currentStart: number = 0;

  const isIgnored = (eventId: string): boolean => {
    return Boolean(correctionIndex[eventId] && correctionIndex[eventId].length > 0);
  };

  for (const row of rows) {
    if (currentWorkerId === null || currentWorkerId !== row.worker_id) {
      inSession = false;
      currentJobId = null;
      currentStart = 0;
      currentWorkerId = row.worker_id;
    }

    if (isIgnored(row.id)) {
      continue;
    }

    if (row.type === "CLOCK_IN") {
      if (!inSession) {
        inSession = true;
        currentJobId = row.job_id;
        currentStart = row.timestamp_ms;
      }
    } else if (row.type === "CLOCK_OUT") {
      if (inSession && currentJobId !== null) {
        const endMs: number = row.timestamp_ms;
        const durationSeconds: number = Math.max(
          0,
          Math.floor((endMs - currentStart) / 1000)
        );

        sessions.push({
          workerId: row.worker_id,
          jobId: currentJobId,
          startTimestampMs: currentStart,
          endTimestampMs: endMs,
          durationSeconds,
          flags: [],
        });

        inSession = false;
        currentJobId = null;
        currentStart = 0;
      }
    }
  }

  return sessions;
}

