import 'package:flutter/material.dart';

/// Bảng màu chính cho ứng dụng Money Tracker.
/// Sử dụng tông màu flat pastel hoạt hình.
class AppColors {
  AppColors._();

  // ── Primary (Vàng cát) ──
  static const Color primaryStart = Color(0xFFF7D273);
  static const Color primaryEnd = Color(0xFFF4C444); 
  static const Color primaryDeep = Color(0xFFE2B026); 

  // ── Accent ──
  static const Color accent = Color(0xFFA7E4D1); 
  static const Color accentLight = Color(0xFFD6F5EA); 

  // ── Income (Xanh lá phẳng) ──
  static const Color incomeStart = Color(0xFF98D8A0);
  static const Color incomeEnd = Color(0xFF98D8A0);
  static const Color incomeLight = Color(0xFFE2F4E5);
  static const Color incomeText = Color(0xFF285A34);

  // ── Expense (Đỏ san hô phẳng) ──
  static const Color expenseStart = Color(0xFFF28C8C);
  static const Color expenseEnd = Color(0xFFF28C8C);
  static const Color expenseLight = Color(0xFFFADCDC);
  static const Color expenseText = Color(0xFF7A2020);

  // ── Balance (Xanh biển nhạt phẳng) ──
  static const Color balanceStart = Color(0xFF90C2F9);
  static const Color balanceEnd = Color(0xFF90C2F9);
  static const Color balanceLight = Color(0xFFE1EFFD);

  // ── Warning ──
  static const Color warning = Color(0xFFFFB74D);
  static const Color warningLight = Color(0xFFFFF3E0);

  // ── Surface / Background ──
  static const Color background = Color(0xFFFDF9F1); // Vàng kem rất nhạt
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF4EFE6);
  static const Color cardBorder = Color(0xFFEADCC6);

  // ── Text ──
  static const Color textPrimary = Color(0xFF3D404A); // Không dùng đen kịt
  static const Color textSecondary = Color(0xFF7A7E8C);
  static const Color textHint = Color(0xFFA8ABB6);
  static const Color textOnGradient = Color(0xFF3D404A); // Chữ tối trên nền sáng (vàng cát)

  // ── Gradients (Giữ hằng số để không lỗi code cũ, nhưng đổi thành Solid) ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryStart, primaryStart],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient incomeGradient = LinearGradient(
    colors: [incomeStart, incomeStart],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient expenseGradient = LinearGradient(
    colors: [expenseStart, expenseStart],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient balanceGradient = LinearGradient(
    colors: [balanceStart, balanceStart],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient headerGradient = LinearGradient(
    colors: [primaryStart, primaryStart],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient fabGradient = LinearGradient(
    colors: [primaryStart, primaryStart],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
