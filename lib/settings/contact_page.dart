// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد مكتبة url_launcher لفتح الروابط الخارجية
import 'package:url_launcher/url_launcher.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import '../core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import '../core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد SupportService للتعامل مع رسائل الدعم
import '../services/support_service.dart';

// واجهة التواصل معنا
class ContactUsPage extends StatefulWidget {

  // Role المستخدم الحالي
  final String role;

  // Constructor للصفحة
  const ContactUsPage({
    super.key,

    // تمرير Role المستخدم بشكل إجباري
    required this.role,
  });

  @override

  // ربط الصفحة بالـ State الخاص فيها
  State<ContactUsPage> createState() =>
      _ContactUsPageState();
}

// إنشاء State الخاص بصفحة التواصل معنا
class _ContactUsPageState
    extends State<ContactUsPage> {

  // Controller لحقل عنوان الرسالة
  final TextEditingController _subjectController =
      TextEditingController();

  // Controller لحقل محتوى الرسالة
  final TextEditingController _messageController =
      TextEditingController();

  // إنشاء كائن من SupportService
  final SupportService _supportService =
      SupportService();

  // متغير لتتبع حالة إرسال الرسالة
  bool _isSubmitting = false;

  // دالة إرسال رسالة التواصل
  Future<void> _sendMessage() async {

    // جلب عنوان الرسالة مع إزالة الفراغات الزائدة
    final subject =
        _subjectController.text.trim();

    // جلب محتوى الرسالة مع إزالة الفراغات الزائدة
    final message =
        _messageController.text.trim();

    // التحقق من أن العنوان أو الرسالة فارغان
    if (subject.isEmpty ||
        message.isEmpty) {

      // عرض رسالة تنبيه للمستخدم
      ScaffoldMessenger.of(context)
          .showSnackBar(

        // إنشاء SnackBar
        const SnackBar(

          // نص الرسالة
          content: Text(
            'يرجى إدخال عنوان الرسالة ومحتواها',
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

      // إنشاء تذكرة دعم جديدة
      await _supportService.createSupportTicket(

        // إرسال Role المستخدم الحالي
        role: widget.role,

        // تحديد نوع التذكرة
        category: 'contact',

        // إرسال عنوان الرسالة
        subject: subject,

        // إرسال محتوى الرسالة
        message: message,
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
            'تم إرسال الرسالة بنجاح',
          ),
        ),
      );

      // تفريغ حقل العنوان
      _subjectController.clear();

      // تفريغ حقل الرسالة
      _messageController.clear();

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
            'فشل إرسال الرسالة: $e',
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
   // دالة لفتح رابط خارجي
  Future<void> _openUrl(

    // الرابط المراد فتحه
    String url,
  ) async {

    // تحويل النص إلى Uri
    final uri = Uri.parse(url);

    // التحقق إذا كان الجهاز قادراً على فتح الرابط
    final canOpen =
        await canLaunchUrl(uri);

    // التحقق إذا كان الرابط غير قابل للفتح
    if (!canOpen) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة خطأ للمستخدم
      ScaffoldMessenger.of(context)
          .showSnackBar(

        // إنشاء SnackBar
        const SnackBar(

          // نص الرسالة
          content: Text(
            'لا يمكن فتح الرابط على هذا الجهاز',
          ),
        ),
      );

      // إيقاف تنفيذ الدالة
      return;
    }

    // فتح الرابط باستخدام تطبيق خارجي
    await launchUrl(

      // الرابط المطلوب فتحه
      uri,

      // إجبار فتح الرابط خارج التطبيق
      mode:
          LaunchMode.externalApplication,
    );
  }

  @override

  // تحرير الموارد المستخدمة عند إغلاق الصفحة
  void dispose() {

    // تحرير Controller عنوان الرسالة
    _subjectController.dispose();

    // تحرير Controller محتوى الرسالة
    _messageController.dispose();

    // استدعاء dispose الأساسي
    super.dispose();
  }

  @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // النص الافتراضي الظاهر للمستخدم
    String description =
        'يمكنك التواصل مع فريق الدعم للمساعدة والاستفسارات.';

    // التحقق إذا كان المستخدم Admin
    if (widget.role == 'admin') {

      // تخصيص الوصف الخاص بالأدمن
      description =
          'تواصل مع فريق الدعم الخاص بإدارة النظام.';

    // التحقق إذا كان المستخدم Employee
    } else if (widget.role ==
        'employee') {

      // تخصيص الوصف الخاص بالموظفين
      description =
          'تواصل مع الدعم بخصوص إدارة البلاغات والمهام.';

    // التحقق إذا كان المستخدم Maintenance
    } else if (widget.role ==
        'maintenance') {

      // تخصيص الوصف الخاص بفريق الصيانة
      description =
          'تواصل مع الدعم الفني الخاص بفريق الصيانة.';
    }

    // إنشاء Scaffold رئيسي للصفحة
    return Scaffold(

      // تحديد لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // إنشاء AppBar أعلى الصفحة
      appBar: AppBar(

        // تحديد لون خلفية AppBar
        backgroundColor:
            AppColors.white,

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

          // تعطيل الزر أثناء الإرسال أو الرجوع للصفحة السابقة
          onPressed: _isSubmitting
              ? null
              : () =>
                  Navigator.pop(
                    context,
                  ),
        ),

        // عنوان الصفحة
        title: const Text(

          // النص الظاهر داخل AppBar
          'تواصل معنا',

          // تنسيق النص
          style: TextStyle(

            // لون النص
            color:
                AppColors.primaryGreen,

            // جعل الخط عريض
            fontWeight:
                FontWeight.bold,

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
            padding:
                const EdgeInsets.all(25),

            // ترتيب العناصر بشكل عمودي
            child: Column(

              // عناصر الصفحة
              children: [

                // عرض أيقونة البريد الإلكتروني
                const Icon(

                  // نوع الأيقونة
                  Icons.email_outlined,

                  // حجم الأيقونة
                  size: 90,

                  // لون الأيقونة
                  color: AppColors
                      .primaryGreen,
                ),
                                // إضافة فراغ عمودي بعد الأيقونة
                const SizedBox(
                    height: 25),

                // عرض عنوان الصفحة
                const Text(

                  // النص الظاهر للمستخدم
                  'ابقَ على تواصل معنا',

                  // تنسيق النص
                  style: TextStyle(

                    // حجم الخط
                    fontSize: 24,

                    // جعل الخط عريض
                    fontWeight:
                        FontWeight.bold,

                    // لون النص
                    color: AppColors
                        .darkGreyText,

                    // استخدام خط Cairo
                    fontFamily:
                        'Cairo',
                  ),
                ),

                // إضافة فراغ عمودي بعد العنوان
                const SizedBox(
                    height: 10),

                // عرض الوصف المناسب حسب Role المستخدم
                Text(

                  // النص المحدد مسبقاً
                  description,

                  // توسيط النص
                  textAlign:
                      TextAlign.center,

                  // تنسيق النص
                  style:
                      const TextStyle(

                    // حجم الخط
                    fontSize: 16,

                    // لون النص
                    color: AppColors
                        .greyText,

                    // استخدام خط Cairo
                    fontFamily:
                        'Cairo',
                  ),
                ),

                // إضافة فراغ عمودي قبل معلومات التواصل
                const SizedBox(
                    height: 35),

                // إنشاء بطاقة البريد الإلكتروني
                _buildInfoCard(

                  // أيقونة البطاقة
                  Icons.email,

                  // عنوان البطاقة
                  'البريد الإلكتروني',

                  // قيمة البريد الإلكتروني
                  'support@helphub.com',

                  // تنفيذ فتح تطبيق البريد الإلكتروني عند الضغط
                  onTap: () => _openUrl(
                    'mailto:support@helphub.com',
                  ),
                ),

                // إضافة فراغ عمودي
                const SizedBox(
                    height: 15),

                // إنشاء بطاقة رقم الهاتف
                _buildInfoCard(

                  // أيقونة البطاقة
                  Icons.phone,

                  // عنوان البطاقة
                  'رقم الهاتف',

                  // رقم الهاتف الظاهر
                  '+970 599 123 456',

                  // تنفيذ فتح تطبيق الاتصال عند الضغط
                  onTap: () => _openUrl(
                    'tel:+970599123456',
                  ),
                ),

                // إضافة فراغ عمودي
                const SizedBox(
                    height: 15),

                // إنشاء بطاقة العنوان
                _buildInfoCard(

                  // أيقونة البطاقة
                  Icons.location_on,

                  // عنوان البطاقة
                  'العنوان',

                  // النص الظاهر للموقع
                  'مبنى البلدية',

                  // فتح الموقع على الخرائط عند الضغط
                  onTap: () => _openUrl(
                    'https://maps.google.com/?q=Nablus%20Palestine',
                  ),
                ),

                // إضافة فراغ عمودي قبل نموذج الرسالة
                const SizedBox(
                    height: 30),

                // إنشاء حقل عنوان الرسالة
                _buildTextField(

                  // النص الإرشادي للحقل
                  hint:
                      'عنوان الرسالة',

                  // Controller المرتبط بالحقل
                  controller:
                      _subjectController,
                ),

                // إضافة فراغ عمودي
                const SizedBox(
                    height: 15),

                // إنشاء حقل محتوى الرسالة
                _buildLargeTextField(

                  // النص الإرشادي للحقل
                  hint:
                      'اكتب رسالتك هنا',

                  // Controller المرتبط بالحقل
                  controller:
                      _messageController,
                ),

                // إضافة فراغ عمودي قبل زر الإرسال
                const SizedBox(
                    height: 25),

                // تحديد حجم الزر
                SizedBox(

                  // جعل عرض الزر بعرض المساحة المتاحة
                  width:
                      double.infinity,

                  // تحديد ارتفاع الزر
                  height: 55,

                  // إنشاء زر إرسال الرسالة
                  child:
                      ElevatedButton(

                    // تخصيص تصميم الزر
                    style:
                        ElevatedButton.styleFrom(

                      // لون خلفية الزر
                      backgroundColor:
                          AppColors
                              .primaryGreen,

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

                    // تعطيل الزر أثناء الإرسال أو تنفيذ الإرسال عند الضغط
                    onPressed:
                        _isSubmitting
                            ? null
                            : _sendMessage,

                    // تحديد محتوى الزر
                    child:
                        _isSubmitting

                            // عرض مؤشر تحميل أثناء الإرسال
                            ? const CircularProgressIndicator(

                                // لون المؤشر
                                color:
                                    Colors.white,
                              )

                            // عرض النص الطبيعي للزر
                            : const Text(

                                // النص الظاهر داخل الزر
                                'إرسال الرسالة',

                                // تنسيق النص
                                style:
                                    TextStyle(

                                  // حجم الخط
                                  fontSize:
                                      18,

                                  // لون النص
                                  color:
                                      Colors.white,

                                  // جعل الخط عريض
                                  fontWeight:
                                      FontWeight.bold,

                                  // استخدام خط Cairo
                                  fontFamily:
                                      'Cairo',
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
    // Widget مخصصة لإنشاء بطاقة معلومات قابلة للضغط
  Widget _buildInfoCard(

    // الأيقونة التي ستظهر داخل البطاقة
    IconData icon,

    // عنوان البطاقة
    String title,

    // النص الفرعي داخل البطاقة
    String subtitle, {

    // الدالة التي ستُنفذ عند الضغط على البطاقة
    VoidCallback? onTap,
  }) {

    // جعل البطاقة قابلة للضغط
    return InkWell(

      // تنفيذ الدالة المرسلة عند الضغط
      onTap: onTap,

      // تحديد شكل تأثير الضغط
      borderRadius:
          BorderRadius.circular(18),

      // محتوى البطاقة
      child: Container(

        // جعل البطاقة تأخذ كامل العرض المتاح
        width: double.infinity,

        // إضافة Padding داخلي
        padding:
            const EdgeInsets.all(18),

        // تنسيق شكل البطاقة
        decoration: BoxDecoration(

          // لون خلفية البطاقة
          color:
              AppColors.lightCardGreen,

          // جعل الحواف دائرية
          borderRadius:
              BorderRadius.circular(
            18,
          ),
        ),

        // ترتيب العناصر أفقياً
        child: Row(

          children: [

            // عرض الأيقونة
            Icon(

              // الأيقونة المرسلة للدالة
              icon,

              // لون الأيقونة
              color: AppColors
                  .primaryGreen,

              // حجم الأيقونة
              size: 28,
            ),

            // إضافة فراغ أفقي
            const SizedBox(
                width: 15),

            // جعل المحتوى النصي يأخذ المساحة المتبقية
            Expanded(

              // ترتيب النصوص بشكل عمودي
              child: Column(

                // محاذاة العناصر لبداية السطر
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  // عرض عنوان البطاقة
                  Text(

                    // النص المرسل للدالة
                    title,

                    // تنسيق النص
                    style:
                        const TextStyle(

                      // حجم الخط
                      fontSize: 17,

                      // جعل الخط عريض
                      fontWeight:
                          FontWeight.bold,

                      // لون النص
                      color: AppColors
                          .darkGreyText,

                      // استخدام خط Cairo
                      fontFamily:
                          'Cairo',
                    ),
                  ),

                  // إضافة فراغ عمودي
                  const SizedBox(
                      height: 5),

                  // عرض النص الفرعي
                  Text(

                    // النص المرسل للدالة
                    subtitle,

                    // تنسيق النص
                    style:
                        const TextStyle(

                      // حجم الخط
                      fontSize: 14,

                      // لون النص
                      color: AppColors
                          .greyText,

                      // استخدام خط Cairo
                      fontFamily:
                          'Cairo',
                    ),
                  ),
                ],
              ),
            ),

            // التحقق إذا كانت البطاقة تحتوي على حدث ضغط
            if (onTap != null)

              // عرض أيقونة تدل على فتح رابط أو إجراء خارجي
              const Icon(

                // شكل الأيقونة
                Icons.open_in_new,

                // حجم الأيقونة
                size: 18,

                // لون الأيقونة
                color: Colors.grey,
              ),
          ],
        ),
      ),
    );
  }

  // Widget مخصصة لإنشاء TextField عادي
  Widget _buildTextField({

    // النص الإرشادي داخل الحقل
    required String hint,

    // Controller المرتبط بالحقل
    required TextEditingController
        controller,
  }) {

    // إنشاء Container يحتوي على الحقل
    return Container(

      // تنسيق شكل الحاوية
      decoration: BoxDecoration(

        // لون الخلفية
        color:
            AppColors.lightCardGreen,

        // جعل الحواف دائرية
        borderRadius:
            BorderRadius.circular(18),
      ),

      // إنشاء TextField
      child: TextField(

        // ربط الحقل بالـ Controller
        controller: controller,

        // تعطيل الحقل أثناء إرسال الرسالة
        enabled: !_isSubmitting,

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

  // Widget مخصصة لإنشاء TextField كبير متعدد الأسطر
  Widget _buildLargeTextField({

    // النص الإرشادي داخل الحقل
    required String hint,

    // Controller المرتبط بالحقل
    required TextEditingController
        controller,
  }) {

    // إنشاء Container يحتوي على الحقل
    return Container(

      // تنسيق شكل الحاوية
      decoration: BoxDecoration(

        // لون الخلفية
        color:
            AppColors.lightCardGreen,

        // جعل الحواف دائرية
        borderRadius:
            BorderRadius.circular(18),
      ),

      // إنشاء TextField
      child: TextField(

        // ربط الحقل بالـ Controller
        controller: controller,

        // تعطيل الحقل أثناء إرسال الرسالة
        enabled: !_isSubmitting,

        // السماح بخمس أسطر للنص
        maxLines: 5,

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