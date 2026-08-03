class TransactionTypes {
  static const String income = 'income';
  static const String expense = 'expense';
}

class AppTransaction {
  final int? id;
  final String type;
  final int? categoryId;
  final String category;
  final String? categoryIconKey;
  final int amount;
  final String note;
  final DateTime transactionDate;
  final DateTime createdAt;

  const AppTransaction({
    this.id,
    required this.type,
    this.categoryId,
    required this.category,
    this.categoryIconKey,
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
    int? categoryId,
    String? category,
    String? categoryIconKey,
    int? amount,
    String? note,
    DateTime? transactionDate,
    DateTime? createdAt,
  }) {
    return AppTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
      categoryIconKey: categoryIconKey ?? this.categoryIconKey,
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
      'category_id': categoryId,
      'category': category,
      'amount': amount,
      'note': note,
      'transaction_date': transactionDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AppTransaction.fromMap(Map<String, dynamic> map) {
    return AppTransaction(
      id: _readNullableInt(map, 'id'),
      type: map['type'] as String,
      categoryId: _readNullableInt(map, 'category_id'),
      category: _readString(
        map,
        preferredKey: 'resolved_category',
        fallbackKey: 'category',
      ),
      categoryIconKey: map['category_icon_key'] as String?,
      amount: _readInt(map, 'amount'),
      note: map['note'] as String? ?? '',
      transactionDate: DateTime.parse(map['transaction_date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  static String _readString(
    Map<String, dynamic> map, {
    required String preferredKey,
    required String fallbackKey,
  }) {
    final preferredValue = map[preferredKey];

    if (preferredValue is String && preferredValue.trim().isNotEmpty) {
      return preferredValue;
    }

    final fallbackValue = map[fallbackKey];

    if (fallbackValue is String && fallbackValue.trim().isNotEmpty) {
      return fallbackValue;
    }

    return '';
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

  static int? _readNullableInt(Map<String, dynamic> map, String key) {
    final value = map[key];

    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString());
  }
}
