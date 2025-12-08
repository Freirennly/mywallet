import 'package:sqflite/sqflite.dart' as sql;
import 'package:path/path.dart' as path_lib;
import 'package:mywallet/models/transaction.dart' as my_transaction;  // Ubah ini

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static sql.Database? _database;

  Future<sql.Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialize database
  Future<sql.Database> _initDatabase() async {
    String dbPath = path_lib.join(await sql.getDatabasesPath(), 'mywallet.db');
    return await sql.openDatabase(
      dbPath,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Create tables
  Future<void> _onCreate(sql.Database db, int version) async {
    // Table untuk transaksi
    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        type TEXT NOT NULL,
        description TEXT,
        paymentMethod TEXT NOT NULL,
        receiptImage TEXT
      )
    ''');

    // Table untuk budget (opsional)
    await db.execute('''
      CREATE TABLE budgets(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Table untuk user settings (opsional)
    await db.execute('''
      CREATE TABLE settings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key TEXT NOT NULL UNIQUE,
        value TEXT NOT NULL
      )
    ''');
  }

  // ============ CRUD Operations untuk Transaksi ============

  // Insert transaksi baru
  Future<int> insertTransaction(my_transaction.Transaction transaction) async {
    sql.Database db = await database;
    return await db.insert('transactions', transaction.toMap());
  }

  // Get semua transaksi
  Future<List<my_transaction.Transaction>> getAllTransactions() async {
    sql.Database db = await database;
    final List<Map<String, dynamic>> maps = 
        await db.query('transactions', orderBy: 'date DESC');
    return List.generate(maps.length, (i) {
      return my_transaction.Transaction.fromMap(maps[i]);
    });
  }

  // Get transaksi berdasarkan ID
  Future<my_transaction.Transaction?> getTransaction(int id) async {
    sql.Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return my_transaction.Transaction.fromMap(maps.first);
    }
    return null;
  }

  // Update transaksi
  Future<int> updateTransaction(my_transaction.Transaction transaction) async {
    sql.Database db = await database;
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  // Delete transaksi
  Future<int> deleteTransaction(int id) async {
    sql.Database db = await database;
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get total income
  Future<double> getTotalIncome() async {
    sql.Database db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total 
      FROM transactions 
      WHERE type = 'income'
    ''');
    double total = result.first['total'] as double? ?? 0.0;
    return total;
  }

  // Get total expense
  Future<double> getTotalExpense() async {
    sql.Database db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total 
      FROM transactions 
      WHERE type = 'expense'
    ''');
    double total = result.first['total'] as double? ?? 0.0;
    return total;
  }

  // Get transactions by category
  Future<Map<String, double>> getExpensesByCategory() async {
    sql.Database db = await database;
    final result = await db.rawQuery('''
      SELECT category, SUM(amount) as total 
      FROM transactions 
      WHERE type = 'expense' 
      GROUP BY category
    ''');

    Map<String, double> categoryTotals = {};
    for (var row in result) {
      String category = row['category'] as String;
      double total = row['total'] as double? ?? 0.0;
      categoryTotals[category] = total;
    }
    return categoryTotals;
  }

  // Get transactions by date range
  Future<List<my_transaction.Transaction>> getTransactionsByDateRange(
    DateTime start, 
    DateTime end
  ) async {
    sql.Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [
        start.toIso8601String(),
        end.toIso8601String(),
      ],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) {
      return my_transaction.Transaction.fromMap(maps[i]);
    });
  }

  // Clear all data (untuk development)
  Future<void> clearAllData() async {
    sql.Database db = await database;
    await db.delete('transactions');
  }

  // Close database
  Future<void> close() async {
    sql.Database db = await database;
    await db.close();
  }
}