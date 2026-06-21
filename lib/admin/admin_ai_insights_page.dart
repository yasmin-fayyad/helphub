// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان الموحدة في التطبيق
import '../core/app_colors.dart';

// استيراد نظام ضبط أبعاد وتوسيط الصفحات
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد المستخدم في الصفحات
import '../core/green_frame_page.dart';

// استيراد خدمة تحليلات الذكاء الاصطناعي
import '../services/admin_ai_insights_service.dart';

// صفحة عرض تحليلات الذكاء الاصطناعي للإدارة
class AdminAiInsightsPage extends StatelessWidget {

  // Constructor للصفحة
  const AdminAiInsightsPage({super.key});

  @override
  Widget build(BuildContext context) {

    // إنشاء كائن من خدمة التحليلات
    final service = AdminAiInsightsService();

    // الهيكل الرئيسي للصفحة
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

          icon: const Icon(
            Icons.arrow_back,

            color: Colors.black,
          ),

          // العودة للصفحة السابقة
          onPressed: () => Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(
          'تحليلات الذكاء الاصطناعي',

          style: TextStyle(

            color: AppColors.primaryGreen,

            fontWeight: FontWeight.bold,

            fontSize: 22,

            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة داخل الإطار الأخضر
      body: GreenFramePage(

        child: LayoutConfig.centerLayout(

          // الاستماع المباشر للبيانات القادمة من Firestore
          child: StreamBuilder<List<Map<String, dynamic>>>(

            // Stream التحليلات الذكية
            stream: service.getAiInsightReportsStream(),

            builder: (context, snapshot) {

              // أثناء تحميل البيانات
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {

                return const Center(

                  child: CircularProgressIndicator(

                    color: AppColors.primaryGreen,
                  ),
                );
              }

              // عند حدوث خطأ أثناء جلب البيانات
              if (snapshot.hasError) {

                return const Center(

                  child: Text(
                    'فشل تحميل التحليلات الذكية',

                    style: TextStyle(

                      color: Colors.red,

                      fontWeight: FontWeight.bold,

                      fontFamily: 'Cairo',
                    ),
                  ),
                );
              }

              // الحصول على البلاغات
              final reports = snapshot.data ?? [];

              // عدد البلاغات التي تم تصعيدها
              final escalatedCount =
                  service.countEscalatedReports(
                reports,
              );

              // عدد البلاغات التي تحتوي على نمط متكرر
              final patternCount =
                  service.countPatternDetectedReports(
                reports,
              );

              // إجمالي عدد التأكيدات
              final totalConfirmations =
                  service.totalConfirmations(
                reports,
              );

              // محتوى الصفحة القابل للتمرير
              return SingleChildScrollView(

                // مسافات داخلية
                padding: const EdgeInsets.all(20),

                child: Center(

                  child: ConstrainedBox(

                    // الحد الأقصى لعرض المحتوى
                    constraints:
                        const BoxConstraints(
                      maxWidth: 380,
                    ),

                    child: Column(

                      children: [

                        // أيقونة الذكاء الاصطناعي
                        const Icon(
                          Icons.auto_awesome,

                          size: 80,

                          color:
                              AppColors.primaryGreen,
                        ),

                        // مسافة عمودية
                        const SizedBox(height: 20),

                        // عنوان التقرير
                        const Text(
                          'تقرير التحليل الذكي',

                          textAlign:
                              TextAlign.center,

                          style: TextStyle(

                            fontSize: 23,

                            fontWeight:
                                FontWeight.bold,

                            color: AppColors
                                .darkGreyText,

                            fontFamily: 'Cairo',
                          ),
                        ),

                        // مسافة عمودية
                        const SizedBox(height: 8),

                        // وصف التقرير
                        const Text(
                          'تحليلات تعتمد على الذكاء الاصطناعي لاكتشاف الأنماط المتكررة وتصعيد الأولويات ومتابعة التأكيدات.',

                          textAlign:
                              TextAlign.center,

                          style: TextStyle(

                            fontSize: 14,

                            color:
                                AppColors.greyText,

                            height: 1.4,

                            fontFamily: 'Cairo',
                          ),
                        ),

                                                // مسافة عمودية بين الأقسام
                        const SizedBox(height: 25),

                        // صف يحتوي بطاقتي ملخص الإحصائيات
                        Row(
                          children: [

                            // البطاقة الأولى تتمدد لتأخذ نصف المساحة
                            Expanded(
                              child: _summaryCard(

                                // عنوان البطاقة
                                title:
                                    'الحالات المصعدة',

                                // عدد الحالات المصعدة
                                value:
                                    escalatedCount
                                        .toString(),

                                // أيقونة التصعيد
                                icon: Icons
                                    .priority_high,
                              ),
                            ),

                            // مسافة أفقية بين البطاقتين
                            const SizedBox(
                                width: 10),

                            // البطاقة الثانية تتمدد لتأخذ النصف الآخر
                            Expanded(
                              child: _summaryCard(

                                // عنوان البطاقة
                                title:
                                    'الأنماط المكتشفة',

                                // عدد الأنماط المكتشفة
                                value:
                                    patternCount
                                        .toString(),

                                // أيقونة الأنماط
                                icon:
                                    Icons.pattern,
                              ),
                            ),
                          ],
                        ),

                        // مسافة عمودية
                        const SizedBox(height: 10),

                        // بطاقة إجمالي التأكيدات
                        _summaryCard(

                          // عنوان البطاقة
                          title:
                              'إجمالي التأكيدات',

                          // قيمة عدد التأكيدات
                          value:
                              totalConfirmations
                                  .toString(),

                          // أيقونة التحقق
                          icon:
                              Icons.verified,
                        ),

                        // مسافة عمودية
                        const SizedBox(height: 25),

                        // في حال عدم وجود تقارير
                        if (reports.isEmpty)

                          // إضافة مسافة علوية للنص
                          const Padding(
                            padding:
                                EdgeInsets.only(
                              top: 30,
                            ),

                            child: Text(

                              // رسالة عدم وجود تقارير
                              'لا توجد تقارير تحليل ذكي حالياً',

                              textAlign:
                                  TextAlign.center,

                              style: TextStyle(

                                color: AppColors
                                    .darkGreyText,

                                fontWeight:
                                    FontWeight
                                        .bold,

                                fontFamily:
                                    'Cairo',
                              ),
                            ),
                          )

                        // في حال وجود تقارير
                        else

                          // عرض جميع التقارير
                          Column(

                            children: reports
                                .map(

                                  // تحويل كل تقرير إلى بطاقة عرض
                                  (report) =>
                                      _insightReportCard(
                                    report,
                                  ),
                                )

                                // تحويل النتائج إلى List Widgets
                                .toList(),
                          ),
                      ],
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

  // دالة إنشاء بطاقة ملخص إحصائية
  Widget _summaryCard({

    // عنوان البطاقة
    required String title,

    // القيمة المعروضة داخل البطاقة
    required String value,

    // الأيقونة المعروضة داخل البطاقة
    required IconData icon,
  }) {

    return Container(

      // عرض كامل للمساحة المتاحة
      width: double.infinity,

      // هوامش داخلية
      padding: const EdgeInsets.all(16),

      // تصميم البطاقة
      decoration: BoxDecoration(

        // لون الخلفية
        color: AppColors.lightCardGreen,

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(16),

        // إطار البطاقة
        border: Border.all(

          color: AppColors.primaryGreen
              .withValues(alpha: 0.25),
        ),
      ),

      child: Column(

        children: [

          // عرض الأيقونة
          Icon(
            icon,

            color: AppColors.primaryGreen,

            size: 30,
          ),

                    // مسافة عمودية بين الأيقونة والقيمة
          const SizedBox(height: 8),

          // عرض القيمة الإحصائية
          Text(
            value,

            style: const TextStyle(

              // حجم الخط
              fontSize: 24,

              // خط عريض
              fontWeight: FontWeight.bold,

              // اللون الأخضر الرئيسي
              color: AppColors.primaryGreen,

              // نوع الخط
              fontFamily: 'Cairo',
            ),
          ),

          // مسافة عمودية بين القيمة والعنوان
          const SizedBox(height: 4),

          // عرض عنوان البطاقة
          Text(
            title,

            // محاذاة النص للمنتصف
            textAlign: TextAlign.center,

            style: const TextStyle(

              // حجم الخط
              fontSize: 13,

              // خط عريض
              fontWeight: FontWeight.bold,

              // لون النص
              color: AppColors.darkGreyText,

              // نوع الخط
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  // دالة إنشاء بطاقة تقرير تحليل ذكي
  Widget _insightReportCard(

    // بيانات التقرير
    Map<String, dynamic> report,
  ) {

    // استخراج عنوان البلاغ أو قيمة افتراضية
    final title = _text(
      report['title'],
      'بلاغ بدون عنوان',
    );

    // استخراج الموقع أو قيمة افتراضية
    final location = _text(
      report['locationText'],
      'بدون موقع',
    );

    // استخراج التصنيف الذكي أو التصنيف العادي
    final category = _text(
      report['aiCategory'] ??
          report['category'],
      'عام',
    );

    // استخراج الأولوية الذكية أو الأولوية العادية
    final priority = _text(
      report['aiPriority'] ??
          report['priority'],
      'منخفضة',
    );

    // عدد البلاغات المشابهة
    final similarReportsCount =
        _number(
      report['similarReportsCount'],
    );

    // عدد التأكيدات
    final confirmationCount =
        _number(
      report['confirmationCount'],
    );

    // هل تم اكتشاف نمط متكرر؟
    final patternDetected =
        report['patternDetected'] == true;

    // هل تم تصعيد الأولوية؟
    final priorityEscalated =
        report['priorityEscalated'] == true;

    // سبب التصعيد
    final escalationReason = _text(
      report['escalationReason'],
      '',
    );

    // بطاقة التقرير
    return Container(

      // عرض كامل
      width: double.infinity,

      // هامش سفلي بين البطاقات
      margin:
          const EdgeInsets.only(bottom: 14),

      // هوامش داخلية
      padding: const EdgeInsets.all(16),

      // تصميم البطاقة
      decoration: BoxDecoration(

        // لون الخلفية
        color: AppColors.lightCardGreen,

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(16),
      ),

      child: Column(

        // محاذاة العناصر للبداية
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // صف يحتوي الأيقونة والعنوان
          Row(
            children: [

              // أيقونة التحليل
              const Icon(
                Icons.insights,

                color:
                    AppColors.primaryGreen,
              ),

              // مسافة أفقية
              const SizedBox(width: 8),

              // جعل العنوان يتمدد حسب المساحة
              Expanded(

                child: Text(
                  title,

                  style: const TextStyle(

                    // حجم الخط
                    fontSize: 17,

                    // خط عريض
                    fontWeight:
                        FontWeight.bold,

                    // لون النص
                    color: AppColors
                        .darkGreyText,

                    // نوع الخط
                    fontFamily:
                        'Cairo',
                  ),
                ),
              ),
            ],
          ),

                    // مسافة عمودية قبل معلومات التقرير
          const SizedBox(height: 10),

          // عرض موقع البلاغ
          _infoLine(
            'الموقع',
            location,
          ),

          // عرض التصنيف الذكي للبلاغ
          _infoLine(
            'التصنيف الذكي',
            category,
          ),

          // عرض مستوى الأولوية الذي حدده الذكاء الاصطناعي
          _infoLine(
            'الأولوية الذكية',
            priority,
          ),

          // عرض عدد البلاغات المشابهة
          _infoLine(
            'البلاغات المشابهة',
            similarReportsCount
                .toString(),
          ),

          // عرض عدد التأكيدات المرتبطة بالبلاغ
          _infoLine(
            'التأكيدات',
            confirmationCount
                .toString(),
          ),

          // مسافة عمودية قبل شارات الحالة
          const SizedBox(height: 8),

          // صف يحتوي على شارات التحليل الذكي
          Row(
            children: [

              // شارة توضح إذا تم اكتشاف نمط متكرر
              _statusChip(
                label: patternDetected
                    ? 'تم اكتشاف نمط'
                    : 'لا يوجد نمط',

                active:
                    patternDetected,
              ),

              // مسافة أفقية بين الشارتين
              const SizedBox(width: 8),

              // شارة توضح إذا تم تصعيد الأولوية
              _statusChip(
                label:
                    priorityEscalated
                        ? 'تم التصعيد'
                        : 'غير مصعد',

                active:
                    priorityEscalated,
              ),
            ],
          ),

          // عرض سبب التصعيد إذا كان موجوداً
          if (escalationReason
              .isNotEmpty) ...[

            // مسافة قبل النص
            const SizedBox(
                height: 10),

            // نص سبب التصعيد
            Text(
              escalationReason,

              style:
                  const TextStyle(

                // لون النص
                color:
                    AppColors.greyText,

                // حجم الخط
                fontSize: 13,

                // ارتفاع السطر
                height: 1.4,

                // سماكة الخط
                fontWeight:
                    FontWeight.w600,

                // نوع الخط
                fontFamily:
                    'Cairo',
              ),
            ),
          ],
        ],
      ),
    );
  }

  // دالة لعرض سطر معلومات (عنوان + قيمة)
  Widget _infoLine(
    String label,
    String value,
  ) {

    return Padding(

      // هامش سفلي بين الأسطر
      padding:
          const EdgeInsets.only(bottom: 5),

      child: RichText(

        text: TextSpan(

          // النمط الأساسي للنص
          style: const TextStyle(

            // حجم الخط
            fontSize: 14,

            // لون النص
            color:
                AppColors.darkGreyText,

            // نوع الخط
            fontFamily: 'Cairo',
          ),

          children: [

            // عنوان الحقل
            TextSpan(
              text: '$label: ',

              style: const TextStyle(
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            // قيمة الحقل
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  // دالة إنشاء شارة حالة
  Widget _statusChip({
    required String label,
    required bool active,
  }) {

    return Container(

      // هوامش داخلية
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),

      // تصميم الشارة
      decoration: BoxDecoration(

        // لون الخلفية حسب الحالة
        color: active
            ? AppColors.primaryGreen
                .withValues(
                    alpha: 0.18)
            : Colors.grey.withValues(
                alpha: 0.18),

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(20),
      ),
            // نص الشارة
      child: Text(
        label,

        style: TextStyle(

          // حجم الخط
          fontSize: 12,

          // سماكة الخط
          fontWeight:
              FontWeight.bold,

          // لون النص حسب حالة الشارة
          color: active
              ? AppColors.primaryGreen
              : Colors.grey,

          // نوع الخط
          fontFamily: 'Cairo',
        ),
      ),
    );
  }

  // دالة إرجاع نص آمن مع قيمة افتراضية
  String _text(
    dynamic value,
    String fallback,
  ) {

    // تحويل القيمة إلى نص وإزالة الفراغات
    final text =
        (value ?? '').toString().trim();

    // إذا كانت القيمة فارغة يتم إرجاع النص الافتراضي
    return text.isEmpty
        ? fallback
        : text;
  }

  // دالة تحويل أي قيمة رقمية إلى int
  int _number(dynamic value) {

    // إذا كانت القيمة int يتم إرجاعها مباشرة
    if (value is int) {
      return value;
    }

    // إذا كانت القيمة num يتم تحويلها إلى int
    if (value is num) {
      return value.toInt();
    }

    // القيمة الافتراضية عند عدم وجود رقم صالح
    return 0;
  }
}