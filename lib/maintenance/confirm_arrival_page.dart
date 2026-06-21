// استيراد مكتبة Flutter لبناء الواجهة
import 'package:flutter/material.dart';

// استيراد مكتبة تحديد الموقع الجغرافي
import 'package:geolocator/geolocator.dart';

// استيراد ألوان المشروع
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط الخاصة بالمشروع
import '../core/layout_config.dart';

// استيراد الإطار الأخضر المستخدم في الصفحات
import '../core/green_frame_page.dart';

// استيراد صفحة رفع صورة الإصلاح بعد تأكيد الوصول
import 'submit_fix_page.dart';

// استيراد خدمة البلاغات للتعامل مع Firestore
import '../services/report_service.dart';

// صفحة تأكيد وصول موظف الصيانة
class ConfirmArrivalPage extends StatefulWidget {

  // رقم المهمة
  final String taskId;

  // رقم البلاغ
  final String reportId;

  // Constructor الصفحة
  const ConfirmArrivalPage({
    super.key,

    // قيمة افتراضية لرقم المهمة
    this.taskId = '',

    // قيمة افتراضية لرقم البلاغ
    this.reportId = '',
  });

  @override

  // إنشاء State الخاص بالصفحة
  State<ConfirmArrivalPage> createState() =>
      _ConfirmArrivalPageState();
}

// State الخاص بالصفحة
class _ConfirmArrivalPageState
    extends State<ConfirmArrivalPage> {

  // متغير لمعرفة هل عملية التأكيد جارية أم لا
  bool _isConfirming = false;

  // دالة تأكيد الوصول للموقع
  Future<void> confirmArrival() async {

    // التحقق من وجود رقم المهمة ورقم البلاغ
    if (widget.taskId.trim().isEmpty ||
        widget.reportId.trim().isEmpty) {

      // عرض رسالة خطأ
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('بيانات المهمة غير مكتملة'),
        ),
      );

      return;
    }

    // متغير لحالة خدمة الموقع
    bool serviceEnabled;

    // متغير لصلاحيات الموقع
    LocationPermission permission;

    // التحقق من أن خدمة الموقع مفعلة
    serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    // التأكد أن الصفحة ما زالت موجودة
    if (!mounted) return;

    // إذا كانت خدمة الموقع غير مفعلة
    if (!serviceEnabled) {

      // عرض رسالة للمستخدم
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خدمة الموقع غير مفعلة'),
        ),
      );

      return;
    }

    // فحص صلاحية الموقع
    permission = await Geolocator.checkPermission();

    // التأكد أن الصفحة ما زالت موجودة
    if (!mounted) return;

    // إذا لم يتم منح الصلاحية
    if (permission == LocationPermission.denied) {

      // طلب الصلاحية من المستخدم
      permission = await Geolocator.requestPermission();

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // إذا رفض المستخدم الصلاحية
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    // تفعيل مؤشر التحميل
    setState(() {
      _isConfirming = true;
    });

    try {

      // الحصول على الموقع الحالي بدقة عالية
      final position =
          await Geolocator.getCurrentPosition(

        locationSettings: const LocationSettings(

          accuracy: LocationAccuracy.high,
        ),
      );

      // تحويل الإحداثيات إلى نص
      final arrivalLocation =
          '${position.latitude}, ${position.longitude}';

      // إنشاء كائن من خدمة البلاغات
      final reportService = ReportService();

      // حفظ بيانات الوصول في قاعدة البيانات
      await reportService.confirmMaintenanceArrival(

        taskId: widget.taskId,

        reportId: widget.reportId,

        arrivalLocation: arrivalLocation,
      );

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة نجاح
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم تأكيد الوصول: $arrivalLocation',
          ),
        ),
      );

      // الانتقال إلى صفحة رفع صورة الإصلاح
      Navigator.push(

        context,

        MaterialPageRoute(

          builder: (context) => SubmitFixPage(

            taskId: widget.taskId,

            reportId: widget.reportId,
          ),
        ),
      );
    }

    // في حال حدوث خطأ
    catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة فشل
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'فشل تأكيد الوصول، حاول مرة أخرى',
          ),
        ),
      );
    }

    // يُنفّذ دائماً سواء نجحت العملية أو فشلت
    finally {

      // التأكد أن الصفحة ما زالت موجودة
      if (mounted) {

        // إيقاف التحميل
        setState(() {
          _isConfirming = false;
        });
      }
    }
  }
   @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // الهيكل الرئيسي للواجهة
    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // الشريط العلوي
      appBar: AppBar(

        // لون خلفية AppBar
        backgroundColor: AppColors.white,

        // إزالة الظل
        elevation: 0,

        // توسيط العنوان
        centerTitle: true,

        // زر الرجوع
        leading: IconButton(

          // أيقونة السهم
          icon: const Icon(

            Icons.arrow_back,

            color: Colors.black,
          ),

          // العودة للصفحة السابقة
          onPressed: () => Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(

          'تأكيد الوصول',

          style: TextStyle(

            // اللون الأخضر الرئيسي
            color: AppColors.primaryGreen,

            // خط عريض
            fontWeight: FontWeight.bold,

            // حجم الخط
            fontSize: 24,

            // نوع الخط
            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        child: LayoutConfig.centerLayout(

          child: SingleChildScrollView(

            child: Center(

              child: ConstrainedBox(

                // تحديد أقصى عرض للمحتوى
                constraints:
                    const BoxConstraints(
                  maxWidth: 360,
                ),

                child: Padding(

                  // الهوامش الداخلية
                  padding: const EdgeInsets.symmetric(

                    horizontal: 20,

                    vertical: 18,
                  ),

                  child: Column(

                    // توسيط العناصر أفقياً
                    crossAxisAlignment:
                        CrossAxisAlignment.center,

                    children: [

                      // فراغ علوي
                      const SizedBox(
                        height: 20,
                      ),

                      // أيقونة الموقع
                      const Icon(

                        Icons.location_on,

                        size: 42,

                        color: Colors.redAccent,
                      ),

                      // فراغ بعد الأيقونة
                      const SizedBox(
                        height: 25,
                      ),

                      // صندوق التعليمات
                      Container(

                        // عرض كامل
                        width: double.infinity,

                        // هوامش داخلية
                        padding:
                            const EdgeInsets.symmetric(

                          horizontal: 16,

                          vertical: 24,
                        ),

                        decoration: BoxDecoration(

                          // لون خلفية الصندوق
                          color:
                              AppColors.lightCardGreen,

                          // تدوير الزوايا
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),

                        // النص التوضيحي
                        child: const Text(

                          'اضغط على الزر أدناه لتأكيد وصولك إلى موقع المهمة وتحديث حالتها',

                          // محاذاة النص لليمين
                          textAlign: TextAlign.right,

                          style: TextStyle(

                            // حجم الخط
                            fontSize: 17,

                            // ارتفاع السطر
                            height: 1.5,

                            // خط عريض
                            fontWeight:
                                FontWeight.bold,

                            // لون النص
                            color: Colors.black,

                            // نوع الخط
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),

                      // فراغ قبل الزر
                      const SizedBox(
                        height: 55,
                      ),

                      // تحديد حجم الزر
                      SizedBox(

                        width: 220,

                        height: 58,

                        child: ElevatedButton(

                          // تنسيق الزر
                          style:
                              ElevatedButton.styleFrom(

                            // لون الزر
                            backgroundColor:
                                AppColors.primaryGreen,

                            // إزالة الظل
                            elevation: 0,

                            // شكل الزر
                            shape:
                                RoundedRectangleBorder(

                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),
                            ),
                          ),

                          // تعطيل الزر أثناء التنفيذ
                          onPressed:
                              _isConfirming
                                  ? null
                                  : confirmArrival,

                          // محتوى الزر
                          child: _isConfirming

                              // دائرة تحميل أثناء التنفيذ
                              ? const CircularProgressIndicator(

                                  color:
                                      Colors.white,
                                )

                              // نص الزر بالحالة الطبيعية
                              : const Text(

                                  'تأكيد الوصول',

                                  style: TextStyle(

                                    // حجم الخط
                                    fontSize: 20,

                                    // لون النص
                                    color:
                                        Colors.white,

                                    // خط عريض
                                    fontWeight:
                                        FontWeight.bold,

                                    // نوع الخط
                                    fontFamily:
                                        'Cairo',
                                  ),
                                ),
                        ),
                      ),

                                            // مسافة بين الزر والنص التوضيحي
                      const SizedBox(
                        height: 16,
                      ),

                      // نص توضيحي للمستخدم
                      const Text(

                        'سيتم تحديث حالة المهمة بعد تأكيد الوصول إلى الموقع',

                        // توسيط النص
                        textAlign: TextAlign.center,

                        style: TextStyle(

                          // حجم الخط
                          fontSize: 14,

                          // لون النص
                          color:
                              AppColors.darkGreyText,

                          // سماكة الخط
                          fontWeight:
                              FontWeight.w600,

                          // نوع الخط
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}