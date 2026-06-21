// استيراد مكتبة Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد Firebase Authentication مع اسم مختصر
import 'package:firebase_auth/firebase_auth.dart'
    as firebase_auth;

// كلاس مسؤول عن إدارة تفضيلات العمل لفريق الصيانة
class WorkPreferencesService {

  // كائن Firestore للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // كائن Authentication للوصول للمستخدم الحالي
  final firebase_auth.FirebaseAuth auth;

  // Constructor مع إمكانية تمرير كائنات مخصصة
  WorkPreferencesService({
    FirebaseFirestore? firestore,
    firebase_auth.FirebaseAuth? auth,
  })

      // استخدام Firestore الافتراضي
      : firestore =
            firestore ??
            FirebaseFirestore.instance,

        // استخدام FirebaseAuth الافتراضي
        auth =
            auth ??
            firebase_auth.FirebaseAuth.instance;

  // القيم الافتراضية لتفضيلات العمل
  Map<String, bool> defaultPreferences() {
    return {

      // استقبال الإشعارات مفعل افتراضياً
      'receiveNotifications': true,

      // متاح لاستقبال المهام افتراضياً
      'availableForTasks': true,
    };
  }

  // جلب تفضيلات العمل الحالية للمستخدم
  Future<Map<String, bool>>
      getPreferences() async {

    // جلب المستخدم الحالي
    final user = auth.currentUser;

    // التحقق من تسجيل الدخول
    if (user == null) {

      // رمي خطأ إذا لم يوجد مستخدم
      throw firebase_auth
          .FirebaseAuthException(
        code: 'not-logged-in',
        message:
            'User must be logged in to load work preferences.',
      );
    }

    // جلب بيانات المستخدم من Firestore
    final userDoc =
        await firestore
            .collection('users')
            .doc(user.uid)
            .get();

    // إذا لم يوجد مستند للمستخدم
    if (!userDoc.exists) {

      // إرجاع القيم الافتراضية
      return defaultPreferences();
    }

    // جلب البيانات
    final data =
        userDoc.data() ?? {};

    // جلب تفضيلات العمل المخزنة
    final storedPreferences =
        data['workPreferences'];

    // التحقق من صحة نوع البيانات
    if (storedPreferences is! Map) {

      // إرجاع القيم الافتراضية
      return defaultPreferences();
    }

    // إرجاع التفضيلات المخزنة
    return {

      // حالة استقبال الإشعارات
      'receiveNotifications':
          storedPreferences[
                      'receiveNotifications']
                  is bool
              ? storedPreferences[
                  'receiveNotifications']
              : true,

      // حالة استقبال المهام
      'availableForTasks':
          storedPreferences[
                      'availableForTasks']
                  is bool
              ? storedPreferences[
                  'availableForTasks']
              : true,
    };
  }

  // تحديث تفضيل معين
  Future<void> updatePreference({

    // اسم التفضيل
    required String key,

    // القيمة الجديدة
    required bool value,
  }) async {

    // جلب المستخدم الحالي
    final user = auth.currentUser;

    // التحقق من تسجيل الدخول
    if (user == null) {

      // رمي خطأ إذا لم يوجد مستخدم
      throw firebase_auth
          .FirebaseAuthException(
        code: 'not-logged-in',
        message:
            'User must be logged in to update work preferences.',
      );
    }

    // قائمة المفاتيح المسموح تعديلها
    const allowedKeys = [

      // استقبال الإشعارات
      'receiveNotifications',

      // التوفر لاستقبال المهام
      'availableForTasks',
    ];

    // التحقق من أن المفتاح صالح
    if (!allowedKeys.contains(key)) {

      // رمي خطأ إذا كان المفتاح غير صحيح
      throw ArgumentError(
        'Invalid work preference key.',
      );
    }

    // حفظ التعديل داخل Firestore
    await firestore
        .collection('users')
        .doc(user.uid)
        .set({

      // تحديث التفضيلات
      'workPreferences': {

        // حفظ المفتاح والقيمة الجديدة
        key: value,
      },

      // تسجيل وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),

    },

            // دمج البيانات مع البيانات الحالية
            SetOptions(
              merge: true,
            ));
  }
}