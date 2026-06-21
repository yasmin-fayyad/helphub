import 'package:flutter/material.dart';

// كلاس يحتوي على جميع الألوان المستخدمة في التطبيق
class AppColors {

  // اللون الأخضر الرئيسي للتطبيق
  static const Color primaryGreen =
      Color(0xFF2E7D32);

  // اللون الأخضر الفاتح المستخدم للبطاقات
  static const Color lightCardGreen =
      Color(0xFFD6F0D9);

  // اللون الأبيض للخلفيات والعناصر
  static const Color white =
      Colors.white;

  // لون النصوص الداكنة
  static const Color darkGreyText =
      Color(0xFF424242);

  // لون النصوص الثانوية أو الرمادية
  static const Color greyText =
      Colors.grey;

  // لون حالة "قيد الانتظار"
  static const Color pendingOrange =
      Colors.orange;

  // لون حالة "قيد المعالجة"
  static const Color inProgressBlue =
      Colors.blue;

  // لون حالة "تم الحل"
  static const Color resolvedGreen =
      Colors.green;
}