import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:money_tracker/app.dart';
import 'package:money_tracker/core/settings/app_settings_controller.dart';
import 'package:money_tracker/core/theme/app_colors.dart';
import 'package:money_tracker/core/theme/app_theme.dart';
import 'package:money_tracker/core/tour/app_tour_service.dart';
import 'package:money_tracker/core/tour/models/app_tour_step.dart';
import 'package:money_tracker/core/tour/widgets/app_tour_coach_card.dart';
import 'package:money_tracker/core/utils/money_formatter.dart';
import 'package:money_tracker/features/dashboard/screens/dashboard_screen.dart';
import 'package:money_tracker/features/dashboard/widgets/summary_card.dart';
import 'package:money_tracker/features/transactions/screens/add_transaction_screen.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({
      'first_launch_onboarding_completed': true,
    });
  });

  test('Interactive tour does not restart after completion', () async {
    SharedPreferences.setMockInitialValues({
      'interactive_tour_active': false,
      'interactive_tour_completed': true,
      'interactive_tour_step': 0,
    });

    await AppTourService.start();

    expect(await AppTourService.isActive(), false);
    expect(await AppTourService.isCompleted(), true);
    expect(await AppTourService.getCurrentStep(), 0);
  });

  testWidgets('Money manager app smoke test', (WidgetTester tester) async {
    final settingsController = AppSettingsController();
    await tester.pumpWidget(
      MoneyManagerApp(settingsController: settingsController),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(SummaryCard), findsNWidgets(3));
    expect(find.byIcon(Icons.add), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.byType(AddTransactionScreen), findsOneWidget);
  });

  testWidgets('Interactive tour coach renders with app button theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        home: Stack(
          children: [
            AppTourCoachCard(
              step: AppTourSteps.steps.first,
              currentStepIndex: 0,
              totalSteps: AppTourSteps.steps.length,
              onNext: () {},
              onBack: () {},
              onSkip: () {},
            ),
          ],
        ),
      ),
    );

    expect(find.byType(AppTourCoachCard), findsOneWidget);
    expect(find.text('Đây là Dashboard'), findsOneWidget);
  });

  testWidgets('Interactive tour action step leaves plus button area clear', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        home: SizedBox(
          width: 390,
          height: 800,
          child: Stack(
            children: [
              AppTourCoachCard(
                step: AppTourSteps.steps[1],
                currentStepIndex: 1,
                totalSteps: AppTourSteps.steps.length,
                onNext: () {},
                onBack: () {},
                onSkip: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(AppTourCoachCard), findsOneWidget);
    expect(find.text('Thêm giao dịch đầu tiên'), findsOneWidget);
    expect(find.text('Thao tác trên app'), findsOneWidget);

    final coachBottom = tester
        .getBottomLeft(find.byKey(const Key('app_tour_coach_card_surface')))
        .dy;
    expect(coachBottom, lessThan(560));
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
