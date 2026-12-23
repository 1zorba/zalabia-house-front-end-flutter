
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ==========================================
  // Brand Colors - الهوية الأساسية
  // ==========================================

  static const Color primary = Color(0xFFF4511E);
  static const Color secondary = Color(0xFFC91820);
  static const Color accent = Color(0xFFFF8A00);
  static const Color gold = Color(0xFFFFB51B);

  // ==========================================
  // Light Theme - الوضع الفاتح
  // ==========================================

  static const Color lightBackground = Color(0xFFFFF5ED);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFFFE6D9);

  static const Color lightTextPrimary = Color(0xFF321B17);
  static const Color lightTextSecondary = Color(0xFF8B7069);

  static const Color lightBorder = Color(0xFFF0DCD2);

  // ==========================================
  // Dark Theme - الوضع الداكن
  // ==========================================

  static const Color darkBackground = Color(0xFF171211);
  static const Color darkSurface = Color(0xFF261B18);
  static const Color darkSurfaceVariant = Color(0xFF382521);

  static const Color darkTextPrimary = Color(0xFFFFF2E9);
  static const Color darkTextSecondary = Color(0xFFBCA9A1);

  static const Color darkBorder = Color(0xFF49332D);

  // ==========================================
  // Semantic Colors - الحالات
  // ==========================================

  static const Color success = Color(0xFF31966B);
  static const Color error = Color(0xFFD93636);
  static const Color warning = Color(0xFFE6A23C);
  static const Color info = Color(0xFF3985B8);

  // ==========================================
  // Category Colors - أقسام المطعم
  // ==========================================

  static const Color meals = Color(0xFFF4511E);
  static const Color desserts = Color(0xFFD93636);
  static const Color drinks = Color(0xFF3985B8);
  static const Color offers = Color(0xFFFFB51B);

  // ==========================================
  // Legacy Aliases - توافق مع الأكواد السابقة
  // ==========================================

  static const Color background = lightBackground;
  static const Color surface = lightSurface;

  static const Color textPrimary = lightTextPrimary;
  static const Color textSecondary = lightTextSecondary;

  static const Color border = lightBorder;
  static const Color darkText = darkTextPrimary;
}
