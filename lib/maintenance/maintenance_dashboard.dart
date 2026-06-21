// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ألوان المشروع المخصصة
import '../core/app_colors.dart';

// استيراد إعدادات تنسيق الواجهة
import '../core/layout_config.dart';

// استيراد إطار التصميم الأخضر المستخدم في الصفحات
import '../core/green_frame_page.dart';

// استيراد صفحة تفاصيل المهمة
import 'task_details_page.dart';

// استيراد صفحة الإعدادات
import '../settings/settings_page.dart';

// استيراد خدمة التعامل مع البلاغات والمهام
import '../services/report_service.dart';

// الواجهة رقم 16: لوحة تحكم فريق الصيانة
class MaintenanceDashboard extends StatelessWidget {

  // Constructor للواجهة
  const MaintenanceDashboard({super.key});

  @override
  Widget build(BuildContext context) {

    // إنشاء كائن من خدمة البلاغات
    final reportService = ReportService();

    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor: AppColors.white,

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

            // لون الأيقونة
            color: Colors.black,
          ),

          // الرجوع للصفحة السابقة
          onPressed: () => Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(
          'لوحة الصيانة',

          style: TextStyle(

            // لون النص
            color: AppColors.primaryGreen,

            // جعل الخط عريض
            fontWeight: FontWeight.bold,

            // حجم الخط
            fontSize: 24,

            // نوع الخط
            fontFamily: 'Cairo',
          ),
        ),

        // الأزرار الموجودة في الجهة اليمنى
        actions: [

          // زر الإعدادات
          IconButton(

            // أيقونة الإعدادات
            icon: const Icon(
              Icons.settings,

              // لون الأيقونة
              color: AppColors.primaryGreen,
            ),

            onPressed: () {

              // الانتقال إلى صفحة إعدادات الصيانة
              Navigator.push(
                context,
                MaterialPageRoute(

                  builder: (context) =>
                      const SettingsPage(

                    // تحديد نوع المستخدم
                    role: 'maintenance',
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

                // تحديد أقصى عرض للمحتوى
                constraints:
                    const BoxConstraints(maxWidth: 360),

                child: Padding(

                  // هوامش داخلية
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),

                  child: Column(

                    // توسيط العناصر أفقياً
                    crossAxisAlignment:
                        CrossAxisAlignment.center,

                    children: [

                      // مسافة بسيطة من الأعلى
                      const SizedBox(height: 5),

                      // عنوان القسم
                      const Text(
                        'المهام المسندة إليك',

                        style: TextStyle(

                          // حجم الخط
                          fontSize: 22,

                          // سماكة الخط
                          fontWeight: FontWeight.bold,

                          // لون النص
                          color: AppColors.darkGreyText,

                          // نوع الخط
                          fontFamily: 'Cairo',
                        ),
                      ),

                      // مسافة بين العنوان والقائمة
                      const SizedBox(height: 25),

                      // StreamBuilder لمتابعة المهام بشكل مباشر من Firestore
                      StreamBuilder<
                          List<Map<String, dynamic>>>(

                        // Stream المهام المسندة لفريق الصيانة الحالي
                        stream: reportService
                            .getAssignedTasksStream(),

                        builder: (context, snapshot) {

                          // أثناء تحميل البيانات
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {

                            return const Center(

                              // دائرة تحميل
                              child:
                                  CircularProgressIndicator(

                                // لون دائرة التحميل
                                color: AppColors
                                    .primaryGreen,
                              ),
                            );
                          }
                                                    // في حال حدوث خطأ أثناء تحميل المهام
                          if (snapshot.hasError) {

                            return const Center(

                              child: Text(
                                'فشل تحميل المهام',

                                style: TextStyle(

                                  // لون نص الخطأ
                                  color: Colors.red,

                                  // جعل النص عريض
                                  fontWeight:
                                      FontWeight.bold,

                                  // نوع الخط
                                  fontFamily:
                                      'Cairo',
                                ),
                              ),
                            );
                          }

                          // جلب المهام من الـ Stream
                          // وإذا كانت فارغة يتم إنشاء List فارغة
                          final tasks =
                              snapshot.data ?? [];

                          // التحقق إذا لم توجد مهام
                          if (tasks.isEmpty) {

                            return const Center(

                              child: Padding(

                                // إضافة مسافة علوية
                                padding:
                                    EdgeInsets.only(
                                  top: 40,
                                ),

                                child: Text(
                                  'لا توجد مهام حالياً',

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

                          // عرض جميع المهام داخل Column
                          return Column(

                            children:
                                tasks.map((task) {

                              // استخراج رقم المهمة
                              final taskId =
                                  (task['id'] ?? '')
                                      .toString();

                              // استخراج رقم البلاغ المرتبط بالمهمة
                              final reportId =
                                  (task['reportId'] ??
                                          '')
                                      .toString();

                              // استخراج حالة المهمة
                              final status =
                                  (task['status'] ??
                                          'assigned')
                                      .toString();

                              // استخراج عنوان المهمة
                              final title =
                                  (task['title'] ??
                                          '')
                                      .toString();

                              // استخراج موقع المهمة
                              final location =
                                  (task['locationText'] ??
                                          '')
                                      .toString();

                              // استخراج وصف المهمة
                              final description =
                                  (task['description'] ??
                                          '')
                                      .toString();

                              // إنشاء بطاقة مهمة وعرض بياناتها
                              return _taskItem(
                                context,

                                // رقم المهمة
                                taskId,

                                // رقم البلاغ
                                reportId,

                                // الحالة بعد تنسيقها للعربية
                                _formatStatus(
                                    status),

                                // لون الحالة
                                _statusColor(
                                    status),

                                // العنوان
                                title,

                                // الموقع
                                location,

                                // الوصف
                                description,
                              );

                            // تحويل النتائج إلى List Widgets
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
    // تحويل حالة المهمة من الإنجليزية إلى العربية
  String _formatStatus(String status) {

    // تحويل النص إلى حروف صغيرة لتسهيل المقارنة
    final normalized =
        status.toLowerCase();

    // إذا كانت المهمة مسندة
    if (normalized == 'assigned') {
      return 'مُسندة';
    }

    // إذا كانت المهمة بانتظار المعالجة أو المراجعة
    if (normalized == 'pending' ||
        normalized == 'underreview') {
      return 'قيد الانتظار';
    }

    // إذا كانت المهمة قيد التنفيذ
    if (normalized == 'inprogress') {
      return 'قيد المعالجة';
    }

    // إذا كانت المهمة منتهية أو محلولة
    if (normalized == 'resolved' ||
        normalized == 'completed') {
      return 'تم الحل';
    }

    // إرجاع النص الأصلي إذا لم تنطبق أي حالة
    return status;
  }

  // تحديد لون الحالة حسب قيمة الـ Status
  Color _statusColor(String status) {

    // تحويل النص إلى حروف صغيرة للمقارنة
    final normalized =
        status.toLowerCase();

    // لون المهام المسندة
    if (normalized == 'assigned') {
      return Colors.purpleAccent;
    }

    // لون المهام قيد التنفيذ
    if (normalized == 'inprogress') {
      return AppColors.inProgressBlue;
    }

    // لون المهام المنجزة
    if (normalized == 'resolved' ||
        normalized == 'completed') {
      return AppColors.resolvedGreen;
    }

    // اللون الافتراضي للحالات الأخرى
    return AppColors.pendingOrange;
  }

  // Widget مسؤولة عن عرض بطاقة المهمة
  Widget _taskItem(

    // Context الصفحة الحالية
    BuildContext context,

    // رقم المهمة
    String taskId,

    // رقم البلاغ المرتبط بالمهمة
    String reportId,

    // حالة المهمة
    String status,

    // لون الحالة
    Color statusColor,

    // عنوان المهمة
    String title,

    // الموقع
    String location,

    // وصف المهمة
    String description,
  ) {

    return GestureDetector(

      // عند الضغط على البطاقة
      onTap: () {

        // الانتقال إلى صفحة تفاصيل المهمة
        Navigator.push(
          context,
          MaterialPageRoute(

            builder: (context) =>
                TaskDetailsPage(

              // تمرير رقم المهمة
              taskId: taskId,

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
            ),
          ),
        );
      },

      child: Container(

        // عرض البطاقة بكامل المساحة
        width: double.infinity,

        // مسافة أسفل البطاقة
        margin:
            const EdgeInsets.only(bottom: 18),

        // هوامش داخلية
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(

          // لون خلفية البطاقة
          color: AppColors.lightCardGreen,

          // تدوير الحواف
          borderRadius:
              BorderRadius.circular(10),
        ),

        child: Column(

          // محاذاة العناصر للبداية
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            // شارة الحالة (Assigned / In Progress / Completed)
            _statusBadge(
              status,
              statusColor,
            ),

            // مسافة بعد شارة الحالة
            const SizedBox(height: 10),

            // عنوان المهمة
            Text(
              title,

              style: const TextStyle(

                // خط عريض
                fontWeight:
                    FontWeight.bold,

                // حجم الخط
                fontSize: 17,

                // لون النص
                color: Colors.black,

                // نوع الخط
                fontFamily: 'Cairo',
              ),
            ),

            // مسافة بين العنوان والموقع
            const SizedBox(height: 6),

            // صف الموقع
            Row(

              // محاذاة العناصر من الأعلى
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                // أيقونة الموقع
                const Icon(
                  Icons.location_on,

                  // حجم الأيقونة
                  size: 16,

                  // لون الأيقونة
                  color: Colors.redAccent,
                ),
                                // مسافة صغيرة بين الأيقونة ونص الموقع
                const SizedBox(width: 4),

                // جعل نص الموقع يتمدد حسب المساحة المتوفرة
                Expanded(

                  child: Text(

                    // عرض الموقع
                    location,

                    style:
                        const TextStyle(

                      // حجم الخط
                      fontSize: 15,

                      // سماكة الخط
                      fontWeight:
                          FontWeight.w600,

                      // لون النص
                      color:
                          Colors.black,

                      // نوع الخط
                      fontFamily:
                          'Cairo',
                    ),
                  ),
                ),
              ],
            ),

            // مسافة بين الموقع والوصف
            const SizedBox(height: 8),

            // عرض وصف المهمة
            Text(

              // نص الوصف
              description,

              style: const TextStyle(

                // حجم الخط
                fontSize: 14,

                // لون النص
                color: Colors.black,

                // سماكة الخط
                fontWeight:
                    FontWeight.w600,

                // تباعد الأسطر
                height: 1.4,

                // نوع الخط
                fontFamily: 'Cairo',
              ),
            ),

            // مسافة بين الوصف والنص السفلي
            const SizedBox(height: 14),

            // محاذاة النص في المنتصف
            const Align(

              alignment: Alignment.center,

              child: Text(

                // رسالة للمستخدم
                'اضغط لعرض تفاصيل المهمة',

                style: TextStyle(

                  // لون النص
                  color:
                      AppColors.darkGreyText,

                  // حجم الخط
                  fontSize: 13,

                  // سماكة الخط
                  fontWeight:
                      FontWeight.w600,

                  // نوع الخط
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget لعرض شارة حالة المهمة
  Widget _statusBadge(

    // نص الحالة
    String text,

    // لون الحالة
    Color color,
  ) {

    return Container(

      // هوامش داخلية للشارة
      padding:
          const EdgeInsets.symmetric(

        // مسافة أفقية
        horizontal: 10,

        // مسافة عمودية
        vertical: 4,
      ),

      decoration: BoxDecoration(

        // لون الخلفية مع شفافية خفيفة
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

          // سماكة الخط
          fontWeight:
              FontWeight.bold,

          // حجم الخط
          fontSize: 12,

          // نوع الخط
          fontFamily: 'Cairo',
        ),
      ),
    );
  }
}