// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد Firebase Authentication للتعامل مع المستخدم الحالي
import 'package:firebase_auth/firebase_auth.dart';

// استيراد Firestore لجلب بيانات المستخدم من قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد ملف الألوان الموحدة بالمشروع
import '../core/app_colors.dart';

// استيراد إعدادات Layout الموحدة
import '../core/layout_config.dart';

// استيراد صفحة تسجيل الدخول
import '../login_page.dart';

// استيراد صفحة تغيير كلمة المرور
import 'change_password_page.dart';

// استيراد صفحة إعدادات الإشعارات
import 'notification_settings_page.dart';

// استيراد صفحة المساعدة والدعم
import 'help_support_page.dart';

// استيراد صفحة خيارات الموظف
import 'employee_options_page.dart';

// استيراد صفحة تحكم المدير
import 'admin_controls_page.dart';

// استيراد صفحة تفضيلات العمل الخاصة بالصيانة
import '../maintenance/work_preferences_page.dart';

// إنشاء صفحة الإعدادات
class SettingsPage extends StatefulWidget {

  // Role المستخدم الحالي
  final String role;

  // Constructor للصفحة
  const SettingsPage({
    super.key,

    // تمرير Role المستخدم بشكل إجباري
    required this.role,
  });

  @override

  // ربط الصفحة بالـ State الخاص بها
  State<SettingsPage> createState() => _SettingsPageState();
}

// إنشاء State الخاص بصفحة الإعدادات
class _SettingsPageState extends State<SettingsPage> {

  // دالة لجلب بيانات المستخدم من Firestore
  Future<Map<String, dynamic>?> _getUserData() async {

    // جلب المستخدم الحالي من FirebaseAuth
    final user = FirebaseAuth.instance.currentUser;

    // التحقق إذا لم يكن هناك مستخدم مسجل دخول
    if (user == null) return null;

    // جلب مستند المستخدم من Collection users
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    // إرجاع بيانات المستخدم
    return doc.data();
  }

  @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // إنشاء Scaffold رئيسي للصفحة
    return Scaffold(

      // لون خلفية الصفحة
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
          'الإعدادات',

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

        // زر الرجوع
        leading: IconButton(

          // أيقونة الرجوع
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),

          // الرجوع للصفحة السابقة
          onPressed: () => Navigator.pop(context),
        ),
      ),

      // محتوى الصفحة
      body: LayoutConfig.centerLayout(

        // السماح بالتمرير
        child: SingleChildScrollView(

          // إضافة Padding حول المحتوى
          padding: const EdgeInsets.all(25.0),

          // إنشاء FutureBuilder لانتظار تحميل بيانات المستخدم
          child: FutureBuilder<Map<String, dynamic>?>(
            
            // الدالة المسؤولة عن جلب البيانات
            future: _getUserData(),

            // بناء الواجهة بعد وصول البيانات
            builder: (context, snapshot) {

              // جلب المستخدم الحالي
              final user = FirebaseAuth.instance.currentUser;

              // تخزين بيانات المستخدم القادمة من Firestore
              final userData = snapshot.data;

              // تحديد اسم المستخدم حسب البيانات المتوفرة
              final userName = userData?['username'] ??
                  userData?['fullName'] ??
                  userData?['name'] ??
                  user?.displayName ??
                  _getUserName();

              // تحديد البريد الإلكتروني حسب البيانات المتوفرة
              final userEmail =
                  userData?['email'] ??
                  user?.email ??
                  "لا يوجد بريد إلكتروني";

              // إنشاء محتوى الصفحة
              return Column(

                children: [

                  // عرض صورة افتراضية للمستخدم
                  const CircleAvatar(

                    // حجم الصورة
                    radius: 55,

                    // لون الخلفية
                    backgroundColor: AppColors.lightCardGreen,

                    // محتوى الصورة
                    child: Icon(

                      // أيقونة المستخدم
                      Icons.person,

                      // حجم الأيقونة
                      size: 60,

                      // لون الأيقونة
                      color: AppColors.primaryGreen,
                    ),
                  ),

                  // إضافة فراغ عمودي
                  const SizedBox(height: 20),

                  // عرض اسم المستخدم
                  Text(

                    // تحويل الاسم إلى String وعرضه
                    userName.toString(),

                    // توسيط النص
                    textAlign: TextAlign.center,

                    // تنسيق النص
                    style: const TextStyle(

                      // حجم الخط
                      fontSize: 22,

                      // جعل الخط عريض
                      fontWeight: FontWeight.bold,

                      // لون النص
                      color: AppColors.darkGreyText,
                    ),
                  ),

                  // عرض البريد الإلكتروني
                  Text(

                    // تحويل البريد إلى String وعرضه
                    userEmail.toString(),

                    // توسيط النص
                    textAlign: TextAlign.center,

                    // تنسيق النص
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),

                  // إضافة فراغ عمودي
                  const SizedBox(height: 25),

                  // إنشاء خيار تغيير كلمة المرور
                  _settingsTile(

                    // Context الحالي
                    context,

                    // أيقونة الخيار
                    Icons.lock_outline,

                    // عنوان الخيار
                    'تغيير كلمة المرور',

                    // وصف الخيار
                    "",

                    // الصفحة التي سيتم فتحها
                    const ChangePasswordPage(),
                  ),

                  // إنشاء خيار إعدادات الإشعارات
                  _settingsTile(

                    // Context الحالي
                    context,

                    // أيقونة الخيار
                    Icons.notifications_none,

                    // عنوان الخيار
                    'إعدادات الإشعارات',

                    // وصف الخيار
                    "",

                    // الصفحة الهدف
                    NotificationSettingsPage(
                      role: widget.role,
                    ),
                  ),
                                    // إنشاء خيار المساعدة والدعم
                  _settingsTile(

                    // Context الحالي
                    context,

                    // أيقونة الخيار
                    Icons.help_outline,

                    // عنوان الخيار
                    'المساعدة والدعم',

                    // لا يوجد وصف لهذا الخيار
                    "",

                    // الصفحة الهدف
                    HelpSupportPage(role: widget.role),
                  ),

                  // التحقق إذا كان المستخدم Admin
                  if (widget.role == 'admin')

                    // إنشاء خيار إدارة النظام
                    _settingsTile(

                      // Context الحالي
                      context,

                      // أيقونة الخيار
                      Icons.admin_panel_settings_outlined,

                      // عنوان الخيار
                      'إدارة النظام',

                      // وصف الخيار
                      'إدارة إعدادات النظام',

                      // الصفحة الهدف
                      const AdminControlsPage(),
                    ),

                  // التحقق إذا كان المستخدم Maintenance
                  if (widget.role == 'maintenance')

                    // إنشاء خيار تفضيلات العمل
                    _settingsTile(

                      // Context الحالي
                      context,

                      // أيقونة الخيار
                      Icons.build_circle_outlined,

                      // عنوان الخيار
                      'تفضيلات العمل',

                      // وصف الخيار
                      'إعدادات المهام',

                      // الصفحة الهدف
                      const WorkPreferencesPage(),
                    ),

                  // التحقق إذا كان المستخدم Employee
                  if (widget.role == 'employee')

                    // إنشاء خيار الموظف
                    _settingsTile(

                      // Context الحالي
                      context,

                      // أيقونة الخيار
                      Icons.business_center_outlined,

                      // عنوان الخيار
                      'خيارات الموظف',

                      // وصف الخيار
                      'إعدادات حساب العمل',

                      // الصفحة الهدف
                      const EmployeeOptionsPage(),
                    ),

                  // إضافة فراغ عمودي قبل زر تسجيل الخروج
                  const SizedBox(height: 40),

                  // جعل زر تسجيل الخروج يأخذ كامل العرض
                  SizedBox(

                    // عرض العنصر
                    width: double.infinity,

                    // إنشاء زر نصي مع أيقونة
                    child: TextButton.icon(

                      // تنفيذ عملية تسجيل الخروج عند الضغط
                      onPressed: () async {

                        // تسجيل خروج المستخدم الحالي من Firebase
                        await FirebaseAuth.instance.signOut();

                        // التأكد أن الصفحة ما زالت موجودة
                        if (!context.mounted) return;

                        // الانتقال لصفحة تسجيل الدخول وحذف جميع الصفحات السابقة
                        Navigator.of(context).pushAndRemoveUntil(

                          // إنشاء Route جديد
                          MaterialPageRoute(

                            // الصفحة الهدف
                            builder: (context) => const LoginPage(),
                          ),

                          // حذف جميع الصفحات السابقة من Stack
                          (route) => false,
                        );
                      },

                      // أيقونة تسجيل الخروج
                      icon: const Icon(

                        // شكل الأيقونة
                        Icons.logout,

                        // لون الأيقونة
                        color: Colors.redAccent,
                      ),

                      // نص الزر
                      label: const Text(

                        // النص الظاهر للمستخدم
                        'تسجيل الخروج',

                        // تنسيق النص
                        style: TextStyle(

                          // لون النص
                          color: Colors.redAccent,

                          // حجم الخط
                          fontSize: 18,

                          // جعل الخط عريض
                          fontWeight: FontWeight.bold,

                          // استخدام خط Cairo
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // Widget مخصصة لإنشاء عنصر داخل صفحة الإعدادات
  Widget _settingsTile(

    // Context الحالي
    BuildContext context,

    // أيقونة العنصر
    IconData icon,

    // عنوان العنصر
    String title,

    // الوصف المختصر للعنصر
    String subtitle,

    // الصفحة التي سيتم الانتقال إليها
    Widget targetPage,
  ) {

    // إنشاء ListTile
    return ListTile(

      // تنفيذ الانتقال عند الضغط على العنصر
      onTap: () {

        // الانتقال إلى الصفحة المطلوبة
        Navigator.push(

          // استخدام Context الحالي
          context,

          // إنشاء Route جديد
          MaterialPageRoute(

            // الصفحة الهدف
            builder: (context) => targetPage,
          ),
        );
      },

      // عرض أيقونة العنصر
      leading: Icon(

        // الأيقونة المرسلة للدالة
        icon,

        // لون الأيقونة
        color: AppColors.primaryGreen,
      ),

      // عرض عنوان العنصر
      title: Text(

        // النص المرسل للدالة
        title,

        // تنسيق النص
        style: const TextStyle(

          // سماكة الخط
          fontWeight: FontWeight.w600,

          // استخدام خط Cairo
          fontFamily: 'Cairo',
        ),
      ),

      // عرض الوصف إذا لم يكن فارغاً
      subtitle: subtitle.isNotEmpty

          // إنشاء Text للوصف
          ? Text(

              // النص المرسل للدالة
              subtitle,

              // تنسيق النص
              style: const TextStyle(

                // استخدام خط Cairo
                fontFamily: 'Cairo',
              ),
            )

          // عدم عرض أي Subtitle
          : null,

      // عرض سهم الانتقال
      trailing: const Icon(

        // شكل الأيقونة
        Icons.arrow_forward_ios,

        // حجم الأيقونة
        size: 16,

        // لون الأيقونة
        color: Colors.grey,
      ),
    );
  }

  // دالة لإرجاع اسم افتراضي حسب Role المستخدم
  String _getUserName() {

    // التحقق إذا كان المستخدم Resident
    if (widget.role == 'resident') {

      // إرجاع الاسم الافتراضي للمقيم
      return 'مستخدم';

    // التحقق إذا كان المستخدم Employee
    } else if (widget.role == 'employee') {

      // إرجاع الاسم الافتراضي للموظف
      return 'موظف';

    // التحقق إذا كان المستخدم Maintenance
    } else if (widget.role == 'maintenance') {

      // إرجاع الاسم الافتراضي لفني الصيانة
      return 'فني صيانة';

    // التحقق إذا كان المستخدم Admin
    } else if (widget.role == 'admin') {

      // إرجاع الاسم الافتراضي للمدير
      return 'مدير النظام';

    } else {

      // إرجاع اسم افتراضي لأي Role غير معروف
      return 'مستخدم';
    }
  }
}