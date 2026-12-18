import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'visit_record.dart';

class LocalDatabase {
  LocalDatabase._();

  static final LocalDatabase instance = LocalDatabase._();
  Database? _database;
  Future<Database>? _opening;

  Future<Database> get database async {
    if (_database case final database?) return database;
    return _opening ??= _open();
  }

  Future<Database> _open() async {
    final databasePath = kIsWeb
        ? 'matru_vaani.db'
        : path.join(await getDatabasesPath(), 'matru_vaani.db');
    final database = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE visits (
            id TEXT PRIMARY KEY,
            patient_reference TEXT NOT NULL,
            assessed_at INTEGER NOT NULL,
            tier TEXT NOT NULL,
            symptoms_json TEXT NOT NULL,
            measurements TEXT NOT NULL,
            summary TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE guideline_chunks (
            id TEXT PRIMARY KEY,
            language TEXT NOT NULL,
            topic TEXT NOT NULL,
            body TEXT NOT NULL,
            source TEXT NOT NULL,
            reviewed INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE facilities (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            address TEXT NOT NULL,
            phone TEXT NOT NULL,
            verified INTEGER NOT NULL DEFAULT 0
          )
        ''');
        try {
          await db.execute('''
            CREATE VIRTUAL TABLE guideline_fts USING fts5(
              id UNINDEXED, language UNINDEXED, topic UNINDEXED, body, source UNINDEXED
            )
          ''');
        } on DatabaseException {
          // LIKE search below is used when FTS5 is unavailable on the device.
        }
      },
    );
    _database = database;
    return database;
  }

  Future<void> saveVisit(VisitRecord visit) async {
    final db = await database;
    await db.insert('visits', visit.toDatabaseRow(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<VisitRecord>> listVisits() async {
    final db = await database;
    final rows = await db.query('visits', orderBy: 'assessed_at DESC');
    return rows.map(VisitRecord.fromDatabaseRow).toList();
  }

  Future<void> deleteVisit(String id) async {
    final db = await database;
    await db.delete('visits', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAllVisits() async {
    final db = await database;
    await db.delete('visits');
  }

  Future<List<LocalFacility>> listFacilities() async {
    final db = await database;
    final rows = await db.query('facilities', orderBy: 'name COLLATE NOCASE');
    return rows.map(LocalFacility.fromDatabaseRow).toList();
  }

  Future<void> saveFacility(LocalFacility facility) async {
    final db = await database;
    await db.insert('facilities', facility.toDatabaseRow(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteFacility(String id) async {
    final db = await database;
    await db.delete('facilities', where: 'id = ?', whereArgs: [id]);
  }
}
