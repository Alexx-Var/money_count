import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/transaction_entry.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  Database? _db;

  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ai_finance_tracker.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE entries(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date INTEGER NOT NULL,
            type TEXT NOT NULL,
            category TEXT NOT NULL,
            amount INTEGER NOT NULL,
            description TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertEntry(TransactionEntry e) async {
    return await _db!.insert('entries', e.toMap());
  }

  Future<List<TransactionEntry>> getEntriesBetween(DateTime from, DateTime to) async {
    final List<Map<String, dynamic>> rows = await _db!.query(
      'entries',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [from.millisecondsSinceEpoch, to.millisecondsSinceEpoch],
      orderBy: 'date DESC',
    );
    return rows.map((m) => TransactionEntry.fromMap(m)).toList();
  }

  Future<void> deleteAll() async {
    await _db!.delete('entries');
  }
}
