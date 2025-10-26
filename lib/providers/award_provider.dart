import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/award.dart';

class AwardProvider with ChangeNotifier {
  Database? _db;
  List<Award> _awards = [];

  List<Award> get awards => _awards;

  Future<void> initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'awards.db');

    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) {
        db.execute('''
          CREATE TABLE awards (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            organization TEXT,
            date TEXT,
            description TEXT,
            category TEXT,
            imagePath TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE awards ADD COLUMN imagePath TEXT');
        }
      },
    );
    await fetchAwards();
  }

  Future<void> fetchAwards() async {
    final data = await _db!.query('awards', orderBy: 'id DESC');
    _awards = data.map((e) => Award.fromMap(e)).toList();
    notifyListeners();
  }

  Future<void> addAward(Award award) async {
    await _db!.insert('awards', award.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    await fetchAwards();
  }

  Future<void> updateAward(Award award) async {
    await _db!.update(
      'awards',
      award.toMap(),
      where: 'id = ?',
      whereArgs: [award.id],
    );
    await fetchAwards();
  }

  Future<void> deleteAward(int id) async {
    await _db!.delete('awards', where: 'id = ?', whereArgs: [id]);
    await fetchAwards();
  }

  
  int get totalAwards => _awards.length;

  Map<String, int> get categoryStats {
    final Map<String, int> stats = {};
    for (final award in _awards) {
      stats[award.category] = (stats[award.category] ?? 0) + 1;
    }
    return stats;
  }
}
