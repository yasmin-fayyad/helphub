// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import 'core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import 'core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import 'core/green_frame_page.dart';

// استيراد صفحة إنشاء حساب جديد
import 'register_page.dart';

// استيراد صفحة الترحيب الخاصة بالمقيم
import 'resident/welcome_page.dart';

// استيراد لوحة تحكم الموظف
import 'employee/employee_dashboard.dart';

// استيراد لوحة تحكم الصيانة
import 'maintenance/maintenance_dashboard.dart';

// استيراد لوحة تحكم الأدمن
import 'admin/admin_dashboard.dart';

// استيراد AuthService للتعامل مع تسجيل الدخول
import 'services/auth_service.dart';

// استيراد صفحة تغيير كلمة المرور
import 'settings/change_password_page.dart';

// إنشاء صفحة LoginPage
class LoginPage extends StatefulWidget {

  // Constructor للصفحة
  const LoginPage({super.key});

  @override

  // ربط الصفحة بالـ State الخاص فيها
  State<LoginPage> createState() => _LoginPageState();
}

// إنشاء State الخاص بصفحة تسجيل الدخول
class _LoginPageState extends State<LoginPage> {

  // Controller لتخزين البريد الإلكتروني
  final TextEditingController _emailController = TextEditingController();

  // Controller لتخزين كلمة المرور
  final TextEditingController _passwordController = TextEditingController();

  // متغير للتحكم بإظهار أو إخفاء كلمة المرور
  bool _showPassword = false;

  // متغير لتتبع حالة التحميل أثناء تسجيل الدخول
  bool _isLoading = false;

  // إنشاء كائن من AuthService لاستخدام خدمات Authentication
  final AuthService _authService = AuthService();

  // دالة تنفيذ عملية تسجيل الدخول
  Future<void> _handleLogin() async {

    // جلب البريد الإلكتروني وإزالة الفراغات وتحويله لأحرف صغيرة
    final email = _emailController.text.trim().toLowerCase();

    // جلب كلمة المرور وإزالة الفراغات الزائدة
    final password = _passwordController.text.trim();

    // التحقق من أن البريد الإلكتروني أو كلمة المرور فارغين
    if (email.isEmpty && password.isEmpty) {

      // إظهار رسالة تطلب تعبئة الحقول المطلوبة
      _showMessage('الرجاء إدخال البريد الإلكتروني وكلمة المرور');

      // إيقاف تنفيذ الدالة
      return;
    }

    // تحديث الواجهة وإظهار حالة التحميل
    setState(() {

      // تشغيل مؤشر التحميل
      _isLoading = true;
    });

    try {

      // تنفيذ عملية تسجيل الدخول وجلب Role المستخدم
      final role = await _authService.loginAndGetRole(

        // إرسال البريد الإلكتروني
        email: email,

        // إرسال كلمة المرور
        password: password,
      );

      // التحقق من أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // متغير لتحديد الصفحة التالية حسب الصلاحية
      Widget nextPage;

      // التحقق إذا كان المستخدم Admin
      if (role == 'admin') {

        // الانتقال إلى لوحة تحكم الأدمن
        nextPage = const AdminDashboard();

      // التحقق إذا كان المستخدم Employee أو Staff أو Municipality Employee
      } else if (role == 'employee' ||
          role == 'staff' ||
          role == 'municipality_employee') {

        // الانتقال إلى لوحة تحكم الموظف
        nextPage = const EmployeeDashboard();

      // التحقق إذا كان المستخدم Maintenance أو Tech
      } else if (role == 'maintenance' || role == 'tech') {

        // الانتقال إلى لوحة تحكم الصيانة
        nextPage = const MaintenanceDashboard();

      } else {

        // الانتقال إلى صفحة الترحيب الخاصة بالمقيم
        nextPage = const WelcomePage();
      }

      // التحقق إذا كان المستخدم مجبر على تغيير كلمة المرور
      final mustChangePassword =
          await _authService.mustChangePassword();

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // التحقق إذا كان يجب تغيير كلمة المرور
      if (mustChangePassword) {

        // استبدال الصفحة الحالية بصفحة تغيير كلمة المرور
        Navigator.pushReplacement(

          // استخدام الـ context الحالي
          context,

          // إنشاء Route جديد
          MaterialPageRoute(

            // فتح صفحة تغيير كلمة المرور
            builder: (context) => ChangePasswordPage(

              // تحديد أن هذا أول تسجيل دخول
              isFirstLogin: true,

              // تمرير الصفحة التالية بعد تغيير كلمة المرور
              nextPage: nextPage,
            ),
          ),
        );

      } else {

        // استبدال الصفحة الحالية بالصفحة المناسبة حسب الدور
        Navigator.pushReplacement(

          // استخدام الـ context الحالي
          context,

          // إنشاء Route جديد
          MaterialPageRoute(

            // فتح الصفحة المحددة سابقاً
            builder: (context) => nextPage,
          ),
        );
      }

    } catch (e) {

      // إظهار رسالة عند فشل تسجيل الدخول
      _showMessage(
        'فشل تسجيل الدخول، يرجى التحقق من البريد الإلكتروني وكلمة المرور',
      );

    } finally {

      // التأكد أن الصفحة ما زالت موجودة
      if (mounted) {

        // تحديث الواجهة
        setState(() {

          // إيقاف حالة التحميل
          _isLoading = false;
        });
      }
    }
  }
    // دالة لعرض رسالة SnackBar داخل الصفحة
  void _showMessage(String message) {

    // عرض SnackBar باستخدام ScaffoldMessenger الحالي
    ScaffoldMessenger.of(context).showSnackBar(

      // إنشاء SnackBar يحتوي على النص المرسل للدالة
      SnackBar(content: Text(message)),
    );
  }

  @override

  // تحرير الموارد المستخدمة عند إغلاق الصفحة
  void dispose() {

    // تحرير Controller البريد الإلكتروني
    _emailController.dispose();

    // تحرير Controller كلمة المرور
    _passwordController.dispose();

    // استدعاء dispose الأساسي
    super.dispose();
  }

  @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // إنشاء Scaffold رئيسي للصفحة
    return Scaffold(

      // تحديد لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // محتوى الصفحة
      body: GreenFramePage(

        // وضع المحتوى داخل Layout موحد
        child: LayoutConfig.centerLayout(

          // إضافة Scroll للمحتوى عند الحاجة
          child: SingleChildScrollView(

            // إضافة Padding أفقي للمحتوى
            padding: const EdgeInsets.symmetric(horizontal: 40),

            // ترتيب العناصر بشكل عمودي
            child: Column(

              // توسيط العناصر عمودياً
              mainAxisAlignment: MainAxisAlignment.center,

              // عناصر الصفحة
              children: [

                // عرض شعار التطبيق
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

                // عرض عنوان الصفحة
                const Text(

                  // النص الظاهر للمستخدم
                  'تسجيل الدخول',

                  // تنسيق النص
                  style: TextStyle(

                    // حجم الخط
                    fontSize: 32,

                    // جعل الخط عريض
                    fontWeight: FontWeight.bold,

                    // لون الخط
                    color: AppColors.primaryGreen,
                  ),
                ),

                // إضافة فراغ عمودي بعد العنوان
                const SizedBox(height: 40),

                // إنشاء حقل البريد الإلكتروني
                _buildTextField(

                  // النص الإرشادي داخل الحقل
                  'البريد الإلكتروني',

                  // Controller المرتبط بالحقل
                  _emailController,
                ),

                // إضافة فراغ عمودي بعد الحقل
                const SizedBox(height: 20),

                // إنشاء حقل كلمة المرور
                _buildTextField(

                  // النص الإرشادي داخل الحقل
                  'كلمة المرور',

                  // Controller المرتبط بالحقل
                  _passwordController,

                  // إخفاء النص أثناء الكتابة
                  isPass: true,
                ),

                // إضافة فراغ عمودي قبل الزر
                const SizedBox(height: 40),

                // تحديد حجم الحاوية الخاصة بالزر
                SizedBox(

                  // جعل عرض الزر بعرض المساحة المتاحة
                  width: double.infinity,

                  // تحديد ارتفاع الزر
                  height: 60,

                  // إنشاء زر تسجيل الدخول
                  child: ElevatedButton(

                    // تخصيص تصميم الزر
                    style: ElevatedButton.styleFrom(

                      // لون خلفية الزر
                      backgroundColor: AppColors.primaryGreen,

                      // تحديد شكل الزر
                      shape: RoundedRectangleBorder(

                        // جعل الحواف دائرية
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),

                    // تعطيل الزر أثناء التحميل أو تنفيذ تسجيل الدخول عند الضغط
                    onPressed: _isLoading ? null : _handleLogin,

                    // تحديد محتوى الزر
                    child: _isLoading

                        // إظهار مؤشر تحميل أثناء تنفيذ تسجيل الدخول
                        ? const CircularProgressIndicator(

                            // لون مؤشر التحميل
                            color: Colors.white,
                          )

                        // إظهار النص الطبيعي للزر
                        : const Text(

                            // النص الظاهر داخل الزر
                            'دخول',

                            // تنسيق النص
                            style: TextStyle(

                              // حجم الخط
                              fontSize: 22,

                              // لون النص
                              color: Colors.white,

                              // جعل الخط عريض
                              fontWeight: FontWeight.bold,

                              // استخدام خط Cairo
                              fontFamily: 'Cairo',
                            ),
                          ),
                  ),
                ),

                // إضافة فراغ عمودي بعد الزر
                const SizedBox(height: 20),

                // إنشاء صف يحتوي على رابط إنشاء الحساب
                Row(

                  // توسيط العناصر أفقياً
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [

                    // عرض نص توضيحي
                    const Text('لا تملك حساباً؟ '),

                    // جعل النص التالي قابلاً للنقر
                    GestureDetector(

                      // فتح صفحة إنشاء الحساب عند الضغط
                      onTap: () => Navigator.push(

                        // استخدام الـ context الحالي
                        context,

                        // إنشاء Route جديد
                        MaterialPageRoute(

                          // فتح صفحة RegisterPage
                          builder: (context) => const RegisterPage(),
                        ),
                      ),

                      // النص القابل للنقر
                      child: const Text(

                        // النص الظاهر للمستخدم
                        'إنشاء حساب',

                        // تنسيق النص
                        style: TextStyle(

                          // لون النص
                          color: AppColors.primaryGreen,

                          // جعل الخط عريض
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
    // Widget مخصصة لإنشاء TextField بنفس التصميم في جميع الحقول
  Widget _buildTextField(

    // النص الإرشادي الذي سيظهر داخل الحقل
    String hint,

    // Controller المرتبط بالحقل
    TextEditingController controller, {

    // تحديد إذا كان الحقل كلمة مرور أم لا
    bool isPass = false,
  }) {

    // إرجاع Container يحتوي على حقل الإدخال
    return Container(

      // تنسيق شكل الحاوية الخارجية
      decoration: BoxDecoration(

        // لون خلفية الحاوية
        color: Colors.white,

        // جعل زوايا الحاوية دائرية
        borderRadius: BorderRadius.circular(30),

        // إضافة إطار حول الحقل
        border: Border.all(

          // لون الإطار
          color: Colors.grey.shade300,

          // سماكة الإطار
          width: 2,
        ),
      ),

      // إنشاء حقل إدخال النص
      child: TextField(

        // ربط الحقل بالـ Controller المرسل للدالة
        controller: controller,

        // إخفاء أو إظهار النص حسب حالة كلمة المرور
        obscureText: isPass ? !_showPassword : false,

        // تنسيق شكل الحقل
        decoration: InputDecoration(

          // النص الإرشادي داخل الحقل
          hintText: hint,

          // تحديد المسافات الداخلية للحقل
          contentPadding: const EdgeInsets.symmetric(

            // مسافة أفقية من الجانبين
            horizontal: 25,

            // مسافة عمودية من الأعلى والأسفل
            vertical: 18,
          ),

          // إزالة الحدود الافتراضية الخاصة بـ TextField
          border: InputBorder.none,

          // إضافة أيقونة جانبية فقط إذا كان الحقل كلمة مرور
          suffixIcon: isPass

              // إنشاء زر لإظهار وإخفاء كلمة المرور
              ? IconButton(

                  // تحديد شكل الأيقونة
                  icon: Icon(

                    // اختيار أيقونة العين المفتوحة أو المغلقة حسب الحالة الحالية
                    _showPassword
                        ? Icons.visibility
                        : Icons.visibility_off,

                    // تحديد لون الأيقونة
                    color: AppColors.greyText,
                  ),

                  // تنفيذ حدث عند الضغط على الأيقونة
                  onPressed: () {

                    // تحديث الواجهة
                    setState(() {

                      // عكس حالة إظهار كلمة المرور
                      _showPassword = !_showPassword;
                    });
                  },
                )

              // عدم إظهار أيقونة إذا لم يكن الحقل كلمة مرور
              : null,
        ),
      ),
    );
  }
}