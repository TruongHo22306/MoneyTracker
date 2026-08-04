import 'package:flutter/material.dart';

import '../../../core/onboarding/onboarding_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/tour/app_tour_service.dart';

class OnboardingChoiceScreen extends StatelessWidget {
  final VoidCallback onCompleted;

  const OnboardingChoiceScreen({super.key, required this.onCompleted});

  Future<void> startAsNewUser(BuildContext context) async {
    await AppTourService.start();
    await OnboardingService.markCompleted();

    onCompleted();
  }

  Future<void> continueAsExistingUser() async {
    await AppTourService.finish();
    await OnboardingService.markCompleted();

    onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: Container(
                    width: 136,
                    height: 136,
                    decoration: BoxDecoration(
                      color: AppColors.primaryStart,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryStart.withValues(alpha: 0.28),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Image.asset(
                        'assets/branding/onboarding_wallet.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Chào mừng đến với Money Tracker',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Text(
                  'Trước khi bắt đầu, hãy cho chúng tôi biết bạn muốn được hướng dẫn từ đầu hay đã quen với Money Tracker.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    height: 1.45,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 28),

                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      startAsNewUser(context);
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(18),
                      child: Row(
                        children: [
                          CircleAvatar(child: Icon(Icons.waving_hand_outlined)),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tôi là người mới',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Hiển thị hướng dẫn từng phần để biết cách quản lý thu chi, tiết kiệm và sổ nợ.',
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: continueAsExistingUser,
                    child: const Padding(
                      padding: EdgeInsets.all(18),
                      child: Row(
                        children: [
                          CircleAvatar(child: Icon(Icons.check_circle_outline)),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tôi đã từng sử dụng',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Bỏ qua hướng dẫn ban đầu. Bạn vẫn có thể xem hướng dẫn trong phần Cài đặt.',
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Bạn có thể xem lại hướng dẫn bất cứ lúc nào trong Cài đặt > Hướng dẫn sử dụng.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
