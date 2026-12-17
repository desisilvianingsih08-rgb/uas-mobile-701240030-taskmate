
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/task_model.dart';
import '../models/schedule_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('taskmate.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // MEMBUAT DATABASE PERTAMA KALI
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        subject TEXT NOT NULL,
        description TEXT NOT NULL,
        deadline TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await _createProfileTable(db);
    await _createScheduleTable(db);
  }

  // MEMPERBARUI DATABASE TANPA MENGHAPUS DATA LAMA
  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createProfileTable(db);
    }

    if (oldVersion < 3) {
      await _createScheduleTable(db);
    }
  }

  // TABEL PROFIL
  Future<void> _createProfileTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS profiles (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL
      )
    ''');

    await db.insert(
      'profiles',
      {
        'id': 1,
        'name': 'Mahasiswa',
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // TABEL JADWAL KULIAH
  Future<void> _createScheduleTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject TEXT NOT NULL,
        dayOfWeek INTEGER NOT NULL,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        lecturer TEXT NOT NULL,
        room TEXT NOT NULL
      )
    ''');
  }

  // =========================
  // OPERASI TUGAS
  // =========================

  Future<int> insertTask(Task task) async {
    final db = await instance.database;
    return await db.insert('tasks', task.toMap());
  }

  Future<List<Task>> getAllTasks() async {
    final db = await instance.database;

    final result = await db.query(
      'tasks',
      orderBy: 'deadline ASC',
    );

    return result.map((map) => Task.fromMap(map)).toList();
  }

  Future<int> updateTask(Task task) async {
    final db = await instance.database;

    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await instance.database;

    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================
  // OPERASI PROFIL
  // =========================

  Future<String> getProfileName() async {
    final db = await instance.database;

    final result = await db.query(
      'profiles',
      where: 'id = ?',
      whereArgs: [1],
    );

    if (result.isEmpty) {
      return 'Mahasiswa';
    }

    return result.first['name'] as String;
  }

  Future<void> updateProfileName(String name) async {
    final db = await instance.database;

    await db.insert(
      'profiles',
      {
        'id': 1,
        'name': name,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // =========================
  // OPERASI JADWAL KULIAH
  // =========================

  // MENAMBAHKAN JADWAL
  Future<int> insertSchedule(Schedule schedule) async {
    final db = await instance.database;

    return await db.insert(
      'schedules',
      schedule.toMap(),
    );
  }

  // MENGAMBIL SEMUA JADWAL
  Future<List<Schedule>> getAllSchedules() async {
    final db = await instance.database;

    final result = await db.query(
      'schedules',
      orderBy: 'dayOfWeek ASC, startTime ASC',
    );

    return result
        .map((map) => Schedule.fromMap(map))
        .toList();
  }

  // MENGAMBIL JADWAL BERDASARKAN HARI
  Future<List<Schedule>> getSchedulesByDay(int dayOfWeek) async {
    final db = await instance.database;

    final result = await db.query(
      'schedules',
      where: 'dayOfWeek = ?',
      whereArgs: [dayOfWeek],
      orderBy: 'startTime ASC',
    );

    return result
        .map((map) => Schedule.fromMap(map))
        .toList();
  }

  // MENGUBAH JADWAL
  Future<int> updateSchedule(Schedule schedule) async {
    final db = await instance.database;

    return await db.update(
      'schedules',
      schedule.toMap(),
      where: 'id = ?',
      whereArgs: [schedule.id],
    );
  }

  // MENGHAPUS JADWAL
  Future<int> deleteSchedule(int id) async {
    final db = await instance.database;

    return await db.delete(
      'schedules',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // MENUTUP DATABASE
  Future<void> close() async {
    final db = await instance.database;

    await db.close();

    _database = null;
  }
}
