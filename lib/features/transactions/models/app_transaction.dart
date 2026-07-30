class TransactionTypes {
  static const String income = 'income';
  static const String expense = 'expense';
}

class AppTransaction {
  final int? id;
  final String type;
  final String category;
  final int amount;
  final String note;
  final DateTime transactionDate;
  final DateTime createdAt;

  const AppTransaction({
    this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.note,
    required this.transactionDate,
    required this.createdAt,
  });

  bool get isIncome => type == TransactionTypes.income;

  bool get isExpense => type == TransactionTypes.expense;

  AppTransaction copyWith({
    int? id,
    String? type,
    String? category,
    int? amount,
    String? note,
    DateTime? transactionDate,
    DateTime? createdAt,
  }) {
    return AppTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      transactionDate: transactionDate ?? this.transactionDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'category': category,
      'amount': amount,
      'note': note,
      'transaction_date': transactionDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AppTransaction.fromMap(Map<String, dynamic> map) {
    return AppTransaction(
      id: map['id'] as int?,
      type: map['type'] as String,
      category: map['category'] as String,
      amount: map['amount'] as int,
      note: map['note'] as String? ?? '',
      transactionDate: DateTime.parse(map['transaction_date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
