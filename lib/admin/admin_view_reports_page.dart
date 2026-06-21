// استيراد مكتبة Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد مكتبة Flutter لبناء الواجهة
import 'package:flutter/material.dart';

// استيراد ألوان التطبيق
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط الموحد
import '../core/layout_config.dart';

// استيراد إطار الصفحة الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد خدمة إدارة البلاغات الخاصة بالمدير
import '../services/admin_report_service.dart';

// صفحة عرض جميع البلاغات للمدير
class AdminViewReportsPage extends StatelessWidget {

  // Constructor للصفحة
  const AdminViewReportsPage({super.key});

  @override
  Widget build(BuildContext context) {

    // إنشاء كائن من خدمة البلاغات
    final adminReportService = AdminReportService();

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
          'عرض البلاغات',

          // تنسيق العنوان
          style: TextStyle(
            color: AppColors.primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        // تطبيق التخطيط الموحد
        child: LayoutConfig.centerLayout(

          // الاستماع المباشر لتحديثات البلاغات
          child: StreamBuilder<List<Map<String, dynamic>>>(

            // Stream الخاص بجلب البلاغات
            stream: adminReportService.getAllReportsStream(),

            builder: (context, snapshot) {

              // أثناء تحميل البيانات
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {

                return const Center(

                  // مؤشر التحميل
                  child: CircularProgressIndicator(
                    color: AppColors.primaryGreen,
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
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                );
              }

              // الحصول على البيانات أو قائمة فارغة
              final reports = snapshot.data ?? [];

              // إذا لم توجد بلاغات
              if (reports.isEmpty) {

                return const Center(
                  child: Text(
                    'لا توجد بلاغات',

                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.darkGreyText,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                );
              }

              // عرض قائمة البلاغات
              return SingleChildScrollView(

                // الحواف الداخلية
                padding: const EdgeInsets.all(20),

                child: Center(

                  child: ConstrainedBox(

                    // تحديد أقصى عرض للمحتوى
                    constraints:
                        const BoxConstraints(maxWidth: 380),

                    child: Column(

                      // إنشاء بطاقة لكل بلاغ
                      children: reports.map((report) {

                        return _reportCard(report);

                      }).toList(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
    // إنشاء بطاقة لعرض بيانات البلاغ
  Widget _reportCard(Map<String, dynamic> report) {

    // استخراج عنوان البلاغ أو قيمة افتراضية
    final title =
        (report['title'] ?? 'بدون عنوان').toString();

    // استخراج وصف البلاغ أو قيمة افتراضية
    final description =
        (report['description'] ?? 'بدون وصف')
            .toString();

    // استخراج موقع البلاغ أو قيمة افتراضية
    final location =
        (report['locationText'] ?? 'بدون موقع')
            .toString();

    // استخراج حالة البلاغ
    final status =
        (report['status'] ?? 'unknown').toString();

    // استخراج تصنيف البلاغ
    final category =
        (report['category'] ?? 'general')
            .toString();

    // استخراج مستوى الأولوية
    final urgencyLevel =
        (report['urgencyLevel'] ?? 'Low')
            .toString();

    // استخراج عدد البلاغات المشابهة
    final similarReportsCount =
        report['similarReportsCount'] ?? 1;

    // استخراج معرف المواطن صاحب البلاغ
    final residentId =
        (report['residentId'] ?? '').toString();

    // استخراج تاريخ إنشاء البلاغ
    final createdAt = report['createdAt'];

    return Container(

      // جعل البطاقة بعرض كامل
      width: double.infinity,

      // هامش سفلي بين البطاقات
      margin: const EdgeInsets.only(bottom: 16),

      // حواف داخلية
      padding: const EdgeInsets.all(16),

      // تصميم البطاقة
      decoration: BoxDecoration(
        color: AppColors.lightCardGreen,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(

        // محاذاة العناصر للبداية
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // شارة حالة البلاغ
          _statusBadge(status),

          // مسافة
          const SizedBox(height: 12),

          // عنوان البلاغ
          Text(
            title,

            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreyText,
              fontFamily: 'Cairo',
            ),
          ),

          // مسافة
          const SizedBox(height: 8),

          // صف الموقع
          Row(
            children: [

              // أيقونة الموقع
              const Icon(
                Icons.location_on,
                size: 16,
                color: Colors.redAccent,
              ),

              // مسافة
              const SizedBox(width: 5),

              // نص الموقع
              Expanded(
                child: Text(
                  location,

                  style: const TextStyle(
                    color: AppColors.greyText,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ],
          ),

          // مسافة
          const SizedBox(height: 8),

          // عرض التصنيف
          Text(
            'التصنيف: $category',

            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
              fontFamily: 'Cairo',
            ),
          ),

          // مسافة
          const SizedBox(height: 6),

          // عرض مستوى الأولوية
          Text(
            'الأولوية: $urgencyLevel',

            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.red,
              fontFamily: 'Cairo',
            ),
          ),

                    // مسافة صغيرة
          const SizedBox(height: 4),

          // عرض عدد البلاغات المشابهة
          Text(
            'البلاغات المشابهة: $similarReportsCount',

            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
              fontFamily: 'Cairo',
            ),
          ),

          // مسافة
          const SizedBox(height: 10),

          // عرض وصف البلاغ
          Text(
            description,

            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Colors.black,
              fontFamily: 'Cairo',
            ),
          ),

          // مسافة
          const SizedBox(height: 12),

          // عرض معرف المواطن صاحب البلاغ
          Text(
            'معرف المواطن: $residentId',

            style: const TextStyle(
              fontSize: 12,
              color: AppColors.greyText,
              fontWeight: FontWeight.w600,
              fontFamily: 'Cairo',
            ),
          ),

          // مسافة
          const SizedBox(height: 4),

          // عرض تاريخ إنشاء البلاغ
          Text(
            'تاريخ الإنشاء: ${_formatDate(createdAt)}',

            style: const TextStyle(
              fontSize: 12,
              color: AppColors.greyText,
              fontWeight: FontWeight.w600,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  // إنشاء شارة حالة البلاغ
  Widget _statusBadge(String status) {

    // تحديد اللون المناسب للحالة
    final color = _statusColor(status);

    return Container(

      // حواف داخلية للشارة
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),

      // تنسيق الشارة
      decoration: BoxDecoration(

        // لون خلفية شفاف حسب الحالة
        color: color.withValues(alpha: 0.12),

        // تدوير الحواف
        borderRadius: BorderRadius.circular(8),
      ),

      child: Text(

        // نص الحالة
        status,

        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 13,
          fontFamily: 'Cairo',
        ),
      ),
    );
  }

  // تحديد لون الحالة
  Color _statusColor(String status) {

    // تحويل النص لأحرف صغيرة لتسهيل المقارنة
    final lowerStatus = status.toLowerCase();

    // إذا كانت الحالة محلولة أو مكتملة
    if (lowerStatus == 'resolved' ||
        lowerStatus == 'completed') {

      return AppColors.resolvedGreen;
    }

    // إذا كانت الحالة قيد المعالجة
    if (lowerStatus == 'inprogress' ||
        lowerStatus == 'in progress') {

      return AppColors.inProgressBlue;
    }

    // اللون الافتراضي للحالات الأخرى
    return AppColors.pendingOrange;
  }

  // تنسيق التاريخ القادم من Firestore
  String _formatDate(dynamic value) {

    // إذا كانت القيمة Timestamp
    if (value is Timestamp) {

      // تحويلها إلى DateTime
      final date = value.toDate();

      // إرجاع التاريخ بصيغة سنة-شهر-يوم
      return '${date.year}-${date.month}-${date.day}';
    }

    // في حال عدم وجود تاريخ صالح
    return 'غير معروف';
  }
}