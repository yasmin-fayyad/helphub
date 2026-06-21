// استيراد مكتبة Flutter لبناء واجهات المستخدم
import 'package:flutter/material.dart';

// استيراد ألوان المشروع
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط الموحد
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد للصفحات
import '../core/green_frame_page.dart';

// استيراد خدمة التقييم
import '../services/rating_service.dart';

// صفحة تقييم الخدمة
class RateServicePage extends StatefulWidget {

  // رقم البلاغ المراد تقييمه
  final String reportId;

  // Constructor
  const RateServicePage({
    super.key,
    required this.reportId,
  });

  @override

  // إنشاء State الخاص بالصفحة
  State<RateServicePage> createState() =>
      _RateServicePageState();
}

// State الخاص بصفحة التقييم
class _RateServicePageState
    extends State<RateServicePage> {

  // التقييم المختار من المستخدم
  int selectedRating = 0;

  // لمعرفة هل عملية الإرسال جارية أم لا
  bool _isSubmitting = false;

  // Controller لحقل الملاحظات
  final TextEditingController
      _feedbackController =
      TextEditingController();

  // كائن خدمة التقييم
  final RatingService _ratingService =
      RatingService();

  // دالة إرسال التقييم
  Future<void> _submitRating() async {

    // التحقق من وجود رقم البلاغ
    if (widget.reportId.trim().isEmpty) {

      // عرض رسالة خطأ
      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            'رقم البلاغ غير موجود',
          ),
        ),
      );

      return;
    }

    // التأكد من اختيار تقييم
    if (selectedRating == 0) {

      // عرض رسالة تنبيه
      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            'يرجى اختيار التقييم',
          ),
        ),
      );

      return;
    }

    // تشغيل حالة التحميل
    setState(() {
      _isSubmitting = true;
    });

    try {

      // إرسال التقييم إلى قاعدة البيانات
      await _ratingService.rateReport(

        // رقم البلاغ
        reportId: widget.reportId,

        // عدد النجوم
        rating: selectedRating,

        // ملاحظات المستخدم
        comment:
            _feedbackController.text
                .trim(),
      );

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة نجاح
      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            'شكراً لملاحظاتك',
          ),
        ),
      );

      // العودة للصفحة السابقة
      Navigator.pop(context);

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة الخطأ
      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(

          content: Text(
            'فشل إرسال التقييم: $e',
          ),
        ),
      );

    } finally {

      // إيقاف التحميل مهما كانت النتيجة
      if (mounted) {

        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {

    // تحرير الذاكرة الخاصة بالـ Controller
    _feedbackController.dispose();

    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor:
          AppColors.white,

      // شريط التطبيق العلوي
      appBar: AppBar(

        // لون الخلفية
        backgroundColor:
            AppColors.white,

        // إزالة الظل
        elevation: 0,

        // توسيط العنوان
        centerTitle: true,

        // زر الرجوع
        leading: IconButton(

          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),

          // الرجوع للصفحة السابقة
          onPressed: () =>
              Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(

          'تقييم الخدمة',

          style: TextStyle(

            color:
                AppColors.primaryGreen,

            fontWeight:
                FontWeight.bold,

            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        child: LayoutConfig.centerLayout(

          child: SingleChildScrollView(

            // المسافات الداخلية
            padding:
                const EdgeInsets.all(
              25.0,
            ),

            child: Column(

              children: [

                // أيقونة التقييم
                const Icon(

                  Icons.star_outline,

                  size: 90,

                  color:
                      AppColors.primaryGreen,
                ),
                                // مسافة بين الأيقونة والعنوان
                const SizedBox(
                  height: 25,
                ),

                // عنوان الصفحة
                const Text(

                  'كيف كانت الخدمة؟',

                  style: TextStyle(

                    // حجم الخط
                    fontSize: 22,

                    // جعل الخط عريض
                    fontWeight:
                        FontWeight.bold,

                    // لون النص
                    color: AppColors
                        .darkGreyText,

                    // نوع الخط
                    fontFamily: 'Cairo',
                  ),
                ),

                // مسافة بين العنوان والوصف
                const SizedBox(
                  height: 10,
                ),

                // وصف الصفحة
                const Text(

                  'ملاحظاتك تساعدنا على تحسين جودة الخدمة',

                  // توسيط النص
                  textAlign:
                      TextAlign.center,

                  style: TextStyle(

                    // حجم الخط
                    fontSize: 16,

                    // لون النص
                    color:
                        AppColors.greyText,

                    // نوع الخط
                    fontFamily: 'Cairo',
                  ),
                ),

                // مسافة قبل النجوم
                const SizedBox(
                  height: 30,
                ),

                // صف النجوم
                Row(

                  // توسيط النجوم
                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  // إنشاء 5 نجوم تلقائياً
                  children: List.generate(
                    5,
                    (index) {

                      return IconButton(

                        // تعطيل الأزرار أثناء الإرسال
                        onPressed:
                            _isSubmitting
                                ? null
                                : () {

                                    // تحديث التقييم المختار
                                    setState(() {

                                      selectedRating =
                                          index + 1;
                                    });
                                  },

                        // أيقونة النجمة
                        icon: Icon(

                          Icons.star,

                          // حجم النجمة
                          size: 35,

                          // تلوين النجوم المختارة
                          color:
                              selectedRating >
                                      index
                                  ? Colors.amber
                                  : Colors.grey
                                      .shade300,
                        ),
                      );
                    },
                  ),
                ),

                // مسافة بعد النجوم
                const SizedBox(
                  height: 30,
                ),

                // حاوية حقل الملاحظات
                Container(

                  decoration:
                      BoxDecoration(

                    // لون الخلفية
                    color: AppColors
                        .lightCardGreen,

                    // تدوير الحواف
                    borderRadius:
                        BorderRadius.circular(
                      18,
                    ),
                  ),

                  child: TextField(

                    // Controller الخاص بالملاحظات
                    controller:
                        _feedbackController,

                    // عدد الأسطر
                    maxLines: 4,

                    // تعطيل الحقل أثناء الإرسال
                    enabled:
                        !_isSubmitting,

                    decoration:
                        const InputDecoration(

                      // النص الافتراضي
                      hintText:
                          'اكتب ملاحظاتك هنا',

                      // إزالة الحدود
                      border:
                          InputBorder.none,

                      // المسافات الداخلية
                      contentPadding:
                          EdgeInsets.all(
                        15,
                      ),
                    ),
                  ),
                ),

                // مسافة قبل الزر
                const SizedBox(
                  height: 40,
                ),

                // حاوية زر الإرسال
                SizedBox(

                  // عرض كامل
                  width:
                      double.infinity,

                  // ارتفاع الزر
                  height: 55,

                  child: ElevatedButton(

                    // تصميم الزر
                    style:
                        ElevatedButton.styleFrom(

                      // لون الخلفية
                      backgroundColor:
                          AppColors
                              .primaryGreen,

                      // تدوير الحواف
                      shape:
                          RoundedRectangleBorder(

                        borderRadius:
                            BorderRadius.circular(
                          18,
                        ),
                      ),
                    ),

                    // تنفيذ الإرسال
                    onPressed:
                        _isSubmitting
                            ? null
                            : _submitRating,

                    child:
                        _isSubmitting

                            // مؤشر تحميل أثناء الإرسال
                            ? const CircularProgressIndicator(
                                color:
                                    Colors.white,
                              )

                            // نص الزر
                            : const Text(

                                'إرسال التقييم',

                                style:
                                    TextStyle(

                                  fontSize: 18,

                                  color:
                                      Colors.white,

                                  fontWeight:
                                      FontWeight.bold,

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
}