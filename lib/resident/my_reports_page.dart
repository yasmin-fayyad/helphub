// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد ألوان المشروع
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط المركزي للواجهات
import '../core/layout_config.dart';

// استيراد الإطار الأخضر المستخدم في المشروع
import '../core/green_frame_page.dart';

// استيراد صفحة تفاصيل البلاغ
import 'resident_report_details.dart';

// استيراد صفحة الترحيب
import 'welcome_page.dart';

// استيراد خدمة البلاغات
import '../services/report_service.dart';

// الواجهة رقم 6: قائمة بلاغات المواطن
class MyReportsPage extends StatelessWidget {

  // Constructor للصفحة
  const MyReportsPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    // إنشاء كائن من خدمة البلاغات
    final reportService =
        ReportService();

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

          // أيقونة الرجوع
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),

          // عند الضغط على زر الرجوع
          onPressed: () {

            // إذا كانت هناك صفحة سابقة
            if (
                Navigator.canPop(
                  context,
                )
            ) {

              // الرجوع للصفحة السابقة
              Navigator.pop(
                context,
              );

            } else {

              // الانتقال إلى صفحة الترحيب
              Navigator.pushReplacement(

                context,

                MaterialPageRoute(

                  builder:
                      (context) =>
                          const WelcomePage(),
                ),
              );
            }
          },
        ),

        // عنوان الصفحة
        title: const Text(

          'بلاغاتي',

          style: TextStyle(

            // لون النص
            color:
                AppColors.primaryGreen,

            // سماكة الخط
            fontWeight:
                FontWeight.bold,

            // حجم الخط
            fontSize: 24,

            // نوع الخط
            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        child:
            LayoutConfig.centerLayout(

          child: SingleChildScrollView(

            // المسافات الداخلية
            padding:
                const EdgeInsets.all(
              20.0,
            ),

            child: Column(

              // محاذاة العناصر للبداية
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                // مسافة علوية
                const SizedBox(
                  height: 10,
                ),

                // عنوان فرعي
                const Text(

                  'متابعة البلاغات والطلبات',

                  style: TextStyle(

                    // حجم الخط
                    fontSize: 22,

                    // سماكة الخط
                    fontWeight:
                        FontWeight.bold,

                    // لون النص
                    color:
                        AppColors.darkGreyText,

                    // نوع الخط
                    fontFamily:
                        'Cairo',
                  ),
                ),

                // مسافة بين العنوان والقائمة
                const SizedBox(
                  height: 20,
                ),

                // الاستماع المباشر للبلاغات من Firestore
                StreamBuilder<
                    List<
                        Map<String, dynamic>
                    >
                >(

                  // Stream الخاص ببلاغات المستخدم
                  stream:
                      reportService
                          .getMyReportsStream(),

                  builder:
                      (
                        context,
                        snapshot,
                      ) {

                    // أثناء تحميل البيانات
                    if (
                        snapshot.connectionState ==
                        ConnectionState.waiting
                    ) {

                      return const Center(

                        child:
                            CircularProgressIndicator(

                          // لون دائرة التحميل
                          color:
                              AppColors.primaryGreen,
                        ),
                      );
                    }

                    // إذا حدث خطأ أثناء تحميل البيانات
                    if (
                        snapshot.hasError
                    ) {

                      return const Center(

                        child: Text(

                          'فشل تحميل البلاغات',

                          style: TextStyle(

                            // لون النص
                            color: Colors.red,

                            // سماكة الخط
                            fontWeight:
                                FontWeight.bold,

                            // نوع الخط
                            fontFamily:
                                'Cairo',
                          ),
                        ),
                      );
                    }

                                        // الحصول على قائمة البلاغات من البيانات القادمة من Stream
                    final reports =
                        snapshot.data ?? [];

                    // التحقق إذا كانت القائمة فارغة
                    if (reports.isEmpty) {

                      return const Center(

                        child: Padding(

                          // مسافة من الأعلى
                          padding:
                              EdgeInsets.only(
                            top: 40,
                          ),

                          child: Text(

                            // رسالة عدم وجود بلاغات
                            'لا توجد بلاغات حتى الآن',

                            style: TextStyle(

                              // حجم الخط
                              fontSize: 16,

                              // لون النص
                              color: AppColors
                                  .darkGreyText,

                              // سماكة الخط
                              fontWeight:
                                  FontWeight.bold,

                              // نوع الخط
                              fontFamily:
                                  'Cairo',
                            ),
                          ),
                        ),
                      );
                    }

                    // عرض جميع البلاغات داخل Column
                    return Column(

                      children: reports.map(

                        (report) {

                          // حالة البلاغ
                          final status =
                              (report['status'] ??
                                      'underReview')
                                  .toString();

                          // عنوان البلاغ
                          final title =
                              (report['title'] ?? '')
                                  .toString();

                          // موقع البلاغ
                          final location =
                              (report['locationText'] ??
                                      '')
                                  .toString();

                          // وصف البلاغ
                          final description =
                              (report['description'] ??
                                      '')
                                  .toString();

                          // تاريخ إنشاء البلاغ
                          final createdAt =
                              report['createdAt'];

                          // رقم البلاغ
                          final reportId =
                              (report['id'] ?? '')
                                  .toString();

                          // التحقق إذا تم تقييم البلاغ
                          final isRated =
                              report['isRated'] ==
                                  true;

                          // التحقق إذا البلاغ يحتوي صورة
                          final hasImage =
                              report['hasImage'] ==
                                  true;

                          // رقم الصورة المرتبطة بالبلاغ
                          final reportImageId =
                              (report[
                                          'reportImageId'] ??
                                      '')
                                  .toString();

                          // إنشاء كرت البلاغ
                          return _reportCard(

                            // Context الحالي
                            context,

                            // الحالة بعد تحويلها للعربية
                            _formatStatus(
                              status,
                            ),

                            // لون الحالة
                            _statusColor(
                              status,
                            ),

                            // عنوان البلاغ
                            title,

                            // موقع البلاغ
                            location,

                            // وصف البلاغ
                            description,

                            // التاريخ بعد تنسيقه
                            _formatDate(
                              createdAt,
                            ),

                            // رقم البلاغ
                            reportId,

                            // هل تم تقييمه
                            isRated,

                            // هل يحتوي صورة
                            hasImage,

                            // رقم الصورة
                            reportImageId,
                          );
                        },

                      // تحويل البيانات إلى List
                      ).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // دالة تحويل حالة البلاغ إلى نص عربي
  String _formatStatus(
    String status,
  ) {

    // تحويل النص إلى أحرف صغيرة
    final normalized =
        status.toLowerCase();

    // إذا كان البلاغ قيد المراجعة أو الانتظار
    if (
        normalized == 'underreview' ||
        normalized == 'pending'
    ) {

      return 'قيد الانتظار';
    }

    // إذا كان البلاغ قيد المعالجة
    if (
        normalized == 'inprogress'
    ) {

      return 'قيد المعالجة';
    }

    // إذا تم حل البلاغ
    if (
        normalized == 'resolved'
    ) {

      return 'تم الحل';
    }

    // إذا تم رفض البلاغ
    if (
        normalized == 'rejected'
    ) {

      return 'مرفوض';
    }

    // إرجاع القيمة الأصلية إذا لم تتطابق مع أي حالة
    return status;
  }

  // دالة تحديد لون الحالة
  Color _statusColor(
    String status,
  ) {

    // تحويل النص إلى أحرف صغيرة
    final normalized =
        status.toLowerCase();

    // اللون الأخضر للبلاغات المحلولة
    if (
        normalized == 'resolved'
    ) {

      return AppColors
          .resolvedGreen;
    }

    // اللون الأزرق للبلاغات قيد المعالجة
    if (
        normalized == 'inprogress'
    ) {

      return AppColors
          .inProgressBlue;
    }

       // اللون البرتقالي للحالات قيد الانتظار
    return AppColors.pendingOrange;
  }

  // دالة تنسيق التاريخ القادم من Firestore
  String _formatDate(
    dynamic createdAt,
  ) {

    // التحقق أن القيمة Timestamp
    if (
        createdAt is Timestamp
    ) {

      // تحويل Timestamp إلى DateTime
      final date =
          createdAt.toDate();

      // إرجاع التاريخ بصيغة سنة-شهر-يوم
      return
          '${date.year}-${date.month}-${date.day}';
    }

    // إرجاع نص فارغ إذا لم يوجد تاريخ
    return '';
  }

  // دالة إنشاء كرت البلاغ
  Widget _reportCard(

    // Context الصفحة الحالية
    BuildContext context,

    // حالة البلاغ
    String status,

    // لون الحالة
    Color statusColor,

    // عنوان البلاغ
    String title,

    // موقع البلاغ
    String location,

    // وصف البلاغ
    String description,

    // تاريخ البلاغ
    String date,

    // رقم البلاغ
    String reportId,

    // هل تم تقييم البلاغ
    bool isRated,

    // هل يحتوي صورة
    bool hasImage,

    // رقم الصورة
    String reportImageId,
  ) {

    return GestureDetector(

      // عند الضغط على الكرت
      onTap: () {

        // الانتقال إلى صفحة تفاصيل البلاغ
        Navigator.push(

          context,

          MaterialPageRoute(

            builder:
                (context) =>

                    ResidentReportDetailsPage(

              // رقم البلاغ
              reportId: reportId,

              // حالة البلاغ
              status: status,

              // عنوان البلاغ
              title: title,

              // الموقع
              location: location,

              // الوصف
              description: description,

              // تاريخ الإرسال
              submittedDate: date,

              // هل تم التقييم
              isRated: isRated,

              // هل توجد صورة
              hasImage: hasImage,

              // رقم الصورة
              reportImageId:
                  reportImageId,
            ),
          ),
        );
      },

      child: Container(

        // جعل الكرت بعرض الشاشة
        width: double.infinity,

        // مسافة خارجية سفلية
        margin: const EdgeInsets.only(
          bottom: 18,
        ),

        // مسافات داخلية
        padding:
            const EdgeInsets.symmetric(

          horizontal: 16,

          vertical: 18,
        ),

        decoration: BoxDecoration(

          // لون الخلفية
          color:
              AppColors.lightCardGreen,

          // تدوير الزوايا
          borderRadius:
              BorderRadius.circular(
            22,
          ),
        ),

        child: Stack(

          children: [

            Padding(

              // ترك مساحة لأيقونة السهم
              padding:
                  const EdgeInsets.only(
                right: 28,
              ),

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  // عرض عنوان البلاغ
                  Text(

                    title,

                    style:
                        const TextStyle(

                      fontSize: 17,

                      fontWeight:
                          FontWeight.bold,

                      color: AppColors
                          .darkGreyText,

                      fontFamily:
                          'Cairo',
                    ),
                  ),

                  // مسافة بعد العنوان
                  const SizedBox(
                    height: 14,
                  ),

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

                      // مسافة صغيرة
                      const SizedBox(
                        width: 6,
                      ),

                      Expanded(

                        child: Text(

                          // نص الموقع
                          location,

                          style:
                              const TextStyle(

                            fontSize: 14,

                            color:
                                Colors.black87,

                            fontWeight:
                                FontWeight.w600,

                            fontFamily:
                                'Cairo',
                          ),
                        ),
                      ),
                    ],
                  ),

                  // مسافة بعد الموقع
                  const SizedBox(
                    height: 18,
                  ),

                  // عرض حالة البلاغ
                  Text(

                    status,

                    style: TextStyle(

                      // لون الحالة
                      color: statusColor,

                      // سماكة الخط
                      fontWeight:
                          FontWeight.bold,

                      // حجم الخط
                      fontSize: 14,

                      // نوع الخط
                      fontFamily:
                          'Cairo',
                    ),
                  ),
                ],
              ),
            ),

            // أيقونة السهم للانتقال للتفاصيل
            const Positioned(

              top: 0,

              right: 0,

              child: Icon(

                Icons
                    .arrow_forward_ios_rounded,

                size: 18,

                color: AppColors
                    .darkGreyText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}