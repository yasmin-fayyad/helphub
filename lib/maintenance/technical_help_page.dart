// استيراد مكتبة Flutter لبناء واجهات المستخدم
import 'package:flutter/material.dart';

// استيراد ألوان المشروع
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط الموحدة
import '../core/layout_config.dart';

// استيراد الإطار الأخضر المستخدم في الصفحات
import '../core/green_frame_page.dart';

// استيراد خدمة الدعم الفني
import '../services/support_service.dart';

// صفحة المساعدة الفنية
class TechnicalHelpPage extends StatefulWidget {

  // Constructor للصفحة
  const TechnicalHelpPage({super.key});

  @override
  State<TechnicalHelpPage> createState() =>
      _TechnicalHelpPageState();
}

// State الخاص بصفحة المساعدة الفنية
class _TechnicalHelpPageState
    extends State<TechnicalHelpPage> {

  // كائن خدمة الدعم الفني
  final SupportService _supportService =
      SupportService();

  // متغير يخزن المشكلة التي يتم إرسالها حالياً
  String? _submittingIssue;

  // دالة إرسال طلب المساعدة الفنية
  Future<void> _submitTechnicalIssue(
      String issue) async {

    // بدء حالة الإرسال
    setState(() {
      _submittingIssue = issue;
    });

    try {

      // إنشاء تذكرة دعم فني جديدة
      await _supportService.createSupportTicket(

        // نوع المستخدم
        role: 'maintenance',

        // تصنيف التذكرة
        category: 'technical_help',

        // عنوان المشكلة
        subject: issue,

        // وصف المشكلة
        message:
            'Maintenance member requested help for: $issue',
      );

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة نجاح
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('تم إرسال طلب المساعدة الفنية'),
        ),
      );

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة الخطأ
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'فشل إرسال الطلب: $e',
          ),
        ),
      );

    } finally {

      // إنهاء حالة الإرسال
      if (mounted) {
        setState(() {
          _submittingIssue = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    // بناء واجهة الصفحة
    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // شريط التطبيق العلوي
      appBar: AppBar(

        // لون الخلفية
        backgroundColor: AppColors.white,

        // إزالة الظل
        elevation: 0,

        // توسيط العنوان
        centerTitle: true,

        // عنوان الصفحة
        title: const Text(
          'المساعدة الفنية',

          // تنسيق العنوان
          style: TextStyle(
            color: AppColors.primaryGreen,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        child: LayoutConfig.centerLayout(

          child: Padding(

            // المسافات الداخلية
            padding: const EdgeInsets.all(25),

            child: Column(
              children: [

                // أيقونة الصيانة والدعم الفني
                const Icon(
                  Icons.build,
                  size: 90,
                  color: AppColors.primaryGreen,
                ),

                // فراغ
                const SizedBox(height: 25),

                // عنوان القسم
                const Text(
                  'دعم فريق الصيانة',

                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),

                // فراغ
                const SizedBox(height: 10),

                // نص توضيحي للمستخدم
                const Text(
                  'اختر المشكلة التي تواجهك لإرسال طلب مساعدة فنية',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontFamily: 'Cairo',
                  ),
                ),

                // فراغ
                const SizedBox(height: 30),

                // خيار مشكلة استلام المهام
                _buildItem(
                  'مشكلة في استلام المهام',
                ),

                // خيار مشكلة تحديث حالة البلاغ
                _buildItem(
                  'مشكلة في تحديث حالة البلاغ',
                ),

                // خيار مشكلة تقنية أخرى
                _buildItem(
                  'مشكلة تقنية أخرى',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

    // دالة إنشاء عنصر من عناصر المساعدة الفنية
  Widget _buildItem(String text) {

    // التحقق إذا كان هذا العنصر قيد الإرسال حالياً
    final isSubmitting =
        _submittingIssue == text;

    // عنصر قابل للضغط
    return InkWell(

      // عند الضغط يتم إرسال طلب الدعم
      onTap: _submittingIssue == null

          // إذا لم يكن هناك طلب قيد الإرسال
          ? () => _submitTechnicalIssue(text)

          // تعطيل الضغط أثناء الإرسال
          : null,

      // تدوير حواف تأثير الضغط
      borderRadius:
          BorderRadius.circular(15),

      child: Container(

        // عرض العنصر كامل
        width: double.infinity,

        // هامش خارجي سفلي
        margin: const EdgeInsets.only(
          bottom: 12,
        ),

        // مسافات داخلية
        padding: const EdgeInsets.all(15),

        // تنسيق العنصر
        decoration: BoxDecoration(

          // لون الخلفية
          color: AppColors.lightCardGreen,

          // تدوير الحواف
          borderRadius:
              BorderRadius.circular(15),
        ),

        child: Row(
          children: [

            // يجعل النص يأخذ المساحة المتبقية
            Expanded(

              // نص المشكلة
              child: Text(
                text,

                // تنسيق النص
                style: const TextStyle(
                  fontWeight:
                      FontWeight.w600,
                  fontFamily: 'Cairo',
                ),
              ),
            ),

            // إذا كانت هذه المشكلة يتم إرسالها الآن
            if (isSubmitting)

              // عرض مؤشر تحميل
              const SizedBox(
                width: 22,
                height: 22,

                child:
                    CircularProgressIndicator(

                  // سماكة المؤشر
                  strokeWidth: 2,

                  // لون المؤشر
                  color:
                      AppColors.primaryGreen,
                ),
              )

            // إذا لم تكن قيد الإرسال
            else

              // عرض سهم الانتقال
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey,
              ),
          ],
        ),
      ),
    );
  }
}

// نهاية صفحة المساعدة الفنية