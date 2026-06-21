// استيراد مكتبة Flutter لبناء واجهات المستخدم
import 'package:flutter/material.dart';

// استيراد مكتبة Confetti لإظهار تأثير الاحتفال
import 'package:confetti/confetti.dart';

// استيراد Uint8List للتعامل مع بيانات الصور الثنائية
import 'dart:typed_data';

// استيراد url_launcher لفتح الروابط الخارجية
import 'package:url_launcher/url_launcher.dart';

// استيراد ألوان المشروع
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط الموحد
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد صفحة تقييم الخدمة
import 'rate_service_page.dart';

// استيراد خدمة جلب الصور من Firestore
import '../services/firestore_image_service.dart';

// صفحة تفاصيل البلاغ الخاصة بالمواطن
class ResidentReportDetailsPage extends StatefulWidget {

  // حالة البلاغ
  final String status;

  // عنوان البلاغ
  final String title;

  // موقع البلاغ
  final String location;

  // وصف البلاغ
  final String description;

  // تاريخ الإرسال
  final String submittedDate;

  // رقم البلاغ
  final String reportId;

  // هل تم تقييم البلاغ أم لا
  final bool isRated;

  // هل البلاغ يحتوي صورة
  final bool hasImage;

  // رقم الصورة المحفوظة
  final String reportImageId;

  // Constructor
  const ResidentReportDetailsPage({
    super.key,
    required this.reportId,
    required this.status,
    required this.title,
    required this.location,
    required this.description,
    required this.submittedDate,
    this.isRated = false,
    this.hasImage = false,
    this.reportImageId = '',
  });

  @override

  // إنشاء State الخاص بالصفحة
  State<ResidentReportDetailsPage> createState() =>
      _ResidentReportDetailsPageState();
}

// State الخاص بالصفحة
class _ResidentReportDetailsPageState
    extends State<ResidentReportDetailsPage> {

  // متحكم الاحتفال الأيسر
  late ConfettiController
      _leftController;

  // متحكم الاحتفال الأيمن
  late ConfettiController
      _rightController;

  // خدمة الصور
  final FirestoreImageService
      _firestoreImageService =
      FirestoreImageService();

  // فتح موقع البلاغ على خرائط Google
  Future<void> _openLocationInMaps() async {

    // جلب الموقع
    final location =
        widget.location.trim();

    // التحقق من وجود الموقع وصحته
    if (location.isEmpty ||
        !location.contains(',')) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            'الموقع غير متوفر',
          ),
        ),
      );

      return;
    }

    // تقسيم الإحداثيات
    final parts =
        location.split(',');

    // التأكد من وجود خط العرض وخط الطول
    if (parts.length < 2) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            'صيغة الموقع غير صحيحة',
          ),
        ),
      );

      return;
    }

    // استخراج خط العرض
    final latitude =
        parts[0].trim();

    // استخراج خط الطول
    final longitude =
        parts[1].trim();

    // إنشاء رابط خرائط Google
    final uri = Uri.parse(

      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );

    // فتح الرابط في تطبيق خارجي
    final opened =
        await launchUrl(

      uri,

      mode:
          LaunchMode.externalApplication,
    );

    // التأكد أن الصفحة ما زالت موجودة
    if (!mounted) return;

    // إذا فشل فتح الرابط
    if (!opened) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            'تعذر فتح خرائط Google',
          ),
        ),
      );
    }
  }

  @override
  void initState() {

    super.initState();

    // إنشاء متحكم الاحتفال الأيسر
    _leftController =
        ConfettiController(

      duration:
          const Duration(
        seconds: 2,
      ),
    );

    // إنشاء متحكم الاحتفال الأيمن
    _rightController =
        ConfettiController(

      duration:
          const Duration(
        seconds: 2,
      ),
    );

    // تنفيذ كود بعد اكتمال بناء الصفحة
    WidgetsBinding.instance
        .addPostFrameCallback((_) {

      // التحقق إذا كان البلاغ محلولاً
      final bool isResolved =

          widget.status ==
              "منجز" ||

          widget.status ==
              "تم الحل" ||

          widget.status ==
              "Resolved";

      // تشغيل تأثير الاحتفال
      if (isResolved) {

        _leftController.play();

        _rightController.play();
      }
    });
  }
    @override
  void dispose() {

    // تحرير متحكم الاحتفال الأيسر من الذاكرة
    _leftController.dispose();

    // تحرير متحكم الاحتفال الأيمن من الذاكرة
    _rightController.dispose();

    // استدعاء dispose الخاص بالأب
    super.dispose();
  }

  // رسم شكل قلب لاستخدامه في مؤثر الاحتفال
  Path drawHeart(
    Size size,
  ) {

    // عرض الشكل
    double w = size.width;

    // ارتفاع الشكل
    double h = size.height;

    // إنشاء مسار الرسم
    final path = Path();

    // نقطة البداية في منتصف القلب
    path.moveTo(
      w * 0.5,
      h * 0.35,
    );

    // رسم الجزء الأيسر من القلب
    path.cubicTo(
      w * 0.2,
      0,
      -w * 0.25,
      h * 0.35,
      w * 0.5,
      h,
    );

    // رسم الجزء الأيمن من القلب
    path.cubicTo(
      w * 1.25,
      h * 0.35,
      w * 0.8,
      0,
      w * 0.5,
      h * 0.35,
    );

    // إرجاع الشكل النهائي
    return path;
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    // التحقق إذا كان البلاغ منجزاً أو محلولاً
    final bool isResolved =

        widget.status == "منجز" ||

        widget.status == "تم الحل" ||

        widget.status == "Resolved";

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

        // زر الرجوع
        leading: IconButton(

          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),

          // العودة للصفحة السابقة
          onPressed: () =>
              Navigator.pop(context),
        ),

        // توسيط العنوان
        centerTitle: true,

        // عنوان الصفحة
        title: const Text(

          'تفاصيل البلاغ',

          style: TextStyle(

            color:
                AppColors.primaryGreen,

            fontWeight:
                FontWeight.bold,

            fontSize: 24,

            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        child: Stack(

          children: [

            // المحتوى الرئيسي للصفحة
            LayoutConfig.centerLayout(

              child: SingleChildScrollView(

                // المسافات الداخلية
                padding:
                    const EdgeInsets.symmetric(

                  horizontal: 20,

                  vertical: 18,
                ),

                child: Column(

                  // محاذاة العناصر لليسار
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    // شارة حالة البلاغ
                    _buildStatusBadge(

                      // نص الحالة
                      widget.status,

                      // لون الحالة
                      _getStatusColor(
                        widget.status,
                      ),
                    ),

                    // مسافة
                    const SizedBox(
                      height: 18,
                    ),

                    // عنوان البلاغ
                    Text(

                      widget.title,

                      style: const TextStyle(

                        fontSize: 18,

                        fontWeight:
                            FontWeight.bold,

                        color: AppColors
                            .darkGreyText,

                        fontFamily: 'Cairo',
                      ),
                    ),

                    // مسافة
                    const SizedBox(
                      height: 12,
                    ),

                    // صف الموقع
                    Row(

                      children: [

                        // أيقونة الموقع
                        const Icon(

                          Icons.location_on,

                          size: 15,

                          color:
                              Colors.redAccent,
                        ),

                        // مسافة
                        const SizedBox(
                          width: 6,
                        ),

                        // جعل النص يتمدد حسب المساحة
                        Expanded(

                          child: Text(

                            // موقع البلاغ
                            widget.location,

                            style:
                                const TextStyle(

                              fontSize: 15,

                              color: AppColors
                                  .greyText,

                              fontWeight:
                                  FontWeight.w600,

                              fontFamily:
                                  'Cairo',
                            ),
                          ),
                        ),
                      ],
                    ),
                                        // مسافة صغيرة بعد الموقع
                    const SizedBox(
                      height: 10,
                    ),

                    // زر فتح الموقع في خرائط Google
                    Align(

                      // محاذاة الزر لليسار
                      alignment:
                          Alignment.centerLeft,

                      child: TextButton.icon(

                        // عند الضغط يتم فتح الموقع في الخرائط
                        onPressed:
                            _openLocationInMaps,

                        // أيقونة الخريطة
                        icon: const Icon(

                          Icons.map_outlined,

                          color: AppColors
                              .primaryGreen,
                        ),

                        // نص الزر
                        label: const Text(

                          'فتح في خرائط Google',

                          style: TextStyle(

                            color: AppColors
                                .primaryGreen,

                            fontWeight:
                                FontWeight.bold,

                            fontFamily:
                                'Cairo',
                          ),
                        ),
                      ),
                    ),

                    // مسافة قبل الوصف
                    const SizedBox(
                      height: 24,
                    ),

                    // عرض وصف البلاغ داخل بطاقة
                    _buildDescriptionCard(
                      widget.description,
                    ),

                    // مسافة
                    const SizedBox(
                      height: 28,
                    ),

                    // عرض صورة البلاغ إن وجدت
                    _buildPhotoCard(),

                    // مسافة
                    const SizedBox(
                      height: 30,
                    ),

                    // إظهار زر التقييم إذا تم حل البلاغ ولم يتم تقييمه بعد
                    if (
                        isResolved &&
                        !widget.isRated
                    )
                      SizedBox(

                        width:
                            double.infinity,

                        height: 55,

                        child: ElevatedButton(

                          // تنسيق الزر
                          style:
                              ElevatedButton
                                  .styleFrom(

                            backgroundColor:
                                AppColors
                                    .primaryGreen,

                            shape:
                                RoundedRectangleBorder(

                              borderRadius:
                                  BorderRadius
                                      .circular(
                                18,
                              ),
                            ),
                          ),

                          // الانتقال لصفحة التقييم
                          onPressed: () {

                            Navigator.push(

                              context,

                              MaterialPageRoute(

                                builder:
                                    (context) =>
                                        RateServicePage(

                                  reportId:
                                      widget
                                          .reportId,
                                ),
                              ),
                            );
                          },

                          // نص الزر
                          child: const Text(

                            'تقييم الخدمة',

                            style: TextStyle(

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

                    // مسافة إضافية بعد زر التقييم
                    if (
                        isResolved &&
                        !widget.isRated
                    )
                      const SizedBox(
                        height: 30,
                      ),

                    // صف تاريخ إرسال البلاغ
                    Row(

                      children: [

                        // أيقونة الوقت
                        const Icon(

                          Icons.access_time,

                          size: 16,

                          color: AppColors
                              .greyText,
                        ),

                        // مسافة
                        const SizedBox(
                          width: 6,
                        ),

                        // عرض التاريخ
                        Expanded(

                          child: Text(

                            "تاريخ الإرسال: ${widget.submittedDate}",

                            style:
                                const TextStyle(

                              fontSize: 14,

                              color:
                                  Colors.black,

                              fontWeight:
                                  FontWeight.bold,

                              fontFamily:
                                  'Cairo',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // عرض مؤثر الاحتفال إذا كان البلاغ محلولاً
            if (isResolved)

              Align(

                // عرض الاحتفال من الجهة اليسرى
                alignment:
                    Alignment.centerLeft,

                child: ConfettiWidget(

                  // متحكم الاحتفال الأيسر
                  confettiController:
                      _leftController,

                  // اتجاه الانفجار نحو اليمين
                  blastDirection: 0,

                  // معدل إطلاق القلوب
                  emissionFrequency: 0.08,

                  // عدد القلوب في كل دفعة
                  numberOfParticles: 25,

                  // قوة الجاذبية
                  gravity: 0.05,

                  // استخدام شكل القلب بدلاً من الشكل الافتراضي
                  createParticlePath:
                      drawHeart,

                  // ألوان القلوب
                  colors: const [

                    Color.fromARGB(
                      255,
                      22,
                      213,
                      76,
                    ),

                    Color.fromARGB(
                      255,
                      244,
                      242,
                      96,
                    ),

                    Color.fromARGB(
                      255,
                      227,
                      155,
                      22,
                    ),
                  ],
                ),
              ),

                        // عرض مؤثر الاحتفال من الجهة اليمنى عند حل البلاغ
            if (isResolved)

              Align(

                // محاذاة المؤثر إلى يمين الشاشة
                alignment:
                    Alignment.centerRight,

                child: ConfettiWidget(

                  // متحكم المؤثر الأيمن
                  confettiController:
                      _rightController,

                  // اتجاه انطلاق القلوب نحو اليسار
                  blastDirection: 3.14,

                  // تكرار إطلاق الجزيئات
                  emissionFrequency: 0.08,

                  // عدد الجزيئات في كل دفعة
                  numberOfParticles: 25,

                  // تأثير الجاذبية
                  gravity: 0.05,

                  // استخدام شكل القلب للجزيئات
                  createParticlePath:
                      drawHeart,

                  // ألوان القلوب
                  colors: const [

                    Color.fromARGB(
                      255,
                      22,
                      213,
                      76,
                    ),

                    Color.fromARGB(
                      255,
                      244,
                      242,
                      96,
                    ),

                    Color.fromARGB(
                      255,
                      227,
                      155,
                      22,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // إنشاء شارة حالة البلاغ (قيد الانتظار - قيد المعالجة - تم الحل)
  Widget _buildStatusBadge(
    String text,
    Color color,
  ) {
    return Container(

      // مسافات داخلية للشارة
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),

      decoration: BoxDecoration(

        // لون الخلفية مع شفافية بسيطة
        color: color.withValues(
          alpha: 0.12,
        ),

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(8),
      ),

      child: Text(

        // نص الحالة
        text,

        style: TextStyle(

          // لون النص حسب الحالة
          color: color,

          // جعل النص عريض
          fontWeight:
              FontWeight.bold,

          fontSize: 13,

          fontFamily: 'Cairo',
        ),
      ),
    );
  }

  // بطاقة عرض وصف البلاغ
  Widget _buildDescriptionCard(
    String descriptionText,
  ) {
    return Container(

      width: double.infinity,

      // مسافات داخلية
      padding:
          const EdgeInsets.all(14),

      decoration: BoxDecoration(

        color:
            AppColors.lightCardGreen,

        borderRadius:
            BorderRadius.circular(
          22,
        ),
      ),

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // عنوان القسم
          const Text(

            "الوصف:",

            style: TextStyle(

              fontSize: 16,

              fontWeight:
                  FontWeight.bold,

              fontFamily: 'Cairo',
            ),
          ),

          // مسافة
          const SizedBox(
            height: 14,
          ),

          // نص الوصف
          Text(

            descriptionText,

            style: const TextStyle(

              fontSize: 15,

              // تباعد الأسطر
              height: 1.5,

              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  // بطاقة عرض صورة البلاغ
  Widget _buildPhotoCard() {

    // إذا لا توجد صورة مرفقة
    if (
        !widget.hasImage ||
        widget.reportImageId.isEmpty
    ) {

      return Container(

        width: double.infinity,

        height: 135,

        padding:
            const EdgeInsets.all(18),

        decoration: BoxDecoration(

          color:
              AppColors.lightCardGreen,

          borderRadius:
              BorderRadius.circular(
            22,
          ),
        ),

        child: const Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            // أيقونة صورة افتراضية
            Icon(

              Icons.image,

              size: 52,

              color:
                  AppColors.greyText,
            ),

            SizedBox(
              height: 18,
            ),

            // عنوان القسم
            Text(

              'الصورة المرفقة',

              style: TextStyle(

                fontSize: 17,

                fontWeight:
                    FontWeight.bold,

                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      );
    }

    // تحميل الصورة من Firestore إذا كانت موجودة
    return FutureBuilder<Uint8List?>(

      future: _firestoreImageService
          .getReportImageBytes(

        imageId:
            widget.reportImageId,
      ),

      builder:
          (context, snapshot) {

        // أثناء تحميل الصورة
        if (
            snapshot.connectionState ==
                ConnectionState
                    .waiting
        ) {

          return Container(

            width: double.infinity,

            height: 135,

            decoration: BoxDecoration(

              color: AppColors
                  .lightCardGreen,

              borderRadius:
                  BorderRadius
                      .circular(
                22,
              ),
            ),

            child: const Center(

              child:
                  CircularProgressIndicator(

                color: AppColors
                    .primaryGreen,
              ),
            ),
          );
        }

                // البيانات المحمّلة من FutureBuilder
        final bytes = snapshot.data;

        // إذا فشل تحميل الصورة أو كانت فارغة
        if (bytes == null) {

          return Container(

            width: double.infinity,

            height: 135,

            // مسافات داخلية
            padding: const EdgeInsets.all(
              18,
            ),

            decoration: BoxDecoration(

              color:
                  AppColors.lightCardGreen,

              borderRadius:
                  BorderRadius.circular(
                22,
              ),
            ),

            child: const Center(

              child: Text(

                // رسالة الخطأ
                'تعذر تحميل الصورة',

                style: TextStyle(

                  color:
                      AppColors.greyText,

                  fontWeight:
                      FontWeight.bold,

                  fontFamily:
                      'Cairo',
                ),
              ),
            ),
          );
        }

        // عرض الصورة إذا تم تحميلها بنجاح
        return ClipRRect(

          // تدوير حواف الصورة
          borderRadius:
              BorderRadius.circular(
            22,
          ),

          child: Image.memory(

            // بيانات الصورة المخزنة داخل Firestore
            bytes,

            width:
                double.infinity,

            height: 180,

            // جعل الصورة تملأ المساحة المتاحة
            fit: BoxFit.cover,
          ),
        );
      },
    );
  }

  // تحديد لون حالة البلاغ
  Color _getStatusColor(
    String status,
  ) {

    // حالة قيد الانتظار
    if (
        status == "قيد الانتظار" ||
        status == "Pending"
    ) {

      return AppColors
          .pendingOrange;
    }

    // حالة قيد المعالجة
    else if (
        status == "قيد المعالجة" ||
        status == "In Progress"
    ) {

      return AppColors
          .inProgressBlue;
    }

    // أي حالة أخرى تعتبر محلولة
    else {

      return AppColors
          .resolvedGreen;
    }
  }
}