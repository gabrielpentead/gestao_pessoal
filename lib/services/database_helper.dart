// services/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';

class DatabaseHelper {
  static Database? _database;
  static const String _tableName = 'expenses';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    return await openDatabase(
      join(dbPath, 'expenses.db'),
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE $_tableName(id INTEGER PRIMARY KEY AUTOINCREMENT, description TEXT, value REAL, date TEXT)',
        );
      },
      version: 1,
    );
  }

  Future<void> insertExpense(Expense expense) async {
    final db = await database;
    await db.insert(
      _tableName,
      expense.toMapForDb(), // Usaremos um método específico para inserção
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Expense>> getExpenses() async {
    final db = await database;
    final maps = await db.query(_tableName, orderBy: 'date DESC');
    return List.generate(maps.length, (i) => Expense.fromMap(maps[i]));
  }

  // --- NOVO MÉTODO PARA ATUALIZAR ---
  Future<void> updateExpense(Expense expense) async {
    final db = await database;
    await db.update(
      _tableName,
      expense.toMapForDb(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  // --- NOVO MÉTODO PARA DELETAR ---
  Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}