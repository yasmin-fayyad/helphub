// استيراد مكتبة Flutter الخاصة ببناء الواجهات
import 'package:flutter/material.dart';

// استيراد ألوان التطبيق
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط العام
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد صفحة تسجيل الدخول
import '../login_page.dart';

// استيراد صفحة الإعدادات
import '../settings/settings_page.dart';

// استيراد صفحة إنشاء إعلان
import '../admin/create_announcement_page.dart';

// استيراد خدمة إحصائيات المدير
import '../services/admin_stats_service.dart';

// صفحة لوحة تحكم المدير
class AdminDashboard extends StatelessWidget {

  // Constructor
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {

    // إنشاء كائن خدمة الإحصائيات
    final adminStatsService = AdminStatsService();

    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // شريط التطبيق العلوي
      appBar: AppBar(

        // لون الخلفية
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

          // العودة للصفحة السابقة
          onPressed: () => Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(
          'لوحة المدير',

          style: TextStyle(

            // اللون الرئيسي
            color: AppColors.primaryGreen,

            // خط عريض
            fontWeight: FontWeight.bold,

            // حجم الخط
            fontSize: 22,

            // نوع الخط
            fontFamily: 'Cairo',
          ),
        ),

        // عناصر الجانب الأيمن
        actions: [

          // زر الإعدادات
          IconButton(

            icon: const Icon(
              Icons.settings,

              // لون الأيقونة
              color: AppColors.primaryGreen,
            ),

            onPressed: () {

              // الانتقال لصفحة الإعدادات
              Navigator.push(
                context,

                MaterialPageRoute(
                  builder: (context) =>
                      const SettingsPage(

                    // تحديد دور المستخدم كمدير
                    role: 'admin',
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
                    const BoxConstraints(
                  maxWidth: 360,
                ),

                child: Padding(

                  // هوامش داخلية
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),

                  child: FutureBuilder<
                      Map<String, int>>(

                    // جلب إحصائيات لوحة التحكم
                    future: adminStatsService
                        .getDashboardStats(),

                    builder: (
                      context,
                      snapshot,
                    ) {

                      // أثناء تحميل البيانات
                      if (snapshot
                              .connectionState ==
                          ConnectionState.waiting) {

                        return const Center(

                          child:
                              CircularProgressIndicator(

                            // لون مؤشر التحميل
                            color: AppColors
                                .primaryGreen,
                          ),
                        );
                      }

                      // عند حدوث خطأ
                      if (snapshot.hasError) {

                        return const Center(

                          child: Text(
                            'فشل تحميل الإحصائيات',

                            textAlign:
                                TextAlign.center,

                            style: TextStyle(

                              // لون الخط
                              color: Colors.red,

                              // خط عريض
                              fontWeight:
                                  FontWeight.bold,

                              // نوع الخط
                              fontFamily:
                                  'Cairo',
                            ),
                          ),
                        );
                      }

                                            // استخراج الإحصائيات أو إرجاع Map فارغة عند عدم وجود بيانات
                      final stats =
                          snapshot.data ?? {};

                      // نص معلومات المستخدمين
                      final usersContent =
                          '• المواطنين: ${stats['residents'] ?? 0}\n'
                          '• الموظفون: ${stats['employees'] ?? 0}\n'
                          '• الصيانة: ${stats['maintenance'] ?? 0}\n'
                          '• المدراء: ${stats['admins'] ?? 0}';

                      // نص معلومات البلاغات
                      final reportsContent =
                          '• قيد الانتظار: ${stats['pending'] ?? 0}\n'
                          '• مُسندة: ${stats['assigned'] ?? 0}\n'
                          '• قيد المعالجة: ${stats['inProgress'] ?? 0}\n'
                          '• تم الحل: ${stats['resolved'] ?? 0}';

                      // نص معلومات الإعلانات
                      final announcementsContent =
                          '• إجمالي الإعلانات: ${stats['announcements'] ?? 0}\n'
                          'إدارة ونشر الإعلانات';

                      // نص معلومات النظام
                      final systemContent =
                          '• المستخدمون: ${stats['totalUsers'] ?? 0}\n'
                          '• البلاغات: ${stats['totalReports'] ?? 0}\n'
                          'النظام يعمل';

                      // عرض محتوى لوحة المدير
                      return Column(
                        children: [

                          // الصف الأول من البطاقات
                          Row(
                            children: [

                              // بطاقة المستخدمين
                              Expanded(
                                child:
                                    _dashboardCard(
                                  title:
                                      'المستخدمون',

                                  content:
                                      usersContent,
                                ),
                              ),

                              // مسافة أفقية بين البطاقتين
                              const SizedBox(
                                  width: 10),

                              // بطاقة البلاغات
                              Expanded(
                                child:
                                    _dashboardCard(
                                  title:
                                      'البلاغات',

                                  content:
                                      reportsContent,
                                ),
                              ),
                            ],
                          ),

                          // مسافة عمودية
                          const SizedBox(
                              height: 10),

                          // الصف الثاني من البطاقات
                          Row(
                            children: [

                              // بطاقة الإعلانات
                              Expanded(
                                child:
                                    _dashboardCard(
                                  title:
                                      'الإعلانات',

                                  content:
                                      announcementsContent,

                                  // زر إنشاء إعلان جديد
                                  child: SizedBox(
                                    width: 95,
                                    height: 42,

                                    child:
                                        ElevatedButton(

                                      style:
                                          ElevatedButton
                                              .styleFrom(

                                        // لون الزر
                                        backgroundColor:
                                            AppColors
                                                .primaryGreen,

                                        // إزالة الظل
                                        elevation:
                                            0,

                                        // شكل الزر
                                        shape:
                                            RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(
                                                  25),
                                        ),

                                        // إزالة الهوامش الداخلية
                                        padding:
                                            EdgeInsets
                                                .zero,
                                      ),

                                      // عند الضغط على الزر
                                      onPressed:
                                          () {

                                        // الانتقال لصفحة إنشاء إعلان
                                        Navigator
                                            .push(
                                          context,

                                          MaterialPageRoute(
                                            builder:
                                                (
                                                  context,
                                                ) =>
                                                    const CreateAnnouncementPage(),
                                          ),
                                        );
                                      },
                                                                           // نص الزر
                                      child:
                                          const Text(
                                        'إنشاء إعلان',

                                        // توسيط النص
                                        textAlign:
                                            TextAlign
                                                .center,

                                        style:
                                            TextStyle(

                                          // حجم الخط
                                          fontSize:
                                              11,

                                          // لون النص
                                          color:
                                              Colors
                                                  .white,

                                          // سماكة الخط
                                          fontWeight:
                                              FontWeight
                                                  .w600,

                                          // نوع الخط
                                          fontFamily:
                                              'Cairo',
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // مسافة أفقية بين البطاقتين
                              const SizedBox(
                                  width: 10),

                              // بطاقة النظام
                              Expanded(
                                child:
                                    _dashboardCard(
                                  title:
                                      'النظام',

                                  content:
                                      systemContent,
                                ),
                              ),
                            ],
                          ),

                          // مسافة عمودية قبل زر تسجيل الخروج
                          const SizedBox(
                              height: 30),

                          // زر تسجيل الخروج
                          SizedBox(
                            width: 220,
                            height: 56,

                            child:
                                ElevatedButton.icon(

                              style:
                                  ElevatedButton
                                      .styleFrom(

                                // لون الزر
                                backgroundColor:
                                    Colors
                                        .redAccent,

                                // إزالة الظل
                                elevation: 0,

                                // شكل الزر
                                shape:
                                    RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                              18),
                                ),
                              ),

                              // عند الضغط على الزر
                              onPressed: () {

                                // العودة إلى صفحة تسجيل الدخول
                                // وحذف جميع الصفحات السابقة من المكدس
                                Navigator.of(
                                        context)
                                    .pushAndRemoveUntil(

                                  MaterialPageRoute(
                                    builder:
                                        (
                                          context,
                                        ) =>
                                            const LoginPage(),
                                  ),

                                  (route) =>
                                      false,
                                );
                              },

                              // أيقونة تسجيل الخروج
                              icon: const Icon(
                                Icons.logout,

                                color:
                                    Colors.white,
                              ),

                              // نص الزر
                              label:
                                  const Text(
                                'تسجيل الخروج',

                                style:
                                    TextStyle(

                                  // حجم الخط
                                  fontSize: 18,

                                  // لون النص
                                  color: Colors
                                      .white,

                                  // سماكة الخط
                                  fontWeight:
                                      FontWeight
                                          .bold,

                                  // نوع الخط
                                  fontFamily:
                                      'Cairo',
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

   // دالة إنشاء بطاقة إحصائية في لوحة المدير
  Widget _dashboardCard({

    // عنوان البطاقة
    required String title,

    // محتوى البطاقة
    required String content,

    // عنصر إضافي اختياري (مثل زر)
    Widget? child,
  }) {

    return Container(

      // ارتفاع البطاقة
      height: 280,

      // الهوامش الداخلية
      padding: const EdgeInsets.all(14),

      // تصميم البطاقة
      decoration: BoxDecoration(

        // لون الخلفية
        color: AppColors.lightCardGreen,

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(14),
      ),

      child: Column(

        // محاذاة العناصر للبداية
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // عنوان البطاقة
          Text(
            title,

            style: const TextStyle(

              // حجم الخط
              fontSize: 17,

              // سماكة الخط
              fontWeight: FontWeight.bold,

              // لون النص
              color: Colors.black,

              // نوع الخط
              fontFamily: 'Cairo',
            ),
          ),

          // مسافة بين العنوان والمحتوى
          const SizedBox(height: 18),

          // محتوى البطاقة
          Text(
            content,

            style: const TextStyle(

              // حجم الخط
              fontSize: 15,

              // سماكة الخط
              fontWeight: FontWeight.w600,

              // لون النص
              color: Colors.black,

              // ارتفاع السطر
              height: 1.5,

              // نوع الخط
              fontFamily: 'Cairo',
            ),
          ),

          // دفع العنصر الإضافي للأسفل
          const Spacer(),

          // عرض العنصر الإضافي إذا كان موجوداً
          if (child != null)

            Center(
              child: child,
            ),
        ],
      ),
    );
  }
}