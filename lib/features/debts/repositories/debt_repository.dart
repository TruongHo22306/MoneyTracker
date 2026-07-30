import '../../../core/database/app_database.dart';
import '../models/debt.dart';
import '../models/debt_payment.dart';

class DebtRepository {
  DebtRepository._privateConstructor();

  static final DebtRepository instance = DebtRepository._privateConstructor();

  static const String debtsTableName = 'debts';
  static const String debtPaymentsTableName = 'debt_payments';

  Future<int> insertDebt(Debt debt) async {
    final db = await AppDatabase.instance.database;

    return db.insert(debtsTableName, debt.toMap());
  }

  Future<List<Debt>> getAllDebts() async {
    final db = await AppDatabase.instance.database;

    final rows = await db.query(
      debtsTableName,
      orderBy: '''
        CASE status
          WHEN 'unpaid' THEN 0
          WHEN 'partial' THEN 1
          WHEN 'paid' THEN 2
          ELSE 3
        END,
        due_date IS NULL,
        due_date ASC,
        created_at DESC
      ''',
    );

    return rows.map(Debt.fromMap).toList();
  }

  Future<List<Debt>> getDebtsByType(String type) async {
    final db = await AppDatabase.instance.database;

    final rows = await db.query(
      debtsTableName,
      where: 'type = ?',
      whereArgs: [type],
      orderBy: '''
        CASE status
          WHEN 'unpaid' THEN 0
          WHEN 'partial' THEN 1
          WHEN 'paid' THEN 2
          ELSE 3
        END,
        due_date IS NULL,
        due_date ASC,
        created_at DESC
      ''',
    );

    return rows.map(Debt.fromMap).toList();
  }

  Future<List<DebtPayment>> getPaymentsByDebt(int debtId) async {
    final db = await AppDatabase.instance.database;

    final rows = await db.query(
      debtPaymentsTableName,
      where: 'debt_id = ?',
      whereArgs: [debtId],
      orderBy: 'payment_date DESC, created_at DESC',
    );

    return rows.map(DebtPayment.fromMap).toList();
  }

  Future<void> addPaymentToDebt({
    required Debt debt,
    required int paymentAmount,
    required DateTime paymentDate,
    required String note,
  }) async {
    final debtId = debt.id;

    if (debtId == null) {
      throw ArgumentError('Debt id is required');
    }

    if (paymentAmount <= 0) {
      throw ArgumentError('Payment amount must be greater than zero');
    }

    if (paymentAmount > debt.remainingAmount) {
      throw ArgumentError('Payment amount cannot exceed remaining amount');
    }

    final db = await AppDatabase.instance.database;

    final newRemainingAmount = debt.remainingAmount - paymentAmount;
    final newStatus = resolveDebtStatus(
      amount: debt.amount,
      remainingAmount: newRemainingAmount,
    );

    await db.transaction((txn) async {
      await txn.insert(
        debtPaymentsTableName,
        DebtPayment(
          debtId: debtId,
          amount: paymentAmount,
          paymentDate: paymentDate,
          note: note,
          createdAt: DateTime.now(),
        ).toMap(),
      );

      await txn.update(
        debtsTableName,
        {'remaining_amount': newRemainingAmount, 'status': newStatus},
        where: 'id = ?',
        whereArgs: [debtId],
      );
    });
  }

  Future<int> deleteDebt(int id) async {
    final db = await AppDatabase.instance.database;

    return db.delete(debtsTableName, where: 'id = ?', whereArgs: [id]);
  }

  String resolveDebtStatus({
    required int amount,
    required int remainingAmount,
  }) {
    if (remainingAmount <= 0) {
      return DebtStatuses.paid;
    }

    if (remainingAmount < amount) {
      return DebtStatuses.partial;
    }

    return DebtStatuses.unpaid;
  }

  int calculateTotalLendRemaining(List<Debt> debts) {
    return debts
        .where((debt) => debt.type == DebtTypes.lend)
        .fold<int>(0, (total, debt) => total + debt.remainingAmount);
  }

  int calculateTotalBorrowRemaining(List<Debt> debts) {
    return debts
        .where((debt) => debt.type == DebtTypes.borrow)
        .fold<int>(0, (total, debt) => total + debt.remainingAmount);
  }

  int calculateNetDebtBalance(List<Debt> debts) {
    final lendRemaining = calculateTotalLendRemaining(debts);
    final borrowRemaining = calculateTotalBorrowRemaining(debts);

    return lendRemaining - borrowRemaining;
  }
}

/*
lend:
- Người khác nợ mình
- remaining_amount là số tiền người khác còn nợ mình

borrow:
- Mình nợ người khác
- remaining_amount là số tiền mình còn phải trả
*/
