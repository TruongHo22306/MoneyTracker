import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  static const String lastUpdated = 'August 4, 2026';

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  String selectedLanguage = 'vi';

  bool get isVietnamese => selectedLanguage == 'vi';

  List<_PolicySectionData> get sections {
    return isVietnamese ? _vietnameseSections : _englishSections;
  }

  String get titleText {
    return isVietnamese ? 'Chính sách quyền riêng tư' : 'Privacy Policy';
  }

  String get lastUpdatedText {
    return isVietnamese
        ? 'Cập nhật lần cuối: ${PrivacyPolicyScreen.lastUpdated}'
        : 'Last updated: ${PrivacyPolicyScreen.lastUpdated}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'vi',
                label: Text('Tiếng Việt'),
                icon: Icon(Icons.translate_outlined),
              ),
              ButtonSegment(
                value: 'en',
                label: Text('English'),
                icon: Icon(Icons.language_outlined),
              ),
            ],
            selected: {selectedLanguage},
            showSelectedIcon: false,
            onSelectionChanged: (value) {
              setState(() {
                selectedLanguage = value.first;
              });
            },
          ),

          const SizedBox(height: 24),

          Text(
            titleText,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            lastUpdatedText,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 24),

          ...sections.map(
            (section) =>
                _PolicySection(title: section.title, body: section.body),
          ),
        ],
      ),
    );
  }
}

class _PolicySectionData {
  final String title;
  final String body;

  const _PolicySectionData({required this.title, required this.body});
}

const List<_PolicySectionData> _vietnameseSections = [
  _PolicySectionData(
    title: '1. Tổng quan',
    body:
        'Money Tracker là ứng dụng quản lý tài chính cá nhân giúp bạn theo dõi khoản thu, khoản chi, mục tiêu tiết kiệm và sổ nợ. Ứng dụng được thiết kế để hoạt động cục bộ trên thiết bị của bạn.',
  ),
  _PolicySectionData(
    title: '2. Dữ liệu được lưu bởi ứng dụng',
    body:
        'Money Tracker có thể lưu các dữ liệu sau trên thiết bị của bạn: giao dịch thu/chi, danh mục, mục tiêu tiết kiệm, khoản nợ, dữ liệu backup/import do bạn chọn, cài đặt giao diện và cài đặt khóa app.',
  ),
  _PolicySectionData(
    title: '3. Dữ liệu tài chính',
    body:
        'Các giao dịch, mục tiêu tiết kiệm và khoản nợ của bạn được lưu cục bộ trên thiết bị. Money Tracker không tải dữ liệu tài chính này lên máy chủ của chúng tôi.',
  ),
  _PolicySectionData(
    title: '4. Khóa app và xác thực',
    body:
        'Nếu bạn bật khóa app, Money Tracker lưu phiên bản đã băm của mã PIN bằng secure storage. Ứng dụng không lưu mã PIN dạng văn bản gốc. Chức năng mở khóa bằng thiết bị hiện đang được tắt trong phiên bản này, và Money Tracker không thu thập hoặc lưu dữ liệu sinh trắc học như vân tay hoặc khuôn mặt.',
  ),
  _PolicySectionData(
    title: '5. Backup và import',
    body:
        'Money Tracker cho phép bạn xuất dữ liệu ra file backup JSON và nhập dữ liệu từ file JSON. File backup chỉ được tạo khi bạn chủ động chọn export. Bạn chịu trách nhiệm lưu trữ và chia sẻ file backup một cách an toàn.',
  ),
  _PolicySectionData(
    title: '6. Chia sẻ dữ liệu',
    body:
        'Money Tracker không bán dữ liệu của bạn. Money Tracker không chia sẻ dữ liệu tài chính cá nhân của bạn cho nhà quảng cáo hoặc dịch vụ phân tích bên thứ ba.',
  ),
  _PolicySectionData(
    title: '7. Internet và máy chủ',
    body:
        'Phiên bản hiện tại của Money Tracker không yêu cầu tài khoản và không cần máy chủ backend cho các chức năng quản lý tài chính chính.',
  ),
  _PolicySectionData(
    title: '8. Xóa dữ liệu',
    body:
        'Bạn có thể xóa từng giao dịch, mục tiêu tiết kiệm, khoản nợ và danh mục trong app. Bạn cũng có thể reset toàn bộ dữ liệu trong phần Cài đặt. Việc gỡ cài đặt app cũng có thể xóa dữ liệu cục bộ tùy theo cài đặt thiết bị.',
  ),
  _PolicySectionData(
    title: '9. Quyền riêng tư của trẻ em',
    body:
        'Money Tracker không hướng đến trẻ em. Ứng dụng không cố ý thu thập thông tin cá nhân từ trẻ em.',
  ),
  _PolicySectionData(
    title: '10. Thay đổi chính sách',
    body:
        'Chúng tôi có thể cập nhật Chính sách quyền riêng tư khi ứng dụng thay đổi. Nếu có thêm các tính năng như đồng bộ đám mây, đăng nhập tài khoản, phân tích, quảng cáo hoặc backup online, chính sách này sẽ được cập nhật tương ứng.',
  ),
  _PolicySectionData(
    title: '11. Liên hệ',
    body:
        'Nếu bạn có câu hỏi về Chính sách quyền riêng tư này, vui lòng liên hệ nhà phát triển tại: hothientruongd@gmail.com',
  ),
];

const List<_PolicySectionData> _englishSections = [
  _PolicySectionData(
    title: '1. Overview',
    body:
        'Money Tracker is a personal finance management app designed to help you track income, expenses, saving goals, and debts. The app is designed to work locally on your device.',
  ),
  _PolicySectionData(
    title: '2. Data Stored By The App',
    body:
        'Money Tracker may store the following information on your device: income and expense records, categories, saving goals, debt records, backup/import data selected by you, app theme settings, and app lock settings.',
  ),
  _PolicySectionData(
    title: '3. Financial Data',
    body:
        'Your transaction records, saving goals, and debt records are stored locally on your device. Money Tracker does not upload this financial data to our server.',
  ),
  _PolicySectionData(
    title: '4. App Lock And Authentication',
    body:
        'If you enable app lock, Money Tracker stores a hashed version of your PIN using secure storage. The app does not store your plain PIN. Device authentication is currently disabled in this project version. Money Tracker does not collect or store biometric data such as fingerprints or facial data.',
  ),
  _PolicySectionData(
    title: '5. Backup And Import',
    body:
        'Money Tracker allows you to export your data to a JSON backup file and import data from a JSON file. Backup files are created only when you choose to export them. You are responsible for storing and sharing backup files safely.',
  ),
  _PolicySectionData(
    title: '6. Data Sharing',
    body:
        'Money Tracker does not sell your data. Money Tracker does not share your personal finance data with advertisers or third-party analytics services.',
  ),
  _PolicySectionData(
    title: '7. Internet And Server Usage',
    body:
        'The current version of Money Tracker does not require an account and does not require a backend server for core finance tracking features.',
  ),
  _PolicySectionData(
    title: '8. Data Deletion',
    body:
        'You can delete individual transactions, saving goals, debts, and categories inside the app. You can also reset all app data from Settings. Uninstalling the app may also remove locally stored app data depending on your device settings.',
  ),
  _PolicySectionData(
    title: '9. Children\'s Privacy',
    body:
        'Money Tracker is not directed to children. The app does not knowingly collect personal information from children.',
  ),
  _PolicySectionData(
    title: '10. Changes To This Policy',
    body:
        'We may update this Privacy Policy when the app changes. If new features such as cloud sync, account login, analytics, ads, or online backup are added, this policy will be updated accordingly.',
  ),
  _PolicySectionData(
    title: '11. Contact',
    body:
        'If you have questions about this Privacy Policy, please contact the developer at: hothientruongd@gmail.com',
  ),
];

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;

  const _PolicySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(height: 1.45)),
        ],
      ),
    );
  }
}
