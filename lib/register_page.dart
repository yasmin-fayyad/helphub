// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import 'core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import 'core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import 'core/green_frame_page.dart';

// استيراد AuthService للتعامل مع عمليات Authentication
import 'services/auth_service.dart';

// إنشاء صفحة RegisterPage
class RegisterPage extends StatefulWidget {

  // Constructor للصفحة
  const RegisterPage({super.key});

  @override

  // ربط الصفحة بالـ State الخاص فيها
  State<RegisterPage> createState() => _RegisterPageState();
}

// إنشاء State الخاص بصفحة التسجيل
class _RegisterPageState extends State<RegisterPage> {

  // Controller لتخزين وإدارة قيمة الاسم الكامل
  final TextEditingController _nameController = TextEditingController();

  // Controller لتخزين وإدارة قيمة البريد الإلكتروني
  final TextEditingController _emailController = TextEditingController();

  // Controller لتخزين وإدارة قيمة كلمة المرور
  final TextEditingController _passwordController = TextEditingController();

  // Controller لتخزين وإدارة قيمة تأكيد كلمة المرور
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // إنشاء كائن من AuthService لاستخدام خدمات التسجيل
  final AuthService _authService = AuthService();

  // متغير لتتبع حالة التحميل أثناء تنفيذ التسجيل
  bool _isLoading = false;

  // دالة تنفيذ عملية إنشاء الحساب
  Future<void> _handleRegister() async {

    // جلب قيمة الاسم وإزالة الفراغات الزائدة
    final name = _nameController.text.trim();

    // جلب البريد الإلكتروني وتحويله لأحرف صغيرة وإزالة الفراغات
    final email = _emailController.text.trim().toLowerCase();

    // جلب كلمة المرور وإزالة الفراغات الزائدة
    final password = _passwordController.text.trim();


    // جلب تأكيد كلمة المرور وإزالة الفراغات الزائدة
    final confirmPassword = _confirmPasswordController.text.trim();

    // التحقق من أن الاسم فارغ
    if (name.isEmpty ||

        // التحقق من أن البريد الإلكتروني فارغ
        email.isEmpty ||

        // التحقق من أن كلمة المرور فارغة
        password.isEmpty ||

        // التحقق من أن تأكيد كلمة المرور فارغ
        confirmPassword.isEmpty) {

      // إظهار رسالة تطلب تعبئة جميع الحقول
      _showMessage('يرجى تعبئة جميع الحقول');

      // إيقاف تنفيذ الدالة
      return;
    }

    // التحقق من احتواء البريد الإلكتروني على رمز @
    if (!email.contains('@gmail.com')) {

      // إظهار رسالة خطأ بالبريد الإلكتروني
      _showMessage('يرجى إدخال بريد إلكتروني صحيح');

      // إيقاف تنفيذ الدالة
      return;
    }

    // التحقق من أن كلمة المرور 6 أحرف أو أكثر
    if (password.length < 6 ) {

      // إظهار رسالة توضح الحد الأدنى لطول كلمة المرور
      _showMessage('كلمة المرور يجب أن تكون 6 أحرف على الأقل');

      // إيقاف تنفيذ الدالة
      return;
    }

    // التحقق من تطابق كلمة المرور مع التأكيد
    if (password != confirmPassword) {

      // إظهار رسالة توضح عدم التطابق
      _showMessage('كلمتا المرور غير متطابقتين');

      // إيقاف تنفيذ الدالة
      return;
    }

    // تحديث الواجهة وإظهار حالة التحميل
    setState(() => _isLoading = true);

    try {

      // استدعاء دالة إنشاء حساب Resident جديد
      await _authService.registerResident(

        // إرسال الاسم الكامل
        fullName: name,

        // إرسال البريد الإلكتروني
        email: email,

        // إرسال كلمة المرور
        password: password,
      );

      // التحقق من أن الصفحة ما زالت موجودة بالشجرة
      if (!mounted) return;

      // إظهار رسالة نجاح إنشاء الحساب
      _showMessage('تم إنشاء الحساب بنجاح');

      // الرجوع للصفحة السابقة
      Navigator.pop(context);

    } catch (e) {

      // إظهار رسالة عند فشل إنشاء الحساب
      _showMessage('فشل إنشاء الحساب، يرجى التحقق من البيانات');

    } finally {

      // التحقق من أن الصفحة ما زالت موجودة
      if (mounted) {

        // إيقاف حالة التحميل
        setState(() => _isLoading = false);
      }
    }
  }

  // دالة لإظهار رسالة SnackBar
  void _showMessage(String message) {

    // عرض SnackBar داخل الصفحة الحالية
    ScaffoldMessenger.of(context).showSnackBar(

      // إنشاء SnackBar يحتوي على الرسالة المرسلة
      SnackBar(content: Text(message)),
    );
  }

  @override

  // تحرير الموارد عند إغلاق الصفحة
  void dispose() {

    // تحرير Controller الاسم
    _nameController.dispose();

    // تحرير Controller البريد الإلكتروني
    _emailController.dispose();

    // تحرير Controller كلمة المرور
    _passwordController.dispose();

    // تحرير Controller تأكيد كلمة المرور
    _confirmPasswordController.dispose();

    // استدعاء dispose الأساسي
    super.dispose();
  }

  @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // إنشاء Scaffold رئيسي للصفحة
    return Scaffold(

      // تحديد لون الخلفية
      backgroundColor: AppColors.white,

      // محتوى الصفحة
      body: GreenFramePage(

        // وضع المحتوى داخل Layout موحد
        child: LayoutConfig.centerLayout(

          // إضافة Scroll للمحتوى عند الحاجة
          child: SingleChildScrollView(

            // إضافة مسافة أفقية للمحتوى
            padding: const EdgeInsets.symmetric(horizontal: 22),

            // ترتيب العناصر بشكل عمودي
            child: Column(

              // توسيط العناصر عمودياً
              mainAxisAlignment: MainAxisAlignment.center,

              // عناصر الصفحة
              children: [

                // عرض أيقونة إنشاء حساب
                const Icon(

                  // نوع الأيقونة
                  Icons.person_add_alt_1_rounded,

                  // حجم الأيقونة
                  size: 78,

                  // لون الأيقونة
                  color: AppColors.primaryGreen,
                ),

                                // إضافة فراغ عمودي بين الأيقونة والعنوان
                const SizedBox(height: 18),

                // عرض عنوان الصفحة
                const Text(

                  // النص الظاهر كعنوان للصفحة
                  'إنشاء حساب',

                  // جعل النص بالمنتصف
                  textAlign: TextAlign.center,

                  // تنسيق شكل العنوان
                  style: TextStyle(

                    // حجم الخط
                    fontSize: 31,

                    // جعل الخط عريض
                    fontWeight: FontWeight.bold,

                    // لون الخط الأخضر الأساسي
                    color: AppColors.primaryGreen,
                  ),
                ),

                // إضافة فراغ عمودي بعد العنوان
                const SizedBox(height: 28),

                // استدعاء TextField خاص بالاسم الكامل
                _buildTextField('الاسم الكامل', _nameController),

                // إضافة فراغ عمودي بعد حقل الاسم
                const SizedBox(height: 14),

                // استدعاء TextField خاص بالبريد الإلكتروني
                _buildTextField(

                  // النص الإرشادي داخل الحقل
                  'البريد الإلكتروني',

                  // Controller المرتبط بالحقل
                  _emailController,
                ),
                
                // إضافة فراغ عمودي بعد حقل البريد الإلكتروني
                const SizedBox(height: 14),

                // استدعاء TextField خاص بكلمة المرور
                _buildTextField(

                  // النص الإرشادي داخل الحقل
                  'كلمة المرور',

                  // Controller المرتبط بالحقل
                  _passwordController,

                  // إخفاء النص أثناء الكتابة
                  isPass: true,
                ),
                // إضافة فراغ عمودي بعد حقل كلمة المرور
                const SizedBox(height: 14),

                // استدعاء TextField خاص بتأكيد كلمة المرور
                _buildTextField(

                  // النص الإرشادي داخل الحقل
                  'تأكيد كلمة المرور',

                  // Controller المرتبط بالحقل
                  _confirmPasswordController,

                  // إخفاء النص أثناء الكتابة
                  isPass: true,
                ),

                // إضافة فراغ عمودي قبل زر التسجيل
                const SizedBox(height: 28),

                // تحديد حجم الحاوية الخاصة بالزر
                SizedBox(

                  // جعل عرض الزر بعرض الشاشة المتاح
                  width: double.infinity,

                  // تحديد ارتفاع الزر
                  height: 58,

                  // إنشاء زر إنشاء الحساب
                  child: ElevatedButton(

                    // تخصيص تصميم الزر
                    style: ElevatedButton.styleFrom(

                      // تحديد لون خلفية الزر
                      backgroundColor: AppColors.primaryGreen,

                      // تحديد شكل حدود الزر
                      shape: RoundedRectangleBorder(

                        // جعل الزر بحواف دائرية
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),

                    // تعطيل الزر أثناء التحميل أو تنفيذ التسجيل عند الضغط
                    onPressed: _isLoading ? null : _handleRegister,

                    // تحديد محتوى الزر
                    child: _isLoading

                        // إظهار مؤشر تحميل أثناء تنفيذ التسجيل
                        ? const CircularProgressIndicator(

                            // تحديد لون مؤشر التحميل
                            color: Colors.white,
                          )

                        // إظهار نص الزر عند عدم وجود تحميل
                        : const Text(

                            // النص الظاهر داخل الزر
                            'إنشاء الحساب',

                            // تنسيق النص
                            style: TextStyle(

                              // حجم الخط
                              fontSize: 21,

                              // لون الخط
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
                const SizedBox(height: 18),

                // إنشاء صف يحتوي على رابط تسجيل الدخول
                Row(

                  // توسيط عناصر الصف
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [

                    // عرض نص توضيحي
                    const Text('لديك حساب بالفعل؟ '),

                    // جعل النص التالي قابل للنقر
                    GestureDetector(

                      // الرجوع للصفحة السابقة عند الضغط
                      onTap: () => Navigator.pop(context),

                      // نص رابط تسجيل الدخول
                      child: const Text(

                        // النص الظاهر للمستخدم
                        'تسجيل الدخول',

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
                  ],
                ),

                // إضافة فراغ سفلي بسيط
                const SizedBox(height: 8),

              ],

            ),

          ),

        ),

      ),

    );

  }

  // Widget مخصصة لإنشاء TextField بنفس التصميم بكل مرة
  Widget _buildTextField(

    // النص الإرشادي داخل الحقل
    String hint,

    // Controller المرتبط بالحقل
    TextEditingController controller, {

    // تحديد إذا كان الحقل كلمة مرور أم لا
    bool isPass = false,
  }) {
        // إرجاع Container يحتوي على حقل الإدخال مع التصميم المخصص
    return Container(

      // تنسيق شكل الحاوية الخارجية
      decoration: BoxDecoration(

        // تحديد لون خلفية الحاوية
        color: Colors.white,

        // جعل زوايا الحاوية دائرية
        borderRadius: BorderRadius.circular(30),

        // إضافة إطار حول الحاوية
        border: Border.all(

          // تحديد لون الإطار
          color: Colors.grey.shade300,

          // تحديد سماكة الإطار
          width: 2,
        ),
      ),

      // إضافة TextField داخل الحاوية
      child: TextField(

        // ربط الحقل بالـ Controller المرسل للدالة
        controller: controller,

        // إخفاء النص إذا كان الحقل كلمة مرور
        obscureText: isPass,

        // تنسيق شكل TextField الداخلي
        decoration: InputDecoration(

          // عرض النص الإرشادي داخل الحقل
          hintText: hint,

          // إضافة مسافات داخلية للنص
          contentPadding: const EdgeInsets.symmetric(

            // مسافة أفقية من اليمين واليسار
            horizontal: 25,

            // مسافة عمودية من الأعلى والأسفل
            vertical: 18,
          ),

          // إزالة الحدود الافتراضية الخاصة بـ TextField
          border: InputBorder.none,
        ),
      ),
    );
  }
}