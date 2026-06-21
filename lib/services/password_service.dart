// استيراد FirebaseAuth للتعامل مع المستخدمين وكلمات المرور
import 'package:firebase_auth/firebase_auth.dart'
    as firebase_auth;

// تعريف Type مخصص لدالة تغيير كلمة المرور
typedef PasswordChangeHandler =
    Future<void> Function(

  // المستخدم الحالي
  firebase_auth.User user,

  // كلمة المرور الحالية
  String currentPassword,

  // كلمة المرور الجديدة
  String newPassword,
);

// Service مسؤول عن تغيير كلمات المرور
class PasswordService {

  // كائن FirebaseAuth المستخدم للمصادقة
  final firebase_auth.FirebaseAuth auth;

  // دالة مخصصة يمكن تمريرها لتنفيذ تغيير كلمة المرور
  final PasswordChangeHandler?
      passwordChangeHandler;

  // Constructor لإنشاء Service
  PasswordService({

    // السماح بتمرير FirebaseAuth مخصص
    firebase_auth.FirebaseAuth? auth,

    // السماح بتمرير Handler مخصص
    this.passwordChangeHandler,
  })

      // استخدام FirebaseAuth الممرر أو الافتراضي
      : auth =
            auth ??
            firebase_auth.FirebaseAuth.instance;

  // دالة تغيير كلمة المرور
  Future<void> changePassword({

    // كلمة المرور الحالية
    required String currentPassword,

    // كلمة المرور الجديدة
    required String newPassword,

    // تأكيد كلمة المرور الجديدة
    required String confirmPassword,
  }) async {

    // جلب المستخدم الحالي
    final user = auth.currentUser;

    // التحقق من وجود مستخدم مسجل دخول
    if (user == null) {

      // رمي Exception عند عدم وجود مستخدم
      throw firebase_auth.FirebaseAuthException(

        // كود الخطأ
        code: 'not-logged-in',

        // رسالة الخطأ
        message:
            'User must be logged in to change password.',
      );
    }

    // جلب البريد الإلكتروني للمستخدم
    final email = user.email;

    // التحقق من وجود البريد الإلكتروني
    if (email == null ||
        email.trim().isEmpty) {

      // رمي Exception عند عدم وجود بريد إلكتروني
      throw firebase_auth.FirebaseAuthException(

        // كود الخطأ
        code: 'missing-email',

        // رسالة الخطأ
        message:
            'User email is missing.',
      );
    }

    // التحقق من أن كلمة المرور الحالية غير فارغة
    if (currentPassword.trim().isEmpty) {

      // رمي خطأ إذا كانت كلمة المرور الحالية فارغة
      throw ArgumentError(
        'Current password cannot be empty.',
      );
    }

    // التحقق أن كلمة المرور الجديدة لا تقل عن 6 أحرف
    if (newPassword.trim().length < 6) {

      // رمي خطأ إذا كانت قصيرة جداً
      throw ArgumentError(
        'New password must be at least 6 characters.',
      );
    }

    // التحقق من تطابق كلمة المرور الجديدة مع التأكيد
    if (newPassword != confirmPassword) {

      // رمي خطأ عند عدم التطابق
      throw ArgumentError(
        'New password and confirm password do not match.',
      );
    }

    // التحقق أن كلمة المرور الجديدة مختلفة عن الحالية
    if (currentPassword == newPassword) {

      // رمي خطأ إذا كانت الكلمتان متطابقتين
      throw ArgumentError(
        'New password must be different from current password.',
      );
    }

    // التحقق إذا تم تمرير Handler مخصص
    if (passwordChangeHandler != null) {

      // تنفيذ الدالة المخصصة
      await passwordChangeHandler!(
        user,
        currentPassword,
        newPassword,
      );

      // إنهاء الدالة بعد التنفيذ
      return;
    }

    // إنشاء Credential باستخدام البريد وكلمة المرور الحالية
    final credential =
        firebase_auth
            .EmailAuthProvider
            .credential(

      // البريد الإلكتروني
      email: email,

      // كلمة المرور الحالية
      password: currentPassword,
    );

    // إعادة التحقق من هوية المستخدم
    await user.reauthenticateWithCredential(
      credential,
    );

    // تحديث كلمة المرور بالحساب
    await user.updatePassword(
      newPassword,
    );
  }
}