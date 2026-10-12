import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// ============================================================
// MODELS
// ============================================================

class Medication {
  final int? id;
  final String name;
  final String dosage;
  final int hour;
  final int minute;

  Medication({
    this.id,
    required this.name,
    required this.dosage,
    required this.hour,
    required this.minute,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'dosage': dosage,
    'hour': hour,
    'minute': minute,
  };

  factory Medication.fromMap(Map<String, dynamic> m) => Medication(
    id: m['id'] as int?,
    name: m['name'] as String,
    dosage: m['dosage'] as String,
    hour: m['hour'] as int,
    minute: m['minute'] as int,
  );

  String get timeFormatted =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

class HistoryEntry {
  final int? id;
  final String title;
  final String description;
  final String date;

  HistoryEntry({
    this.id,
    required this.title,
    required this.description,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'date': date,
  };

  factory HistoryEntry.fromMap(Map<String, dynamic> m) => HistoryEntry(
    id: m['id'] as int?,
    title: m['title'] as String,
    description: m['description'] as String,
    date: m['date'] as String,
  );
}

class User {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
  };

  factory User.fromMap(Map<String, dynamic> m) => User(
    id: m['id'] as int?,
    name: m['name'] as String,
    email: m['email'] as String,
    passwordHash: m['passwordHash'] as String,
  );
}

class ActivityEntry {
  final int? id;
  final String userEmail;
  final String action;
  final String details;
  final String timestamp;

  ActivityEntry({
    this.id,
    required this.userEmail,
    required this.action,
    required this.details,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'userEmail': userEmail,
    'action': action,
    'details': details,
    'timestamp': timestamp,
  };

  factory ActivityEntry.fromMap(Map<String, dynamic> m) => ActivityEntry(
    id: m['id'] as int?,
    userEmail: m['userEmail'] as String,
    action: m['action'] as String,
    details: m['details'] as String,
    timestamp: m['timestamp'] as String,
  );
}

// ============================================================
// DATABASE HELPER
// ============================================================

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _db;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB('smart_aid.db');
    return _db!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE medications(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            dosage TEXT NOT NULL,
            hour INTEGER NOT NULL,
            minute INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            date TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            passwordHash TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE activity_log(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userEmail TEXT NOT NULL,
            action TEXT NOT NULL,
            details TEXT NOT NULL,
            timestamp TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE history(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              description TEXT NOT NULL,
              date TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE users(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              email TEXT NOT NULL UNIQUE,
              passwordHash TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE activity_log(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              userEmail TEXT NOT NULL,
              action TEXT NOT NULL,
              details TEXT NOT NULL,
              timestamp TEXT NOT NULL
            )
          ''');
        }
      },
    );
  }

  // -------------------- MEDICATIONS --------------------

  Future<int> insertMedication(Medication med) async {
    final db = await database;
    return await db.insert('medications', med.toMap());
  }

  Future<List<Medication>> getAllMedications() async {
    final db = await database;
    final result = await db.query('medications', orderBy: 'hour, minute');
    return result.map((m) => Medication.fromMap(m)).toList();
  }

  Future<int> deleteMedication(int id) async {
    final db = await database;
    return await db.delete('medications', where: 'id = ?', whereArgs: [id]);
  }

  // -------------------- MEDICAL HISTORY (MANUAL) --------------------

  Future<int> insertHistory(HistoryEntry entry) async {
    final db = await database;
    return await db.insert('history', entry.toMap());
  }

  Future<List<HistoryEntry>> getAllHistory() async {
    final db = await database;
    final result = await db.query('history', orderBy: 'id DESC');
    return result.map((m) => HistoryEntry.fromMap(m)).toList();
  }

  Future<int> deleteHistory(int id) async {
    final db = await database;
    return await db.delete('history', where: 'id = ?', whereArgs: [id]);
  }

  // -------------------- USERS --------------------

  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  // -------------------- ACTIVITY LOG --------------------

  Future<int> logActivity({
    required String userEmail,
    required String action,
    required String details,
  }) async {
    final db = await database;
    final now = DateTime.now();
    final ts =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return await db.insert('activity_log', {
      'userEmail': userEmail,
      'action': action,
      'details': details,
      'timestamp': ts,
    });
  }

  Future<List<ActivityEntry>> getActivitiesForUser(String userEmail) async {
    final db = await database;
    final result = await db.query(
      'activity_log',
      where: 'userEmail = ?',
      whereArgs: [userEmail],
      orderBy: 'id DESC',
    );
    return result.map((m) => ActivityEntry.fromMap(m)).toList();
  }

  Future<int> clearActivitiesForUser(String userEmail) async {
    final db = await database;
    return await db.delete(
      'activity_log',
      where: 'userEmail = ?',
      whereArgs: [userEmail],
    );
  }
}
