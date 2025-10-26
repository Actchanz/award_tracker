import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/award.dart';

class AwardDatabase {
  static final AwardDatabase instance = AwardDatabase._init();
  static Database? _database;

  AwardDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('awards.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE awards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        organization TEXT NOT NULL,
        date TEXT NOT NULL,
        description TEXT,
        category TEXT
      )
    ''');
  }

  Future<Award> create(Award award) async {
    final db = await instance.database;
    final id = await db.insert('awards', award.toMap());
    return award.copyWith(id: id);
  }

  Future<List<Award>> readAllAwards() async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query('awards', orderBy: orderBy);
    return result.map((json) => Award.fromMap(json)).toList();
  }

  Future<int> update(Award award) async {
    final db = await instance.database;
    return db.update(
      'awards',
      award.toMap(),
      where: 'id = ?',
      whereArgs: [award.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete('awards', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}

extension Copy on Award {
  Award copyWith({
    int? id,
    String? title,
    String? organization,
    String? date,
    String? description,
    String? category,
  }) {
    return Award(
      id: id ?? this.id,
      title: title ?? this.title,
      organization: organization ?? this.organization,
      date: date ?? this.date,
      description: description ?? this.description,
      category: category ?? this.category,
    );
  }
}
