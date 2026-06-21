// استيراد Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد FirebaseAuth للتعامل مع المستخدم الحالي
import 'package:firebase_auth/firebase_auth.dart'
    as firebase_auth;

// Service مسؤول عن إدارة إعدادات الإشعارات
class NotificationSettingsService {

  // كائن Firestore المستخدم للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // كائن FirebaseAuth المستخدم للوصول للمستخدم الحالي
  final firebase_auth.FirebaseAuth auth;

  // Constructor لإنشاء Service
  NotificationSettingsService({

    // السماح بتمرير Firestore مخصص عند الحاجة
    FirebaseFirestore? firestore,

    // السماح بتمرير FirebaseAuth مخصص عند الحاجة
    firebase_auth.FirebaseAuth? auth,
  })

      // استخدام Firestore الممرر أو الافتراضي
      : firestore =
            firestore ??
            FirebaseFirestore.instance,

        // استخدام FirebaseAuth الممرر أو الافتراضي
        auth =
            auth ??
            firebase_auth.FirebaseAuth.instance;

  // قائمة المفاتيح المسموح حفظها داخل إعدادات الإشعارات
  static const List<String> allowedKeys = [

    // إشعارات تحديثات البلاغات
    'reportUpdates',

    // إشعارات الإعلانات
    'announcements',

    // إشعارات الرسائل
    'messages',

    // إشعارات إسناد المهام
    'taskAssignments',

    // إشعارات النظام
    'systemAlerts',
  ];

  // دالة لإرجاع الإعدادات الافتراضية حسب Role المستخدم
  Map<String, bool> defaultSettingsForRole(
    String role,
  ) {

    // التحقق إذا كان المستخدم Resident
    if (role == 'resident') {

      // إرجاع الإعدادات الافتراضية للمقيم
      return {
        'reportUpdates': true,
        'announcements': true,
        'messages': false,
        'taskAssignments': false,
        'systemAlerts': false,
      };
    }

    // التحقق إذا كان المستخدم Employee
    if (role == 'employee') {

      // إرجاع الإعدادات الافتراضية للموظف
      return {
        'reportUpdates': true,
        'announcements': true,
        'messages': false,
        'taskAssignments': true,
        'systemAlerts': false,
      };
    }

    // التحقق إذا كان المستخدم Maintenance
    if (role == 'maintenance') {

      // إرجاع الإعدادات الافتراضية لفني الصيانة
      return {
        'reportUpdates': true,
        'announcements': true,
        'messages': false,
        'taskAssignments': true,
        'systemAlerts': false,
      };
    }

    // التحقق إذا كان المستخدم Admin
    if (role == 'admin') {

      // إرجاع الإعدادات الافتراضية للمدير
      return {
        'reportUpdates': true,
        'announcements': true,
        'messages': false,
        'taskAssignments': false,
        'systemAlerts': true,
      };
    }

    // إرجاع إعدادات افتراضية لأي Role غير معروف
    return {
      'reportUpdates': true,
      'announcements': true,
      'messages': false,
      'taskAssignments': false,
      'systemAlerts': false,
    };
  }

  // دالة لجلب إعدادات الإشعارات للمستخدم الحالي
  Future<Map<String, bool>> getSettings({

    // Role المستخدم
    required String role,
  }) async {

    // جلب المستخدم الحالي
    final user = auth.currentUser;

    // التحقق من وجود مستخدم مسجل دخول
    if (user == null) {

      // رمي Exception إذا لم يكن هناك مستخدم
      throw firebase_auth.FirebaseAuthException(

        // كود الخطأ
        code: 'not-logged-in',

        // رسالة الخطأ
        message:
            'User must be logged in to load notification settings.',
      );
    }

    // جلب الإعدادات الافتراضية الخاصة بالدور الحالي
    final defaults =
        defaultSettingsForRole(role);

    // جلب مستند المستخدم من Firestore
    final userDoc =
        await firestore
            .collection('users')
            .doc(user.uid)
            .get();

    // التحقق إذا لم يكن المستند موجوداً
    if (!userDoc.exists) {

      // إرجاع الإعدادات الافتراضية
      return defaults;
    }

    // جلب بيانات المستخدم
    final data =
        userDoc.data() ?? {};

    // جلب إعدادات الإشعارات المخزنة
    final storedSettings =
        data['notificationSettings'];

    // التحقق أن البيانات من نوع Map
    if (storedSettings is! Map) {

      // إرجاع الإعدادات الافتراضية إذا لم تكن البيانات صحيحة
      return defaults;
    }

    // إنشاء نسخة من الإعدادات الافتراضية
    final result =
        Map<String, bool>.from(defaults);

    // المرور على جميع المفاتيح المسموح بها
    for (final key in allowedKeys) {

      // جلب القيمة المخزنة للمفتاح الحالي
      final value =
          storedSettings[key];

      // التحقق أن القيمة Boolean
      if (value is bool) {

        // استبدال القيمة الافتراضية بالقيمة المخزنة
        result[key] = value;
      }
    }

    // إرجاع الإعدادات النهائية
    return result;
  }

  // دالة لتحديث إعداد واحد من إعدادات الإشعارات
  Future<void> updateSetting({

    // اسم الإعداد
    required String key,

    // القيمة الجديدة
    required bool value,
  }) async {

    // جلب المستخدم الحالي
    final user = auth.currentUser;

    // التحقق من وجود مستخدم مسجل دخول
    if (user == null) {

      // رمي Exception عند عدم وجود مستخدم
      throw firebase_auth.FirebaseAuthException(

        // كود الخطأ
        code: 'not-logged-in',

        // رسالة الخطأ
        message:
            'User must be logged in to update notification settings.',
      );
    }

    // التحقق أن المفتاح مسموح
    if (!allowedKeys.contains(key)) {

      // رمي خطأ عند استخدام مفتاح غير معروف
      throw ArgumentError(
        'Invalid notification setting key.',
      );
    }

    // تحديث إعداد الإشعار داخل مستند المستخدم
    await firestore
        .collection('users')
        .doc(user.uid)
        .set({

      // حفظ إعدادات الإشعارات
      'notificationSettings': {

        // حفظ المفتاح والقيمة الجديدة
        key: value,
      },

      // تحديث وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),

    // دمج البيانات الجديدة مع البيانات الموجودة
    }, SetOptions(merge: true));
  }
}