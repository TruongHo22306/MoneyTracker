## Task 03: Add SQLite database and save real transactions
- Thêm SQLite database
- Lưu khoản thu / khoản chi thật
- Dashboard đọc dữ liệu thật từ database
- Không còn hard-code Tổng thu / Tổng chi
- Sau khi thêm giao dịch, Dashboard tự reload
```
sqflite              SQLite database cho Flutter
sqflite_common_ffi   Giúp SQLite chạy được trên Windows desktop
path                 Ghép đường dẫn database an toàn
intl                 Format tiền Việt Nam và ngày tháng

app_transactions là bảng lưu khoản thu/khoản chi.
amount dùng INTEGER để tránh lỗi số thập phân tiền.
transaction_date dùng để lọc theo tháng.
created_at dùng để sort giao dịch mới nhất.
```
## Walkthrough: Nâng cấp giao diện MoneyTracker
Giao diện MoneyTracker được nâng cấp theo hướng hiện đại, mượt mà và trực quan hơn, tập trung vào trải nghiệm người dùng trong ứng dụng quản lý tài chính cá nhân.

### 1. Typography và Dark Mode
- Cập nhật hệ thống chữ sang `GoogleFonts.inter`, phù hợp với giao diện tài chính hiện đại.
- Điều chỉnh nền của `darkTheme`, đặc biệt là màu `surface`, xuống tông đen sâu hơn `#1A1D26` để tăng độ tương phản cho các thẻ nội dung.

### 2. Nút bấm chính FAB
- Thay `FloatingActionButton` mặc định bằng custom button.
- Áp dụng `AppColors.fabGradient` với dải màu chuyển từ xanh teal sang tím.
- Thêm hiệu ứng đổ bóng glow để nút nổi bật hơn.
- Dùng `flutter_animate` tạo hiệu ứng nhịp đập nhẹ, giúp thu hút người dùng vào hành động thêm giao dịch.

### 3. Thẻ tổng quan SummaryCard
- Làm mềm phần drop shadow của các thẻ Tổng thu, Tổng chi, Số dư bằng cách tăng `blurRadius` và giảm alpha của bóng.
- Thêm hiệu ứng `slideY` kết hợp `fadeIn` khi vào Dashboard để các thẻ xuất hiện mượt hơn.

### 4. Báo cáo chi tiêu MonthlyReportCard
- Tích hợp thư viện `fl_chart`.
- Hiển thị biểu đồ tròn dạng donut bằng `PieChart` phía trên danh sách top danh mục chi tiêu.
- Màu sắc biểu đồ lấy từ `AppColors` để đồng bộ với theme của ứng dụng.

### 5. Danh sách giao dịch và Dashboard
- Câu chào theo thời gian trong ngày có hiệu ứng `slideX` khi hiển thị.
- Các giao dịch gần đây dùng staggered animation, xuất hiện lần lượt theo thứ tự để tạo cảm giác giao diện sống động hơn.

### 6. Empty State
- Phóng to biểu tượng empty state để dễ nhìn hơn.
- Thêm animation trôi nổi `moveY` và hiệu ứng shimmer nhẹ, giúp màn hình chưa có dữ liệu bớt đơn điệu.

### Kết quả kiểm thử
- Dự án build thành công sau khi tích hợp `fl_chart` và `flutter_animate`.
- Giao diện đáp ứng tốt ở cả Light Mode và Dark Mode.
- Hiệu ứng chuyển động mượt, không gây cản trở trải nghiệm chính của người dùng.
