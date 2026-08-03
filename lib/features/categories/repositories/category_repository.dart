import '../../../core/database/app_database.dart';
import '../models/transaction_category.dart';

class CategoryRepository {
  CategoryRepository._privateConstructor();

  static final CategoryRepository instance =
      CategoryRepository._privateConstructor();

  static const String tableName = 'categories';

  Future<List<TransactionCategory>> getCategories({
    String? type,
    bool includeInactive = false,
  }) async {
    final db = await AppDatabase.instance.database;

    final whereParts = <String>[];
    final whereArgs = <Object?>[];

    if (type != null && type != 'all') {
      whereParts.add('type = ?');
      whereArgs.add(type);
    }

    if (!includeInactive) {
      whereParts.add('is_active = 1');
    }

    final rows = await db.query(
      tableName,
      where: whereParts.isEmpty ? null : whereParts.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: '''
        type ASC,
        is_default DESC,
        name ASC
      ''',
    );

    return rows.map(TransactionCategory.fromMap).toList();
  }

  Future<TransactionCategory?> getCategoryById(int id) async {
    final db = await AppDatabase.instance.database;

    final rows = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return TransactionCategory.fromMap(rows.first);
  }

  Future<int> insertCategory(TransactionCategory category) async {
    final db = await AppDatabase.instance.database;

    return db.insert(tableName, category.toMap());
  }

  Future<int> updateCategory(TransactionCategory category) async {
    final db = await AppDatabase.instance.database;

    final id = category.id;

    if (id == null) {
      throw ArgumentError('Category id is required for update');
    }

    final data = category.toMap();
    data.remove('id');
    data.remove('created_at');
    data.remove('is_default');

    return db.update(tableName, data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deactivateCategory(int id) async {
    final db = await AppDatabase.instance.database;

    return db.update(
      tableName,
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> reactivateCategory(int id) async {
    final db = await AppDatabase.instance.database;

    return db.update(
      tableName,
      {'is_active': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> hasCategoryWithName({
    required String name,
    required String type,
    int? exceptId,
  }) async {
    final db = await AppDatabase.instance.database;

    final whereParts = ['LOWER(name) = LOWER(?)', 'type = ?'];

    final whereArgs = <Object?>[name.trim(), type];

    if (exceptId != null) {
      whereParts.add('id != ?');
      whereArgs.add(exceptId);
    }

    final rows = await db.query(
      tableName,
      columns: ['id'],
      where: whereParts.join(' AND '),
      whereArgs: whereArgs,
      limit: 1,
    );

    return rows.isNotEmpty;
  }
}
