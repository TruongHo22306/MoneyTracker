class DebtTypes {
  static const String lend = 'lend';
  static const String borrow = 'borrow';
}

class DebtStatuses {
  static const String unpaid = 'unpaid';
  static const String partial = 'partial';
  static const String paid = 'paid';
}

class Debt {
  final int? id;
  final String personName;
  final String type;
  final int amount;
  final int remainingAmount;
  final DateTime? dueDate;
  final String status;
  final String note;
  final DateTime createdAt;

  const Debt({
    this.id,
    required this.personName,
    required this.type,
    required this.amount,
    required this.remainingAmount,
    required this.dueDate,
    required this.status,
    required this.note,
    required this.createdAt,
  });

  bool get isLend => type == DebtTypes.lend;

  bool get isBorrow => type == DebtTypes.borrow;

  bool get isPaid => status == DebtStatuses.paid;

  int get paidAmount {
    final value = amount - remainingAmount;

    if (value < 0) {
      return 0;
    }

    return value;
  }

  double get paymentProgress {
    if (amount <= 0) {
      return 0;
    }

    final value = paidAmount / amount;

    if (value < 0) {
      return 0;
    }

    if (value > 1) {
      return 1;
    }

    return value;
  }

  Debt copyWith({
    int? id,
    String? personName,
    String? type,
    int? amount,
    int? remainingAmount,
    DateTime? dueDate,
    String? status,
    String? note,
    DateTime? createdAt,
  }) {
    return Debt(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'person_name': personName,
      'type': type,
      'amount': amount,
      'remaining_amount': remainingAmount,
      'due_date': dueDate?.toIso8601String(),
      'status': status,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Debt.fromMap(Map<String, dynamic> map) {
    final dueDateValue = map['due_date'] as String?;

    return Debt(
      id: map['id'] as int?,
      personName: map['person_name'] as String,
      type: map['type'] as String,
      amount: _readInt(map, 'amount'),
      remainingAmount: _readInt(map, 'remaining_amount'),
      dueDate: dueDateValue == null ? null : DateTime.parse(dueDateValue),
      status: map['status'] as String,
      note: map['note'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  static int _readInt(Map<String, dynamic> map, String key) {
    final value = map[key];

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.parse(value.toString());
  }
}
