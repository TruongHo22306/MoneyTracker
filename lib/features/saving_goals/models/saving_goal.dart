class SavingGoalStatuses {
  static const String active = 'active';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';
}

class SavingGoal {
  final int? id;
  final String name;
  final int targetAmount;
  final int currentAmount;
  final DateTime? deadline;
  final String status;
  final DateTime createdAt;

  const SavingGoal({
    this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.deadline,
    required this.status,
    required this.createdAt,
  });

  double get progress {
    if (targetAmount <= 0) {
      return 0;
    }

    final value = currentAmount / targetAmount;

    if (value < 0) {
      return 0;
    }

    if (value > 1) {
      return 1;
    }

    return value;
  }

  int get remainingAmount {
    final remaining = targetAmount - currentAmount;

    if (remaining < 0) {
      return 0;
    }

    return remaining;
  }

  bool get isCompleted {
    return status == SavingGoalStatuses.completed;
  }

  SavingGoal copyWith({
    int? id,
    String? name,
    int? targetAmount,
    int? currentAmount,
    DateTime? deadline,
    String? status,
    DateTime? createdAt,
  }) {
    return SavingGoal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'deadline': deadline?.toIso8601String(),
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SavingGoal.fromMap(Map<String, dynamic> map) {
    final deadlineValue = map['deadline'] as String?;

    return SavingGoal(
      id: map['id'] as int?,
      name: map['name'] as String,
      targetAmount: map['target_amount'] as int,
      currentAmount: map['current_amount'] as int,
      deadline: deadlineValue == null ? null : DateTime.parse(deadlineValue),
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
