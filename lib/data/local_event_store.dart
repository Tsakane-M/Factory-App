import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/event.dart';

class LocalEventStore {
  LocalEventStore._internal();

  static final LocalEventStore _instance = LocalEventStore._internal();

  factory LocalEventStore() {
    return _instance;
  }

  Database? _database;

  Future<void> init() async {
    if (_database != null) {
      return;
    }
    final String databasesPath = await getDatabasesPath();
    final String dbPath = p.join(databasesPath, 'audit_events.db');
    _database = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute(
          'CREATE TABLE events('
          'id TEXT PRIMARY KEY,'
          'device_id TEXT NOT NULL,'
          'worker_id TEXT NOT NULL,'
          'job_id TEXT NOT NULL,'
          'type TEXT NOT NULL,'
          'timestamp_ms INTEGER NOT NULL,'
          'is_synced INTEGER NOT NULL,'
          'payload TEXT'
          ')',
        );
      },
    );
  }

  Future<void> insertEvent(EventModel event) async {
    final Database database = _requireDb();
    await database.insert(
      'events',
      <String, Object?>{
        'id': event.id,
        'device_id': event.deviceId,
        'worker_id': event.workerId,
        'job_id': event.jobId,
        'type': eventTypeToString(event.type),
        'timestamp_ms': event.timestampMs,
        'is_synced': event.isSynced ? 1 : 0,
        'payload': event.payload == null ? null : jsonEncode(event.payload),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<EventModel>> getAllEvents() async {
    final Database database = _requireDb();
    final List<Map<String, Object?>> rows = await database.query(
      'events',
      orderBy: 'timestamp_ms DESC',
    );
    return rows.map(_rowToEvent).toList();
  }

  Future<List<EventModel>> getUnsyncedEvents() async {
    final Database database = _requireDb();
    final List<Map<String, Object?>> rows = await database.query(
      'events',
      where: 'is_synced = 0',
      orderBy: 'timestamp_ms ASC',
    );
    return rows.map(_rowToEvent).toList();
  }

  Future<void> markEventsSynced(List<String> ids) async {
    if (ids.isEmpty) {
      return;
    }
    final Database database = _requireDb();
    final String placeholders = List<String>.generate(
      ids.length,
      (int index) => '?',
    ).join(',');
    await database.rawUpdate(
      'UPDATE events SET is_synced = 1 WHERE id IN ($placeholders)',
      ids,
    );
  }

  Database _requireDb() {
    final Database? database = _database;
    if (database == null) {
      throw StateError('LocalEventStore.init must be called before use');
    }
    return database;
  }

  EventModel _rowToEvent(Map<String, Object?> row) {
    final String typeString = row['type']! as String;
    final EventType type = eventTypeFromString(typeString);
    final String id = row['id']! as String;
    final String deviceId = row['device_id']! as String;
    final String workerId = row['worker_id']! as String;
    final String jobId = row['job_id']! as String;
    final int timestampMs = row['timestamp_ms']! as int;
    final int isSyncedInt = row['is_synced']! as int;
    final bool isSynced = isSyncedInt == 1;
    final String? payloadString = row['payload'] as String?;
    final Map<String, Object?>? payload =
        payloadString == null ? null : jsonDecode(payloadString) as Map<String, Object?>;

    return EventModel(
      id: id,
      deviceId: deviceId,
      workerId: workerId,
      jobId: jobId,
      type: type,
      timestampMs: timestampMs,
      isSynced: isSynced,
      payload: payload,
    );
  }
}

