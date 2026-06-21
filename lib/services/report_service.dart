// استيراد مكتبة Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد FirebaseAuth مع إعطاء اسم مختصر للمكتبة
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

// استيراد ملف الكلمات المفتاحية الخاصة بالتصنيف الذكي
import '../ai_keywords.dart';
import 'notification_service.dart';
// كلاس مسؤول عن إدارة البلاغات
class ReportService {
final NotificationService notificationService =
    NotificationService();
  // كائن Firestore المستخدم للتعامل مع قاعدة البيانات
  final FirebaseFirestore firestore;

  // كائن FirebaseAuth المستخدم للتعامل مع المستخدم الحالي
  final firebase_auth.FirebaseAuth auth;

  // Constructor لاستقبال الخدمات أو إنشاء القيم الافتراضية
  ReportService({

    // إمكانية تمرير Firestore من الخارج
    FirebaseFirestore? firestore,

    // إمكانية تمرير FirebaseAuth من الخارج
    firebase_auth.FirebaseAuth? auth,

  })

      // استخدام Firestore الافتراضي إذا لم يتم تمريره
      : firestore = firestore ?? FirebaseFirestore.instance,

        // استخدام FirebaseAuth الافتراضي إذا لم يتم تمريره
        auth = auth ?? firebase_auth.FirebaseAuth.instance;

  // دالة إنشاء بلاغ جديد وإرجاع معرفه
  Future<String> createReport({

    // عنوان البلاغ
    required String title,

    // وصف البلاغ
    required String description,

    // الموقع النصي للبلاغ
    required String locationText,

    // مسار الصورة المحلي إن وجد
    String imagePath = '',

    // رابط الصورة إن وجد
    String imageUrl = '',
  }) async {

    // جلب المستخدم الحالي المسجل دخوله
    final user = auth.currentUser;

    // التحقق من وجود مستخدم مسجل دخول
    if (user == null) {

      // رمي استثناء عند عدم تسجيل الدخول
      throw firebase_auth.FirebaseAuthException(

        // كود الخطأ
        code: 'not-logged-in',

        // رسالة الخطأ
        message: 'User must be logged in to create a report.',
      );
    }

    // حساب عدد البلاغات المشابهة
    final similarCount = await getSimilarReportsCount(

      // إرسال الوصف للمقارنة
      description: description,

      // إرسال الموقع للمقارنة
      locationText: locationText,
    );

    // تحديد التصنيف المناسب اعتماداً على الوصف
    final detectedCategory =
        detectCategory(description);

    // تعيين مستوى الخطورة الابتدائي
    String urgencyLevel = 'Low';

    // رفع الخطورة إلى Medium إذا كان عدد البلاغات المشابهة 3 أو أكثر
    if (similarCount >= 3) {

      // تحديث مستوى الخطورة
      urgencyLevel = 'Medium';
    }

    // رفع الخطورة إلى High إذا كان عدد البلاغات المشابهة 6 أو أكثر
    if (similarCount >= 6) {

      // تحديث مستوى الخطورة
      urgencyLevel = 'High';
    }

    // رفع الخطورة إلى Critical إذا كان عدد البلاغات المشابهة 10 أو أكثر
    if (similarCount >= 10) {

      // تحديث مستوى الخطورة
      urgencyLevel = 'Critical';
    }

    // إنشاء مستند جديد داخل Collection البلاغات
    final docRef =
        await firestore.collection('reports').add({

      // تخزين عنوان البلاغ بعد إزالة الفراغات
      'title': title.trim(),

      // تخزين وصف البلاغ بعد إزالة الفراغات
      'description': description.trim(),

      // تخزين الموقع بعد إزالة الفراغات
      'locationText': locationText.trim(),

      // تخزين مسار الصورة
      'imagePath': imagePath,

      // تخزين رابط الصورة
      'imageUrl': imageUrl,

      // تحديد أن البلاغ لا يحتوي صورة مرتبطة حالياً
      'hasImage': false,

      // تخزين معرف الصورة المرتبطة بالبلاغ
      'reportImageId': '',

      // تعيين حالة البلاغ الافتراضية
      'status': 'underReview',

      // تعيين أولوية البلاغ الافتراضية
      'priority': 'medium',

      // تخزين التصنيف المكتشف
      'category': detectedCategory,

      // تخزين معرف صاحب البلاغ
      'residentId': user.uid,

      // تخزين معرف الموظف المسند إليه البلاغ
      'assignedToEmployeeId': '',

      // تخزين معرف الفريق المسند إليه البلاغ
      'assignedToTeamId': '',

      // تخزين ملاحظات الموظف
      'employeeNotes': '',

      // تخزين تاريخ الإنشاء
      'createdAt': FieldValue.serverTimestamp(),

      // تخزين تاريخ آخر تعديل
      'updatedAt': FieldValue.serverTimestamp(),

      // تخزين عدد البلاغات المشابهة
      'similarReportsCount': similarCount,

      // تخزين مستوى الخطورة المحسوب
      'urgencyLevel': urgencyLevel,
      
    });// إنشاء إشعار جديد عند إضافة البلاغ
await notificationService
    .createNotification(
  title: 'تم إنشاء بلاغ جديد',
  message:
      'تم استلام البلاغ وسيتم مراجعته قريباً',
  userId: user.uid,
  type: 'new_report',
  relatedId: docRef.id,
);
    // إرجاع معرف البلاغ الجديد
    return docRef.id;
  }

  // دالة للتحقق إذا كان البلاغ مكرراً
  Future<bool> checkDuplicateReport({

    // وصف البلاغ الجديد
    required String description,

    // موقع البلاغ الجديد
    required String locationText,
  }) async {

    // جلب جميع البلاغات من قاعدة البيانات
    final reportsSnapshot =
        await firestore.collection('reports').get();

    // تحويل الوصف الجديد لصيغة موحدة للمقارنة
    final newDescription =
        description.toLowerCase().trim();

    // تنظيف الموقع الجديد للمقارنة
    final newLocation =
        locationText.trim();

    // المرور على جميع البلاغات الموجودة
    for (final doc in reportsSnapshot.docs) {

      // جلب بيانات البلاغ الحالي
      final data = doc.data();

      // استخراج الوصف القديم وتحويله لصيغة موحدة
      final oldDescription =
          (data['description'] ?? '')
              .toString()
              .toLowerCase();

      // استخراج حالة البلاغ الحالية
      final reportStatus =
          data['status'] ?? '';

      // تجاهل البلاغات التي تم حلها
      if (reportStatus == 'resolved') {

        // الانتقال للبلاغ التالي
        continue;
      }
          // استخراج الموقع القديم من البلاغ الحالي
      final oldLocation =
          (data['locationText'] ?? '')

              // تحويل القيمة إلى String
              .toString()

              // إزالة الفراغات الزائدة
              .trim();

      // أخذ أول 5 أحرف من الموقع الجديد إذا كان طويلاً بما يكفي
      final safeNewLocation =
          newLocation.length >= 5

              // استخراج أول 5 أحرف
              ? newLocation.substring(0, 5)

              // استخدام النص كاملاً إذا كان أقصر من 5 أحرف
              : newLocation;

      // أخذ أول 5 أحرف من الموقع القديم إذا كان طويلاً بما يكفي
      final safeOldLocation =
          oldLocation.length >= 5

              // استخراج أول 5 أحرف
              ? oldLocation.substring(0, 5)

              // استخدام النص كاملاً إذا كان أقصر من 5 أحرف
              : oldLocation;

      // التحقق إذا كان الموقعان متشابهين
      final sameLocation =

          // التحقق إذا كان الموقع القديم يحتوي جزءاً من الموقع الجديد
          oldLocation.contains(
            safeNewLocation,
          )

          // أو
          ||

          // التحقق إذا كان الموقع الجديد يحتوي جزءاً من الموقع القديم
          newLocation.contains(
            safeOldLocation,
          );

      // تقسيم الوصف القديم إلى كلمات منفصلة
      final oldWords =
          oldDescription.split(' ');

      // عداد الكلمات المتشابهة
      int matchCount = 0;

      // المرور على جميع الكلمات القديمة
      for (final word in oldWords) {

        // التحقق أن الكلمة أطول من 3 أحرف وموجودة داخل الوصف الجديد
        if (
            word.length > 3 &&
            newDescription.contains(word)
        ) {

          // زيادة عدد الكلمات المتشابهة
          matchCount++;
        }
      }

      // اعتبار الوصفين متشابهين إذا وُجدت كلمتان متشابهتان أو أكثر
      final similarDescription =
          matchCount >= 2;

      // التحقق إذا كان الموقع والوصف متشابهين
      if (sameLocation &&
          similarDescription) {

        // اعتبار البلاغ مكرراً
        return true;
      }
    }

    // عدم العثور على أي بلاغ مكرر
    return false;
  }

  // دالة تحديد تصنيف البلاغ اعتماداً على الكلمات المفتاحية
  String detectCategory(
    String description,
  ) {

    // تجهيز النص للمقارنة
    final text = description

        // تحويل النص لأحرف صغيرة
        .toLowerCase()

        // حذف "ال" لتسهيل المطابقة
        .replaceAll('ال', '')

        // توحيد التاء المربوطة
        .replaceAll('ة', 'ه');

    // المرور على جميع التصنيفات
    for (final entry in aiKeywords.entries) {

      // استخراج اسم التصنيف
      final category =
          entry.key;

      // استخراج الكلمات المفتاحية الخاصة بالتصنيف
      final keywords =
          entry.value;

      // المرور على الكلمات المفتاحية
      for (final keyword in keywords) {

        // التحقق إذا كان النص يحتوي الكلمة المفتاحية
        if (text.contains(
          keyword.toLowerCase(),
        )) {

          // إرجاع التصنيف المكتشف
          return category;
        }
      }
    }

    // إرجاع general إذا لم يتم العثور على تصنيف مناسب
    return 'general';
  }

  // دالة حساب عدد البلاغات المشابهة
  Future<int> getSimilarReportsCount({

    // وصف البلاغ الجديد
    required String description,

    // موقع البلاغ الجديد
    required String locationText,
  }) async {

    // جلب جميع البلاغات من قاعدة البيانات
    final reportsSnapshot =
        await firestore.collection('reports').get();

    // تجهيز الوصف الجديد للمقارنة
    final newDescription =
        description.toLowerCase().trim();

    // تجهيز الموقع الجديد للمقارنة
    final newLocation =
        locationText.trim();

    // عداد البلاغات المشابهة
    int similarCount = 0;

    // المرور على جميع البلاغات
    for (final doc in reportsSnapshot.docs) {

      // جلب بيانات البلاغ الحالي
      final data = doc.data();

      // استخراج الوصف القديم وتحويله لصيغة موحدة
      final oldDescription =
          (data['description'] ?? '')
              .toString()
              .toLowerCase();

      // استخراج حالة البلاغ
      final reportStatus =
          data['status'] ?? '';

      // تجاهل البلاغات المحلولة
      if (reportStatus == 'resolved') {

        // الانتقال للبلاغ التالي
        continue;
      }
        // استخراج الموقع القديم من البلاغ الحالي
    final oldLocation =
        (data['locationText'] ?? '')

            // تحويل القيمة إلى String
            .toString()

            // إزالة الفراغات الزائدة
            .trim();

    // أخذ أول 5 أحرف من الموقع الجديد للمقارنة
    final safeNewLocation =
        newLocation.length >= 5

            // استخراج أول 5 أحرف
            ? newLocation.substring(0, 5)

            // استخدام النص كاملاً إذا كان أقصر من 5 أحرف
            : newLocation;

    // أخذ أول 5 أحرف من الموقع القديم للمقارنة
    final safeOldLocation =
        oldLocation.length >= 5

            // استخراج أول 5 أحرف
            ? oldLocation.substring(0, 5)

            // استخدام النص كاملاً إذا كان أقصر من 5 أحرف
            : oldLocation;

    // التحقق إذا كان الموقعان متشابهين
    final sameLocation =

        // التحقق إذا كان الموقع القديم يحتوي جزءاً من الموقع الجديد
        oldLocation.contains(safeNewLocation)

        // أو
        ||

        // التحقق إذا كان الموقع الجديد يحتوي جزءاً من الموقع القديم
        newLocation.contains(safeOldLocation);

    // تقسيم الوصف القديم إلى كلمات منفصلة
    final oldWords =
        oldDescription.split(' ');

    // عداد الكلمات المتشابهة
    int matchCount = 0;

    // المرور على جميع الكلمات القديمة
    for (final word in oldWords) {

      // التحقق أن الكلمة أطول من 3 أحرف وموجودة داخل الوصف الجديد
      if (
          word.length > 3 &&
          newDescription.contains(word)
      ) {

        // زيادة عدد الكلمات المتشابهة
        matchCount++;
      }
    }

    // اعتبار الوصفين متشابهين إذا وُجدت كلمتان متشابهتان أو أكثر
    final similarDescription =
        matchCount >= 2;

    // التحقق إذا كان الموقع والوصف متشابهين
    if (sameLocation && similarDescription) {

      // زيادة عدد البلاغات المشابهة
      similarCount++;
    }
  }

  // إرجاع عدد البلاغات المشابهة مع احتساب البلاغ الحالي
  return similarCount + 1;

}

// دالة إرجاع Stream لبلاغات المستخدم الحالي فقط
Stream<List<Map<String, dynamic>>> getMyReportsStream() {

  // جلب المستخدم الحالي
  final user = auth.currentUser;

  // التحقق من وجود مستخدم مسجل دخول
  if (user == null) {

    // إرجاع قائمة فارغة
    return Stream.value([]);
  }

  // جلب بلاغات المستخدم الحالي فقط
  return firestore

      // الوصول إلى Collection البلاغات
      .collection('reports')

      // فلترة البلاغات حسب معرف المستخدم
      .where(
        'residentId',
        isEqualTo: user.uid,
      )

      // الاستماع للتحديثات المباشرة
      .snapshots()

      // تحويل البيانات للقائمة المطلوبة
      .map((snapshot) {
final reports =
    snapshot.docs.map((doc) {

  final data = doc.data();
  data['id'] = doc.id;
  return data;

}).toList();

reports.sort((a, b) {

  final aDate = a['createdAt'];
  final bDate = b['createdAt'];

  if (aDate is Timestamp &&
      bDate is Timestamp) {

    return bDate.compareTo(aDate);
  }

  return 0;
});

return reports;
    
  });
}

// دالة إرجاع جميع البلاغات
Stream<List<Map<String, dynamic>>> getAllReportsStream() {

  // جلب جميع البلاغات مع التحديث المباشر
 return firestore
    .collection('reports')
    .snapshots()
    .map((snapshot) {

  final reports =
      snapshot.docs.map((doc) {

    final data = doc.data();
    data['id'] = doc.id;

    return data;

  }).toList();

  reports.sort((a, b) {

    final aDate = a['createdAt'];
    final bDate = b['createdAt'];

    if (aDate is Timestamp &&
        bDate is Timestamp) {

      return bDate.compareTo(aDate);
    }

    return 0;
  });

  return reports;
});
  ;
}

// دالة تحديث حالة البلاغ
Future<void> updateReportStatus({

  // معرف البلاغ
  required String reportId,

  // الحالة الجديدة
  required String status,

  // ملاحظات الموظف
  String employeeNotes = '',
}) async {

  // جلب المستخدم الحالي
  final user = auth.currentUser;

  // التحقق من وجود مستخدم مسجل دخول
  if (user == null) {

    // رمي استثناء عند عدم تسجيل الدخول
    throw firebase_auth.FirebaseAuthException(
      code: 'not-logged-in',
      message: 'User must be logged in to update report status.',
    );
  }

  // التحقق من صحة معرف البلاغ
  if (reportId.trim().isEmpty) {

    // رمي خطأ إذا كان المعرف فارغاً
    throw ArgumentError(
      'Report ID cannot be empty.',
    );
  }

  // تحديث بيانات البلاغ
  await firestore
      .collection('reports')
      .doc(reportId)
      .update({

    // تحديث الحالة
    'status': status,

    // تحديث ملاحظات الموظف
    'employeeNotes':
        employeeNotes.trim(),

    // تخزين معرف الموظف الذي قام بالتحديث
    'assignedToEmployeeId':
        user.uid,

    // تحديث وقت آخر تعديل
    'updatedAt':
        FieldValue.serverTimestamp(),
  });
  // جلب بيانات البلاغ لمعرفة صاحبه
final reportDoc =
    await firestore
        .collection('reports')
        .doc(reportId)
        .get();

// استخراج معرف صاحب البلاغ
final residentId =
    reportDoc.data()?['residentId'] ?? '';

// إنشاء إشعار لصاحب البلاغ
await notificationService
    .createNotification(
  title: 'تم تحديث حالة البلاغ',
  message:
      'تم تغيير حالة البلاغ إلى $status',
  userId: residentId,
  type: 'report_status_update',
  relatedId: reportId,
);}

// دالة إسناد البلاغ لفريق الصيانة
Future<String> assignReportToMaintenance({

  // معرف البلاغ
  required String reportId,

  // عنوان البلاغ
  required String title,

  // وصف البلاغ
  required String description,

  // موقع البلاغ
  required String locationText,

  // معرف فريق الصيانة
  required String maintenanceTeamId,

  // أولوية البلاغ
  required String priority,

  // ملاحظات الموظف
  String employeeNotes = '',
}) async {

  // جلب المستخدم الحالي
  final user = auth.currentUser;

  // التحقق من وجود مستخدم مسجل دخول
  if (user == null) {

    // رمي استثناء عند عدم تسجيل الدخول
    throw firebase_auth.FirebaseAuthException(
      code: 'not-logged-in',
      message: 'User must be logged in to assign a report.',
    );
  }

  // التحقق من صحة معرف البلاغ
  if (reportId.trim().isEmpty) {

    // رمي خطأ إذا كان المعرف فارغاً
    throw ArgumentError(
      'Report ID cannot be empty.',
    );
  }

        // التحقق من اختيار فريق صيانة صالح
    if (maintenanceTeamId == 'select' ||
        maintenanceTeamId.trim().isEmpty) {

      // رمي خطأ إذا لم يتم اختيار فريق صيانة
      throw ArgumentError(
        'Maintenance team must be selected.',
      );
    }

    // إنشاء مهمة جديدة داخل Collection المهام
    final taskRef =
        await firestore.collection('tasks').add({

      // تخزين معرف البلاغ المرتبط بالمهمة
      'reportId': reportId,

      // تخزين عنوان البلاغ
      'title': title.trim(),

      // تخزين وصف البلاغ
      'description': description.trim(),

      // تخزين موقع البلاغ
      'locationText': locationText.trim(),

      // تخزين معرف فريق الصيانة
      'maintenanceTeamId': maintenanceTeamId,

      // تخزين معرف الفني المستلم للمهمة
      'assignedToUid': '',

      // تخزين أولوية المهمة
      'priority': priority,

      // تعيين حالة المهمة كمسندة
      'status': 'assigned',

      // تخزين ملاحظات الموظف
      'notes': employeeNotes.trim(),

      // تخزين معرف الموظف الذي أنشأ المهمة
      'createdByEmployeeId': user.uid,

      // تخزين وقت إنشاء المهمة
      'createdAt': FieldValue.serverTimestamp(),

      // تخزين وقت آخر تعديل
      'updatedAt': FieldValue.serverTimestamp(),

      // عدم وجود وقت إكمال حالياً
      'completedAt': null,
    });

    // تحديث بيانات البلاغ بعد إسناده للصيانة
    await firestore
        .collection('reports')
        .doc(reportId)
        .update({
          

      // تخزين معرف الفريق المسند إليه البلاغ
      'assignedToTeamId': maintenanceTeamId,

      // تخزين معرف الموظف الذي قام بالإسناد
      'assignedToEmployeeId': user.uid,

      // تحديث الأولوية
      'priority': priority,

      // تحديث الحالة إلى assigned
      'status': 'assigned',

      // تخزين ملاحظات الموظف
      'employeeNotes': employeeNotes.trim(),

      // تحديث وقت آخر تعديل
      'updatedAt': FieldValue.serverTimestamp(),
    });
// جلب جميع الموظفين التابعين للقسم المحدد
final employees =
    await firestore
        .collection('users')
        .where(
          'department',
          isEqualTo: maintenanceTeamId,
        )
        .get();

// المرور على جميع موظفي القسم
for (final employee in employees.docs) {

  // إنشاء إشعار لكل موظف
  await notificationService
    .createNotification(
  title: 'مهمة صيانة جديدة',
  message:
      'تم إسناد بلاغ جديد إلى قسمك',
  userId: employee.id,
  type: 'new_task',
  relatedId: reportId,
);}
    // إرجاع معرف المهمة الجديدة
    return taskRef.id;
  }

  // دالة إرجاع المهام المخصصة لفريق الصيانة الحالي
  Stream<List<Map<String, dynamic>>>
      getAssignedTasksStream() async* {

    // جلب المستخدم الحالي
    final user = auth.currentUser;

    // التحقق من وجود مستخدم مسجل دخول
    if (user == null) {

      // إرجاع قائمة فارغة
      yield [];

      // إنهاء الدالة
      return;
    }

    // جلب بيانات المستخدم الحالي
    final userDoc =
        await firestore
            .collection('users')
            .doc(user.uid)
            .get();

    // التحقق من وجود مستند المستخدم
    if (!userDoc.exists) {

      // إرجاع قائمة فارغة
      yield [];

      // إنهاء الدالة
      return;
    }

    // جلب بيانات المستخدم
    final userData =
        userDoc.data() ?? {};

    // استخراج القسم التابع له المستخدم
    final department =
        (userData['department'] ?? '')
            .toString()
            .trim();

    // التحقق من وجود قسم
    if (department.isEmpty) {

      // إرجاع قائمة فارغة
      yield [];

      // إنهاء الدالة
      return;
    }

    // إرجاع المهام التابعة لقسم الصيانة الحالي
    yield* firestore

        // الوصول إلى Collection المهام
        .collection('tasks')

        // فلترة المهام حسب القسم
        .where(
          'maintenanceTeamId',
          isEqualTo: department,
        )

        // الاستماع للتحديثات المباشرة
        .snapshots()

        // تحويل البيانات إلى List
        .map((snapshot) {

      return snapshot.docs

          // تحويل المستندات إلى Maps
          .map((doc) {

            // جلب بيانات المستند
            final data = doc.data();

            // إضافة معرف المستند داخل البيانات
            data['id'] = doc.id;

            // إرجاع البيانات
            return data;
          })

          // استبعاد المهام المكتملة أو المحلولة
          .where((task) {

            // استخراج حالة المهمة
            final status =
                (task['status'] ?? '')
                    .toString()
                    .toLowerCase();

            // إرجاع المهام غير المكتملة فقط
            return status != 'completed' &&
                status != 'resolved';
          })

          // تحويل النتيجة إلى List
          .toList();
    });
  }

  // دالة تأكيد وصول فريق الصيانة للموقع
  Future<void> confirmMaintenanceArrival({

    // معرف المهمة
    required String taskId,

    // معرف البلاغ
    required String reportId,

    // موقع الوصول
    String arrivalLocation = '',
  }) async {

    // جلب المستخدم الحالي
    final user = auth.currentUser;

    // التحقق من وجود مستخدم مسجل دخول
    if (user == null) {

      // رمي استثناء عند عدم تسجيل الدخول
      throw firebase_auth.FirebaseAuthException(
        code: 'not-logged-in',
        message: 'User must be logged in to confirm arrival.',
      );
    }

    // التحقق من صحة معرف المهمة
    if (taskId.trim().isEmpty) {

      // رمي خطأ إذا كان المعرف فارغاً
      throw ArgumentError(
        'Task ID cannot be empty.',
      );
    }

    // التحقق من صحة معرف البلاغ
    if (reportId.trim().isEmpty) {

      // رمي خطأ إذا كان المعرف فارغاً
      throw ArgumentError(
        'Report ID cannot be empty.',
      );
    }

    // تحديث بيانات المهمة بعد الوصول
    await firestore
        .collection('tasks')
        .doc(taskId)
        .update({

      // تحديث الحالة إلى قيد التنفيذ
      'status': 'inProgress',

      // تخزين معرف الفني الذي وصل
      'assignedToUid': user.uid,

      // تخزين موقع الوصول
      'arrivalLocation':
          arrivalLocation.trim(),

      // تخزين وقت تأكيد الوصول
      'arrivalConfirmedAt':
          FieldValue.serverTimestamp(),

      // تحديث وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),
    });

    // تحديث حالة البلاغ المرتبط
    await firestore
        .collection('reports')
        .doc(reportId)
        .update({

      // تحديث الحالة إلى قيد التنفيذ
      'status': 'inProgress',

      // تحديث وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),
          
    });
    final reportDoc =
    await firestore
        .collection('reports')
        .doc(reportId)
        .get();

final residentId =
    reportDoc.data()?['residentId'] ?? '';

await notificationService
    .createNotification(
  title: 'بدأت أعمال الصيانة',
  message:
      'فريق الصيانة وصل للموقع وبدأ معالجة البلاغ',
  userId: residentId,
  type: 'maintenance_started',
  relatedId: reportId,
);
  }

  // دالة إنهاء مهمة الصيانة
  Future<void> completeMaintenanceTask({

    // معرف المهمة
    required String taskId,

    // معرف البلاغ
    required String reportId,

    // مسار صورة الإنجاز
    String completionImagePath = '',
  }) async {

    // جلب المستخدم الحالي
    final user = auth.currentUser;

    // التحقق من وجود مستخدم مسجل دخول
    if (user == null) {

      // رمي استثناء عند عدم تسجيل الدخول
      throw firebase_auth.FirebaseAuthException(
        code: 'not-logged-in',
        message: 'User must be logged in to complete a task.',
      );
    }

    // التحقق من صحة معرف المهمة
    if (taskId.trim().isEmpty) {

      // رمي خطأ إذا كان المعرف فارغاً
      throw ArgumentError(
        'Task ID cannot be empty.',
      );
    }

    // التحقق من صحة معرف البلاغ
    if (reportId.trim().isEmpty) {

      // رمي خطأ إذا كان المعرف فارغاً
      throw ArgumentError(
        'Report ID cannot be empty.',
      );
    }

    // تحديث بيانات المهمة بعد الإنهاء
    await firestore
        .collection('tasks')
        .doc(taskId)
        .update({

      // تحديث الحالة إلى مكتملة
      'status': 'completed',

      // تخزين معرف الفني الذي أنهى المهمة
      'completedByUid': user.uid,

      // تخزين صورة الإنجاز
      'completionImagePath':
          completionImagePath.trim(),

      // تخزين وقت الإنهاء
      'completedAt':
          FieldValue.serverTimestamp(),

      // تحديث وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),
    });

    // تحديث البلاغ إلى محلول
    await firestore
        .collection('reports')
        .doc(reportId)
        .update({

      // تحديث الحالة إلى محلول
      'status': 'resolved',

      // تخزين وقت الحل
      'resolvedAt':
          FieldValue.serverTimestamp(),

      // تحديث وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),
    });
    // جلب بيانات البلاغ
final reportDoc =
    await firestore
        .collection('reports')
        .doc(reportId)
        .get();

// جلب صاحب البلاغ
final residentId =
    reportDoc.data()?['residentId'] ?? '';

// إنشاء إشعار إتمام البلاغ
await notificationService
    .createNotification(
  title: 'تم حل البلاغ',
  message:
      'تم الانتهاء من معالجة البلاغ الخاص بك',
  userId: residentId,
  type: 'report_resolved',
  relatedId: reportId,
);}
}