import 'package:flutter/material.dart';
import 'app_colors.dart';

// ويدجت موحدة لإنشاء الإطار الأخضر المستخدم في جميع الصفحات
class GreenFramePage extends StatelessWidget {

  // المحتوى الذي سيتم عرضه داخل الإطار
  final Widget child;

  // متغير اختياري لتحديد إظهار زر الرجوع أو لا
  final bool showBackButton;

  const GreenFramePage({
    super.key,

    required this.child,

    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {

    return SafeArea(

      // ضمان عدم تداخل المحتوى مع النوتش أو شريط النظام
      child: Container(

        // مسافة خارجية حول الإطار
        margin: const EdgeInsets.all(16),

        // مسافة داخلية بين الإطار والمحتوى
        padding: const EdgeInsets.all(18),

        // تصميم الإطار
        decoration: BoxDecoration(

          // لون الخلفية
          color: Colors.white,

          // زوايا دائرية
          borderRadius:
              BorderRadius.circular(30),

          // إطار أخضر حول الصفحة
          border: Border.all(
            color: AppColors.primaryGreen,
            width: 1.4,
          ),

          // ظل خفيف للإطار
          boxShadow: const [

            BoxShadow(
              color: Colors.black12,

              blurRadius: 8,

              offset: Offset(0, 2),
            ),
          ],
        ),

        // المحتوى المرسل للصفحة
        child: child,
      ),
    );
  }
}