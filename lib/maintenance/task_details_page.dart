// استيراد مكتبة واجهات Flutter
import 'package:flutter/material.dart';

// استيراد مكتبة الموقع الجغرافي
import 'package:geolocator/geolocator.dart';

// استيراد مكتبة فتح الروابط الخارجية
import 'package:url_launcher/url_launcher.dart';

// استيراد ألوان المشروع
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد صفحة تأكيد الوصول
import 'confirm_arrival_page.dart';

// صفحة تفاصيل المهمة
class TaskDetailsPage extends StatefulWidget {

  // رقم المهمة
  final String taskId;

  // رقم البلاغ المرتبط بالمهمة
  final String reportId;

  // حالة المهمة
  final String status;

  // عنوان المهمة
  final String title;

  // موقع المهمة
  final String location;

  // وصف المهمة
  final String description;

  const TaskDetailsPage({
    super.key,

    // القيمة الافتراضية لرقم المهمة
    this.taskId = '',

    // القيمة الافتراضية لرقم البلاغ
    this.reportId = '',

    // الحالة الافتراضية
    this.status = "In Progress",

    // العنوان الافتراضي
    this.title = "Street light repair",

    // الموقع الافتراضي
    this.location = "Main Street – City Center",

    // الوصف الافتراضي
    this.description =
        "The street light has not been working for two days, causing poor visibility at night.",
  });

  @override
  State<TaskDetailsPage> createState() =>
      _TaskDetailsPageState();
}

// State الخاص بصفحة تفاصيل المهمة
class _TaskDetailsPageState extends State<TaskDetailsPage> {

  // دالة فتح موقع المهمة في خرائط Google
  Future<void> _openTaskLocationInMaps() async {

    // تنظيف الموقع من الفراغات
    final location = widget.location.trim();

    // التحقق من وجود الموقع وصيغته
    if (location.isEmpty || !location.contains(',')) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الموقع غير متوفر'),
        ),
      );

      return;
    }

    // تقسيم الإحداثيات
    final parts = location.split(',');

    // التحقق من صحة الإحداثيات
    if (parts.length < 2) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('صيغة الموقع غير صحيحة'),
        ),
      );

      return;
    }

    // استخراج خط العرض
    final latitude = parts[0].trim();

    // استخراج خط الطول
    final longitude = parts[1].trim();

    // إنشاء رابط خرائط Google
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );

    // فتح الرابط خارج التطبيق
    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    // التأكد أن الصفحة ما زالت موجودة
    if (!mounted) return;

    // في حال فشل فتح الرابط
    if (!opened) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر فتح خرائط Google'),
        ),
      );
    }
  }

  // دالة الحصول على الموقع الحالي
  Future<void> getLocation() async {

    // متغير لمعرفة إن كانت خدمة الموقع مفعلة
    bool serviceEnabled;

    // متغير لصلاحية الموقع
    LocationPermission permission;

    // التحقق من تفعيل GPS
    serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    // التأكد أن الصفحة ما زالت موجودة
    if (!mounted) return;

    // إذا كانت خدمة الموقع مغلقة
    if (!serviceEnabled) return;

    // قراءة صلاحية الموقع الحالية
    permission = await Geolocator.checkPermission();

    if (!mounted) return;

    // إذا لم يتم منح الصلاحية
    if (permission == LocationPermission.denied) {

      // طلب الصلاحية من المستخدم
      permission = await Geolocator.requestPermission();

      if (!mounted) return;

      // إذا رفض المستخدم الصلاحية
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    // إذا تم رفض الصلاحية نهائياً
    if (permission == LocationPermission.deniedForever) {
      return;
    }

    // الحصول على الموقع الحالي بدقة عالية
    Position position =
        await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );

    if (!mounted) return;

    // عرض الإحداثيات الحالية للمستخدم
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "الموقع: ${position.latitude}, ${position.longitude}",
        ),
      ),
    );
  }

    @override
  Widget build(BuildContext context) {

    // بناء واجهة صفحة تفاصيل المهمة
    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // شريط التطبيق العلوي
      appBar: AppBar(

        // لون خلفية الـ AppBar
        backgroundColor: AppColors.white,

        // إزالة الظل
        elevation: 0,

        // توسيط العنوان
        centerTitle: true,

        // زر الرجوع
        leading: IconButton(

          // أيقونة الرجوع
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),

          // العودة للصفحة السابقة
          onPressed: () => Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(
          'تفاصيل المهمة',

          // تنسيق العنوان
          style: TextStyle(
            color: AppColors.primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        // تطبيق تخطيط الصفحة الموحد
        child: LayoutConfig.centerLayout(

          child: SingleChildScrollView(

            child: Center(

              child: ConstrainedBox(

                // تحديد أقصى عرض للمحتوى
                constraints:
                    const BoxConstraints(maxWidth: 360),

                child: Padding(

                  // المسافات الداخلية
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),

                  child: Column(

                    // محاذاة العناصر للمنتصف
                    crossAxisAlignment:
                        CrossAxisAlignment.center,

                    children: [

                      // شارة حالة المهمة
                      _buildStatusBadge(
                        widget.status,
                        _getStatusColor(widget.status),
                      ),

                      // فراغ
                      const SizedBox(height: 18),

                      // بطاقة معلومات المهمة
                      Container(

                        // عرض البطاقة كامل
                        width: double.infinity,

                        // حشوة داخلية
                        padding: const EdgeInsets.all(14),

                        // تنسيق البطاقة
                        decoration: BoxDecoration(
                          color:
                              AppColors.lightCardGreen,

                          borderRadius:
                              BorderRadius.circular(10),
                        ),

                        child: Column(

                          // محاذاة العناصر لبداية السطر
                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [

                            // عنوان المهمة
                            Text(
                              widget.title,

                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                                color: Colors.black,
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // فراغ
                            const SizedBox(height: 8),

                            // صف الموقع
                            Row(
                              children: [

                                // أيقونة الموقع
                                const Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color:
                                      Colors.redAccent,
                                ),

                                // فراغ أفقي
                                const SizedBox(width: 4),

                                // جعل النص يتمدد حسب المساحة
                                Expanded(

                                  // عرض الموقع
                                  child: Text(
                                    widget.location,

                                    style:
                                        const TextStyle(
                                      fontSize: 15,
                                      fontWeight:
                                          FontWeight.w600,
                                      color:
                                          Colors.black,
                                      fontFamily:
                                          'Cairo',
                                    ),
                                  ),
                                ),
                              ],
                            ),

                                                        // فراغ بين الموقع والوصف
                            const SizedBox(height: 10),

                            // محاذاة زر الخرائط إلى اليسار
                            Align(
                              alignment:
                                  Alignment.centerLeft,

                              // زر فتح الموقع في خرائط Google
                              child: TextButton.icon(

                                // عند الضغط يتم فتح الموقع على الخريطة
                                onPressed:
                                    _openTaskLocationInMaps,

                                // أيقونة الخريطة
                                icon: const Icon(
                                  Icons.map_outlined,
                                  color: AppColors
                                      .primaryGreen,
                                ),

                                // نص الزر
                                label: const Text(
                                  'فتح في خرائط Google',

                                  // تنسيق النص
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

                            // فراغ قبل الوصف
                            const SizedBox(height: 12),

                            // وصف المهمة
                            Text(
                              widget.description,

                              // تنسيق الوصف
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: Colors.black,
                                fontWeight:
                                    FontWeight.w600,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),

                      // فراغ بعد بطاقة المهمة
                      const SizedBox(height: 20),

                      // بطاقة عرض الموقع الحالي
                      GestureDetector(

                        // عند الضغط يتم جلب الموقع الحالي
                        onTap: getLocation,

                        child: Container(

                          // عرض البطاقة كامل
                          width: double.infinity,

                          // مسافات داخلية عمودية
                          padding:
                              const EdgeInsets.symmetric(
                            vertical: 18,
                          ),

                          // تنسيق البطاقة
                          decoration: BoxDecoration(
                            color:
                                AppColors.lightCardGreen,

                            borderRadius:
                                BorderRadius.circular(10),
                          ),

                          // محتويات البطاقة
                          child: const Column(
                            children: [

                              // أيقونة الموقع
                              Icon(
                                Icons.location_on,
                                size: 34,
                                color:
                                    Colors.redAccent,
                              ),

                              // فراغ
                              SizedBox(height: 10),

                              // نص البطاقة
                              Text(
                                'عرض الموقع على الخريطة',

                                // تنسيق النص
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight:
                                      FontWeight.bold,
                                  color: Colors.black,
                                  fontFamily:
                                      'Cairo',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // فراغ قبل زر تأكيد الوصول
                      const SizedBox(height: 40),

                      // تحديد حجم الزر
                      SizedBox(
                        width: 220,
                        height: 58,

                        // زر تأكيد الوصول
                        child: ElevatedButton(

                          // تنسيق الزر
                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                AppColors.primaryGreen,

                            // إزالة الظل
                            elevation: 0,

                            // تدوير الحواف
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                      18),
                            ),
                          ),
                                                    // عند الضغط على الزر
                          onPressed: () {

                            // الانتقال إلى صفحة تأكيد الوصول
                            Navigator.push(
                              context,

                              MaterialPageRoute(

                                // إنشاء صفحة ConfirmArrivalPage
                                builder: (context) =>
                                    ConfirmArrivalPage(

                                  // إرسال رقم المهمة
                                  taskId:
                                      widget.taskId,

                                  // إرسال رقم البلاغ
                                  reportId:
                                      widget.reportId,
                                ),
                              ),
                            );
                          },

                          // نص الزر
                          child: const Text(
                            'تأكيد الوصول',

                            // تنسيق النص
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight:
                                  FontWeight.bold,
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
          ),
        ),
      ),
    );
  }

  // دالة إنشاء شارة حالة المهمة
  Widget _buildStatusBadge(
    String text,
    Color color,
  ) {

    // صندوق يحتوي على الحالة
    return Container(

      // مسافات داخلية
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),

      // تنسيق الشارة
      decoration: BoxDecoration(

        // لون الشارة مع شفافية
        color: color.withValues(alpha: 0.12),

        // تدوير الحواف
        borderRadius: BorderRadius.circular(8),
      ),

      // نص الحالة
      child: Text(
        text,

        // تنسيق النص
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 13,
          fontFamily: 'Cairo',
        ),
      ),
    );
  }

  // دالة تحديد لون الحالة
  Color _getStatusColor(String status) {

    // إذا كانت المهمة قيد الانتظار
    if (status == "قيد الانتظار" ||
        status == "Pending") {

      return AppColors.pendingOrange;

    // إذا كانت المهمة قيد المعالجة
    } else if (status == "قيد المعالجة" ||
        status == "In Progress") {

      return AppColors.inProgressBlue;

    // أي حالة أخرى تعتبر منجزة
    } else {

      return AppColors.resolvedGreen;
    }
  }
}

// نهاية صفحة تفاصيل المهمة