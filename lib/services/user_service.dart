// استيراد مكتبة Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// كلاس مسؤول عن إدارة المستخدمين
class UserService {

  // كائن Firestore للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // Constructor مع إمكانية تمرير Firestore مخصص
  UserService({
    FirebaseFirestore? firestore,
  })

      // استخدام Firestore الافتراضي إذا لم يتم تمريره
      : firestore = firestore ?? FirebaseFirestore.instance;

  // جلب جميع المستخدمين بشكل مباشر (Realtime)
  Stream<List<Map<String, dynamic>>> getUsersStream() {

    return firestore
        .collection('users')
        .snapshots()
        .map((snapshot) {

      // تحويل كل Document إلى Map
      return snapshot.docs.map((doc) {

        // جلب بيانات المستخدم
        final data = doc.data();

        // إضافة معرف المستند داخل البيانات
        data['id'] = doc.id;

        // إرجاع البيانات
        return data;

      }).toList();
    });
  }

  // تحديث دور المستخدم والقسم الخاص به
  Future<void> updateUserRoleAndDepartment({

    // معرف المستخدم
    required String userId,

    // الدور الجديد
    required String role,

    // القسم (اختياري)
    String department = '',
  }) async {

    // التحقق من أن معرف المستخدم غير فارغ
    if (userId.trim().isEmpty) {
      throw ArgumentError(
        'User ID cannot be empty.',
      );
    }

    // قائمة الأدوار المسموح بها
    const allowedRoles = [
      'resident',
      'employee',
      'maintenance',
      'admin',
    ];

    // أقسام الصيانة المسموح بها
    const allowedDepartments = [
      'electrical',
      'water',
      'road',
    ];

    // التحقق من صحة الدور
    if (!allowedRoles.contains(role)) {
      throw ArgumentError(
        'Invalid role.',
      );
    }

    // إذا كان المستخدم من قسم الصيانة
    if (role == 'maintenance') {

      // التحقق من صحة القسم
      if (!allowedDepartments.contains(department)) {
        throw ArgumentError(
          'Invalid maintenance department.',
        );
      }
    }

    // تحديث بيانات المستخدم في Collection users
    await firestore
        .collection('users')
        .doc(userId)
        .update({

      // تحديث الدور
      'role': role,

      // حفظ القسم إذا كان المستخدم صيانة
      'department':
          role == 'maintenance'
              ? department
              : '',

      // تحديث وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),
    });

    // البحث عن المستخدم داخل Collection employees
    final employeeDoc =
        await firestore
            .collection('employees')
            .doc(userId)
            .get();

    // إذا كان موجوداً
    if (employeeDoc.exists) {

      // تحديث بياناته هناك أيضاً
      await firestore
          .collection('employees')
          .doc(userId)
          .update({

        // تحديث الدور
        'role': role,

        // تحديث القسم
        'departmentId':
            role == 'maintenance'
                ? department
                : '',

        // تحديث وقت آخر تعديل
        'updatedAt':
            FieldValue.serverTimestamp(),
      });
    }
  }

  // تعطيل حساب مستخدم
  Future<void> deactivateUser({
    required String userId,
  }) async {

    // التحقق من صحة المعرف
    if (userId.trim().isEmpty) {
      throw ArgumentError(
        'User ID cannot be empty.',
      );
    }

    // تعطيل المستخدم داخل users
    await firestore
        .collection('users')
        .doc(userId)
        .update({

      // جعل الحساب غير نشط
      'isActive': false,

      // تحديث وقت التعديل
      'updatedAt':
          FieldValue.serverTimestamp(),
    });

    // التحقق من وجود المستخدم داخل employees
    final employeeDoc =
        await firestore
            .collection('employees')
            .doc(userId)
            .get();

    // إذا كان موظفاً
    if (employeeDoc.exists) {

      // تعطيل حسابه الوظيفي أيضاً
      await firestore
          .collection('employees')
          .doc(userId)
          .update({

        // الحساب غير نشط
        'isActive': false,

        // غير متاح لاستقبال مهام
        'isAvailable': false,

        // وقت آخر تعديل
        'updatedAt':
            FieldValue.serverTimestamp(),
      });
    }
  }

  // إعادة تفعيل حساب مستخدم
  Future<void> activateUser({
    required String userId,
  }) async {

    // التحقق من صحة المعرف
    if (userId.trim().isEmpty) {
      throw ArgumentError(
        'User ID cannot be empty.',
      );
    }

    // تفعيل الحساب داخل users
    await firestore
        .collection('users')
        .doc(userId)
        .update({

      // تفعيل الحساب
      'isActive': true,

      // تحديث وقت التعديل
      'updatedAt':
          FieldValue.serverTimestamp(),
    });

    // البحث عن المستخدم داخل employees
    final employeeDoc =
        await firestore
            .collection('employees')
            .doc(userId)
            .get();

    // إذا كان موظفاً
    if (employeeDoc.exists) {

      // إعادة تفعيل الحساب الوظيفي
      await firestore
          .collection('employees')
          .doc(userId)
          .update({

        // الحساب فعال
        'isActive': true,

        // متاح لاستقبال المهام
        'isAvailable': true,

        // وقت آخر تعديل
        'updatedAt':
            FieldValue.serverTimestamp(),
      });
    }
  }

  // إنشاء سجل موظف جديد
  Future<void> createEmployee({

    // اسم الموظف
    required String fullName,

    // البريد الإلكتروني
    required String email,

    // الدور
    required String role,

    // المسمى الوظيفي
    required String jobTitle,

    // كلمة المرور المؤقتة
    required String temporaryPassword,
  }) async {

    // إضافة موظف جديد داخل Collection employees
    await firestore
        .collection('employees')
        .add({

      // الاسم الكامل
      'fullName': fullName,

      // البريد الإلكتروني
      'email': email,

      // الدور
      'role': role,

      // المسمى الوظيفي
      'jobTitle': jobTitle,

      // كلمة المرور المؤقتة
      'temporaryPassword':
          temporaryPassword,

      // يجب تغيير كلمة المرور عند أول تسجيل دخول
      'mustChangePassword': true,

      // وقت إنشاء السجل
      'createdAt':
          FieldValue.serverTimestamp(),
    });
  }
}