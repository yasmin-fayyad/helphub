// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ألوان المشروع
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط وتوسيط المحتوى
import '../core/layout_config.dart';

// استيراد الإطار الأخضر المستخدم في الصفحات
import '../core/green_frame_page.dart';

// استيراد صفحة إنشاء بلاغ
import 'create_report_page.dart';

// استيراد صفحة بلاغاتي
import 'my_reports_page.dart';

// استيراد صفحة الإشعارات
import 'notifications_page.dart';

// استيراد صفحة الإعدادات
import '../settings/settings_page.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// الواجهة رقم 4: الصفحة الرئيسية للمواطن
class WelcomePage extends StatefulWidget {

  // Constructor للصفحة
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() =>
      _WelcomePageState();
}

// State الخاص بالصفحة
class _WelcomePageState
    extends State<WelcomePage> {

  // متغير لمنع ظهور أكثر من Dialog بنفس الوقت
  bool _dialogShown = false;

  // متغير لتجاهل أول تحميل للإشعارات
  bool _firstLoadFinished = false;

  @override
  void initState() {

    // استدعاء initState الأساسي
    super.initState();

    // بدء الاستماع المباشر للإشعارات الخاصة بالمستخدم الحالي
    FirebaseFirestore.instance

        // الدخول إلى Collection الإشعارات
        .collection('notifications')

        // جلب إشعارات المستخدم الحالي فقط
        .where(
          'userId',
          isEqualTo:
              FirebaseAuth.instance.currentUser?.uid,
        )

        // ترتيب الإشعارات من الأحدث إلى الأقدم
        .orderBy(
          'createdAt',
          descending: true,
        )

        // إنشاء Stream مباشر للتحديثات
        .snapshots()

        // الاستماع لأي تغيير يحدث داخل Collection
        .listen((event) {

      // رسالة Debug للتأكد من وصول Snapshot جديد
      print("SNAPSHOT FIRED");

      // طباعة عدد المستندات الحالية
      print(
        "NEW EVENT => ${event.docs.length}",
      );

      // تجاهل أول تحميل للبيانات
      if (!_firstLoadFinished) {

        // اعتبار أن أول تحميل انتهى
        _firstLoadFinished = true;

        // الخروج وعدم إظهار Popup
        return;
      }

      // إذا لم يوجد تغييرات
      // أو الصفحة أُغلقت
      // أو يوجد Dialog ظاهر حالياً
      if (
          event.docChanges.isEmpty ||
          !mounted ||
          _dialogShown
      ) {
        return;
      }

      // أخذ أول تغيير حدث داخل Collection
      final change =
          event.docChanges.first;

      // التحقق أن التغيير عبارة عن إضافة مستند جديد
      if (
          change.type !=
          DocumentChangeType.added
      ) {
        return;
      }

      // استخراج بيانات الإشعار الجديد
      final data =
          change.doc.data();

      // التحقق من وجود بيانات
      if (data == null) return;

      // منع ظهور Dialog آخر أثناء عرض الحالي
      _dialogShown = true;

      // تأخير بسيط قبل إظهار Popup
      Future.delayed(

        // مدة التأخير
        const Duration(
          milliseconds: 300,
        ),

        // الكود الذي سينفذ بعد التأخير
        () {

          // التأكد أن الصفحة ما زالت موجودة
          if (!mounted) return;

          // رسائل Debug
          print("SHOWING POPUP");

          print(
            "POPUP SHOULD APPEAR NOW",
          );

          // عرض نافذة منبثقة للمستخدم
          showDialog(

            // سياق الصفحة الحالية
            context: context,

            // بناء نافذة الحوار
            builder: (_) => AlertDialog(

              // عنوان الإشعار
              title: Text(

                // استخدام عنوان الإشعار أو عنوان افتراضي
                data['title'] ??
                    'إشعار جديد',
              ),

              // محتوى الإشعار
              content: Text(

                // رسالة الإشعار
                data['message'] ?? '',
              ),

              // أزرار النافذة
              actions: [

                // زر الإغلاق
                TextButton(

                  // عند الضغط على الزر
                  onPressed: () {

                    // إغلاق Dialog
                    Navigator.pop(context);

                    // السماح بإظهار Dialog جديد لاحقاً
                    _dialogShown = false;
                  },

                  // نص الزر
                  child: const Text(
                    'موافق',
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {

    // بناء واجهة الصفحة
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

        // عنوان التطبيق
        title: const Text(

          'HelpHub',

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

        // أزرار يمين AppBar
        actions: [

          // زر الإعدادات
          IconButton(

            // أيقونة الإعدادات
            icon: const Icon(

              Icons.settings,

              color: AppColors.primaryGreen,
            ),

            onPressed: () {

              // الانتقال إلى صفحة الإعدادات
              Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (context) =>
                      const SettingsPage(
                    role: 'resident',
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

                // تحديد عرض أقصى للواجهة
                constraints: const BoxConstraints(
                  maxWidth: 330,
                ),

                child: Padding(

                  // الهوامش الداخلية
                  padding: const EdgeInsets.symmetric(

                    horizontal: 20,

                    vertical: 25,
                  ),

                  child: Column(

                    children: [

                      // فراغ علوي
                      const SizedBox(
                        height: 10,
                      ),

                      // رسالة الترحيب
                      const Text(

                        'مرحباً بك',

                        style: TextStyle(

                          fontSize: 28,

                          fontWeight: FontWeight.bold,

                          color: AppColors.darkGreyText,

                          fontFamily: 'Cairo',
                        ),
                      ),

                      // فراغ بعد العنوان
                      const SizedBox(
                        height: 40,
                      ),

                      // نص توضيحي للمستخدم
                      const Text(

                        'كيف يمكننا مساعدتك اليوم؟',

                        textAlign: TextAlign.center,

                        style: TextStyle(

                          fontSize: 16,

                          fontWeight: FontWeight.bold,

                          color: Colors.black,

                          fontFamily: 'Cairo',
                        ),
                      ),

                      // فراغ قبل البطاقات
                      const SizedBox(
                        height: 25,
                      ),

                      // بطاقة إنشاء بلاغ
                      _buildMenuCard(

                        context,

                        'إنشاء بلاغ',

                        'إرسال بلاغ جديد للجهة المختصة',

                        Icons.warning_amber_rounded,

                        const CreateReportPage(),
                      ),

                      // مسافة بين البطاقات
                      const SizedBox(
                        height: 15,
                      ),

                      // بطاقة بلاغاتي
                      _buildMenuCard(

                        context,

                        'بلاغاتي',

                        'عرض ومتابعة البلاغات الخاصة بك',

                        Icons.assignment_outlined,

                        const MyReportsPage(),
                      ),

                      // مسافة بين البطاقات
                      const SizedBox(
                        height: 15,
                      ),

                      // بطاقة الإشعارات
                      _buildMenuCard(

                        context,

                        'الإشعارات',

                        'عرض آخر التحديثات والتنبيهات',

                        Icons.notifications,

                        const NotificationsPage(),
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
  // دالة إنشاء بطاقة من القائمة الرئيسية
Widget _buildMenuCard(

  // سياق الصفحة الحالي
  BuildContext context,

  // عنوان البطاقة
  String title,

  // الوصف المختصر أسفل العنوان
  String subtitle,

  // الأيقونة المعروضة داخل البطاقة
  IconData icon,

  // الصفحة الهدف عند الضغط على البطاقة
  Widget targetPage,
) {

  // تحديد حجم البطاقة
  return SizedBox(

    // عرض البطاقة بكامل المساحة المتاحة
    width: double.infinity,

    // ارتفاع البطاقة
    height: 155,

    child: ElevatedButton(

      // تنسيق شكل البطاقة
      style: ElevatedButton.styleFrom(

        // لون الخلفية
        backgroundColor: AppColors.lightCardGreen,

        // اللون الافتراضي للعناصر الداخلية
        foregroundColor: Colors.black,

        // إزالة الظل
        elevation: 0,

        // المسافات الداخلية
        padding: const EdgeInsets.symmetric(

          horizontal: 20,

          vertical: 18,
        ),

        // تدوير الزوايا
        shape: RoundedRectangleBorder(

          borderRadius: BorderRadius.circular(10),
        ),
      ),

      // عند الضغط على البطاقة
      onPressed: () {

        // الانتقال للصفحة المطلوبة
        Navigator.push(

          context,

          MaterialPageRoute(

            builder: (context) => targetPage,
          ),
        );
      },

      // محتويات البطاقة
      child: Column(

        // توسيط العناصر عمودياً
        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          // عرض الأيقونة
          Icon(

            icon,

            // حجم الأيقونة
            size: 50,

            // لون الأيقونة
            color: Colors.black,
          ),

          // مسافة بعد الأيقونة
          const SizedBox(
            height: 10,
          ),

          // عنوان البطاقة
          Text(

            title,

            // توسيط النص
            textAlign: TextAlign.center,

            style: const TextStyle(

              // حجم الخط
              fontSize: 17,

              // جعل الخط عريض
              fontWeight: FontWeight.bold,

              // لون النص
              color: Colors.black,

              // نوع الخط
              fontFamily: 'Cairo',
            ),
          ),

          // مسافة بين العنوان والوصف
          const SizedBox(
            height: 8,
          ),

          // وصف البطاقة
          Text(

            subtitle,

            // توسيط النص
            textAlign: TextAlign.center,

            style: const TextStyle(

              // حجم الخط
              fontSize: 14,

              // لون النص
              color: AppColors.darkGreyText,

              // نوع الخط
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    ),
  );
}}