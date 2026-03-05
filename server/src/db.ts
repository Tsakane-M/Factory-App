import Database from "better-sqlite3";
import path from "path";
import fs from "fs";

const dataDir: string = path.join(__dirname, "..", "data");
if (!fs.existsSync(dataDir)) {
  fs.mkdirSync(dataDir, { recursive: true });
}

const dbPath: string = path.join(dataDir, "audit.db");

export const db = new Database(dbPath);

db.pragma("journal_mode = WAL");

db.exec(`
  CREATE TABLE IF NOT EXISTS events (
    id TEXT PRIMARY KEY,
    device_id TEXT NOT NULL,
    worker_id TEXT NOT NULL,
    job_id TEXT NOT NULL,
    type TEXT NOT NULL,
    timestamp_ms INTEGER NOT NULL,
    created_at_ms INTEGER NOT NULL,
    payload TEXT,
    target_event_id TEXT,
    reason TEXT
  );
`);

db.exec(`
  CREATE TABLE IF NOT EXISTS settings (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
  );
`);

const envSupervisorPin: string | undefined = process.env.SUPERVISOR_PIN;
if (envSupervisorPin && envSupervisorPin.length > 0) {
  db.prepare(
    "INSERT OR IGNORE INTO settings (key, value) VALUES ('supervisor_pin', ?)"
  ).run(envSupervisorPin);
}

