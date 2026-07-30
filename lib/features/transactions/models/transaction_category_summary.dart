class TransactionCategorySummary {
  final String category;
  final int totalAmount;
  final int transactionCount;
  final double percentage;

  const TransactionCategorySummary({
    required this.category,
    required this.totalAmount,
    required this.transactionCount,
    required this.percentage,
  });
}
