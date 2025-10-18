import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user.dart';
import '../models/teacher.dart';
import '../models/course.dart';
import '../models/schedule.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  DatabaseHelper._();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, 'aube_nouvelle.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fullName TEXT NOT NULL,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        email TEXT NOT NULL,
        dateNaissance TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE teachers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firstName TEXT NOT NULL,
        lastName TEXT NOT NULL,
        email TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE courses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        teacherId INTEGER NOT NULL,
        FOREIGN KEY (teacherId) REFERENCES teachers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        courseId INTEGER NOT NULL,
        date TEXT NOT NULL,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        room TEXT NOT NULL,
        FOREIGN KEY (courseId) REFERENCES courses(id)
      )
    ''');
  }

  Future<void> createUser(User user) async {
    final db = await database;
    await db.insert('users', user.toMap());
  }

  Future<User?> getUser(String username, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Course>> getCourses() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT c.*, t.firstName, t.lastName
      FROM courses c
      LEFT JOIN teachers t ON c.teacherId = t.id
    ''');
    return maps.isNotEmpty
        ? maps.map((map) => Course.fromMap(map)).toList()
        : [];
  }

  Future<List<Schedule>> getSchedules() async {
    final db = await database;
    final maps = await db.query('schedules');
    return maps.isNotEmpty
        ? maps.map((map) => Schedule.fromMap(map)).toList()
        : [];
  }

  Future<List<Schedule>> getSchedulesForCourseAndDate(int courseId, String date) async {
    final db = await database;
    final maps = await db.query(
      'schedules',
      where: 'courseId = ? AND date = ?',
      whereArgs: [courseId, date],
    );
    return maps.isNotEmpty
        ? maps.map((map) => Schedule.fromMap(map)).toList()
        : [];
  }

  Future<List<Schedule>> getSchedulesForCourse(int courseId) async {
    final db = await database;
    final maps = await db.query(
      'schedules',
      where: 'courseId = ?',
      whereArgs: [courseId],
    );
    return maps.isNotEmpty
        ? maps.map((map) => Schedule.fromMap(map)).toList()
        : [];
  }

  Future<void> logoutUser() async {
    // Pour l'instant, on ne fait rien de spécifique, mais on peut ajouter
    // une logique pour effacer les données de session si nécessaire
    // Exemple : await db.delete('sessions'); (si une table de sessions existe)
  }
}