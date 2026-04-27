import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:diabetes_app/models/glucose_record.dart';
import 'package:diabetes_app/models/medical_profile.dart';
import 'package:diabetes_app/models/activity_record.dart';

class DatabaseService {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'diabetes.db');
    return openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE glucose_records(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          glucoseLevel REAL NOT NULL,
          carbsGrams REAL,
          insulinDose REAL,
          mealType TEXT,
          notes TEXT,
          recordedAt TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE medical_profile(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          insulinCarbRatio REAL,
          sensitivityFactor REAL,
          targetGlucoseMin REAL,
          targetGlucoseMax REAL,
          fastInsulinType TEXT,
          slowInsulinType TEXT,
          weight REAL,
          age INTEGER,
          slowInsulinSchedule TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE activity_records(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          activityType TEXT NOT NULL,
          durationMinutes INTEGER NOT NULL,
          heartRate INTEGER,
          notes TEXT,
          recordedAt TEXT NOT NULL
        )
      ''');
    });
  }

  // Glucose Records
  Future<int> insertGlucoseRecord(GlucoseRecord record) async {
    final db = await database;
    return db.insert('glucose_records', record.toMap());
  }

  Future<int> deleteGlucoseRecord(int id) async {
    final db = await database;
    return db.delete('glucose_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<GlucoseRecord>> getGlucoseRecords({int limit = 50}) async {
    final db = await database;
    final maps = await db.query('glucose_records', orderBy: 'recordedAt DESC', limit: limit);
    return maps.map((m) => GlucoseRecord.fromMap(m)).toList();
  }

  // Activity Records
  Future<int> insertActivityRecord(ActivityRecord record) async {
    final db = await database;
    return db.insert('activity_records', record.toMap());
  }

  Future<int> deleteActivityRecord(int id) async {
    final db = await database;
    return db.delete('activity_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ActivityRecord>> getActivityRecords({int limit = 50}) async {
    final db = await database;
    final maps = await db.query('activity_records', orderBy: 'recordedAt DESC', limit: limit);
    return maps.map((m) => ActivityRecord.fromMap(m)).toList();
  }

  // Medical Profile (singleton row)
  Future<void> saveMedicalProfile(MedicalProfile profile) async {
    final db = await database;
    final existing = await db.query('medical_profile', limit: 1);
    if (existing.isEmpty) {
      await db.insert('medical_profile', profile.toMap());
    } else {
      await db.update('medical_profile', profile.toMap(), where: 'id = ?', whereArgs: [existing.first['id']]);
    }
  }

  Future<MedicalProfile?> getMedicalProfile() async {
    final db = await database;
    final maps = await db.query('medical_profile', limit: 1);
    if (maps.isEmpty) return null;
    return MedicalProfile.fromMap(maps.first);
  }
}
