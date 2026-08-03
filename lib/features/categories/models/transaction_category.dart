class TransactionCategory {
  final int? id;
  final String name;
  final String type;
  final String iconKey;
  final bool isDefault;
  final bool isActive;
  final DateTime createdAt;

  const TransactionCategory({
    this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.isDefault,
    required this.isActive,
    required this.createdAt,
  });

  TransactionCategory copyWith({
    int? id,
    String? name,
    String? type,
    String? iconKey,
    bool? isDefault,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return TransactionCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconKey: iconKey ?? this.iconKey,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'icon_key': iconKey,
      'is_default': isDefault ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TransactionCategory.fromMap(Map<String, dynamic> map) {
    return TransactionCategory(
      id: _readNullableInt(map, 'id'),
      name: map['name'] as String,
      type: map['type'] as String,
      iconKey: map['icon_key'] as String? ?? 'category',
      isDefault: _readInt(map, 'is_default') == 1,
      isActive: _readInt(map, 'is_active') == 1,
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
