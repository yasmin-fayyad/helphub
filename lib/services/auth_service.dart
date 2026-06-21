// استيراد Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد FirebaseAuth للتعامل مع المستخدمين والمصادقة
import 'package:firebase_auth/firebase_auth.dart';

// استيراد Firebase Core لإنشاء Firebase App إضافي
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// استيراد إعدادات Firebase الخاصة بالمشروع
import '../firebase_options.dart';

// Service مسؤول عن تسجيل الدخول وإدارة الحسابات
class AuthService {

  // كائن FirebaseAuth المستخدم للمصادقة
  final FirebaseAuth auth;

  // كائن Firestore المستخدم للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // Constructor لإنشاء Service
  AuthService({

    // السماح بتمرير FirebaseAuth مخصص عند الحاجة
    FirebaseAuth? auth,

    // السماح بتمرير Firestore مخصص عند الحاجة
    FirebaseFirestore? firestore,
  })

      // استخدام FirebaseAuth الممرر أو الافتراضي
      : auth = auth ?? FirebaseAuth.instance,

        // استخدام Firestore الممرر أو الافتراضي
        firestore =
            firestore ??
            FirebaseFirestore.instance;

  // Getter لإرجاع المستخدم الحالي
  User? get currentUser => auth.currentUser;

  // دالة تسجيل حساب Resident جديد
  Future<void> registerResident({

    // الاسم الكامل للمستخدم
    required String fullName,

    // البريد الإلكتروني
    required String email,

    // كلمة المرور
    required String password,
  }) async {

    // إنشاء حساب جديد داخل Firebase Authentication
    final userCredential =
        await auth.createUserWithEmailAndPassword(

      // البريد الإلكتروني بعد إزالة الفراغات
      email: email.trim(),

      // كلمة المرور بعد إزالة الفراغات
      password: password.trim(),
    );

    // جلب المستخدم الذي تم إنشاؤه
    final user = userCredential.user;

    // التحقق أن المستخدم تم إنشاؤه بنجاح
    if (user == null) {

      // رمي Exception عند فشل الإنشاء
      throw FirebaseAuthException(

        // كود الخطأ
        code: 'user-not-created',

        // رسالة الخطأ
        message: 'User was not created.',
      );
    }

    // إنشاء مستند المستخدم داخل Collection users
    await firestore
        .collection('users')
        .doc(user.uid)
        .set({

      // حفظ اسم المستخدم
      'username': fullName.trim(),

      // حفظ الاسم الكامل
      'fullName': fullName.trim(),

      // حفظ البريد الإلكتروني بصيغة lowercase
      'email':
          email.trim().toLowerCase(),

      // تحديد Role المستخدم كمقيم
      'role': 'resident',

      // إنشاء حقل الهاتف فارغاً
      'phone': '',

      // إنشاء حقل القسم فارغاً
      'department': '',

      // إنشاء رابط الصورة الشخصية فارغاً
      'profileImageUrl': '',

      // تفعيل الحساب
      'isActive': true,

      // عدم إجبار المستخدم على تغيير كلمة المرور
      'mustChangePassword': false,

      // حفظ تاريخ الإنشاء من السيرفر
      'createdAt':
          FieldValue.serverTimestamp(),
    });
  }

  // دالة إنشاء حساب موظف أو صيانة أو مدير بواسطة Admin
  Future<String> createEmployeeAccountByAdmin({

    // الاسم الكامل
    required String fullName,

    // البريد الإلكتروني
    required String email,

    // Role الحساب
    required String role,

    // المسمى الوظيفي
    required String jobTitle,

    // القسم
    required String department,

    // كلمة المرور المؤقتة
    required String temporaryPassword,
  }) async {

    // قائمة الأدوار المسموح بها
    const allowedRoles = [

      // موظف
      'employee',

      // فني صيانة
      'maintenance',

      // مدير
      'admin',
    ];

    // الأقسام المسموحة لفني الصيانة
    const allowedDepartments = [

      // قسم الكهرباء
      'electrical',

      // قسم المياه
      'water',

      // قسم الطرق
      'road',
    ];

    // التحقق من صحة البيانات المدخلة
    if (fullName.trim().isEmpty ||
        email.trim().isEmpty ||
        jobTitle.trim().isEmpty ||
        temporaryPassword.trim().length < 6) {

      // رمي خطأ إذا كانت البيانات غير صحيحة
      throw ArgumentError(
        'Invalid employee data.',
      );
    }

    // التحقق أن الـ Role مسموح
    if (!allowedRoles.contains(role)) {

      // رمي خطأ عند وجود Role غير صالح
      throw ArgumentError(
        'Invalid employee role.',
      );
    }

    // التحقق من القسم إذا كان الحساب Maintenance
    if (role == 'maintenance' &&
        !allowedDepartments.contains(department)) {

      // رمي خطأ إذا كان القسم غير صالح
      throw ArgumentError(
        'Invalid maintenance department.',
      );
    }

    // إنشاء اسم فريد لـ Firebase App المؤقت
    final appName =
        'employeeCreationApp_${DateTime.now().millisecondsSinceEpoch}';

    // إنشاء Firebase App ثانوي مؤقت
    final secondaryApp =
        await Firebase.initializeApp(

      // اسم التطبيق المؤقت
      name: appName,

      // إعدادات Firebase الخاصة بالمشروع
      options:
          DefaultFirebaseOptions.currentPlatform,
    );

    try {

      // إنشاء FirebaseAuth خاص بالتطبيق الثانوي
      final secondaryAuth =
          FirebaseAuth.instanceFor(
        app: secondaryApp,
      );

            // إنشاء حساب جديد داخل Firebase Authentication الثانوي
      final userCredential =
          await secondaryAuth.createUserWithEmailAndPassword(

        // البريد الإلكتروني بعد إزالة الفراغات وتحويله لأحرف صغيرة
        email: email.trim().toLowerCase(),

        // كلمة المرور المؤقتة بعد إزالة الفراغات
        password: temporaryPassword.trim(),
      );

      // جلب المستخدم الذي تم إنشاؤه
      final employeeUser =
          userCredential.user;

      // التحقق من نجاح إنشاء الحساب
      if (employeeUser == null) {

        // رمي Exception عند فشل إنشاء الحساب
        throw FirebaseAuthException(

          // كود الخطأ
          code: 'employee-not-created',

          // رسالة الخطأ
          message:
              'Employee account was not created.',
        );
      }

      // إنشاء سجل المستخدم داخل Collection users
      await firestore
          .collection('users')
          .doc(employeeUser.uid)
          .set({

        // حفظ اسم المستخدم
        'username': fullName.trim(),

        // حفظ الاسم الكامل
        'fullName': fullName.trim(),

        // حفظ البريد الإلكتروني
        'email':
            email.trim().toLowerCase(),

        // حفظ Role الحساب
        'role': role,

        // إنشاء حقل الهاتف فارغاً
        'phone': '',

        // حفظ القسم فقط إذا كان الحساب Maintenance
        'department':
            role == 'maintenance'
                ? department
                : '',

        // حفظ المسمى الوظيفي
        'jobTitle':
            jobTitle.trim(),

        // إنشاء رابط صورة شخصية فارغ
        'profileImageUrl': '',

        // تفعيل الحساب
        'isActive': true,

        // إجبار المستخدم على تغيير كلمة المرور عند أول دخول
        'mustChangePassword': true,

        // حفظ UID المدير الذي أنشأ الحساب
        'createdBy':
            currentUser?.uid ?? '',

        // حفظ تاريخ الإنشاء
        'createdAt':
            FieldValue.serverTimestamp(),

        // حفظ تاريخ آخر تحديث
        'updatedAt':
            FieldValue.serverTimestamp(),
      });

      // إنشاء سجل إضافي داخل Collection employees
      await firestore
          .collection('employees')
          .doc(employeeUser.uid)
          .set({

        // حفظ UID المستخدم
        'userId': employeeUser.uid,

        // حفظ الاسم
        'name': fullName.trim(),

        // حفظ البريد الإلكتروني
        'email':
            email.trim().toLowerCase(),

        // حفظ الدور الوظيفي
        'role': role,

        // حفظ المسمى الوظيفي
        'jobTitle':
            jobTitle.trim(),

        // حفظ القسم إذا كان Maintenance
        'departmentId':
            role == 'maintenance'
                ? department
                : '',

        // اعتبار الموظف متاحاً بشكل افتراضي
        'isAvailable': true,

        // إجبار الموظف على تغيير كلمة المرور
        'mustChangePassword': true,

        // حفظ UID المدير الذي أنشأ الحساب
        'createdBy':
            currentUser?.uid ?? '',

        // حفظ تاريخ الإنشاء
        'createdAt':
            FieldValue.serverTimestamp(),

        // حفظ تاريخ آخر تحديث
        'updatedAt':
            FieldValue.serverTimestamp(),
      });

      // تسجيل الخروج من الحساب المؤقت
      await secondaryAuth.signOut();

      // إرجاع UID الحساب الجديد
      return employeeUser.uid;

    } finally {

      // حذف Firebase App المؤقت بعد انتهاء العملية
      await secondaryApp.delete();
    }
  }

  // دالة تسجيل الدخول وإرجاع Role المستخدم
  Future<String> loginAndGetRole({

    // البريد الإلكتروني
    required String email,

    // كلمة المرور
    required String password,
  }) async {

    // محاولة تسجيل الدخول
    final userCredential =
        await auth.signInWithEmailAndPassword(

      // البريد الإلكتروني بعد إزالة الفراغات
      email: email.trim(),

      // كلمة المرور بعد إزالة الفراغات
      password: password.trim(),
    );

    // جلب المستخدم المسجل
    final user = userCredential.user;

    // التحقق من نجاح تسجيل الدخول
    if (user == null) {

      // رمي Exception عند الفشل
      throw FirebaseAuthException(

        // كود الخطأ
        code: 'login-failed',

        // رسالة الخطأ
        message: 'Login failed.',
      );
    }

    // جلب بيانات المستخدم من Firestore
    final userDoc =
        await firestore
            .collection('users')
            .doc(user.uid)
            .get();

    // التحقق إذا لم يكن للمستخدم سجل داخل Firestore
    if (!userDoc.exists) {

      // إنشاء سجل افتراضي للمستخدم
      await firestore
          .collection('users')
          .doc(user.uid)
          .set({

        // اسم المستخدم فارغ
        'username': '',

        // الاسم الكامل فارغ
        'fullName': '',

        // حفظ البريد الإلكتروني
        'email':
            email.trim().toLowerCase(),

        // تعيين Role افتراضي Resident
        'role': 'resident',

        // رقم الهاتف فارغ
        'phone': '',

        // القسم فارغ
        'department': '',

        // الصورة الشخصية فارغة
        'profileImageUrl': '',

        // تفعيل الحساب
        'isActive': true,

        // عدم إجبار المستخدم على تغيير كلمة المرور
        'mustChangePassword': false,

        // حفظ تاريخ الإنشاء
        'createdAt':
            FieldValue.serverTimestamp(),
      });

      // إرجاع Role الافتراضي
      return 'resident';
    }

    // جلب بيانات المستخدم
    final data = userDoc.data()!;

    // التحقق إذا كان الحساب معطلاً
    if (data['isActive'] == false) {

      // رمي Exception عند محاولة الدخول لحساب معطل
      throw FirebaseAuthException(

        // كود الخطأ
        code: 'account-disabled',

        // رسالة الخطأ
        message:
            'This account is disabled.',
      );
    }
    // إرجاع Role المستخدم من البيانات المخزنة
return (data['role'] ?? 'resident').toString();
  }

  // دالة للتحقق إذا كان المستخدم مجبراً على تغيير كلمة المرور
  Future<bool> mustChangePassword() async {

    // جلب المستخدم الحالي
    final user = currentUser;

    // التحقق إذا لم يكن هناك مستخدم مسجل دخول
    if (user == null) {

      // إرجاع false عند عدم وجود مستخدم
      return false;
    }

    // جلب مستند المستخدم من Collection users
    final userDoc =
        await firestore
            .collection('users')
            .doc(user.uid)
            .get();

    // جلب بيانات المستند
    final data = userDoc.data();

    // التحقق من قيمة mustChangePassword وإرجاع النتيجة
    return data?['mustChangePassword'] == true;
  }

  // دالة لتسجيل أن المستخدم قام بتغيير كلمة المرور
  Future<void> markPasswordChanged() async {

    // جلب المستخدم الحالي
    final user = currentUser;

    // التحقق من وجود مستخدم مسجل دخول
    if (user == null) {

      // رمي Exception إذا لم يكن هناك مستخدم
      throw FirebaseAuthException(

        // كود الخطأ
        code: 'not-logged-in',

        // رسالة الخطأ
        message: 'User must be logged in.',
      );
    }

    // تحديث بيانات المستخدم داخل Collection users
    await firestore
        .collection('users')
        .doc(user.uid)
        .update({

      // إلغاء إجبار المستخدم على تغيير كلمة المرور
      'mustChangePassword': false,

      // تحديث وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),
    });

    // تحديث بيانات الموظف داخل Collection employees
    await firestore
        .collection('employees')
        .doc(user.uid)
        .update({

      // إلغاء إجبار الموظف على تغيير كلمة المرور
      'mustChangePassword': false,

      // تحديث وقت آخر تعديل
      'updatedAt':
          FieldValue.serverTimestamp(),
    });
  }

  // دالة تسجيل الخروج من النظام
  Future<void> logout() async {

    // تنفيذ عملية تسجيل الخروج من Firebase Authentication
    await auth.signOut();
  }
}