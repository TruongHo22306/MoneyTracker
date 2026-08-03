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
  /// v4: categories, app_transactions.category_id
  static const int databaseVersion = 4;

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
    await _createCategoriesTable(db);
    await _insertDefaultCategories(db);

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

    if (oldVersion < 4) {
      await _createCategoriesTable(db);
      await _insertDefaultCategories(db);
      await _addCategoryIdToTransactionsIfNeeded(db);
      await _insertCategoriesFromExistingTransactions(db);
      await _migrateTransactionCategoryIds(db);
    }
  }

  Future<void> _createCategoriesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
        icon_key TEXT NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0 CHECK(is_default IN (0, 1)),
        is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0, 1)),
        created_at TEXT NOT NULL,
        UNIQUE(name, type)
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_categories_type
      ON categories(type)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_categories_is_active
      ON categories(is_active)
    ''');
  }

  Future<void> _insertDefaultCategories(DatabaseExecutor db) async {
    final now = DateTime.now().toIso8601String();

    final defaultCategories = [
      {
        'name': 'Ăn uống',
        'type': 'expense',
        'icon_key': 'restaurant',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Đi lại',
        'type': 'expense',
        'icon_key': 'transport',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Mua sắm',
        'type': 'expense',
        'icon_key': 'shopping',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Học tập',
        'type': 'expense',
        'icon_key': 'education',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Giải trí',
        'type': 'expense',
        'icon_key': 'game',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Nhà cửa',
        'type': 'expense',
        'icon_key': 'home',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Sức khỏe',
        'type': 'expense',
        'icon_key': 'health',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Khác',
        'type': 'expense',
        'icon_key': 'category',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Lương',
        'type': 'income',
        'icon_key': 'work',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Thưởng',
        'type': 'income',
        'icon_key': 'gift',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Được cho',
        'type': 'income',
        'icon_key': 'donation',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Bán đồ',
        'type': 'income',
        'icon_key': 'sell',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Đầu tư',
        'type': 'income',
        'icon_key': 'investment',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
      {
        'name': 'Khác',
        'type': 'income',
        'icon_key': 'payments',
        'is_default': 1,
        'is_active': 1,
        'created_at': now,
      },
    ];

    final batch = db.batch();

    for (final category in defaultCategories) {
      batch.insert(
        'categories',
        category,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> _createTransactionsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
        category_id INTEGER,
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

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_app_transactions_category_id
      ON app_transactions(category_id)
    ''');
  }

  Future<void> _addCategoryIdToTransactionsIfNeeded(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(app_transactions)');

    final hasCategoryId = columns.any(
      (column) => column['name'] == 'category_id',
    );

    if (hasCategoryId) {
      return;
    }

    await db.execute('''
      ALTER TABLE app_transactions
      ADD COLUMN category_id INTEGER
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_app_transactions_category_id
      ON app_transactions(category_id)
    ''');
  }

  Future<void> _insertCategoriesFromExistingTransactions(Database db) async {
    await db.execute('''
      INSERT OR IGNORE INTO categories (
        name,
        type,
        icon_key,
        is_default,
        is_active,
        created_at
      )
      SELECT DISTINCT
        category,
        type,
        'category',
        0,
        1,
        datetime('now')
      FROM app_transactions
      WHERE category IS NOT NULL
        AND TRIM(category) != ''
    ''');
  }

  Future<void> _migrateTransactionCategoryIds(Database db) async {
    await db.execute('''
      UPDATE app_transactions
      SET category_id = (
        SELECT categories.id
        FROM categories
        WHERE categories.name = app_transactions.category
          AND categories.type = app_transactions.type
        LIMIT 1
      )
      WHERE category_id IS NULL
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

  Future<void> resetAllData() async {
    final db = await database;

    await db.transaction((transaction) async {
      await transaction.delete('debt_payments');
      await transaction.delete('debts');
      await transaction.delete('app_transactions');
      await transaction.delete('saving_goals');
      await transaction.delete('categories');

      await transaction.rawDelete('''
        DELETE FROM sqlite_sequence
        WHERE name IN (
          'debt_payments',
          'debts',
          'app_transactions',
          'saving_goals',
          'categories'
        )
      ''');

      await _insertDefaultCategories(transaction);
    });
  }

  Future<void> closeDatabase() async {
    final db = _database;

    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
