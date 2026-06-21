import 'package:flutter/material.dart';

// كلاس مسؤول عن ضبط عرض الصفحات داخل التطبيق
// لضمان ظهور الواجهة بشكل مرتب على الشاشات الكبيرة والصغيرة
class LayoutConfig {

  // دالة ثابتة تقوم بتوسيط المحتوى داخل الشاشة
  static Widget centerLayout({

    // الويدجت التي سيتم عرضها داخل التخطيط
    required Widget child,

  }) {

    return Center(

      // توسيط المحتوى أفقياً داخل الشاشة
      child: ConstrainedBox(

        // تحديد أقصى عرض للمحتوى
        // حتى لا يتمدد كثيراً على الأجهزة الكبيرة
        constraints: const BoxConstraints(
          maxWidth: 430,
        ),

        // المحتوى القادم من الصفحة
        child: child,
      ),
    );
  }
}