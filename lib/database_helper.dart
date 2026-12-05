import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gwk_database.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2, // УВЕЛИЧИЛИ ВЕРСИЮ ДЛЯ ОБНОВЛЕНИЯ СХЕМЫ
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute(
        'CREATE TABLE exams (id TEXT PRIMARY KEY, subject TEXT NOT NULL, format TEXT NOT NULL, date TEXT NOT NULL)');
    await db.execute(
        'CREATE TABLE topics (id TEXT PRIMARY KEY, examId TEXT NOT NULL, title TEXT NOT NULL, description TEXT, importance INTEGER NOT NULL, difficulty INTEGER NOT NULL)');
    // Добавили поля isKnown и lastReviewed
    await db.execute(
        'CREATE TABLE cards (id TEXT PRIMARY KEY, topicId TEXT NOT NULL, question TEXT NOT NULL, answer TEXT NOT NULL, isKnown INTEGER DEFAULT 0, lastReviewed TEXT)');
    await db.execute(
        'CREATE TABLE tests (id TEXT PRIMARY KEY, examId TEXT NOT NULL, title TEXT NOT NULL, questionsJson TEXT NOT NULL)');
    // Новая таблица для плана
    await db.execute(
        'CREATE TABLE plan_tasks (id TEXT PRIMARY KEY, examId TEXT NOT NULL, taskDate TEXT NOT NULL, type TEXT NOT NULL, content TEXT NOT NULL, isDone INTEGER DEFAULT 0)');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Обновляем таблицу карточек
      await db
          .execute("ALTER TABLE cards ADD COLUMN isKnown INTEGER DEFAULT 0");
      await db.execute("ALTER TABLE cards ADD COLUMN lastReviewed TEXT");
      // Создаем таблицу плана
      await db.execute(
          'CREATE TABLE plan_tasks (id TEXT PRIMARY KEY, examId TEXT NOT NULL, taskDate TEXT NOT NULL, type TEXT NOT NULL, content TEXT NOT NULL, isDone INTEGER DEFAULT 0)');
    }
  }

  // --- ЭКЗАМЕНЫ ---
  Future<void> insertExam(Map<String, dynamic> exam) async {
    final db = await instance.database;
    await db.insert('exams', exam,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getExams() async {
    final db = await instance.database;
    return await db.query('exams');
  }

  // --- ТЕМЫ ---
  Future<void> insertTopic(Map<String, dynamic> topic) async {
    final db = await instance.database;
    await db.insert('topics', topic,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getTopics() async {
    final db = await instance.database;
    return await db.query('topics');
  }

  Future<void> deleteTopic(String id) async {
    final db = await instance.database;
    await db.delete('topics', where: 'id = ?', whereArgs: [id]);
  }

  // --- КАРТОЧКИ ---
  Future<void> insertCard(Map<String, dynamic> card) async {
    final db = await instance.database;
    await db.insert('cards', card,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getCards() async {
    final db = await instance.database;
    return await db.query('cards');
  }

  Future<void> deleteCard(String id) async {
    final db = await instance.database;
    await db.delete('cards', where: 'id = ?', whereArgs: [id]);
  }

  // --- ТЕСТЫ ---
  Future<void> insertTest(Map<String, dynamic> test) async {
    final db = await instance.database;
    await db.insert('tests', test,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getTests() async {
    final db = await instance.database;
    return await db.query('tests');
  }

  Future<void> deleteTest(String id) async {
    final db = await instance.database;
    await db.delete('tests', where: 'id = ?', whereArgs: [id]);
  }

  // --- ПЛАН ---
  Future<void> clearPlan() async {
    final db = await instance.database;
    await db.delete('plan_tasks');
  }

  Future<void> insertPlanTask(Map<String, dynamic> task) async {
    final db = await instance.database;
    await db.insert('plan_tasks', task);
  }

  Future<List<Map<String, dynamic>>> getPlanTasks() async {
    final db = await instance.database;
    return await db.query('plan_tasks');
  }

  Future<void> updatePlanTaskStatus(String id, bool isDone) async {
    final db = await instance.database;
    await db.update('plan_tasks', {'isDone': isDone ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final db = await instance.database;
    await db.delete('exams');
    await db.delete('topics');
    await db.delete('cards');
    await db.delete('tests');
    await db.delete('plan_tasks');
  }
}
