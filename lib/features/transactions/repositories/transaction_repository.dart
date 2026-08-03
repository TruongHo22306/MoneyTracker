import '../../../core/database/app_database.dart';
import '../../../core/utils/date_range_helper.dart';
import '../models/app_transaction.dart';
import '../models/transaction_category_summary.dart';

class TransactionRepository {
  TransactionRepository._privateConstructor();

  static final TransactionRepository instance =
      TransactionRepository._privateConstructor();

  static const String tableName = 'app_transactions';

  Future<int> insertTransaction(AppTransaction transaction) async {
    final db = await AppDatabase.instance.database;

    return db.insert(tableName, transaction.toMap());
  }

  Future<int> updateTransaction(AppTransaction transaction) async {
    final db = await AppDatabase.instance.database;

    final id = transaction.id;

    if (id == null) {
      throw ArgumentError('Transaction id is required for update');
    }

    final data = transaction.toMap();
    data.remove('id');

    return db.update(tableName, data, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<AppTransaction>> getAllTransactions({String? type}) async {
    return getTransactions(type: type);
  }

  Future<List<AppTransaction>> getTransactionsByMonth(
    DateTime month, {
    String? type,
  }) async {
    return getTransactions(
      startDate: DateRangeHelper.startOfMonth(month),
      endDate: DateRangeHelper.startOfNextMonth(month),
      type: type,
    );
  }

  Future<List<AppTransaction>> getTransactionsByWeek(
    DateTime date, {
    String? type,
  }) async {
    return getTransactions(
      startDate: DateRangeHelper.startOfWeek(date),
      endDate: DateRangeHelper.startOfNextWeek(date),
      type: type,
    );
  }

  Future<List<AppTransaction>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? type,
    int? limit,
  }) async {
    final db = await AppDatabase.instance.database;

    final whereParts = <String>[];
    final whereArgs = <Object?>[];

    if (startDate != null) {
      whereParts.add('t.transaction_date >= ?');
      whereArgs.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      whereParts.add('t.transaction_date < ?');
      whereArgs.add(endDate.toIso8601String());
    }

    if (type != null && type != 'all') {
      whereParts.add('t.type = ?');
      whereArgs.add(type);
    }

    final sql = StringBuffer('''
      SELECT
        t.*,
        COALESCE(c.name, t.category) AS resolved_category,
        c.icon_key AS category_icon_key
      FROM app_transactions t
      LEFT JOIN categories c ON c.id = t.category_id
    ''');

    if (whereParts.isNotEmpty) {
      sql.write(' WHERE ${whereParts.join(' AND ')}');
    }

    sql.write(' ORDER BY t.transaction_date DESC, t.created_at DESC');

    if (limit != null) {
      sql.write(' LIMIT ?');
      whereArgs.add(limit);
    }

    final rows = await db.rawQuery(sql.toString(), whereArgs);

    return rows.map(AppTransaction.fromMap).toList();
  }

  Future<int> deleteTransaction(int id) async {
    final db = await AppDatabase.instance.database;

    return db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  int calculateTotalIncome(List<AppTransaction> transactions) {
    return transactions
        .where((transaction) => transaction.type == TransactionTypes.income)
        .fold<int>(0, (total, transaction) => total + transaction.amount);
  }

  int calculateTotalExpense(List<AppTransaction> transactions) {
    return transactions
        .where((transaction) => transaction.type == TransactionTypes.expense)
        .fold<int>(0, (total, transaction) => total + transaction.amount);
  }

  int calculateBalance(List<AppTransaction> transactions) {
    final income = calculateTotalIncome(transactions);
    final expense = calculateTotalExpense(transactions);

    return income - expense;
  }

  List<TransactionCategorySummary> calculateExpenseCategorySummaries(
    List<AppTransaction> transactions,
  ) {
    final expenseTransactions = transactions.where(
      (transaction) => transaction.type == TransactionTypes.expense,
    );

    final totalExpense = expenseTransactions.fold<int>(
      0,
      (total, transaction) => total + transaction.amount,
    );

    final amountByCategory = <String, int>{};
    final countByCategory = <String, int>{};

    for (final transaction in expenseTransactions) {
      amountByCategory[transaction.category] =
          (amountByCategory[transaction.category] ?? 0) + transaction.amount;

      countByCategory[transaction.category] =
          (countByCategory[transaction.category] ?? 0) + 1;
    }

    final summaries = amountByCategory.entries.map((entry) {
      final category = entry.key;
      final amount = entry.value;

      return TransactionCategorySummary(
        category: category,
        totalAmount: amount,
        transactionCount: countByCategory[category] ?? 0,
        percentage: totalExpense == 0 ? 0 : amount / totalExpense,
      );
    }).toList();

    summaries.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));

    return summaries;
  }

  TransactionCategorySummary? getTopExpenseCategory(
    List<AppTransaction> transactions,
  ) {
    final summaries = calculateExpenseCategorySummaries(transactions);

    if (summaries.isEmpty) {
      return null;
    }

    return summaries.first;
  }
}
