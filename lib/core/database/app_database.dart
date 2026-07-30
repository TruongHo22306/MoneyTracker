import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AppDatabase {
  AppDatabase._privateConstructor();

  static final AppDatabase instance = AppDatabase._privateConstructor();

  static const String databaseName = 'money_manager_mobile.db';

  /// v1: app_transactions
  /// v2: saving_goals
  /// v3: debts, debt_payments
  static const int databaseVersion = 3;

  static Database? _database;
  static bool _databaseFactoryInitialized = false;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _initDatabaseFactoryIfNeeded();

    final dbPath = await getDatabasesPath();
    final fullPath = path.join(dbPath, databaseName);

    _database = await openDatabase(
      fullPath,
      version: databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );

    return _database!;
  }

  void _initDatabaseFactoryIfNeeded() {
    if (_databaseFactoryInitialized) {
      return;
    }

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    _databaseFactoryInitialized = true;
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createTransactionsTable(db);
    await _createSavingGoalsTable(db);
    await _createDebtsTables(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSavingGoalsTable(db);
    }

    if (oldVersion < 3) {
      await _createDebtsTables(db);
    }
  }

  Future<void> _createTransactionsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
        category TEXT NOT NULL,
        amount INTEGER NOT NULL CHECK(amount > 0),
        note TEXT,
        transaction_date TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_app_transactions_transaction_date
      ON app_transactions(transaction_date)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_app_transactions_type
      ON app_transactions(type)
    ''');
  }

  Future<void> _createSavingGoalsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS saving_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        target_amount INTEGER NOT NULL CHECK(target_amount > 0),
        current_amount INTEGER NOT NULL DEFAULT 0 CHECK(current_amount >= 0),
        deadline TEXT,
        status TEXT NOT NULL CHECK(status IN ('active', 'completed', 'cancelled')),
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_saving_goals_status
      ON saving_goals(status)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_saving_goals_deadline
      ON saving_goals(deadline)
    ''');
  }

  Future<void> _createDebtsTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS debts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        person_name TEXT NOT NULL,
        type TEXT NOT NULL CHECK(type IN ('lend', 'borrow')),
        amount INTEGER NOT NULL CHECK(amount > 0),
        remaining_amount INTEGER NOT NULL CHECK(remaining_amount >= 0),
        due_date TEXT,
        status TEXT NOT NULL CHECK(status IN ('unpaid', 'partial', 'paid')),
        note TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS debt_payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        debt_id INTEGER NOT NULL,
        amount INTEGER NOT NULL CHECK(amount > 0),
        payment_date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (debt_id) REFERENCES debts(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_debts_type
      ON debts(type)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_debts_status
      ON debts(status)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_debts_due_date
      ON debts(due_date)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_debt_payments_debt_id
      ON debt_payments(debt_id)
    ''');
  }

  Future<void> closeDatabase() async {
    final db = _database;

    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
