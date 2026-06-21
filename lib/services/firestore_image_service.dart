// استيراد Uint8List للتعامل مع بيانات الصور بصيغة Bytes
import 'dart:typed_data';

// استيراد Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// Service مسؤول عن حفظ واسترجاع الصور من Firestore
class FirestoreImageService {

  // كائن Firestore المستخدم للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // Constructor لإنشاء Service
  FirestoreImageService({

    // السماح بتمرير Firestore مخصص عند الحاجة
    FirebaseFirestore? firestore,
  })

      // استخدام Firestore الممرر أو الافتراضي
      : firestore =
            firestore ??
            FirebaseFirestore.instance;

  // دالة لحفظ صورة مرتبطة ببلاغ
  Future<String> saveReportImage({

    // ID البلاغ المرتبط بالصورة
    required String reportId,

    // ID المستخدم الذي رفع الصورة
    required String userId,

    // بيانات الصورة بصيغة Bytes
    required Uint8List imageBytes,
  }) async {

    // التحقق من أن Report ID غير فارغ
    if (reportId.trim().isEmpty) {

      // رمي خطأ إذا كان Report ID فارغاً
      throw ArgumentError(
        'Report ID cannot be empty.',
      );
    }

    // التحقق من أن User ID غير فارغ
    if (userId.trim().isEmpty) {

      // رمي خطأ إذا كان User ID فارغاً
      throw ArgumentError(
        'User ID cannot be empty.',
      );
    }

    // التحقق من أن بيانات الصورة موجودة
    if (imageBytes.isEmpty) {

      // رمي خطأ إذا لم توجد بيانات صورة
      throw ArgumentError(
        'Image bytes cannot be empty.',
      );
    }

    // تعليق توضيحي بأن حجم مستند Firestore محدود
    // لذلك يجب إبقاء الصورة صغيرة الحجم

    // التحقق إذا تجاوز حجم الصورة الحد المسموح
    if (imageBytes.length >
        750 * 1024) {

      // رمي خطأ إذا كانت الصورة كبيرة جداً
      throw ArgumentError(

        // رسالة الخطأ
        'Image is too large. Please choose a smaller or lower quality image.',
      );
    }

    // إنشاء مستند جديد داخل Collection reportImages
    final docRef =
        await firestore
            .collection('reportImages')
            .add({

      // حفظ ID البلاغ
      'reportId': reportId,

      // حفظ ID المستخدم
      'userId': userId,

      // حفظ الصورة بصيغة Blob داخل Firestore
      'imageBytes':
          Blob(imageBytes),

      // تحديد نوع الملف
      'contentType':
          'image/jpeg',

      // حفظ تاريخ رفع الصورة
      'createdAt':
          FieldValue.serverTimestamp(),
    });

    // تحديث البلاغ المرتبط بالصورة
    await firestore
        .collection('reports')
        .doc(reportId)
        .set({

      // الإشارة إلى أن البلاغ يحتوي على صورة
      'hasImage': true,

      // حفظ ID الصورة المرتبطة بالبلاغ
      'reportImageId':
          docRef.id,

      // تحديث وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),

    // دمج البيانات الجديدة مع البيانات الموجودة
    }, SetOptions(merge: true));

    // إرجاع ID الصورة التي تم حفظها
    return docRef.id;
  }

  // دالة لاسترجاع بيانات الصورة بصيغة Bytes
  Future<Uint8List?> getReportImageBytes({

    // ID الصورة المطلوب جلبها
    required String imageId,
  }) async {

    // التحقق من أن Image ID غير فارغ
    if (imageId.trim().isEmpty) {

      // إرجاع null إذا كان المعرف فارغاً
      return null;
    }

    // جلب مستند الصورة من Collection reportImages
    final doc =
        await firestore
            .collection('reportImages')
            .doc(imageId)
            .get();

    // التحقق إذا لم يكن المستند موجوداً
    if (!doc.exists) {

      // إرجاع null عند عدم وجود الصورة
      return null;
    }

    // جلب بيانات المستند
    final data = doc.data();

    // التحقق من وجود البيانات
    if (data == null) {

      // إرجاع null إذا لم توجد بيانات
      return null;
    }

    // جلب بيانات الصورة المخزنة
    final imageBlob =
        data['imageBytes'];

    // التحقق أن البيانات من نوع Blob
    if (imageBlob is Blob) {

      // إرجاع الصورة بصيغة Bytes
      return imageBlob.bytes;
    }

    // إرجاع null إذا لم تكن البيانات بصيغة صحيحة
    return null;
  }
}