import 'package:flutter/material.dart';

class UserGuideScreen extends StatelessWidget {
  const UserGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hướng dẫn sử dụng'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _IntroCard(),

          SizedBox(height: 16),

          _GuideSectionCard(
            icon: Icons.dashboard_outlined,
            title: '1. Dashboard',
            description:
                'Dashboard giúp bạn xem nhanh tình hình tài chính trong tháng.',
            steps: [
              'Xem tổng thu, tổng chi và số dư hiện tại.',
              'Dùng nút chọn tháng để xem dữ liệu của tháng khác.',
              'Xem báo cáo chi tiêu tháng để biết tổng chi tiêu, chi tiêu trung bình mỗi ngày và danh mục chi nhiều nhất.',
              'Khi chưa có dữ liệu, hãy bấm nút + để thêm giao dịch đầu tiên.',
            ],
          ),

          _GuideSectionCard(
            icon: Icons.add_card_outlined,
            title: '2. Thêm khoản thu / khoản chi',
            description:
                'Bạn có thể thêm giao dịch bằng nút + ở góc dưới màn hình.',
            steps: [
              'Bấm nút +.',
              'Chọn loại giao dịch: Khoản chi hoặc Khoản thu.',
              'Chọn danh mục phù hợp.',
              'Nhập số tiền, ghi chú và ngày giao dịch.',
              'Bấm Lưu để thêm giao dịch.',
              'Sau khi lưu, Dashboard và danh sách giao dịch sẽ tự cập nhật.',
            ],
          ),

          _GuideSectionCard(
            icon: Icons.edit_note_outlined,
            title: '3. Sửa hoặc xóa giao dịch',
            description:
                'Bạn có thể chỉnh sửa hoặc xóa giao dịch đã nhập sai.',
            steps: [
              'Vào tab Giao dịch.',
              'Bấm vào một giao dịch để mở màn hình chỉnh sửa.',
              'Cập nhật thông tin cần sửa rồi bấm Lưu.',
              'Để xóa, nhấn giữ vào giao dịch.',
              'Xác nhận xóa trong hộp thoại.',
            ],
          ),

          _GuideSectionCard(
            icon: Icons.category_outlined,
            title: '4. Quản lý danh mục',
            description:
                'Danh mục giúp bạn phân loại khoản thu và khoản chi rõ ràng hơn.',
            steps: [
              'Vào Cài đặt.',
              'Chọn Quản lý danh mục.',
              'Chọn loại danh mục: Khoản thu hoặc Khoản chi.',
              'Thêm danh mục mới nếu danh mục mặc định chưa đủ.',
              'Có thể sửa tên, đổi icon, ẩn hoặc khôi phục danh mục.',
              'Danh mục bị ẩn sẽ không hiện khi thêm giao dịch mới.',
            ],
          ),

          _GuideSectionCard(
            icon: Icons.receipt_long_outlined,
            title: '5. Danh sách giao dịch',
            description:
                'Tab Giao dịch giúp bạn xem lại lịch sử thu chi và lọc dữ liệu.',
            steps: [
              'Vào tab Giao dịch.',
              'Dùng bộ lọc tuần, tháng hoặc tất cả.',
              'Dùng bộ lọc loại giao dịch để xem khoản thu, khoản chi hoặc toàn bộ.',
              'Xem tổng quan và danh mục chi tiêu nhiều nhất trong giai đoạn đang chọn.',
            ],
          ),

          _GuideSectionCard(
            icon: Icons.savings_outlined,
            title: '6. Kế hoạch tiết kiệm',
            description:
                'Tính năng này giúp bạn theo dõi mục tiêu tiết kiệm cá nhân.',
            steps: [
              'Vào tab Tiết kiệm.',
              'Bấm nút + để tạo mục tiêu mới.',
              'Nhập tên mục tiêu, số tiền cần đạt, số tiền hiện có và deadline nếu có.',
              'Cập nhật số tiền đã tiết kiệm khi bạn bỏ thêm tiền vào mục tiêu.',
              'Khi đủ tiền, mục tiêu có thể được đánh dấu hoàn thành.',
            ],
          ),

          _GuideSectionCard(
            icon: Icons.account_balance_outlined,
            title: '7. Sổ nợ',
            description:
                'Sổ nợ giúp bạn theo dõi ai nợ mình và mình đang nợ ai.',
            steps: [
              'Vào tab Sổ nợ.',
              'Bấm nút + để thêm khoản nợ mới.',
              'Chọn loại: Ai nợ mình hoặc Mình nợ ai.',
              'Nhập tên người liên quan, số tiền, ghi chú và ngày nếu cần.',
              'Khi có thanh toán một phần, cập nhật số tiền đã trả.',
              'Khi trả xong, khoản nợ sẽ được đánh dấu là đã thanh toán.',
            ],
          ),

          _GuideSectionCard(
            icon: Icons.lock_outline,
            title: '8. Khóa app',
            description:
                'Khóa app giúp bảo vệ dữ liệu tài chính cá nhân của bạn.',
            steps: [
              'Vào Cài đặt.',
              'Tìm mục Bảo mật.',
              'Bấm Bật để đặt mã PIN.',
              'Sau khi bật, app sẽ yêu cầu PIN khi mở lại.',
              'Nếu thiết bị hỗ trợ, bạn có thể bật mở khóa bằng vân tay, Face ID hoặc PIN hệ thống.',
              'Không nên dùng PIN quá dễ đoán như 0000 hoặc 1234.',
            ],
          ),

          _GuideSectionCard(
            icon: Icons.backup_outlined,
            title: '9. Backup và khôi phục dữ liệu',
            description:
                'Backup giúp bạn lưu lại dữ liệu phòng trường hợp đổi máy hoặc xóa app.',
            steps: [
              'Vào Cài đặt.',
              'Chọn Export backup để xuất dữ liệu ra file JSON.',
              'Lưu file backup ở nơi an toàn.',
              'Khi cần khôi phục, chọn Import backup.',
              'Chọn file JSON đã export trước đó.',
              'Lưu ý: Import backup sẽ thay thế dữ liệu hiện tại trong app.',
            ],
          ),

          _GuideSectionCard(
            icon: Icons.delete_forever_outlined,
            title: '10. Reset dữ liệu',
            description:
                'Reset dữ liệu sẽ xóa toàn bộ thông tin trong app và đưa app về trạng thái ban đầu.',
            steps: [
              'Vào Cài đặt.',
              'Tìm khu vực nguy hiểm hoặc Reset dữ liệu.',
              'Đọc kỹ cảnh báo trước khi xác nhận.',
              'Sau khi reset, giao dịch, mục tiêu tiết kiệm, sổ nợ và danh mục tùy chỉnh sẽ bị xóa.',
              'Nên export backup trước khi reset nếu bạn còn cần dữ liệu.',
            ],
          ),

          _GuideSectionCard(
            icon: Icons.privacy_tip_outlined,
            title: '11. Quyền riêng tư',
            description:
                'Money Tracker được thiết kế theo hướng offline và riêng tư.',
            steps: [
              'App không yêu cầu tài khoản đăng nhập.',
              'App không cần backend để dùng các chức năng chính.',
              'Dữ liệu tài chính được lưu local trên thiết bị của bạn.',
              'App không tự upload dữ liệu tài chính lên server.',
              'Backup file chỉ được tạo khi bạn chủ động export.',
              'Bạn có thể xem Privacy Policy trong phần Cài đặt.',
            ],
          ),

          SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 36,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Cách sử dụng Money Tracker',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Money Tracker giúp bạn ghi lại thu chi, theo dõi tiết kiệm, quản lý sổ nợ và xem báo cáo tài chính cá nhân. App hoạt động offline và không yêu cầu tài khoản.',
              style: TextStyle(
                height: 1.45,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final List<String> steps;

  const _GuideSectionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ExpansionTile(
          leading: CircleAvatar(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            child: Icon(icon),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(description),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            const Divider(),
            ...steps.asMap().entries.map(
              (entry) {
                final index = entry.key;
                final step = entry.value;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          step,
                          style: const TextStyle(
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}