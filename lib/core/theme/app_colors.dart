import 'package:flutter/material.dart';

/// Bảng màu chính cho ứng dụng Money Tracker.
/// Sử dụng tông teal-blue sang trọng với accent colors cho income/expense.
class AppColors {
  AppColors._();

  // ── Primary Gradient ──
  static const Color primaryStart = Color(0xFF00B4D8); // Teal sáng
  static const Color primaryEnd = Color(0xFF0077B6); // Blue đậm
  static const Color primaryDeep = Color(0xFF023E8A); // Blue rất đậm

  // ── Accent ──
  static const Color accent = Color(0xFF48CAE4); // Cyan nhạt
  static const Color accentLight = Color(0xFFCAF0F8); // Cyan rất nhạt

  // ── Income (xanh lá) ──
  static const Color incomeStart = Color(0xFF2DC653);
  static const Color incomeEnd = Color(0xFF1B9E3E);
  static const Color incomeLight = Color(0xFFE8F5E9);
  static const Color incomeText = Color(0xFF1B7A34);

  // ── Expense (coral / đỏ) ──
  static const Color expenseStart = Color(0xFFFF6B6B);
  static const Color expenseEnd = Color(0xFFEE4545);
  static const Color expenseLight = Color(0xFFFFEBEE);
  static const Color expenseText = Color(0xFFC62828);

  // ── Balance (tím) ──
  static const Color balanceStart = Color(0xFF7B68EE);
  static const Color balanceEnd = Color(0xFF5C4BD4);
  static const Color balanceLight = Color(0xFFEDE7F6);

  // ── Warning ──
  static const Color warning = Color(0xFFFFA726);
  static const Color warningLight = Color(0xFFFFF3E0);

  // ── Surface / Background ──
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0F2F5);
  static const Color cardBorder = Color(0xFFE8ECF0);

  // ── Text ──
  static const Color textPrimary = Color(0xFF1A1D26);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);
  static const Color textOnGradient = Color(0xFFFFFFFF);

  // ── Gradients ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryStart, primaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient incomeGradient = LinearGradient(
    colors: [incomeStart, incomeEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient expenseGradient = LinearGradient(
    colors: [expenseStart, expenseEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient balanceGradient = LinearGradient(
    colors: [balanceStart, balanceEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient headerGradient = LinearGradient(
    colors: [primaryEnd, primaryDeep],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient fabGradient = LinearGradient(
    colors: [Color(0xFF00B4D8), Color(0xFF7B68EE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
