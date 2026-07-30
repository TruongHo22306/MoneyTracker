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