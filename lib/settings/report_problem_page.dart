// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import '../core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import '../core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد Service المسؤول عن إنشاء تذاكر الدعم
import '../services/support_service.dart';

// واجهة الإبلاغ عن مشكلة تقنية
class ReportProblemPage extends StatefulWidget {

  // Role المستخدم الحالي
  final String role;

  // Constructor للصفحة
  const ReportProblemPage({
    super.key,

    // قيمة افتراضية للـ Role إذا لم يتم تمريره
    this.role = 'resident',
  });

  @override

  // ربط الصفحة بالـ State الخاص فيها
  State<ReportProblemPage> createState() => _ReportProblemPageState();
}

// إنشاء State الخاص بواجهة الإبلاغ عن مشكلة
class _ReportProblemPageState extends State<ReportProblemPage> {

  // Controller لحقل عنوان المشكلة
  final TextEditingController _subjectController =
      TextEditingController();

  // Controller لحقل وصف المشكلة
  final TextEditingController _descriptionController =
      TextEditingController();

  // إنشاء كائن من SupportService
  final SupportService _supportService =
      SupportService();

  // متغير لتتبع حالة إرسال المشكلة
  bool _isSubmitting = false;

  // دالة إرسال المشكلة
  Future<void> _submitProblem() async {

    // جلب عنوان المشكلة مع إزالة الفراغات الزائدة
    final subject =
        _subjectController.text.trim();

    // جلب وصف المشكلة مع إزالة الفراغات الزائدة
    final description =
        _descriptionController.text.trim();

    // التحقق من أن الحقول ليست فارغة
    if (subject.isEmpty ||
        description.isEmpty) {

      // عرض رسالة تنبيه للمستخدم
      ScaffoldMessenger.of(context)
          .showSnackBar(

        // إنشاء SnackBar
        const SnackBar(

          // نص الرسالة
          content: Text(
            'يرجى إدخال عنوان المشكلة ووصفها',
          ),
        ),
      );

      // إيقاف تنفيذ الدالة
      return;
    }

    // تحديث الواجهة
    setState(() {

      // تشغيل حالة الإرسال
      _isSubmitting = true;
    });

    try {

      // إنشاء تذكرة دعم جديدة للمشكلة
      await _supportService.createSupportTicket(

        // إرسال Role المستخدم الحالي
        role: widget.role,

        // تحديد نوع التذكرة
        category: 'report_problem',

        // إرسال عنوان المشكلة
        subject: subject,

        // إرسال وصف المشكلة
        message: description,
      );

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة نجاح
      ScaffoldMessenger.of(context)
          .showSnackBar(

        // إنشاء SnackBar
        const SnackBar(

          // نص الرسالة
          content: Text(
            'تم إرسال المشكلة بنجاح',
          ),
        ),
      );

      // تفريغ حقل عنوان المشكلة
      _subjectController.clear();

      // تفريغ حقل وصف المشكلة
      _descriptionController.clear();

      // الرجوع للصفحة السابقة
      Navigator.pop(context);

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة خطأ
      ScaffoldMessenger.of(context)
          .showSnackBar(

        // إنشاء SnackBar
        SnackBar(

          // عرض تفاصيل الخطأ
          content: Text(
            'فشل إرسال المشكلة: $e',
          ),
        ),
      );

    } finally {

      // التأكد أن الصفحة ما زالت موجودة
      if (mounted) {

        // تحديث الواجهة
        setState(() {

          // إيقاف حالة الإرسال
          _isSubmitting = false;
        });
      }
    }
  }
    @override

  // تحرير الموارد المستخدمة عند إغلاق الصفحة
  void dispose() {

    // تحرير Controller عنوان المشكلة
    _subjectController.dispose();

    // تحرير Controller وصف المشكلة
    _descriptionController.dispose();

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
          'الإبلاغ عن مشكلة',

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

          // تعطيل الرجوع أثناء الإرسال أو الرجوع للصفحة السابقة
          onPressed: _isSubmitting
              ? null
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

                // عرض أيقونة الإبلاغ عن مشكلة
                const Icon(

                  // نوع الأيقونة
                  Icons.report_problem_outlined,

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
                  'الإبلاغ عن مشكلة تقنية',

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

                // عرض وصف الصفحة
                const Text(

                  // النص الظاهر للمستخدم
                  'صف المشكلة التقنية التي تواجهها وسيتم إرسالها لفريق الدعم.',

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

                // إنشاء حقل عنوان المشكلة
                _buildTextField(

                  // النص الإرشادي للحقل
                  'عنوان المشكلة',

                  // Controller المرتبط بالحقل
                  _subjectController,
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 20),

                // إنشاء حقل وصف المشكلة
                _buildLargeTextField(

                  // النص الإرشادي للحقل
                  'اكتب تفاصيل المشكلة',

                  // Controller المرتبط بالحقل
                  _descriptionController,
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 35),

                // تحديد أبعاد زر الإرسال
                SizedBox(

                  // جعل عرض الزر يأخذ كامل المساحة
                  width: double.infinity,

                  // تحديد ارتفاع الزر
                  height: 55,

                  // إنشاء زر إرسال المشكلة
                  child: ElevatedButton(

                    // تخصيص تصميم الزر
                    style:
                        ElevatedButton.styleFrom(

                      // لون خلفية الزر
                      backgroundColor:
                          AppColors.primaryGreen,

                      // تحديد شكل الزر
                      shape:
                          RoundedRectangleBorder(

                        // جعل الحواف دائرية
                        borderRadius:
                            BorderRadius.circular(
                          18,
                        ),
                      ),
                                            ),

                    // تعطيل الزر أثناء الإرسال أو تنفيذ دالة إرسال المشكلة عند الضغط
                    onPressed: _isSubmitting
                        ? null
                        : _submitProblem,

                    // تحديد محتوى الزر
                    child: _isSubmitting

                        // عرض مؤشر تحميل أثناء إرسال المشكلة
                        ? const CircularProgressIndicator(

                            // لون المؤشر
                            color: Colors.white,
                          )

                        // عرض النص الطبيعي للزر
                        : const Text(

                            // النص الظاهر داخل الزر
                            'إرسال المشكلة',

                            // تنسيق النص
                            style: TextStyle(

                              // حجم الخط
                              fontSize: 18,

                              // لون النص
                              color: Colors.white,

                              // جعل الخط عريض
                              fontWeight:
                                  FontWeight.bold,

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

  // Widget مخصصة لإنشاء حقل نص عادي
  Widget _buildTextField(

    // النص الإرشادي للحقل
    String hint,

    // Controller المرتبط بالحقل
    TextEditingController controller,
  ) {

    // إنشاء Container يحتوي الحقل
    return Container(

      // تنسيق شكل الحاوية
      decoration: BoxDecoration(

        // لون الخلفية
        color: AppColors.lightCardGreen,

        // جعل الحواف دائرية
        borderRadius:
            BorderRadius.circular(18),
      ),

      // إنشاء TextField
      child: TextField(

        // ربط الحقل بالـ Controller
        controller: controller,

        // تعطيل الحقل أثناء إرسال المشكلة
        enabled: !_isSubmitting,

        // تنسيق النص المُدخل
        style: const TextStyle(

          // استخدام خط Cairo
          fontFamily: 'Cairo',
        ),

        // تنسيق شكل الحقل
        decoration: InputDecoration(

          // النص الإرشادي
          hintText: hint,

          // إزالة الحدود الافتراضية
          border: InputBorder.none,

          // إضافة مسافات داخلية
          contentPadding:
              const EdgeInsets.symmetric(

            // مسافة أفقية
            horizontal: 15,

            // مسافة عمودية
            vertical: 18,
          ),
        ),
      ),
    );
  }

  // Widget مخصصة لإنشاء حقل نص كبير متعدد الأسطر
  Widget _buildLargeTextField(

    // النص الإرشادي للحقل
    String hint,

    // Controller المرتبط بالحقل
    TextEditingController controller,
  ) {

    // إنشاء Container يحتوي الحقل
    return Container(

      // تنسيق شكل الحاوية
      decoration: BoxDecoration(

        // لون الخلفية
        color: AppColors.lightCardGreen,

        // جعل الحواف دائرية
        borderRadius:
            BorderRadius.circular(18),
      ),

      // إنشاء TextField
      child: TextField(

        // ربط الحقل بالـ Controller
        controller: controller,

        // تعطيل الحقل أثناء إرسال المشكلة
        enabled: !_isSubmitting,

        // السماح بكتابة عدة أسطر
        maxLines: 5,

        // تنسيق النص المُدخل
        style: const TextStyle(

          // استخدام خط Cairo
          fontFamily: 'Cairo',
        ),

        // تنسيق شكل الحقل
        decoration: InputDecoration(

          // النص الإرشادي
          hintText: hint,

          // إزالة الحدود الافتراضية
          border: InputBorder.none,

          // إضافة مسافات داخلية
          contentPadding:
              const EdgeInsets.symmetric(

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