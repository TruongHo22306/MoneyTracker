import 'package:flutter/material.dart';

class AppTourStep {
  final int tabIndex;
  final IconData icon;
  final String title;
  final String message;
  final String primaryActionLabel;
  final bool requiresUserAction;

  const AppTourStep({
    required this.tabIndex,
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryActionLabel,
    this.requiresUserAction = false,
  });
}

class AppTourSteps {
  AppTourSteps._();

  static const List<AppTourStep> steps = [
    AppTourStep(
      tabIndex: 0,
      icon: Icons.dashboard_outlined,
      title: 'Đây là Dashboard',
      message:
          'Dashboard giúp bạn xem nhanh tổng thu, tổng chi, số dư và báo cáo chi tiêu trong tháng. Bạn có thể đổi tháng để xem lại dữ liệu cũ.',
      primaryActionLabel: 'Tiếp tục',
    ),
    AppTourStep(
      tabIndex: 0,
      icon: Icons.add_circle_outline,
      title: 'Thêm giao dịch đầu tiên',
      message:
          'Bây giờ hãy bấm nút + thật ở màn hình này để thêm một khoản thu hoặc khoản chi. Sau khi bạn lưu giao dịch, hướng dẫn sẽ tự chuyển sang bước tiếp theo.',
      primaryActionLabel: 'Tôi sẽ bấm nút +',
      requiresUserAction: true,
    ),
    AppTourStep(
      tabIndex: 1,
      icon: Icons.receipt_long_outlined,
      title: 'Tab Giao dịch',
      message:
          'Đây là nơi xem lại lịch sử thu chi. Bạn có thể lọc theo tuần, tháng, tất cả, hoặc lọc riêng khoản thu và khoản chi.',
      primaryActionLabel: 'Tiếp tục',
    ),
    AppTourStep(
      tabIndex: 2,
      icon: Icons.savings_outlined,
      title: 'Tab Tiết kiệm',
      message:
          'Ở đây bạn có thể tạo mục tiêu tiết kiệm như mua laptop, đi du lịch hoặc quỹ khẩn cấp. App sẽ giúp bạn theo dõi tiến độ.',
      primaryActionLabel: 'Tiếp tục',
    ),
    AppTourStep(
      tabIndex: 3,
      icon: Icons.account_balance_outlined,
      title: 'Tab Sổ nợ',
      message:
          'Sổ nợ giúp bạn quản lý ai đang nợ mình và mình đang nợ ai. Bạn cũng có thể cập nhật thanh toán một phần.',
      primaryActionLabel: 'Tiếp tục',
    ),
    AppTourStep(
      tabIndex: 4,
      icon: Icons.settings_outlined,
      title: 'Tab Cài đặt',
      message:
          'Trong Cài đặt, bạn có thể đổi giao diện, bật khóa app, quản lý danh mục, export/import backup, xem hướng dẫn sử dụng và Privacy Policy.',
      primaryActionLabel: 'Hoàn thành',
    ),
  ];
}
