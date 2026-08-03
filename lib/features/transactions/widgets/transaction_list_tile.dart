import 'package:flutter/material.dart';

import '../../../core/utils/category_icon_helper.dart';
import '../../../core/utils/money_formatter.dart';
import '../models/app_transaction.dart';

class TransactionListTile extends StatelessWidget {
  final AppTransaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const TransactionListTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final bool isExpense = transaction.type == TransactionTypes.expense;

    return Card(
      child: ListTile(
        onTap: onTap,
        onLongPress: onLongPress,
        leading: CircleAvatar(
          child: Icon(
            CategoryIconHelper.getTransactionIcon(
              transactionType: transaction.type,
              category: transaction.category,
              iconKey: transaction.categoryIconKey,
            ),
          ),
        ),
        title: Text(transaction.category),
        subtitle: Text(_buildSubtitle()),
        trailing: Text(
          MoneyFormatter.formatSignedVnd(
            amount: transaction.amount,
            transactionType: transaction.type,
          ),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isExpense ? Colors.red : Colors.green,
          ),
        ),
      ),
    );
  }

  String _buildSubtitle() {
    final dateText = MoneyFormatter.formatDate(transaction.transactionDate);
    final note = transaction.note.trim();

    if (note.isEmpty) {
      return dateText;
    }

    return '$note • $dateText';
  }
}
