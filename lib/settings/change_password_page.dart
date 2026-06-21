// استيراد FirebaseAuth مع إعطاء اسم مختصر لتجنب التعارض مع أي Auth آخر
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import '../core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import '../core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد AuthService للتعامل مع بيانات المستخدم
import '../services/auth_service.dart';

// استيراد PasswordService المسؤول عن تغيير كلمات المرور
import '../services/password_service.dart';

// إنشاء صفحة ChangePasswordPage
class ChangePasswordPage extends StatefulWidget {

  // متغير يحدد إذا كانت هذه أول عملية تسجيل دخول
  final bool isFirstLogin;

  // الصفحة التي سيتم الانتقال إليها بعد تغيير كلمة المرور
  final Widget? nextPage;

  // Constructor للصفحة
  const ChangePasswordPage({
    super.key,

    // القيمة الافتراضية ليست أول تسجيل دخول
    this.isFirstLogin = false,

    // الصفحة التالية اختيارية
    this.nextPage,
  });

  @override

  // ربط الصفحة بالـ State الخاص فيها
  State<ChangePasswordPage> createState() =>
      _ChangePasswordPageState();
}

// إنشاء State الخاص بصفحة تغيير كلمة المرور
class _ChangePasswordPageState
    extends State<ChangePasswordPage> {

  // Controller لحقل كلمة المرور الحالية
  final TextEditingController _currentPasswordController =
      TextEditingController();

  // Controller لحقل كلمة المرور الجديدة
  final TextEditingController _newPasswordController =
      TextEditingController();

  // Controller لحقل تأكيد كلمة المرور الجديدة
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // إنشاء كائن من PasswordService
  final PasswordService _passwordService = PasswordService();

  // إنشاء كائن من AuthService
  final AuthService _authService = AuthService();

  // متغير للتحكم بإظهار أو إخفاء كلمة المرور الحالية
  bool _showCurrentPassword = false;

  // متغير للتحكم بإظهار أو إخفاء كلمة المرور الجديدة
  bool _showNewPassword = false;

  // متغير للتحكم بإظهار أو إخفاء تأكيد كلمة المرور
  bool _showConfirmPassword = false;

  // متغير لتتبع حالة التحديث الحالية
  bool _isUpdating = false;

  // دالة تنفيذ عملية تحديث كلمة المرور
  Future<void> _updatePassword() async {

    // تحديث الواجهة
    setState(() {

      // تشغيل حالة التحديث
      _isUpdating = true;
    });

    try {

      // استدعاء خدمة تغيير كلمة المرور
      await _passwordService.changePassword(

        // إرسال كلمة المرور الحالية
        currentPassword: _currentPasswordController.text.trim(),

        // إرسال كلمة المرور الجديدة
        newPassword: _newPasswordController.text.trim(),

        // إرسال تأكيد كلمة المرور
        confirmPassword: _confirmPasswordController.text.trim(),
      );

      // التحقق إذا كانت هذه أول عملية تسجيل دخول
      if (widget.isFirstLogin) {

        // تحديث حالة المستخدم بأنه غيّر كلمة المرور
        await _authService.markPasswordChanged();
      }

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة نجاح
      ScaffoldMessenger.of(context).showSnackBar(

        // إنشاء SnackBar
        const SnackBar(

          // نص الرسالة
          content: Text('تم تحديث كلمة المرور بنجاح'),
        ),
      );

      // تفريغ حقل كلمة المرور الحالية
      _currentPasswordController.clear();

      // تفريغ حقل كلمة المرور الجديدة
      _newPasswordController.clear();

      // تفريغ حقل تأكيد كلمة المرور
      _confirmPasswordController.clear();

      // التحقق إذا كانت أول عملية تسجيل دخول ويوجد صفحة تالية
      if (widget.isFirstLogin && widget.nextPage != null) {

        // استبدال الصفحة الحالية بالصفحة التالية
        Navigator.pushReplacement(

          // استخدام الـ context الحالي
          context,

          // إنشاء Route جديد
          MaterialPageRoute(

            // فتح الصفحة التالية
            builder: (context) => widget.nextPage!,
          ),
        );

      } else {

        // الرجوع للصفحة السابقة
        Navigator.pop(context);
      }

    }

    // التقاط أخطاء Firebase Authentication
    on firebase_auth.FirebaseAuthException catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // رسالة افتراضية للخطأ
      String message = 'فشل تحديث كلمة المرور';

      // التحقق إذا كانت كلمة المرور الحالية خاطئة
      if (e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {

        // تخصيص رسالة الخطأ
        message = 'كلمة المرور الحالية غير صحيحة';

      // التحقق إذا كان Firebase يطلب تسجيل دخول جديد
      } else if (e.code == 'requires-recent-login') {

        // تخصيص رسالة الخطأ
        message =
            'يرجى تسجيل الدخول مرة أخرى قبل تغيير كلمة المرور';

      // التحقق إذا كان Firebase أعاد رسالة جاهزة
      } else if (e.message != null) {

        // استخدام الرسالة القادمة من Firebase
        message = e.message!;
      }

      // عرض رسالة الخطأ
      _showMessage(message);

    }

    // التقاط أخطاء البيانات المرسلة للدالة
    on ArgumentError catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض نص الخطأ
      _showMessage(e.message.toString());

    }

    // التقاط أي خطأ آخر غير متوقع
    catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة الخطأ
      _showMessage('فشل تحديث كلمة المرور: $e');

    }

    finally {

      // التأكد أن الصفحة ما زالت موجودة
      if (mounted) {

        // تحديث الواجهة
        setState(() {

          // إيقاف حالة التحديث
          _isUpdating = false;
        });
      }
    }
  }

    // دالة لعرض رسالة SnackBar داخل الصفحة
  void _showMessage(String message) {

    // عرض SnackBar باستخدام ScaffoldMessenger الحالي
    ScaffoldMessenger.of(context).showSnackBar(

      // إنشاء SnackBar جديد
      SnackBar(

        // النص الذي سيظهر داخل الرسالة
        content: Text(message),
      ),
    );
  }

  @override

  // تحرير الموارد المستخدمة عند إغلاق الصفحة
  void dispose() {

    // تحرير Controller كلمة المرور الحالية
    _currentPasswordController.dispose();

    // تحرير Controller كلمة المرور الجديدة
    _newPasswordController.dispose();

    // تحرير Controller تأكيد كلمة المرور
    _confirmPasswordController.dispose();

    // استدعاء dispose الأساسي
    super.dispose();
  }

  @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // تحديد النص التوضيحي حسب نوع الدخول
    final subtitle = widget.isFirstLogin

        // النص الظاهر إذا كانت أول عملية تسجيل دخول
        ? 'يجب تغيير كلمة المرور المؤقتة قبل الدخول إلى النظام.'

        // النص الظاهر إذا كان تغيير كلمة مرور عادي
        : 'أدخل كلمة المرور الحالية ثم كلمة المرور الجديدة.';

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
          'تغيير كلمة المرور',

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

        // تحديد زر الرجوع حسب حالة الصفحة
        leading: widget.isFirstLogin

            // إخفاء زر الرجوع إذا كانت أول عملية تسجيل دخول
            ? null

            // عرض زر الرجوع إذا لم تكن أول عملية تسجيل دخول
            : IconButton(

                // أيقونة الرجوع
                icon: const Icon(

                  // شكل الأيقونة
                  Icons.arrow_back,

                  // لون الأيقونة
                  color: Colors.black,
                ),

                // تعطيل الزر أثناء تنفيذ عملية التحديث
                onPressed: _isUpdating

                    ? null

                    // الرجوع للصفحة السابقة
                    : () => Navigator.pop(context),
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

                // عرض أيقونة القفل
                const Icon(

                  // نوع الأيقونة
                  Icons.lock_outline,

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
                  'تحديث كلمة المرور',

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

                // عرض النص التوضيحي
                Text(

                  // النص المحدد مسبقاً
                  subtitle,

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

                // إضافة فراغ عمودي قبل الحقول
                const SizedBox(height: 35),

                // إنشاء حقل كلمة المرور الحالية
                _buildPasswordField(

                  // عنوان الحقل
                  'كلمة المرور الحالية',

                  // Controller المرتبط بالحقل
                  _currentPasswordController,

                  // حالة إظهار كلمة المرور الحالية
                  _showCurrentPassword,

                  // تنفيذ حدث الضغط على أيقونة العين
                  () {

                    // تحديث الواجهة
                    setState(() {

                      // عكس حالة الإظهار الحالية
                      _showCurrentPassword = !_showCurrentPassword;
                    });
                  },
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 20),

                // إنشاء حقل كلمة المرور الجديدة
                _buildPasswordField(

                  // عنوان الحقل
                  'كلمة المرور الجديدة',

                  // Controller المرتبط بالحقل
                  _newPasswordController,

                  // حالة إظهار كلمة المرور الجديدة
                  _showNewPassword,

                  // تنفيذ حدث الضغط على أيقونة العين
                  () {

                    // تحديث الواجهة
                    setState(() {

                      // عكس حالة الإظهار الحالية
                      _showNewPassword = !_showNewPassword;
                    });
                  },
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 20),

                // إنشاء حقل تأكيد كلمة المرور
                _buildPasswordField(

                  // عنوان الحقل
                  'تأكيد كلمة المرور',

                  // Controller المرتبط بالحقل
                  _confirmPasswordController,

                  // حالة إظهار تأكيد كلمة المرور
                  _showConfirmPassword,

                  // تنفيذ حدث الضغط على أيقونة العين
                  () {

                    // تحديث الواجهة
                    setState(() {

                      // عكس حالة الإظهار الحالية
                      _showConfirmPassword =
                          !_showConfirmPassword;
                    });
                  },
                      ),

                // إضافة فراغ عمودي قبل زر التحديث
                const SizedBox(height: 40),

                // تحديد أبعاد الحاوية الخاصة بالزر
                SizedBox(

                  // جعل عرض الزر يأخذ كامل المساحة المتاحة
                  width: double.infinity,

                  // تحديد ارتفاع الزر
                  height: 55,

                  // إنشاء زر تحديث كلمة المرور
                  child: ElevatedButton(

                    // تخصيص تصميم الزر
                    style: ElevatedButton.styleFrom(

                      // لون خلفية الزر
                      backgroundColor: AppColors.primaryGreen,

                      // تحديد شكل الزر
                      shape: RoundedRectangleBorder(

                        // جعل الحواف دائرية
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),

                    // تعطيل الزر أثناء التحديث أو تنفيذ التحديث عند الضغط
                    onPressed: _isUpdating ? null : _updatePassword,

                    // تحديد محتوى الزر
                    child: _isUpdating

                        // إظهار مؤشر تحميل أثناء تنفيذ العملية
                        ? const CircularProgressIndicator(

                            // لون مؤشر التحميل
                            color: Colors.white,
                          )

                        // إظهار النص الطبيعي للزر
                        : const Text(

                            // النص الظاهر داخل الزر
                            'تحديث كلمة المرور',

                            // تنسيق النص
                            style: TextStyle(

                              // حجم الخط
                              fontSize: 18,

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
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget مخصصة لإنشاء حقل كلمة مرور
  Widget _buildPasswordField(

    // النص الإرشادي للحقل
    String hint,

    // Controller المرتبط بالحقل
    TextEditingController controller,

    // يحدد إذا كانت كلمة المرور ظاهرة أو مخفية
    bool isVisible,

    // الدالة التي سيتم تنفيذها عند الضغط على أيقونة العين
    VoidCallback onToggle,
  ) {

    // إنشاء Container يحتوي الحقل
    return Container(

      // تنسيق شكل الحاوية
      decoration: BoxDecoration(

        // لون خلفية الحاوية
        color: AppColors.lightCardGreen,

        // جعل الحواف دائرية
        borderRadius: BorderRadius.circular(18),
      ),

      // إنشاء TextField
      child: TextField(

        // ربط الحقل بالـ Controller
        controller: controller,

        // تعطيل الحقل أثناء تنفيذ عملية التحديث
        enabled: !_isUpdating,

        // إخفاء أو إظهار كلمة المرور حسب القيمة الحالية
        obscureText: !isVisible,

        // تنسيق شكل الحقل
        decoration: InputDecoration(

          // النص الإرشادي داخل الحقل
          hintText: hint,

          // أيقونة تظهر ببداية الحقل
          prefixIcon: const Icon(

            // أيقونة القفل
            Icons.lock_outline,

            // لون الأيقونة
            color: AppColors.primaryGreen,
          ),

          // أيقونة تظهر بنهاية الحقل
          suffixIcon: IconButton(

            // شكل الأيقونة
            icon: Icon(

              // تحديد أيقونة العين المفتوحة أو المغلقة
              isVisible ? Icons.visibility : Icons.visibility_off,

              // لون الأيقونة
              color: AppColors.greyText,
            ),

            // تعطيل الزر أثناء التحديث أو تنفيذ الدالة المرسلة
            onPressed: _isUpdating ? null : onToggle,
          ),

          // إزالة الحدود الافتراضية للحقل
          border: InputBorder.none,

          // إضافة مسافات داخلية للحقل
          contentPadding: const EdgeInsets.symmetric(

            // مسافة أفقية
            horizontal: 15,

            // مسافة عمودية
            vertical: 18,
          ),
        ),
      ),
    );
  }
}