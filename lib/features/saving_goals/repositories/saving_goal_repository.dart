import '../../../core/database/app_database.dart';
import '../models/saving_goal.dart';

class SavingGoalRepository {
  SavingGoalRepository._privateConstructor();

  static final SavingGoalRepository instance =
      SavingGoalRepository._privateConstructor();

  static const String tableName = 'saving_goals';

  Future<int> insertSavingGoal(SavingGoal savingGoal) async {
    final db = await AppDatabase.instance.database;

    return db.insert(tableName, savingGoal.toMap());
  }

  Future<List<SavingGoal>> getAllSavingGoals() async {
    final db = await AppDatabase.instance.database;

    final rows = await db.query(
      tableName,
      orderBy: '''
        CASE status
          WHEN 'active' THEN 0
          WHEN 'completed' THEN 1
          WHEN 'cancelled' THEN 2
          ELSE 3
        END,
        deadline IS NULL,
        deadline ASC,
        created_at DESC
      ''',
    );

    return rows.map(SavingGoal.fromMap).toList();
  }

  Future<int> updateCurrentAmount({
    required int id,
    required int currentAmount,
    required int targetAmount,
  }) async {
    final db = await AppDatabase.instance.database;

    final status = currentAmount >= targetAmount
        ? SavingGoalStatuses.completed
        : SavingGoalStatuses.active;

    return db.update(
      tableName,
      {'current_amount': currentAmount, 'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateStatus({required int id, required String status}) async {
    final db = await AppDatabase.instance.database;

    return db.update(
      tableName,
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteSavingGoal(int id) async {
    final db = await AppDatabase.instance.database;

    return db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  int calculateTotalTargetAmount(List<SavingGoal> goals) {
    return goals
        .where((goal) => goal.status != SavingGoalStatuses.cancelled)
        .fold<int>(0, (total, goal) => total + goal.targetAmount);
  }

  int calculateTotalCurrentAmount(List<SavingGoal> goals) {
    return goals
        .where((goal) => goal.status != SavingGoalStatuses.cancelled)
        .fold<int>(0, (total, goal) => total + goal.currentAmount);
  }
}
