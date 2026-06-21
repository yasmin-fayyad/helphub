// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import '../core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import '../core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// واجهة خيارات الموظف
class EmployeeOptionsPage extends StatefulWidget {

  // Constructor للصفحة
  const EmployeeOptionsPage({super.key});

  @override

  // ربط الصفحة بالـ State الخاص فيها
  State<EmployeeOptionsPage> createState() =>
      _EmployeeOptionsPageState();
}

// إنشاء State الخاص بصفحة خيارات الموظف
class _EmployeeOptionsPageState
    extends State<EmployeeOptionsPage> {

  // متغير يحدد إذا كان الموظف متاحاً لاستقبال البلاغات
  bool availableForReports = true;

  // متغير يحدد إذا كان سيتم استقبال البلاغات العاجلة فقط
  bool receiveUrgentOnly = false;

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

        // عنوان الصفحة
        title: const Text(

          // النص الظاهر داخل AppBar
          'خيارات الموظف',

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

          // إضافة إمكانية التمرير عند الحاجة
          child: SingleChildScrollView(

            // إضافة Padding حول المحتوى
            padding: const EdgeInsets.all(25),

            // ترتيب العناصر بشكل عمودي
            child: Column(

              // عناصر الصفحة
              children: [

                // عرض أيقونة العمل
                const Icon(

                  // نوع الأيقونة
                  Icons.work_outline,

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
                  'إعدادات حساب الموظف',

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

                // عرض الوصف التوضيحي للصفحة
                const Text(

                  // النص الظاهر للمستخدم
                  'يمكنك التحكم ببعض إعدادات العمل الخاصة بك من هنا.',

                  // توسيط النص
                  textAlign: TextAlign.center,

                  // تنسيق النص
                  style: TextStyle(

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

                // إنشاء خيار التحكم باستقبال البلاغات
                _buildSwitchTile(

                  // عنوان الخيار
                  'متاح لاستقبال البلاغات',

                  // وصف الخيار
                  'السماح بإسناد البلاغات الجديدة إليك',

                  // القيمة الحالية للخيار
                  availableForReports,

                  // تنفيذ الحدث عند تغيير القيمة
                  (value) {

                    // تحديث الواجهة
                    setState(() {

                      // تخزين القيمة الجديدة
                      availableForReports = value;
                    });
                  },
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 15),

                // إنشاء خيار استقبال البلاغات العاجلة فقط
                _buildSwitchTile(

                  // عنوان الخيار
                  'استقبال البلاغات العاجلة فقط',

                  // وصف الخيار
                  'عرض البلاغات ذات الأولوية العالية فقط',

                  // القيمة الحالية للخيار
                  receiveUrgentOnly,

                  // تنفيذ الحدث عند تغيير القيمة
                  (value) {

                    // تحديث الواجهة
                    setState(() {

                      // تخزين القيمة الجديدة
                      receiveUrgentOnly = value;
                    });
                  },
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 15),

                // عرض معلومات القسم
                _buildInfoCard(

                  // أيقونة البطاقة
                  Icons.badge_outlined,

                  // عنوان البطاقة
                  'القسم',

                  // قيمة القسم
                  'قسم متابعة البلاغات',
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 15),

                // عرض معلومات الدور الوظيفي
                _buildInfoCard(

                  // أيقونة البطاقة
                  Icons.assignment_ind_outlined,

                  // عنوان البطاقة
                  'الدور',

                  // قيمة الدور
                  'موظف',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

    // Widget مخصصة لإنشاء بطاقة تحتوي على Switch
  Widget _buildSwitchTile(

    // عنوان الخيار
    String title,

    // الوصف الخاص بالخيار
    String subtitle,

    // القيمة الحالية للـ Switch
    bool value,

    // الدالة التي سيتم تنفيذها عند تغيير قيمة الـ Switch
    ValueChanged<bool> onChanged,
  ) {

    // إنشاء Container يحتوي على الخيار
    return Container(

      // جعل الحاوية تأخذ كامل العرض
      width: double.infinity,

      // إضافة Padding داخلي
      padding: const EdgeInsets.all(16),

      // تنسيق شكل الحاوية
      decoration: BoxDecoration(

        // لون الخلفية
        color: AppColors.lightCardGreen,

        // جعل الحواف دائرية
        borderRadius: BorderRadius.circular(18),
      ),

      // ترتيب العناصر أفقياً
      child: Row(

        children: [

          // جعل المحتوى النصي يأخذ المساحة المتبقية
          Expanded(

            // ترتيب النصوص بشكل عمودي
            child: Column(

              // محاذاة العناصر لبداية السطر
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                // عرض عنوان الخيار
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

                // عرض وصف الخيار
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

          // إنشاء Switch للتحكم بالخيار
          Switch(

            // القيمة الحالية للـ Switch
            value: value,

            // لون الدائرة عند التفعيل
            activeThumbColor:
                AppColors.primaryGreen,

            // تنفيذ الدالة المرسلة عند تغيير القيمة
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  // Widget مخصصة لإنشاء بطاقة معلومات
  Widget _buildInfoCard(

    // الأيقونة التي ستظهر داخل البطاقة
    IconData icon,

    // عنوان البطاقة
    String title,

    // النص الوصفي داخل البطاقة
    String subtitle,
  ) {

    // إنشاء Container يحتوي على المعلومات
    return Container(

      // جعل البطاقة تأخذ كامل العرض
      width: double.infinity,

      // إضافة Padding داخلي
      padding: const EdgeInsets.all(16),

      // تنسيق شكل البطاقة
      decoration: BoxDecoration(

        // لون الخلفية
        color: AppColors.lightCardGreen,

        // جعل الحواف دائرية
        borderRadius: BorderRadius.circular(18),
      ),

      // ترتيب العناصر أفقياً
      child: Row(

        children: [

          // عرض الأيقونة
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

                // عرض النص الوصفي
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
        ],
      ),
    );
  }
}