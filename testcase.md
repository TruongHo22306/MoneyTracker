## Case 1: Mở app lần đầu
Expected:
- Dashboard hiện 0đ
- Giao dịch gần đây báo chưa có giao dịch

## Case 2: Thêm khoản chi
Input:
- Type: Khoản chi
- Amount: 50000
- Category: Ăn uống
- Note: Ăn trưa
Expected:
- Quay lại Dashboard
- Tổng chi = 50.000đ
- Số dư = -50.000đ
- List có giao dịch Ăn uống

## Case 3: Thêm khoản thu
Input:
- Type: Khoản thu
- Amount: 8000000
- Category: Lương
- Note: Lương tháng này
Expected:
- Tổng thu = 8.000.000đ
- Tổng chi = 50.000đ
- Số dư = 7.950.000đ

## Case 4: Chuyển tháng
Expected:
- Chỉ thống kê giao dịch thuộc tháng đang chọn

## Case 5: Xóa giao dịch
Action:
- Long press vào một giao dịch
- Chọn Xóa
Expected:
- Giao dịch biến mất
- Tổng thu / Tổng chi / Số dư cập nhật lại

## TEST CASE 4

Case 1: Bottom Navigation hiển thị đủ 4 tab
Expected:
- Dashboard
- Giao dịch
- Tiết kiệm
- Sổ nợ

Case 2: Bấm từng tab
Expected:
- Dashboard hiển thị thống kê
- Giao dịch hiển thị danh sách giao dịch
- Tiết kiệm hiển thị placeholder
- Sổ nợ hiển thị placeholder

Case 3: Thêm giao dịch từ tab Dashboard
Expected:
- Bấm nút +
- Thêm khoản chi/khoản thu
- Lưu xong quay lại Dashboard
- Dashboard tự cập nhật tổng tiền

Case 4: Qua tab Giao dịch
Expected:
- Giao dịch mới vừa thêm xuất hiện ở danh sách

Case 5: Xóa giao dịch ở tab Giao dịch
Action:
- Long press vào giao dịch
- Chọn Xóa
Expected:
- Giao dịch bị xóa
- Dashboard reload lại khi quay về tab Dashboard

Case 6: Filter theo tháng / tất cả
Expected:
- Theo tháng chỉ hiện giao dịch trong tháng đang chọn
- Tất cả hiện toàn bộ giao dịch