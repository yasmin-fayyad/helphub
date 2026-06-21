// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import '../core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import '../core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد صفحة الأسئلة الشائعة
import 'faq_page.dart';

// استيراد صفحة التواصل معنا
import 'contact_page.dart';

// استيراد صفحة الإبلاغ عن مشكلة
import 'report_problem_page.dart';

// استيراد صفحة مساعدة المدير
import 'admin_help_page.dart';

// استيراد صفحة المساعدة التقنية الخاصة بالصيانة
import '../maintenance/technical_help_page.dart';

// واجهة المساعدة والدعم
class HelpSupportPage extends StatelessWidget {

  // Role المستخدم الحالي
  final String role;

  // Constructor للصفحة
  const HelpSupportPage({
    super.key,

    // تمرير Role المستخدم بشكل إجباري
    required this.role,
  });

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

        // إزالة الظل
        elevation: 0,

        // جعل العنوان بالمنتصف
        centerTitle: true,

        // عنوان الصفحة
        title: const Text(

          // النص الظاهر داخل AppBar
          'المساعدة والدعم',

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

        // إنشاء زر الرجوع
        leading: IconButton(

          // أيقونة الرجوع
          icon: const Icon(

            // شكل الأيقونة
            Icons.arrow_back,

            // لون الأيقونة
            color: Colors.black,
          ),

          // الرجوع للصفحة السابقة
          onPressed: () => Navigator.pop(context),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        // وضع المحتوى داخل Layout موحد
        child: LayoutConfig.centerLayout(

          // إضافة إمكانية التمرير عند الحاجة
          child: SingleChildScrollView(

            // إضافة Padding حول المحتوى
            padding: const EdgeInsets.all(25),

            // ترتيب العناصر بشكل عمودي
            child: Column(

              // عناصر الصفحة
              children: [

                // عرض أيقونة المساعدة
                const Icon(

                  // نوع الأيقونة
                  Icons.help_outline,

                  // حجم الأيقونة
                  size: 90,

                  // لون الأيقونة
                  color: AppColors.primaryGreen,
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 25),

                // عرض عنوان الصفحة
                const Text(

                  // النص الظاهر للمستخدم
                  'كيف يمكننا مساعدتك؟',

                  // تنسيق النص
                  style: TextStyle(

                    // حجم الخط
                    fontSize: 24,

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

                // عرض الوصف المناسب حسب Role المستخدم
                Text(

                  // استدعاء الدالة التي تعيد الوصف المناسب
                  _getDescription(),

                  // توسيط النص
                  textAlign: TextAlign.center,

                  // تنسيق النص
                  style: const TextStyle(

                    // حجم الخط
                    fontSize: 16,

                    // لون النص
                    color: AppColors.greyText,

                    // استخدام خط Cairo
                    fontFamily: 'Cairo',
                  ),
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 35),

                // إنشاء بطاقة الأسئلة الشائعة
                _buildHelpCard(

                  // تمرير context الحالي
                  context,

                  // أيقونة البطاقة
                  Icons.info_outline,

                  // عنوان البطاقة
                  'الأسئلة الشائعة',

                  // وصف البطاقة
                  'استعرض الإجابات على أكثر الأسئلة شيوعاً',

                  // الصفحة التي سيتم فتحها
                  FaqPage(role: role),
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 15),

                // إنشاء بطاقة التواصل معنا
                _buildHelpCard(

                  // تمرير context الحالي
                  context,

                  // أيقونة البطاقة
                  Icons.email_outlined,

                  // عنوان البطاقة
                  'اتصل بنا',

                  // وصف البطاقة
                  'تواصل مع فريق الدعم والمساعدة',

                  // الصفحة التي سيتم فتحها
                  ContactUsPage(role: role),
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 15),

                // إنشاء بطاقة الإبلاغ عن مشكلة
                _buildHelpCard(

                  // تمرير context الحالي
                  context,

                  // أيقونة البطاقة
                  Icons.report_problem_outlined,

                  // عنوان البطاقة
                  'الإبلاغ عن مشكلة',

                  // وصف البطاقة
                  'أبلغ عن أي مشكلة تقنية تواجهك',

                  // الصفحة التي سيتم فتحها
                  ReportProblemPage(role: role),
                ),

                // التحقق إذا كان المستخدم Admin
                if (role == 'admin') ...[

                  // إضافة فراغ عمودي
                  const SizedBox(height: 15),

                  // إنشاء بطاقة مساعدة المدير
                  _buildHelpCard(

                    // تمرير context الحالي
                    context,

                    // أيقونة البطاقة
                    Icons.admin_panel_settings_outlined,

                    // عنوان البطاقة
                    'مساعدة المدير',

                    // وصف البطاقة
                    'دليل خاص بإدارة النظام والإعدادات',

                    // الصفحة التي سيتم فتحها
                    const AdminHelpPage(),
                  ),
                ],

                // التحقق إذا كان المستخدم Maintenance
                if (role == 'maintenance') ...[

                  // إضافة فراغ عمودي
                  const SizedBox(height: 15),

                  // إنشاء بطاقة المساعدة التقنية
                  _buildHelpCard(

                    // تمرير context الحالي
                    context,

                    // أيقونة البطاقة
                    Icons.build_outlined,

                    // عنوان البطاقة
                    'المساعدة التقنية',

                    // وصف البطاقة
                    'الحصول على دعم فني لفريق الصيانة',

                    // الصفحة التي سيتم فتحها
                    const TechnicalHelpPage(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
    // Widget مخصصة لإنشاء بطاقة من خيارات المساعدة والدعم
  Widget _buildHelpCard(

    // الـ context الحالي المستخدم بالتنقل بين الصفحات
    BuildContext context,

    // الأيقونة الخاصة بالبطاقة
    IconData icon,

    // عنوان البطاقة
    String title,

    // الوصف المختصر للبطاقة
    String subtitle,

    // الصفحة التي سيتم الانتقال إليها عند الضغط
    Widget targetPage,
  ) {

    // جعل كامل البطاقة قابلة للضغط
    return GestureDetector(

      // تنفيذ عملية الانتقال عند الضغط على البطاقة
      onTap: () {

        // الانتقال إلى الصفحة المطلوبة
        Navigator.push(

          // استخدام الـ context الحالي
          context,

          // إنشاء Route جديد
          MaterialPageRoute(

            // الصفحة الهدف التي سيتم فتحها
            builder: (context) => targetPage,
          ),
        );
      },

      // محتوى البطاقة
      child: Container(

        // جعل البطاقة تأخذ كامل العرض
        width: double.infinity,

        // إضافة Padding داخلي
        padding: const EdgeInsets.all(18),

        // تنسيق شكل البطاقة
        decoration: BoxDecoration(

          // لون خلفية البطاقة
          color: AppColors.lightCardGreen,

          // جعل الحواف دائرية
          borderRadius: BorderRadius.circular(18),
        ),

        // ترتيب العناصر بشكل أفقي
        child: Row(

          children: [

            // عرض أيقونة البطاقة
            Icon(

              // الأيقونة المرسلة للدالة
              icon,

              // لون الأيقونة
              color: AppColors.primaryGreen,

              // حجم الأيقونة
              size: 28,
            ),

            // إضافة فراغ أفقي
            const SizedBox(width: 15),

            // جعل المحتوى النصي يأخذ المساحة المتبقية
            Expanded(

              // ترتيب النصوص بشكل عمودي
              child: Column(

                // محاذاة العناصر لبداية السطر
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  // عرض عنوان البطاقة
                  Text(

                    // النص المرسل للدالة
                    title,

                    // تنسيق النص
                    style: const TextStyle(

                      // حجم الخط
                      fontSize: 17,

                      // جعل الخط عريض
                      fontWeight: FontWeight.bold,

                      // لون النص
                      color: AppColors.darkGreyText,

                      // استخدام خط Cairo
                      fontFamily: 'Cairo',
                    ),
                  ),

                  // إضافة فراغ عمودي
                  const SizedBox(height: 5),

                  // عرض وصف البطاقة
                  Text(

                    // النص المرسل للدالة
                    subtitle,

                    // تنسيق النص
                    style: const TextStyle(

                      // حجم الخط
                      fontSize: 14,

                      // لون النص
                      color: AppColors.greyText,

                      // استخدام خط Cairo
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),

            // عرض أيقونة السهم للدلالة على إمكانية الدخول
            const Icon(

              // شكل الأيقونة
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

  // دالة لإرجاع وصف صفحة المساعدة حسب Role المستخدم
  String _getDescription() {

    // التحقق إذا كان المستخدم Resident
    if (role == 'resident') {

      // إرجاع وصف خاص بالمقيم
      return 'احصل على المساعدة المتعلقة بالبلاغات والحساب والإشعارات.';
    }

    // التحقق إذا كان المستخدم Employee
    if (role == 'employee') {

      // إرجاع وصف خاص بالموظف
      return 'احصل على المساعدة الخاصة بإدارة البلاغات ومتابعتها.';
    }

    // التحقق إذا كان المستخدم Maintenance
    if (role == 'maintenance') {

      // إرجاع وصف خاص بفريق الصيانة
      return 'احصل على الدعم الفني ومتابعة المهام الموكلة إليك.';
    }

    // التحقق إذا كان المستخدم Admin
    if (role == 'admin') {

      // إرجاع وصف خاص بالمدير
      return 'إدارة النظام والمستخدمين والإعدادات العامة.';
    }

    // إرجاع وصف افتراضي لأي Role غير معروف
    return 'اختر نوع المساعدة التي تحتاجها.';
  }
}