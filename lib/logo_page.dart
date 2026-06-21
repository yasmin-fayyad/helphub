// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import 'core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import 'core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import 'core/green_frame_page.dart';

// استيراد صفحة تسجيل الدخول للانتقال إليها عند الضغط على الزر
import 'login_page.dart';

// الواجهة رقم 1: واجهة الشعار والترحيب الأولية
class LogoPage extends StatelessWidget {

  // Constructor للصفحة
  const LogoPage({super.key});

  @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // إنشاء Scaffold رئيسي للصفحة
    return Scaffold(

      // تحديد لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // محتوى الصفحة
      body: GreenFramePage(

        // إخفاء زر الرجوع من الإطار
        showBackButton: false,

        // وضع المحتوى داخل Layout موحد
        child: LayoutConfig.centerLayout(

          // إضافة Padding حول المحتوى
          child: Padding(

            // إضافة مسافات أفقية من الجانبين
            padding: const EdgeInsets.symmetric(horizontal: 30),

            // ترتيب العناصر بشكل عمودي
            child: Column(

              // توسيط العناصر عمودياً داخل الصفحة
              mainAxisAlignment: MainAxisAlignment.center,

              // عناصر الصفحة
              children: [

                // عرض شعار التطبيق من ملفات assets
                Image.asset(

                  // مسار صورة الشعار
                  'assets/logo.png',

                  // عرض الصورة
                  width: 150,

                  // ارتفاع الصورة
                  height: 150,

                  // تلوين الشعار باللون الأخضر الأساسي
                  color: AppColors.primaryGreen,
                ),

                // إضافة فراغ عمودي بعد الشعار
                const SizedBox(height: 20),

                // عرض اسم التطبيق
                const Text(

                  // النص الظاهر
                  "HelpHub",

                  // تنسيق النص
                  style: TextStyle(

                    // حجم الخط
                    fontSize: 42,

                    // جعل الخط عريض
                    fontWeight: FontWeight.bold,

                    // لون النص
                    color: AppColors.primaryGreen,
                  ),
                ),

                // عرض الوصف المختصر للتطبيق
                const Text(

                  // النص الظاهر
                  "منصتك الذكية لإدارة ومتابعة البلاغات بسهولة",

                  // جعل النص بالمنتصف
                  textAlign: TextAlign.center,

                  // تنسيق النص
                  style: TextStyle(

                    // حجم الخط
                    fontSize: 16,

                    // لون النص
                    color: AppColors.greyText,
                  ),
                ),

                // إضافة فراغ كبير قبل الزر
                const SizedBox(height: 70),

                // تحديد عرض الزر
                SizedBox(

                  // عرض ثابت للزر
                  width: 300,

                  // إنشاء زر البدء
                  child: ElevatedButton(

                    // تنفيذ حدث عند الضغط على الزر
                    onPressed: () {

                      // الانتقال إلى صفحة LoginPage
                      Navigator.push(

                        // استخدام الـ context الحالي
                        context,

                        // إنشاء Route جديد للانتقال للصفحة
                        MaterialPageRoute(

                          // تحديد الصفحة التي سيتم فتحها
                          builder: (context) => const LoginPage(),
                        ),
                      );
                    },

                    // النص الظاهر داخل الزر
                    child: const Text(

                      // نص الزر
                      "ابدأ الآن",

                      // تنسيق النص
                      style: TextStyle(

                        // حجم الخط
                        fontSize: 25,

                        // نوع الخط المستخدم
                        fontFamily: 'Cairo',

                        // جعل الخط عريض
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}