// استيراد مكتبة Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// كلاس مسؤول عن إدارة إعدادات النظام العامة
class SystemSettingsService {

  // كائن Firestore للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // Constructor مع إمكانية تمرير Firestore مخصص للاختبارات
  SystemSettingsService({
    FirebaseFirestore? firestore,
  })

      // استخدام Firestore الافتراضي إذا لم يتم تمرير واحد
      : firestore = firestore ?? FirebaseFirestore.instance;

  // اسم Collection الذي يحتوي إعدادات النظام
  static const String collectionName =
      'systemSettings';

  // اسم Document الرئيسي للإعدادات
  static const String documentId =
      'general';

  // الإعدادات الافتراضية للنظام
  Map<String, bool> defaultSettings() {
    return {

      // وضع الصيانة مغلق افتراضياً
      'maintenanceMode': false,

      // السماح بإنشاء بلاغات جديدة
      'allowNewReports': true,

      // السماح بإنشاء حسابات جديدة
      'allowNewRegistrations': true,
    };
  }

  // جلب إعدادات النظام الحالية
  Future<Map<String, bool>>
      getSystemSettings() async {

    // قراءة مستند الإعدادات من Firestore
    final doc = await firestore
        .collection(collectionName)
        .doc(documentId)
        .get();

    // تحميل القيم الافتراضية
    final defaults =
        defaultSettings();

    // إذا لم يكن المستند موجوداً
    if (!doc.exists) {

      // إرجاع الإعدادات الافتراضية
      return defaults;
    }

    // جلب بيانات المستند
    final data = doc.data() ?? {};

    // إرجاع الإعدادات مع التحقق من صحة نوع البيانات
    return {

      // حالة وضع الصيانة
      'maintenanceMode':
          data['maintenanceMode']
                  is bool
              ? data['maintenanceMode']
              : defaults[
                  'maintenanceMode']!,

      // السماح بإنشاء بلاغات جديدة
      'allowNewReports':
          data['allowNewReports']
                  is bool
              ? data[
                  'allowNewReports']
              : defaults[
                  'allowNewReports']!,

      // السماح بإنشاء حسابات جديدة
      'allowNewRegistrations':
          data['allowNewRegistrations']
                  is bool
              ? data[
                  'allowNewRegistrations']
              : defaults[
                  'allowNewRegistrations']!,
    };
  }

  // تحديث إعداد معين في النظام
  Future<void> updateSystemSetting({

    // اسم الإعداد
    required String key,

    // القيمة الجديدة
    required bool value,
  }) async {

    // قائمة الإعدادات المسموح تعديلها
    const allowedKeys = [
      'maintenanceMode',
      'allowNewReports',
      'allowNewRegistrations',
    ];

    // التحقق أن المفتاح موجود ضمن القائمة المسموحة
    if (!allowedKeys.contains(key)) {

      // رمي خطأ إذا كان المفتاح غير صالح
      throw ArgumentError(
        'Invalid system setting key.',
      );
    }

    // حفظ الإعداد الجديد في Firestore
    await firestore
        .collection(collectionName)
        .doc(documentId)
        .set({

      // تحديث قيمة الإعداد
      key: value,

      // تحديث وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),

    },

            // دمج البيانات مع البيانات الموجودة
            SetOptions(
              merge: true,
            ));
  }
}