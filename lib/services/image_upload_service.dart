// استيراد Firebase Storage للتعامل مع رفع الملفات
import 'package:firebase_storage/firebase_storage.dart';

// استيراد Image Picker للتعامل مع الصور المختارة من الجهاز
import 'package:image_picker/image_picker.dart';

// Service مسؤول عن رفع الصور إلى Firebase Storage
class ImageUploadService {

  // كائن Firebase Storage المستخدم للتخزين
  final FirebaseStorage storage;

  // Constructor لإنشاء Service
  ImageUploadService({

    // السماح بتمرير Storage مخصص عند الحاجة
    FirebaseStorage? storage,
  })

      // استخدام Storage الممرر أو الافتراضي
      : storage =
            storage ??
            FirebaseStorage.instance;

  // دالة رفع صورة بلاغ جديد
  Future<String> uploadReportImage({

    // ملف الصورة المختار
    required XFile imageFile,

    // ID المستخدم
    required String userId,
  }) async {

    // قراءة الصورة وتحويلها إلى Bytes
    final bytes =
        await imageFile.readAsBytes();

    // إنشاء اسم ملف فريد اعتماداً على الوقت الحالي
    final fileName =
        DateTime.now()
            .millisecondsSinceEpoch
            .toString();

    // إنشاء مسار التخزين داخل Firebase Storage
    final ref = storage

        // الوصول إلى الجذر
        .ref()

        // الدخول إلى مجلد report_images
        .child('report_images')

        // إنشاء مجلد خاص بالمستخدم
        .child(userId)

        // إنشاء اسم الملف
        .child('$fileName.jpg');

    // رفع الصورة إلى Firebase Storage
    final uploadTask =
        await ref.putData(

      // بيانات الصورة
      bytes,

      // تحديد نوع الملف
      SettableMetadata(
        contentType: 'image/jpeg',
      ),
    );

    // إرجاع رابط تحميل الصورة
    return uploadTask.ref.getDownloadURL();
  }

  // دالة رفع صورة إكمال أو إنجاز المهمة
  Future<String> uploadCompletionImage({

    // ملف الصورة المختار
    required XFile imageFile,

    // ID المستخدم
    required String userId,
  }) async {

    // قراءة الصورة وتحويلها إلى Bytes
    final bytes =
        await imageFile.readAsBytes();

    // إنشاء اسم ملف فريد اعتماداً على الوقت الحالي
    final fileName =
        DateTime.now()
            .millisecondsSinceEpoch
            .toString();

    // إنشاء مسار التخزين الخاص بصور الإنجاز
    final ref = storage

        // الوصول إلى الجذر
        .ref()

        // الدخول إلى مجلد completion_images
        .child('completion_images')

        // إنشاء مجلد خاص بالمستخدم
        .child(userId)

        // إنشاء اسم الملف
        .child('$fileName.jpg');

    // رفع الصورة إلى Firebase Storage
    final uploadTask =
        await ref.putData(

      // بيانات الصورة
      bytes,

      // تحديد نوع الملف
      SettableMetadata(
        contentType: 'image/jpeg',
      ),
    );

    // إرجاع رابط تحميل الصورة بعد رفعها
    return uploadTask.ref.getDownloadURL();
  }
}