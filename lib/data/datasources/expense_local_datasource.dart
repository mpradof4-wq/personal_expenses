import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/expense_model.dart';

class ExpenseLocalDatasource {
  static Database? _db;

  Future<Database> get _database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'expenses.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE expenses (
          id          TEXT PRIMARY KEY,
          amount      REAL NOT NULL,
          category    TEXT NOT NULL,
          description TEXT NOT NULL,
          date        TEXT NOT NULL,
          period      TEXT NOT NULL
        )
      '''),
    );
  }

  Future<List<ExpenseModel>> fetchAll() async {
    final db   = await _database;
    final rows = await db.query('expenses', orderBy: 'date DESC');
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<List<ExpenseModel>> fetchByPeriod(String period) async {
    final db   = await _database;
    final rows = await db.query(
      'expenses',
      where:     'period = ?',
      whereArgs: [period],
      orderBy:   'date DESC',
    );
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<List<ExpenseModel>> fetchByCategory(String category) async {
    final db   = await _database;
    final rows = await db.query(
      'expenses',
      where:     'category = ?',
      whereArgs: [category],
      orderBy:   'date DESC',
    );
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<void> insert(ExpenseModel model) async {
    final db = await _database;
    await db.insert(
      'expenses',
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(ExpenseModel model) async {
    final db = await _database;
    await db.update(
      'expenses',
      model.toMap(),
      where:     'id = ?',
      whereArgs: [model.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}
