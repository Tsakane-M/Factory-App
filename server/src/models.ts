export type EventType = "CLOCK_IN" | "CLOCK_OUT" | "TRANSFER_DEVICE" | "CORRECTION";

export interface EventDTO {
  id: string;
  deviceId: string;
  workerId: string;
  jobId: string;
  type: EventType;
  timestampMs: number;
  payload?: Record<string, unknown>;
}

export interface EventRow {
  id: string;
  device_id: string;
  worker_id: string;
  job_id: string;
  type: string;
  timestamp_ms: number;
  created_at_ms: number;
  payload: string | null;
  target_event_id: string | null;
  reason: string | null;
}

export interface SyncRequestBody {
  deviceId: string;
  events: EventDTO[];
}

export interface SessionSummary {
  workerId: string;
  jobId: string;
  startTimestampMs: number;
  endTimestampMs: number;
  durationSeconds: number;
  flags: string[];
}

export interface SupervisorPinVerifyBody {
  pin: string;
}


