// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ألوان المشروع المخصصة
import '../core/app_colors.dart';

// استيراد إعدادات توزيع وتوسيط المحتوى
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد المستخدم في الصفحات
import '../core/green_frame_page.dart';

// استيراد صفحة تفاصيل البلاغ للموظف
import 'employee_report_details.dart';

// استيراد صفحة الإعدادات
import '../settings/settings_page.dart';

// استيراد خدمة التعامل مع البلاغات
import '../services/report_service.dart';

// صفحة لوحة تحكم الموظف
class EmployeeDashboard extends StatelessWidget {

  // Constructor الخاص بالصفحة
  const EmployeeDashboard({super.key});

  @override
  Widget build(BuildContext context) {

    // إنشاء كائن من خدمة البلاغات
    final reportService = ReportService();

    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // شريط التطبيق العلوي
      appBar: AppBar(

        // لون خلفية AppBar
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
          'لوحة الموظف',

          style: TextStyle(
            color: AppColors.primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            fontFamily: 'Cairo',
          ),
        ),

        // أزرار يمين AppBar
        actions: [

          // زر الإعدادات
          IconButton(

            // أيقونة الإعدادات
            icon: const Icon(
              Icons.settings,
              color: AppColors.primaryGreen,
            ),

            // الانتقال إلى صفحة الإعدادات
            onPressed: () {

              Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (context) =>
                      const SettingsPage(

                    // تحديد دور المستخدم
                    role: 'employee',
                  ),
                ),
              );
            },
          ),
        ],
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        child: LayoutConfig.centerLayout(

          child: SingleChildScrollView(

            child: Center(

              child: ConstrainedBox(

                // تحديد أقصى عرض للواجهة
                constraints:
                    const BoxConstraints(
                  maxWidth: 360,
                ),

                child: Padding(

                  // الهوامش الداخلية
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),

                  child: Column(

                    // توسيط العناصر
                    crossAxisAlignment:
                        CrossAxisAlignment.center,

                    children: [

                      // مسافة علوية
                      const SizedBox(height: 5),

                      // عنوان القسم
                      const Text(
                        'البلاغات الواردة',

                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreyText,
                          fontFamily: 'Cairo',
                        ),
                      ),

                      // مسافة بين العنوان والقائمة
                      const SizedBox(height: 25),

                      // الاستماع المباشر للبلاغات من Firestore
                      StreamBuilder<
                          List<Map<String, dynamic>>>(

                        // جلب جميع البلاغات
                        stream: reportService
                            .getAllReportsStream(),

                        builder: (context, snapshot) {

                          // أثناء التحميل
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {

                            return const Center(

                              child:
                                  CircularProgressIndicator(

                                color:
                                    AppColors.primaryGreen,
                              ),
                            );
                          }

                          // في حال حدوث خطأ
                          if (snapshot.hasError) {

                            return const Center(

                              child: Text(
                                'فشل تحميل البلاغات',

                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight:
                                      FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            );
                          }
                                                    // الحصول على قائمة البلاغات القادمة من Firestore
                          final reports =
                              snapshot.data ?? [];

                          // إذا لم توجد أي بلاغات
                          if (reports.isEmpty) {

                            return const Center(

                              child: Padding(

                                // مسافة من الأعلى
                                padding:
                                    EdgeInsets.only(
                                  top: 40,
                                ),

                                child: Text(

                                  // رسالة عدم وجود بيانات
                                  'لا توجد بلاغات حالياً',

                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppColors
                                        .darkGreyText,
                                    fontWeight:
                                        FontWeight.bold,
                                    fontFamily:
                                        'Cairo',
                                  ),
                                ),
                              ),
                            );
                          }

                          // عرض جميع البلاغات داخل Column
                          return Column(

                            children:
                                reports.map((report) {

                              // رقم البلاغ
                              final reportId =
                                  (report['id'] ?? '')
                                      .toString();

                              // حالة البلاغ
                              final status =
                                  (report['status'] ??
                                          'underReview')
                                      .toString();

                              // عنوان البلاغ
                              final title =
                                  (report['title'] ??
                                          '')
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

                              // مسار الصورة المحلي إن وجد
                              final imagePath =
                                  (report['imagePath'] ??
                                          '')
                                      .toString();

                              // رابط الصورة من Firebase
                              final imageUrl =
                                  (report['imageUrl'] ??
                                          '')
                                      .toString();

                              // رقم الصورة داخل قاعدة البيانات
                              final reportImageId =
                                  (report['reportImageId'] ??
                                          '')
                                      .toString();

                              // مستوى الأولوية الناتج عن الذكاء الاصطناعي
                              final urgencyLevel =
                                  (report['aiPriority'] ??
                                              report[
                                                  'urgencyLevel'] ??
                                              report[
                                                  'priority'] ??
                                              'low')
                                          .toString();

                              // عدد البلاغات المشابهة
                              final similarReportsCount =
                                  (report['similarReportsCount'] ??
                                          0)
                                      as int;

                              // إنشاء بطاقة البلاغ
                              return _reportItem(

                                // Context الحالي
                                context,

                                // رقم البلاغ
                                reportId,

                                // الحالة بعد تحويلها للعربية
                                _formatStatus(
                                    status),

                                // لون الحالة
                                _statusColor(
                                    status),

                                // عنوان البلاغ
                                title,

                                // الموقع
                                location,

                                // الوصف
                                description,

                                // التصنيف الناتج عن الذكاء الاصطناعي
                                (report['aiCategory'] ??
                                            report[
                                                'category'] ??
                                            'general')
                                        .toString(),

                                // مستوى الخطورة أو الأولوية
                                urgencyLevel,

                                // عدد البلاغات المشابهة
                                similarReportsCount,

                                // مسار الصورة
                                imagePath,

                                // رابط الصورة
                                imageUrl,

                                // رقم الصورة
                                reportImageId,
                              );

                            }).toList(),
                          );
                        },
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

  // تحويل حالة البلاغ من الإنجليزية إلى العربية
String _formatStatus(String status) {

  // تحويل النص إلى أحرف صغيرة لتسهيل المقارنة
  final normalized =
      status.toLowerCase();

  // حالة قيد الانتظار
  if (normalized == 'underreview' ||
      normalized == 'pending') {

    return 'قيد الانتظار';
  }

  // حالة قيد المعالجة
  if (normalized == 'inprogress') {

    return 'قيد المعالجة';
  }

  // حالة تم الحل
  if (normalized == 'resolved') {

    return 'تم الحل';
  }

  // حالة مرفوض
  if (normalized == 'rejected') {

    return 'مرفوض';
  }

  // إرجاع الحالة الأصلية إذا لم يتم التعرف عليها
  return status;
}

// تحديد لون الحالة حسب قيمتها
Color _statusColor(String status) {

  // تحويل الحالة لأحرف صغيرة
  final normalized =
      status.toLowerCase();

  // اللون الأخضر للبلاغات المحلولة
  if (normalized == 'resolved') {

    return AppColors.resolvedGreen;
  }

  // اللون الأزرق للبلاغات قيد المعالجة
  if (normalized == 'inprogress') {

    return AppColors.inProgressBlue;
  }

  // اللون البرتقالي لباقي الحالات
  return AppColors.pendingOrange;
}

// إنشاء بطاقة بلاغ واحدة داخل القائمة
Widget _reportItem(

  // Context الصفحة
  BuildContext context,

  // رقم البلاغ
  String reportId,

  // حالة البلاغ
  String status,

  // لون الحالة
  Color statusColor,

  // عنوان البلاغ
  String title,

  // الموقع
  String location,

  // الوصف
  String description,

  // التصنيف
  String category,

  // مستوى الأولوية
  String urgencyLevel,

  // عدد البلاغات المشابهة
  int similarReportsCount,

  // مسار الصورة
  String imagePath,

  // رابط الصورة
  String imageUrl,

  // رقم الصورة
  String reportImageId,
) {

  return GestureDetector(

    // عند الضغط على البطاقة
    onTap: () {

      // الانتقال إلى صفحة تفاصيل البلاغ
      Navigator.push(

        context,

        MaterialPageRoute(

          builder: (context) =>
              EmployeeReportDetailsPage(

            // تمرير رقم البلاغ
            reportId: reportId,

            // تمرير الحالة
            status: status,

            // تمرير العنوان
            title: title,

            // تمرير الموقع
            location: location,

            // تمرير الوصف
            description: description,

            // تمرير التصنيف
            category: category,

            // تمرير مستوى الأولوية
            urgencyLevel: urgencyLevel,

            // تمرير عدد البلاغات المشابهة
            similarReportsCount:
                similarReportsCount,

            // تمرير مسار الصورة
            imagePath: imagePath,

            // تمرير رابط الصورة
            imageUrl: imageUrl,

            // تمرير رقم الصورة
            reportImageId: reportImageId,
          ),
        ),
      );
    },

    child: Container(

      // عرض البطاقة كامل الشاشة
      width: double.infinity,

      // مسافة أسفل البطاقة
      margin:
          const EdgeInsets.only(bottom: 18),

      // هوامش داخلية
      padding: const EdgeInsets.all(14),

      // تصميم البطاقة
      decoration: BoxDecoration(

        color: AppColors.lightCardGreen,

        borderRadius:
            BorderRadius.circular(10),
      ),

      child: Column(

        // محاذاة العناصر لليسار
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // شارة الحالة
          _statusBadge(
            status,
            statusColor,
          ),

          // مسافة
          const SizedBox(height: 10),

          // عنوان البلاغ
          Text(

            title,

            style: const TextStyle(
              fontWeight:
                  FontWeight.bold,
              fontSize: 17,
              color: Colors.black,
              fontFamily: 'Cairo',
            ),
          ),

                       // مسافة بين العنوان والموقع
            const SizedBox(height: 6),

            // صف يحتوي على أيقونة الموقع ونص الموقع
            Row(

              // محاذاة العناصر من الأعلى
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                // أيقونة الموقع
                const Icon(
                  Icons.location_on,
                  size: 16,
                  color: Colors.redAccent,
                ),

                // مسافة بين الأيقونة والنص
                const SizedBox(width: 4),

                // جعل النص يتمدد ضمن المساحة المتاحة
                Expanded(

                  child: Text(

                    // عرض موقع البلاغ
                    location,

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

            // مسافة بين الموقع والوصف
            const SizedBox(height: 8),

            // عرض وصف البلاغ
            Text(

              description,

              style: const TextStyle(
                fontSize: 14,
                color: Colors.black,
                fontWeight:
                    FontWeight.w600,
                height: 1.4,
                fontFamily: 'Cairo',
              ),
            ),

            // مسافة قبل النص السفلي
            const SizedBox(height: 14),

            // رسالة توضيحية للمستخدم
            const Align(

              // توسيط النص
              alignment: Alignment.center,

              child: Text(

                'اضغط لعرض تفاصيل البلاغ',

                style: TextStyle(
                  color:
                      AppColors.darkGreyText,
                  fontSize: 13,
                  fontWeight:
                      FontWeight.w600,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // إنشاء شارة الحالة الملونة
  Widget _statusBadge(

    // نص الحالة
    String text,

    // لون الحالة
    Color color,
  ) {

    return Container(

      // هوامش داخلية
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),

      // تصميم الشارة
      decoration: BoxDecoration(

        // لون الخلفية بشفافية خفيفة
        color:
            color.withValues(alpha: 0.12),

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(8),
      ),

      child: Text(

        // عرض نص الحالة
        text,

        style: TextStyle(

          // لون النص حسب الحالة
          color: color,

          // تنسيق الخط
          fontWeight:
              FontWeight.bold,

          fontSize: 12,

          fontFamily: 'Cairo',
        ),
      ),
    );
  }
}