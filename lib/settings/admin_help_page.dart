// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import '../core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import '../core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد SupportService للتعامل مع تذاكر الدعم والمساعدة
import '../services/support_service.dart';

// إنشاء صفحة AdminHelpPage
class AdminHelpPage extends StatefulWidget {

  // Constructor للصفحة
  const AdminHelpPage({super.key});

  @override

  // ربط الصفحة بالـ State الخاص فيها
  State<AdminHelpPage> createState() => _AdminHelpPageState();
}

// إنشاء State الخاص بصفحة المساعدة
class _AdminHelpPageState extends State<AdminHelpPage> {

  // إنشاء كائن من SupportService للتعامل مع طلبات الدعم
  final SupportService _supportService = SupportService();

  // متغير لتخزين عنوان الطلب الجاري إرساله حالياً
  String? _submittingTitle;

  // دالة لإرسال طلب مساعدة جديد
  Future<void> _submitAdminHelp({

    // عنوان الطلب
    required String title,

    // وصف أو تفاصيل الطلب
    required String subtitle,
  }) async {

    // تحديث الواجهة
    setState(() {

      // تخزين عنوان الطلب الجاري إرساله
      _submittingTitle = title;
    });

    try {

      // إنشاء تذكرة دعم جديدة داخل النظام
      await _supportService.createSupportTicket(

        // تحديد أن الطلب صادر من Admin
        role: 'admin',

        // تحديد تصنيف الطلب
        category: 'admin_help',

        // إرسال عنوان الطلب
        subject: title,

        // إرسال وصف الطلب
        message: subtitle,
      );

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض نافذة نجاح بعد إرسال الطلب
      await showDialog(

        // استخدام الـ context الحالي
        context: context,

        // إنشاء محتوى النافذة
        builder: (context) => AlertDialog(

          // عنوان النافذة
          title: const Text('تم الإرسال'),

          // محتوى النافذة
          content: const Text(

            // رسالة النجاح
            'تم إرسال طلب المساعدة بنجاح',
          ),

          // الأزرار الموجودة داخل النافذة
          actions: [

            // زر الإغلاق
            TextButton(

              // إغلاق النافذة عند الضغط
              onPressed: () => Navigator.pop(context),

              // نص الزر
              child: const Text('موافق'),
            ),
          ],
        ),
      );

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة خطأ أسفل الشاشة
      ScaffoldMessenger.of(context).showSnackBar(

        // إنشاء SnackBar
        SnackBar(

          // عرض نص الخطأ
          content: Text(

            // إظهار سبب الفشل
            'فشل إرسال الطلب: $e',
          ),
        ),
      );

    } finally {

      // التأكد أن الصفحة ما زالت موجودة
      if (mounted) {

        // تحديث الواجهة
        setState(() {

          // تفريغ عنوان الطلب الجاري إرساله
          _submittingTitle = null;
        });
      }
    }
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

        // إزالة الظل من AppBar
        elevation: 0,

        // جعل العنوان بالمنتصف
        centerTitle: true,

        // زر الرجوع للخلف
        leading: IconButton(

          // أيقونة الرجوع
          icon: const Icon(

            // شكل الأيقونة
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
          'مساعدة المدير',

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

          // إضافة Padding حول المحتوى
          child: Padding(

            // إضافة مسافات من جميع الجهات
            padding: const EdgeInsets.all(25),

            // ترتيب العناصر بشكل عمودي
            child: Column(

              // عناصر الصفحة
              children: [

                // عرض أيقونة خاصة بالمدير
                const Icon(

                  // نوع الأيقونة
                  Icons.admin_panel_settings,

                  // حجم الأيقونة
                  size: 80,

                  // لون الأيقونة
                  color: AppColors.primaryGreen,
                ),
                                // إضافة فراغ عمودي بعد الأيقونة
                const SizedBox(height: 25),

                // عرض عنوان الصفحة
                const Text(

                  // النص الظاهر للمستخدم
                  'مركز دعم المدير',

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

                // إضافة فراغ عمودي بعد العنوان
                const SizedBox(height: 10),

                // عرض وصف الصفحة
                const Text(

                  // النص التوضيحي للمستخدم
                  'اختر نوع المساعدة التي تحتاجها وسيتم إرسال طلب لفريق الدعم.',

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

                // إضافة فراغ عمودي قبل البطاقات
                const SizedBox(height: 30),

                // إنشاء بطاقة خاصة بمشاكل النظام
                _buildCard(

                  // أيقونة البطاقة
                  icon: Icons.bug_report,

                  // عنوان البطاقة
                  title: 'مشاكل النظام',

                  // وصف البطاقة
                  subtitle: 'الإبلاغ عن الأخطاء والمشكلات التقنية',
                ),

                // إنشاء بطاقة خاصة بالتقارير والإحصائيات
                _buildCard(

                  // أيقونة البطاقة
                  icon: Icons.analytics,

                  // عنوان البطاقة
                  title: 'التقارير والإحصائيات',

                  // وصف البطاقة
                  subtitle: 'المساعدة في إدارة التقارير والتحليلات',
                ),

                // إنشاء بطاقة خاصة بإعدادات النظام
                _buildCard(

                  // أيقونة البطاقة
                  icon: Icons.settings,

                  // عنوان البطاقة
                  title: 'إعدادات النظام',

                  // وصف البطاقة
                  subtitle: 'المساعدة في إعدادات وتكوين النظام',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget مخصصة لإنشاء بطاقة مساعدة
  Widget _buildCard({

    // الأيقونة الخاصة بالبطاقة
    required IconData icon,

    // عنوان البطاقة
    required String title,

    // وصف البطاقة
    required String subtitle,
  }) {

    // التحقق إذا كانت هذه البطاقة هي التي يتم إرسالها حالياً
    final isSubmitting =
        _submittingTitle == title;

    // إنشاء بطاقة قابلة للضغط
    return InkWell(

      // تنفيذ حدث الضغط إذا لم يكن هناك طلب قيد الإرسال
      onTap: _submittingTitle == null

          // تنفيذ إرسال طلب المساعدة
          ? () {

              // استدعاء دالة إرسال طلب المساعدة
              _submitAdminHelp(

                // إرسال عنوان الطلب
                title: title,

                // إرسال وصف الطلب
                subtitle: subtitle,
              );
            }

          // تعطيل الضغط أثناء وجود طلب قيد الإرسال
          : null,

      // تحديد شكل منطقة الضغط
      borderRadius: BorderRadius.circular(15),

      // محتوى البطاقة
      child: Container(

        // إضافة هامش سفلي بين البطاقات
        margin: const EdgeInsets.only(

          // مقدار الهامش السفلي
          bottom: 15,
        ),

        // إضافة Padding داخلي للبطاقة
        padding: const EdgeInsets.all(15),

        // تنسيق شكل البطاقة
        decoration: BoxDecoration(

          // لون خلفية البطاقة
          color: AppColors.lightCardGreen,

          // جعل الحواف دائرية
          borderRadius:
              BorderRadius.circular(15),
        ),

        // ترتيب عناصر البطاقة بشكل أفقي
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

            // جعل المحتوى النصي يأخذ المساحة المتبقية
            Expanded(

              // ترتيب النصوص بشكل عمودي
              child: Column(

                // محاذاة النصوص لليسار
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  // عرض عنوان البطاقة
                  Text(

                    // النص المرسل للدالة
                    title,

                    // تنسيق النص
                    style: const TextStyle(

                      // جعل الخط عريض
                      fontWeight:
                          FontWeight.bold,

                      // استخدام خط Cairo
                      fontFamily: 'Cairo',
                    ),
                     ),

                  // عرض الوصف الخاص بالبطاقة
                  Text(

                    // النص الوصفي المرسل للدالة
                    subtitle,

                    // تنسيق النص
                    style: const TextStyle(

                      // لون النص
                      color: Colors.grey,

                      // استخدام خط Cairo
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),

            // التحقق إذا كانت البطاقة الحالية قيد الإرسال
            if (isSubmitting)

              // عرض مؤشر تحميل أثناء إرسال الطلب
              const SizedBox(

                // عرض الحاوية
                width: 22,

                // ارتفاع الحاوية
                height: 22,

                // محتوى الحاوية
                child:
                    CircularProgressIndicator(

                  // سماكة المؤشر
                  strokeWidth: 2,

                  // لون المؤشر
                  color:
                      AppColors.primaryGreen,
                ),
              )

            // إذا لم يكن هناك إرسال جاري
            else

              // عرض أيقونة السهم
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
}