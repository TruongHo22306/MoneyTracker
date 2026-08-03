import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:money_tracker/app.dart';
import 'package:money_tracker/core/settings/app_settings_controller.dart';
import 'package:money_tracker/core/theme/app_colors.dart';
import 'package:money_tracker/core/utils/money_formatter.dart';
import 'package:money_tracker/features/dashboard/screens/dashboard_screen.dart';
import 'package:money_tracker/features/dashboard/widgets/summary_card.dart';
import 'package:money_tracker/features/transactions/screens/add_transaction_screen.dart';

void main() {
  testWidgets('Money manager app smoke test', (WidgetTester tester) async {
    final settingsController = AppSettingsController();
    await tester.pumpWidget(
      MoneyManagerApp(settingsController: settingsController),
    );

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(SummaryCard), findsNWidgets(3));
    expect(find.byIcon(Icons.add), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.byType(AddTransactionScreen), findsOneWidget);
  });

  testWidgets('Negative balance summary is shown in red', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SummaryCard(
            title: 'Số dư',
            amount: -50000,
            icon: Icons.account_balance_wallet,
            warningText: 'Số dư âm',
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final amountText = tester.widget<Text>(
      find.text(MoneyFormatter.formatVnd(-50000)),
    );
    final warningText = tester.widget<Text>(find.text('Số dư âm'));

    expect(amountText.style?.color, AppColors.expenseText);
    expect(warningText.style?.color, AppColors.expenseText);
  });
}
