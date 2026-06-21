// استيراد Firestore للتعامل مع قاعدة البيانات
import 'notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد FirebaseAuth للتعامل مع المستخدم الحالي
import 'package:firebase_auth/firebase_auth.dart'
    as firebase_auth;

// Service مسؤول عن إدارة الإعلانات
class AnnouncementService {
final NotificationService notificationService =
    NotificationService();
  // كائن Firestore المستخدم للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // كائن FirebaseAuth المستخدم للوصول للمستخدم الحالي
  final firebase_auth.FirebaseAuth auth;

  // Constructor لإنشاء Service
  AnnouncementService({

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

  // دالة لإنشاء إعلان جديد
  Future<String> createAnnouncement({

    // عنوان الإعلان
    required String title,

    // وصف الإعلان
    required String description,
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
            'Admin must be logged in to create announcement.',
      );
    }

    // التحقق من أن عنوان الإعلان غير فارغ
    if (title.trim().isEmpty) {

      // رمي خطأ إذا كان العنوان فارغاً
      throw ArgumentError(
        'Announcement title cannot be empty.',
      );
    }

    // التحقق من أن وصف الإعلان غير فارغ
    if (description.trim().isEmpty) {

      // رمي خطأ إذا كان الوصف فارغاً
      throw ArgumentError(
        'Announcement description cannot be empty.',
      );
    }

    // إنشاء مستند جديد داخل Collection announcements
    final docRef =
        await firestore
            .collection('announcements')
            .add({

      // حفظ عنوان الإعلان بعد إزالة الفراغات
      'title': title.trim(),

      // حفظ وصف الإعلان
      'description': description.trim(),

      // حفظ المحتوى أيضاً بنفس الوصف
      'content': description.trim(),

      // حفظ UID المستخدم الذي أنشأ الإعلان
      'createdByUid': user.uid,

      // تحديد أن الإعلان مفعل
      'isActive': true,

      // حفظ تاريخ الإنشاء من السيرفر
      'createdAt':
          FieldValue.serverTimestamp(),

      // حفظ تاريخ آخر تحديث من السيرفر
      'updatedAt':
          FieldValue.serverTimestamp(),
          
    });
// جلب جميع المستخدمين
final users =
    await firestore
        .collection('users')
        .get();

// إرسال إشعار إعلان لكل مستخدم
for (final user in users.docs) {

  await notificationService
      .createNotification(
    title: title,
    message: description,
    userId: user.id,
    type: 'announcement',
    relatedId: docRef.id,
  );
}
    // إرجاع ID الإعلان الذي تم إنشاؤه
    return docRef.id;
  }

  ///////////////

  // Stream لجلب الإعلانات المفعلة فقط
  Stream<List<Map<String, dynamic>>>
      getActiveAnnouncementsStream() {

    // الاستماع المستمر لتغييرات Collection announcements
    return firestore
        .collection('announcements')
        .snapshots()
        .map((snapshot) {

      // تحويل المستندات إلى List
      final announcements =
          snapshot.docs.map((doc) {

        // جلب بيانات المستند
        final data = doc.data();

        // إضافة ID المستند داخل البيانات
        data['id'] = doc.id;

        // إرجاع البيانات
        return data;

      })

      // فلترة الإعلانات المفعلة فقط
      .where((announcement) {

        // التحقق أن الإعلان مفعل
        return announcement['isActive'] == true;
      })

      // تحويل النتائج إلى List
      .toList();

      // ترتيب الإعلانات من الأحدث إلى الأقدم
      announcements.sort((a, b) {

        // جلب تاريخ الإعلان الأول
        final aDate = a['createdAt'];

        // جلب تاريخ الإعلان الثاني
        final bDate = b['createdAt'];

        // التأكد أن التاريخين من نوع Timestamp
        if (aDate is Timestamp &&
            bDate is Timestamp) {

          // ترتيب تنازلي حسب التاريخ
          return bDate.compareTo(aDate);
        }

        // عدم تغيير الترتيب إذا لم تكن القيم صالحة
        return 0;
      });

      // إرجاع القائمة النهائية
      return announcements;
    });
  }

  ///////////////
}