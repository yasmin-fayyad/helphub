// استيراد مكتبة Flutter الأساسية
import 'package:flutter/material.dart';

// استيراد مكتبة Firebase الأساسية
import 'package:firebase_core/firebase_core.dart';

// استيراد إعدادات Firebase الخاصة بكل منصة
import 'firebase_options.dart';

// استيراد ملف الألوان المستخدم بالمشروع
import 'core/app_colors.dart';

// استيراد صفحة LogoPage التي ستظهر أول ما يفتح التطبيق
import 'logo_page.dart';

// استيراد مكتبة Firebase Messaging الخاصة بالإشعارات
import 'package:firebase_messaging/firebase_messaging.dart';

// استيراد Firestore لاستخدامه لاحقاً في حفظ Token الإشعارات
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد Firebase Authentication للوصول للمستخدم الحالي
import 'package:firebase_auth/firebase_auth.dart';

// استيراد مكتبة الإشعارات المحلية لإظهار الإشعار أثناء فتح التطبيق
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// إنشاء كائن مسؤول عن عرض الإشعارات المحلية داخل التطبيق
final FlutterLocalNotificationsPlugin localNotifications =
    FlutterLocalNotificationsPlugin();
// الدالة الرئيسية التي يبدأ منها تشغيل التطبيق
Future<void> main() async {

  // التأكد من تهيئة Flutter قبل استدعاء أي كود Async أو Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة وربط Firebase بالتطبيق
  await Firebase.initializeApp(

    // تحميل إعدادات Firebase المناسبة للمنصة الحالية
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // إعدادات الإشعارات الخاصة بنظام أندرويد
const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

// تهيئة مكتبة الإشعارات المحلية
await localNotifications.initialize(
  const InitializationSettings(
    android: androidSettings,
  ),
);
  // طلب صلاحية إرسال واستقبال الإشعارات من المستخدم
await FirebaseMessaging.instance.requestPermission(
  

  // السماح بإظهار التنبيهات
  alert: true,

  // السماح بإظهار شارة الإشعارات على أيقونة التطبيق
  badge: true,

  // السماح بتشغيل صوت عند وصول الإشعار
  sound: true,
);
// جلب FCM Token الخاص بالجهاز الحالي
String? token;

try {
  token = await FirebaseMessaging.instance.getToken();
  print("FCM Token: $token");
} catch (e) {
  print("FCM Error: $e");
}

// طباعة قيمة FCM Token داخل Debug Console للتأكد من إنشائه
print("FCM TOKEN = $token");

// التحقق من وجود مستخدم مسجل دخول حالياً ووجود Token صالح
if (FirebaseAuth.instance.currentUser != null &&
    token != null) {

  // حفظ FCM Token داخل وثيقة المستخدم في Firestore
  await FirebaseFirestore.instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .update({

    // تخزين Token الإشعارات الخاص بالجهاز
    'fcmToken': token,
  });
}
// الاستماع للإشعارات الواردة أثناء فتح التطبيق
FirebaseMessaging.onMessage.listen((RemoteMessage message) async {

  // طباعة عنوان الإشعار داخل الـ Console
  print(
    'Notification Received: ${message.notification?.title}',
  );

  // عرض الإشعار أعلى الشاشة أثناء تشغيل التطبيق
  await localNotifications.show(
    0,

    // عنوان الإشعار
    message.notification?.title ?? 'HelpHub',

    // نص الإشعار
    message.notification?.body ?? '',

    const NotificationDetails(
      android: AndroidNotificationDetails(
        'helphub_channel',

        'HelpHub Notifications',

        importance: Importance.max,

        priority: Priority.high,
      ),
    ),
  );
});

  // تشغيل التطبيق وفتح HelpHubApp
  runApp(const HelpHubApp());
}

// إنشاء التطبيق الرئيسي
class HelpHubApp extends StatelessWidget {

  // Constructor للتطبيق
  const HelpHubApp({super.key});

  @override

  // بناء واجهة التطبيق الرئيسية
  Widget build(BuildContext context) {

    // إنشاء MaterialApp الخاص بالتطبيق
    return MaterialApp(

      // إخفاء شريط Debug الموجود أثناء التطوير
      debugShowCheckedModeBanner: false,

      // اسم التطبيق
      title: 'HelpHub',

      // إعدادات الثيم العام للتطبيق
      theme: ThemeData(

        // تحديد اللون الأساسي للتطبيق
        primaryColor: AppColors.primaryGreen,

        // تحديد لون الخلفية الافتراضي للصفحات
        scaffoldBackgroundColor: AppColors.white,

        // تحديد الخط الافتراضي المستخدم بالتطبيق
        fontFamily: 'Cairo',

        // إعداد نظام الألوان العام
        colorScheme: ColorScheme.fromSeed(

          // اللون الأساسي الذي سيتم توليد نظام الألوان بناءً عليه
          seedColor: AppColors.primaryGreen,

          // تحديد اللون الأساسي بشكل مباشر
          primary: AppColors.primaryGreen,
        ),

        // تخصيص شكل النصوص الافتراضية
        textTheme: const TextTheme(

          // تنسيق النصوص الكبيرة
          bodyLarge: TextStyle(color: AppColors.darkGreyText),

          // تنسيق النصوص المتوسطة
          bodyMedium: TextStyle(color: AppColors.darkGreyText),
        ),

        // تخصيص شكل جميع ElevatedButton بالتطبيق
        elevatedButtonTheme: ElevatedButtonThemeData(

          // إنشاء التصميم الافتراضي للأزرار
          style: ElevatedButton.styleFrom(

            // لون خلفية الأزرار
            backgroundColor: AppColors.primaryGreen,

            // لون النصوص والأيقونات داخل الأزرار
            foregroundColor: Colors.white,

            // إضافة Padding عمودي داخل الأزرار
            padding: const EdgeInsets.symmetric(vertical: 15),

            // تحديد شكل حدود الأزرار
            shape: RoundedRectangleBorder(

              // جعل حواف الأزرار دائرية
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),

        // تخصيص شكل AppBar بجميع صفحات التطبيق
        appBarTheme: const AppBarTheme(

          // لون خلفية AppBar
          backgroundColor: AppColors.white,

          // إزالة الظل أسفل AppBar
          elevation: 0,

          // جعل العنوان بالمنتصف
          centerTitle: true,

          // تنسيق عنوان AppBar
          titleTextStyle: TextStyle(

            // لون العنوان
            color: AppColors.primaryGreen,

            // حجم الخط
            fontSize: 20,

            // جعل الخط عريض
            fontWeight: FontWeight.bold,

            // استخدام خط Cairo
            fontFamily: 'Cairo',
          ),

          // تنسيق الأيقونات داخل AppBar
          iconTheme: IconThemeData(

            // لون الأيقونات
            color: Colors.black,
          ),
        ),
      ),

      // الصفحة الأولى التي تظهر عند تشغيل التطبيق
      home: const LogoPage(),
    );
  }
}