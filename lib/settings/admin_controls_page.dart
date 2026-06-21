// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import '../core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import '../core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد صفحة إدارة المستخدمين
import '../admin/manage_users_page.dart';

// استيراد صفحة إدارة وعرض البلاغات
import '../admin/admin_view_reports_page.dart';

// استيراد صفحة إعدادات النظام
import '../admin/admin_system_settings_page.dart';

// استيراد صفحة تحليلات الذكاء الاصطناعي
import '../admin/admin_ai_insights_page.dart';

// إنشاء صفحة AdminControlsPage
class AdminControlsPage extends StatelessWidget {

  // Constructor للصفحة
  const AdminControlsPage({super.key});

  @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // إنشاء Scaffold رئيسي للصفحة
    return Scaffold(

      // تحديد لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // إنشاء AppBar أعلى الصفحة
      appBar: AppBar(

        // لون خلفية AppBar
        backgroundColor: AppColors.white,

        // إزالة الظل من AppBar
        elevation: 0,

        // جعل العنوان بالمنتصف
        centerTitle: true,

        // زر الرجوع الموجود على يسار AppBar
        leading: IconButton(

          // تحديد شكل الأيقونة
          icon: const Icon(

            // أيقونة الرجوع للخلف
            Icons.arrow_back,

            // لون الأيقونة
            color: Colors.black,
          ),

          // الرجوع للصفحة السابقة عند الضغط
          onPressed: () => Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(

          // النص الظاهر داخل AppBar
          'إدارة النظام',

          // تنسيق النص
          style: TextStyle(

            // لون النص
            color: AppColors.primaryGreen,

            // جعل الخط عريض
            fontWeight: FontWeight.bold,

            // استخدام خط Cairo
            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        // وضع المحتوى داخل Layout موحد
        child: LayoutConfig.centerLayout(
// إضافة Scroll للصفحة
child: SingleChildScrollView(

  child: Padding(

    // إضافة مسافات من جميع الجهات
    padding: const EdgeInsets.all(25),

    // ترتيب العناصر بشكل عمودي
    child: Column(

              // عناصر الصفحة
              children: [

                // عرض أيقونة الإعدادات
                const Icon(

                  // نوع الأيقونة
                  Icons.settings,

                  // حجم الأيقونة
                  size: 80,

                  // لون الأيقونة
                  color: AppColors.primaryGreen,
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 20),

                // عرض عنوان الصفحة
                const Text(

                  // النص الظاهر للمستخدم
                  'إدارة إعدادات النظام',

                  // تنسيق النص
                  style: TextStyle(

                    // حجم الخط
                    fontSize: 22,

                    // جعل الخط عريض
                    fontWeight: FontWeight.bold,

                    // لون النص
                    color: AppColors.darkGreyText,

                    // استخدام خط Cairo
                    fontFamily: 'Cairo',
                  ),
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 10),

                // عرض وصف الصفحة
                const Text(

                  // النص التوضيحي
                  'يمكنك من هنا إدارة المستخدمين والبلاغات والإعدادات والتحليلات الذكية.',

                  // توسيط النص
                  textAlign: TextAlign.center,

                  // تنسيق النص
                  style: TextStyle(

                    // لون النص
                    color: AppColors.greyText,

                    // استخدام خط Cairo
                    fontFamily: 'Cairo',
                  ),
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 30),

                // إنشاء بطاقة إدارة المستخدمين
                _card(

                  // عنوان البطاقة
                  title: 'إدارة المستخدمين',

                  // أيقونة البطاقة
                  icon: Icons.people,

                  // تنفيذ حدث عند الضغط على البطاقة
                  onTap: () {

                    // الانتقال إلى صفحة ManageUsersPage
                    Navigator.push(

                      // استخدام الـ context الحالي
                      context,

                      // إنشاء Route جديد
                      MaterialPageRoute(

                        // الصفحة التي سيتم فتحها
                        builder: (context) => const ManageUsersPage(),
                      ),
                    );
                  },
                ),

                // إنشاء بطاقة تحليلات الذكاء الاصطناعي
                _card(

                  // عنوان البطاقة
                  title: 'تحليلات الذكاء الاصطناعي',

                  // أيقونة البطاقة
                  icon: Icons.auto_awesome,

                  // تنفيذ حدث عند الضغط على البطاقة
                  onTap: () {

                    // الانتقال إلى صفحة تحليلات الذكاء الاصطناعي
                    Navigator.push(

                      // استخدام الـ context الحالي
                      context,

                      // إنشاء Route جديد
                      MaterialPageRoute(

                        // الصفحة التي سيتم فتحها
                        builder: (context) =>
                            const AdminAiInsightsPage(),
                      ),
                    );
                  },
                ),
                                // إنشاء بطاقة إعدادات النظام
                _card(

                  // عنوان البطاقة
                  title: 'إعدادات النظام',

                  // أيقونة البطاقة
                  icon: Icons.settings,

                  // تنفيذ حدث عند الضغط على البطاقة
                  onTap: () {

                    // الانتقال إلى صفحة إعدادات النظام
                    Navigator.push(

                      // استخدام الـ context الحالي
                      context,

                      // إنشاء Route جديد
                      MaterialPageRoute(

                        // الصفحة التي سيتم فتحها
                        builder: (context) =>
                            const AdminSystemSettingsPage(),
                      ),
                    );
                  },
                ),

                // إنشاء بطاقة عرض البلاغات
                _card(

                  // عنوان البطاقة
                  title: 'عرض البلاغات',

                  // أيقونة البطاقة
                  icon: Icons.analytics,

                  // تنفيذ حدث عند الضغط على البطاقة
                  onTap: () {

                    // الانتقال إلى صفحة عرض البلاغات
                    Navigator.push(

                      // استخدام الـ context الحالي
                      context,

                      // إنشاء Route جديد
                      MaterialPageRoute(

                        // الصفحة التي سيتم فتحها
                        builder: (context) =>
                            const AdminViewReportsPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }

  // Widget مخصصة لإنشاء بطاقة قابلة للضغط
  Widget _card({

    // عنوان البطاقة الذي سيظهر للمستخدم
    required String title,

    // الأيقونة التي ستظهر داخل البطاقة
    required IconData icon,

    // الدالة التي سيتم تنفيذها عند الضغط على البطاقة
    VoidCallback? onTap,
  }) {

    // جعل كامل البطاقة قابلة للضغط
    return GestureDetector(

      // تنفيذ الحدث المرسل عند الضغط
      onTap: onTap,

      // إنشاء الحاوية الخاصة بالبطاقة
      child: Container(

        // إضافة مسافة سفلية بين البطاقات
        margin: const EdgeInsets.only(bottom: 15),

        // إضافة Padding داخلي للبطاقة
        padding: const EdgeInsets.all(15),

        // تنسيق شكل البطاقة
        decoration: BoxDecoration(

          // لون خلفية البطاقة
          color: AppColors.lightCardGreen,

          // جعل الحواف دائرية
          borderRadius: BorderRadius.circular(15),
        ),

        // ترتيب عناصر البطاقة أفقياً
        child: Row(

          children: [

            // عرض أيقونة البطاقة
            Icon(

              // الأيقونة المرسلة للدالة
              icon,

              // لون الأيقونة
              color: AppColors.primaryGreen,
            ),

            // إضافة فراغ أفقي بعد الأيقونة
            const SizedBox(width: 15),

            // جعل النص يأخذ المساحة المتبقية
            Expanded(

              // عرض عنوان البطاقة
              child: Text(

                // النص المرسل للدالة
                title,

                // تنسيق النص
                style: const TextStyle(

                  // جعل الخط عريض
                  fontWeight: FontWeight.bold,

                  // استخدام خط Cairo
                  fontFamily: 'Cairo',
                ),
              ),
            ),

            // عرض أيقونة السهم للدلالة على إمكانية الدخول
            const Icon(

              // أيقونة السهم
              Icons.arrow_forward_ios,

              // حجم الأيقونة
              size: 16,

              // لون الأيقونة
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}