// استيراد مكتبة Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد Firebase Authentication وإعطاؤه اسم مختصر
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

// كلاس مسؤول عن إدارة طلبات الدعم الفني
class SupportService {

  // كائن Firestore للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // كائن Authentication للوصول للمستخدم الحالي
  final firebase_auth.FirebaseAuth auth;

  // Constructor مع إمكانية تمرير كائنات مخصصة للاختبار
  SupportService({
    FirebaseFirestore? firestore,
    firebase_auth.FirebaseAuth? auth,
  })

      // استخدام الكائن الممرر أو الافتراضي
      : firestore = firestore ?? FirebaseFirestore.instance,

        // استخدام كائن المصادقة الافتراضي
        auth = auth ?? firebase_auth.FirebaseAuth.instance;

  // دالة إنشاء تذكرة دعم جديدة
  Future<String> createSupportTicket({

    // دور المستخدم
    required String role,

    // نوع التذكرة
    required String category,

    // عنوان التذكرة
    required String subject,

    // محتوى الرسالة
    required String message,

    // بريد تواصل إضافي (اختياري)
    String contactEmail = '',
  }) async {

    // جلب المستخدم الحالي
    final user = auth.currentUser;

    // التحقق من وجود مستخدم مسجل دخول
    if (user == null) {

      // رمي استثناء في حال عدم تسجيل الدخول
      throw firebase_auth.FirebaseAuthException(
        code: 'not-logged-in',
        message: 'User must be logged in to contact support.',
      );
    }

    // التحقق من أن الدور غير فارغ
    if (role.trim().isEmpty) {

      // رمي خطأ إذا كان الدور فارغاً
      throw ArgumentError(
        'Role cannot be empty.',
      );
    }

    // التحقق من أن التصنيف غير فارغ
    if (category.trim().isEmpty) {

      // رمي خطأ إذا كان التصنيف فارغاً
      throw ArgumentError(
        'Category cannot be empty.',
      );
    }

    // التحقق من أن العنوان غير فارغ
    if (subject.trim().isEmpty) {

      // رمي خطأ إذا كان العنوان فارغاً
      throw ArgumentError(
        'Subject cannot be empty.',
      );
    }

    // التحقق من أن الرسالة غير فارغة
    if (message.trim().isEmpty) {

      // رمي خطأ إذا كانت الرسالة فارغة
      throw ArgumentError(
        'Message cannot be empty.',
      );
    }

    // إنشاء مستند جديد داخل Collection الدعم الفني
    final docRef =
        await firestore
            .collection('supportTickets')
            .add({

      // تخزين معرف المستخدم
      'userId': user.uid,

      // تخزين البريد الإلكتروني للمستخدم
      'userEmail': user.email ?? '',

      // تخزين الدور
      'role': role.trim(),

      // تخزين نوع التذكرة
      'category': category.trim(),

      // تخزين عنوان الرسالة
      'subject': subject.trim(),

      // تخزين محتوى الرسالة
      'message': message.trim(),

      // تخزين بريد التواصل الإضافي
      'contactEmail': contactEmail.trim(),

      // تعيين حالة التذكرة كمفتوحة
      'status': 'open',

      // تسجيل وقت الإنشاء
      'createdAt': FieldValue.serverTimestamp(),

      // تسجيل وقت آخر تحديث
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // إرجاع معرف التذكرة التي تم إنشاؤها
    return docRef.id;
  }
}