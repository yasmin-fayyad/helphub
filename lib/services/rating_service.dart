// استيراد Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_service.dart';
// استيراد FirebaseAuth للتعامل مع المستخدم الحالي
import 'package:firebase_auth/firebase_auth.dart'
    as firebase_auth;

// Service مسؤول عن تقييم البلاغات والخدمات المنجزة
class RatingService {
final NotificationService notificationService =
    NotificationService();
  // كائن Firestore المستخدم للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // كائن FirebaseAuth المستخدم للوصول للمستخدم الحالي
  final firebase_auth.FirebaseAuth auth;

  // Constructor لإنشاء Service
  RatingService({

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

  // دالة لإضافة تقييم على بلاغ تم حله
  Future<void> rateReport({

    // ID البلاغ المراد تقييمه
    required String reportId,

    // قيمة التقييم
    required int rating,

    // تعليق اختياري
    String comment = '',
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
            'User must be logged in to rate a service.',
      );
    }

    // التحقق من أن Report ID غير فارغ
    if (reportId.trim().isEmpty) {

      // رمي خطأ إذا كان Report ID فارغاً
      throw ArgumentError(
        'Report ID cannot be empty.',
      );
    }

    // التحقق أن التقييم بين 1 و 5
    if (rating < 1 || rating > 5) {

      // رمي خطأ إذا كانت القيمة خارج النطاق المسموح
      throw ArgumentError(
        'Rating must be between 1 and 5.',
      );
    }

    // إنشاء مرجع للبلاغ المطلوب
    final reportRef =
        firestore
            .collection('reports')
            .doc(reportId);

    // جلب بيانات البلاغ
    final reportDoc =
        await reportRef.get();

    // التحقق من وجود البلاغ
    if (!reportDoc.exists) {

      // رمي خطأ إذا لم يكن البلاغ موجوداً
      throw ArgumentError(
        'Report does not exist.',
      );
    }

    // جلب بيانات البلاغ
    final reportData =
        reportDoc.data()!;

    // جلب صاحب البلاغ
    final residentId =
        (reportData['residentId'] ?? '')
            .toString();

    // جلب حالة البلاغ
    final status =
        (reportData['status'] ?? '')
            .toString()
            .toLowerCase();

    // التحقق أن المستخدم الحالي هو صاحب البلاغ
    if (residentId != user.uid) {

      // رمي Exception إذا حاول شخص آخر التقييم
      throw firebase_auth.FirebaseAuthException(

        // كود الخطأ
        code: 'not-report-owner',

        // رسالة الخطأ
        message:
            'Only the report owner can rate this service.',
      );
    }

    // التحقق أن البلاغ محلول أو مكتمل
    if (status != 'resolved' &&
        status != 'completed') {

      // رمي خطأ إذا لم يتم حل البلاغ بعد
      throw ArgumentError(
        'Only resolved reports can be rated.',
      );
    }

    // إنشاء مرجع التقييم باستخدام Report ID
    final ratingRef =
        firestore
            .collection('ratings')
            .doc(reportId);

    // جلب مستند التقييم
    final ratingDoc =
        await ratingRef.get();

    // التحقق إذا كان البلاغ مُقيماً سابقاً
    if (ratingDoc.exists) {

      // رمي خطأ لمنع التقييم أكثر من مرة
      throw ArgumentError(
        'This report has already been rated.',
      );
    }

    // إنشاء مستند التقييم داخل Collection ratings
    await ratingRef.set({

      // حفظ ID البلاغ
      'reportId': reportId,

      // حفظ ID صاحب البلاغ
      'residentId': user.uid,

      // حفظ قيمة التقييم
      'rating': rating,

      // حفظ التعليق
      'comment': comment.trim(),

      // حفظ تاريخ إنشاء التقييم
      'createdAt':
          FieldValue.serverTimestamp(),
    });

    // تحديث بيانات البلاغ بعد إضافة التقييم
    await reportRef.update({

      // حفظ التقييم داخل البلاغ
      'rating': rating,

      // حفظ تعليق التقييم
      'ratingComment':
          comment.trim(),

      // حفظ وقت التقييم
      'ratedAt':
          FieldValue.serverTimestamp(),

      // تحديد أن البلاغ تم تقييمه
      'isRated': true,

      // تحديث وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),
    });
    // جلب جميع الأدمنز
final admins =
    await firestore
        .collection('users')
        .where(
          'role',
          isEqualTo: 'admin',
        )
        .get();

// إرسال إشعار لكل أدمن
for (final admin in admins.docs) {

  await notificationService
      .createNotification(
    title: 'تقييم جديد',
    message:
        'تمت إضافة تقييم جديد بقيمة $rating نجوم',
    userId: admin.id,
    type: 'new_rating',
    relatedId: reportId,
  );
}
  }
}