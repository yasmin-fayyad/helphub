// استيراد مكتبة توليد الأرقام العشوائية
import 'dart:math';

// استيراد عناصر Flutter الأساسية
import 'package:flutter/material.dart';

// استيراد ألوان التطبيق
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط الموحد
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد خدمة المصادقة وإنشاء الحسابات
import '../services/auth_service.dart';

// استيراد خدمة إدارة المستخدمين
import '../services/user_service.dart';

// صفحة إدارة المستخدمين
class ManageUsersPage extends StatefulWidget {

  // Constructor الصفحة
  const ManageUsersPage({super.key});

  @override
  State<ManageUsersPage> createState() =>
      _ManageUsersPageState();
}

// State الخاص بصفحة إدارة المستخدمين
class _ManageUsersPageState
    extends State<ManageUsersPage> {

  // كائن خدمة المستخدمين
  final UserService _userService =
      UserService();

  // كائن خدمة المصادقة
  final AuthService _authService =
      AuthService();

  // Controller لاسم الموظف
  final TextEditingController
      _employeeNameController =
      TextEditingController();

  // Controller لبريد الموظف
  final TextEditingController
      _employeeEmailController =
      TextEditingController();

  // حفظ الدور المحدد لكل مستخدم
  final Map<String, String>
      _selectedRoles = {};

  // حفظ القسم المحدد لكل مستخدم
  final Map<String, String>
      _selectedDepartments = {};

  // المستخدمون الذين يتم حفظ بياناتهم حالياً
  final Set<String> _savingUsers = {};

  // المستخدمون الذين يتم تغيير حالتهم حالياً
  final Set<String>
      _statusChangingUsers = {};

  // الدور الافتراضي للموظف الجديد
  String _newEmployeeRole =
      'employee';

  // القسم الافتراضي للموظف الجديد
  String _newEmployeeDepartment =
      'electrical';

  // المسمى الوظيفي الافتراضي
  String _newEmployeeJobTitle =
      'منسق بلاغات';

  // هل عملية إنشاء الموظف جارية؟
  bool _creatingEmployee = false;

  // جميع الأدوار الموجودة بالنظام
  final List<String> _roles = const [
    'resident',
    'employee',
    'maintenance',
    'admin',
  ];

  // الأدوار المسموح إنشاؤها من المدير
  final List<String> _employeeRoles =
      const [
    'employee',
    'maintenance',
    'admin',
  ];

  // الأقسام المتوفرة
  final List<String> _departments =
      const [
    'electrical',
    'water',
    'road',
  ];

  // المسميات الوظيفية حسب الدور
  final Map<String, List<String>>
      _jobTitles = const {

    // وظائف الموظف
    'employee': [
      'منسق بلاغات',
      'موظف خدمة مواطنين',
      'مفتش ميداني',
    ],

    // وظائف الصيانة
    'maintenance': [
      'فني كهرباء',
      'فني مياه',
      'فني طرق',
    ],

    // وظائف الإدارة
    'admin': [
      'مدير نظام',
      'مشرف قسم',
      'مدير بلدية',
    ],
  };

  @override
  void dispose() {

    // تحرير Controller الاسم
    _employeeNameController.dispose();

    // تحرير Controller البريد الإلكتروني
    _employeeEmailController.dispose();

    // استدعاء dispose الخاص بالأب
    super.dispose();
  }

  // إنشاء كلمة مرور مؤقتة عشوائية
  String _generateTemporaryPassword() {

    // الأحرف والأرقام المسموح استخدامها
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

    // مولد أرقام عشوائية
    final random = Random();

    // إنشاء كلمة مرور بطول 8 أحرف
    return List.generate(
      8,

      // اختيار حرف عشوائي بكل مرة
      (_) => chars[
          random.nextInt(chars.length)],
    ).join();
  }

  // إنشاء موظف جديد بواسطة المدير
  Future<void> _createEmployee() async {

    // قراءة الاسم وإزالة الفراغات
    final fullName =
        _employeeNameController.text.trim();

    // قراءة البريد وتحويله لأحرف صغيرة
    final email =
        _employeeEmailController.text
            .trim()
            .toLowerCase();

    // المسمى الوظيفي الحالي
    final jobTitle =
        _newEmployeeJobTitle;

    // التحقق من تعبئة الحقول المطلوبة
    if (fullName.isEmpty ||
        email.isEmpty) {

      // عرض رسالة تنبيه
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى تعبئة جميع بيانات الموظف',
          ),
        ),
      );

      return;
    }

    // إنشاء كلمة مرور مؤقتة
    final temporaryPassword =
        _generateTemporaryPassword();

    // تشغيل حالة التحميل
    setState(() {
      _creatingEmployee = true;
    });

    try {

      // إنشاء حساب الموظف عبر خدمة المصادقة
      await _authService
          .createEmployeeAccountByAdmin(
        fullName: fullName,
        email: email,
        role: _newEmployeeRole,
        jobTitle: jobTitle,

        // إضافة القسم فقط إذا كان المستخدم من الصيانة
        department:
            _newEmployeeRole ==
                    'maintenance'
                ? _newEmployeeDepartment
                : '',

        // كلمة المرور المؤقتة
        temporaryPassword:
            temporaryPassword,
      );

            // التأكد أن الصفحة ما زالت موجودة في الواجهة
      if (!mounted) return;

      // تفريغ حقل اسم الموظف بعد الإنشاء
      _employeeNameController.clear();

      // تفريغ حقل البريد الإلكتروني بعد الإنشاء
      _employeeEmailController.clear();

      // إعادة القيم الافتراضية للنموذج
      setState(() {

        // إعادة الدور الافتراضي
        _newEmployeeRole = 'employee';

        // إعادة القسم الافتراضي
        _newEmployeeDepartment = 'electrical';

        // إعادة أول مسمى وظيفي خاص بالموظف
        _newEmployeeJobTitle =
            _jobTitles['employee']!.first;
      });

      // عرض نافذة نجاح إنشاء الموظف
      showDialog(

        // سياق الصفحة الحالية
        context: context,

        // بناء محتوى النافذة
        builder: (_) => AlertDialog(

          // عنوان النافذة
          title: const Text(
            'تم إنشاء الموظف',

            // تنسيق العنوان
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              color: AppColors.primaryGreen,
            ),
          ),

          // محتوى النافذة
          content: SelectableText(

            // عرض البريد وكلمة المرور المؤقتة
            'البريد الإلكتروني:\n$email\n\n'
            'كلمة المرور المؤقتة:\n$temporaryPassword\n\n'
            'يرجى إرسال هذه البيانات للموظف، ويجب عليه تغيير كلمة المرور عند أول دخول.',

            // توسيط النص
            textAlign: TextAlign.center,

            // تنسيق النص
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w600,
            ),
          ),

          // توسيط الأزرار
          actionsAlignment:
              MainAxisAlignment.center,

          // أزرار النافذة
          actions: [

            // زر الإغلاق
            TextButton(

              // إغلاق النافذة
              onPressed: () =>
                  Navigator.pop(context),

              child: const Text(
                'موافق',

                // تنسيق النص
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );

    // في حال حدوث خطأ أثناء إنشاء الحساب
    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة الخطأ
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'فشل إنشاء الموظف: $e',
          ),
        ),
      );

    // تنفيذ هذا الجزء دائماً سواء نجحت العملية أو فشلت
    } finally {

      // التأكد أن الصفحة ما زالت موجودة
      if (mounted) {

        setState(() {

          // إيقاف حالة التحميل
          _creatingEmployee = false;
        });
      }
    }
  }

  // حفظ تعديلات مستخدم موجود
  Future<void> _saveUser({

    // معرف المستخدم
    required String userId,

    // الدور الجديد
    required String role,

    // القسم الجديد
    required String department,
  }) async {

    // إضافة المستخدم إلى قائمة المستخدمين الجاري حفظهم
    setState(() {
      _savingUsers.add(userId);
    });

    try {

      // تحديث الدور والقسم في قاعدة البيانات
      await _userService
          .updateUserRoleAndDepartment(

        // معرف المستخدم
        userId: userId,

        // الدور المحدد
        role: role,

        // حفظ القسم فقط إذا كان المستخدم من الصيانة
        department:
            role == 'maintenance'
                ? department
                : '',
      );

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة نجاح
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'تم تحديث المستخدم بنجاح',
          ),
        ),
      );

    // في حال حدوث خطأ
    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة فشل
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'فشل تحديث المستخدم',
          ),
        ),
      );

    // تنفيذ هذا الجزء دائماً
    } finally {

      // التأكد أن الصفحة ما زالت موجودة
      if (mounted) {

        setState(() {

          // إزالة المستخدم من قائمة الحفظ الجاري
          _savingUsers.remove(userId);
        });
      }
    }
  }

    // تغيير حالة المستخدم (تفعيل / تعطيل)
  Future<void> _changeUserStatus({

    // معرف المستخدم
    required String userId,

    // الاسم الكامل للمستخدم
    required String fullName,

    // الحالة الحالية للمستخدم
    required bool isActive,
  }) async {

    // عرض نافذة تأكيد قبل تنفيذ العملية
    final confirmed = await showDialog<bool>(

      // سياق الصفحة الحالية
      context: context,

      // بناء نافذة التأكيد
      builder: (_) => AlertDialog(

        // عنوان النافذة
        title: Text(

          // تحديد العنوان حسب الحالة الحالية
          isActive
              ? 'تعطيل المستخدم'
              : 'تفعيل المستخدم',

          // توسيط النص
          textAlign: TextAlign.center,

          // تنسيق العنوان
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            color: AppColors.primaryGreen,
          ),
        ),

        // نص التأكيد
        content: Text(

          // الرسالة تختلف حسب العملية المطلوبة
          isActive
              ? 'هل أنت متأكد من تعطيل حساب $fullName؟ لن يتمكن من تسجيل الدخول.'
              : 'هل أنت متأكد من تفعيل حساب $fullName؟ سيتمكن من تسجيل الدخول مرة أخرى.',

          // توسيط النص
          textAlign: TextAlign.center,

          // تنسيق النص
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w600,
          ),
        ),

        // توسيط الأزرار
        actionsAlignment:
            MainAxisAlignment.center,

        // أزرار النافذة
        actions: [

          // زر الإلغاء
          TextButton(

            // إغلاق النافذة وإرجاع false
            onPressed: () =>
                Navigator.pop(
              context,
              false,
            ),

            child: const Text(
              'إلغاء',

              style: TextStyle(
                fontFamily: 'Cairo',
                color:
                    AppColors.darkGreyText,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),

          // زر التأكيد
          TextButton(

            // إغلاق النافذة وإرجاع true
            onPressed: () =>
                Navigator.pop(
              context,
              true,
            ),

            child: Text(

              // النص حسب العملية
              isActive
                  ? 'تعطيل'
                  : 'تفعيل',

              style: const TextStyle(
                fontFamily: 'Cairo',
                color:
                    AppColors.primaryGreen,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    // إذا لم يتم التأكيد يتم الخروج
    if (confirmed != true) return;

    // إضافة المستخدم إلى قائمة العمليات الجارية
    setState(() {
      _statusChangingUsers.add(userId);
    });

    try {

      // إذا كان المستخدم مفعل يتم تعطيله
      if (isActive) {

        await _userService
            .deactivateUser(
          userId: userId,
        );

      // إذا كان معطل يتم تفعيله
      } else {

        await _userService
            .activateUser(
          userId: userId,
        );
      }

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة نجاح
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(

            // الرسالة حسب العملية
            isActive
                ? 'تم تعطيل المستخدم بنجاح'
                : 'تم تفعيل المستخدم بنجاح',
          ),
        ),
      );

    // في حال حدوث خطأ
    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة فشل
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'فشل تغيير حالة المستخدم',
          ),
        ),
      );

    // تنفيذ هذا الجزء دائماً
    } finally {

      // التأكد أن الصفحة ما زالت موجودة
      if (mounted) {

        setState(() {

          // إزالة المستخدم من قائمة العمليات الجارية
          _statusChangingUsers
              .remove(userId);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    // بناء واجهة الصفحة
    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor:
          AppColors.white,

      // شريط التطبيق العلوي
      appBar: AppBar(

        // لون الخلفية
        backgroundColor:
            AppColors.white,

        // إزالة الظل
        elevation: 0,

        // توسيط العنوان
        centerTitle: true,

        // زر الرجوع
        leading: IconButton(

          // أيقونة الرجوع
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),

          // العودة للصفحة السابقة
          onPressed: () =>
              Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(
          'إدارة المستخدمين',

          // تنسيق العنوان
          style: TextStyle(
            color:
                AppColors.primaryGreen,
            fontWeight:
                FontWeight.bold,
            fontSize: 22,
            fontFamily: 'Cairo',
          ),
        ),
      ),
            // محتوى الصفحة داخل الإطار الأخضر الموحد
      body: GreenFramePage(

        // تطبيق التخطيط الموحد للصفحة
        child: LayoutConfig.centerLayout(

          // الاستماع المباشر لتغييرات المستخدمين من Firestore
          child: StreamBuilder<List<Map<String, dynamic>>>(

            // Stream جلب المستخدمين
            stream: _userService.getUsersStream(),

            // بناء الواجهة حسب حالة البيانات
            builder: (context, snapshot) {

              // أثناء تحميل البيانات
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {

                return const Center(

                  // مؤشر تحميل
                  child: CircularProgressIndicator(
                    color:
                        AppColors.primaryGreen,
                  ),
                );
              }

              // في حال حدوث خطأ
              if (snapshot.hasError) {

                return const Center(

                  // رسالة الخطأ
                  child: Text(
                    'فشل تحميل المستخدمين',

                    style: TextStyle(
                      color: Colors.red,
                      fontWeight:
                          FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                );
              }

              // قائمة المستخدمين القادمة من قاعدة البيانات
              final users =
                  snapshot.data ?? [];

              // محتوى الصفحة القابل للتمرير
              return SingleChildScrollView(

                // الحواف الداخلية
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),

                child: Center(

                  child: ConstrainedBox(

                    // أقصى عرض للمحتوى
                    constraints:
                        const BoxConstraints(
                      maxWidth: 360,
                    ),

                    child: Column(

                      children: [

                        // بطاقة إضافة موظف جديد
                        _addEmployeeCard(),

                        // مسافة
                        const SizedBox(
                          height: 18,
                        ),

                        // إذا لم يوجد مستخدمون
                        if (users.isEmpty)

                          const Text(
                            'لا يوجد مستخدمون',

                            style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.bold,
                              color: AppColors
                                  .darkGreyText,
                              fontFamily: 'Cairo',
                            ),
                          )

                        // إذا وجد مستخدمون
                        else

                          // إنشاء بطاقة لكل مستخدم
                          ...users.map((user) {

                            // معرف المستخدم
                            final userId =
                                (user['id'] ?? '')
                                    .toString();

                            // الاسم الكامل
                            final fullName =
                                (user['fullName'] ??
                                        'بدون اسم')
                                    .toString();

                            // البريد الإلكتروني
                            final email =
                                (user['email'] ??
                                        'بدون بريد')
                                    .toString();

                            // الدور الحالي
                            final currentRole =
                                (user['role'] ??
                                        'resident')
                                    .toString();

                            // القسم الحالي
                            final currentDepartment =
                                (user['department'] ??
                                        '')
                                    .toString();

                            // حالة التفعيل الحالية
                            final isActive =
                                user['isActive'] !=
                                    false;

                            // الدور المختار حالياً
                            final selectedRole =
                                _selectedRoles[
                                        userId] ??
                                    currentRole;

                            // القسم المختار حالياً
                            final selectedDepartment =
                                _selectedDepartments[
                                        userId] ??
                                    (currentDepartment
                                            .isNotEmpty
                                        ? currentDepartment
                                        : 'electrical');

                            // هل المستخدم قيد الحفظ؟
                            final isSaving =
                                _savingUsers
                                    .contains(
                                        userId);

                            // هل حالة المستخدم تتغير حالياً؟
                            final isStatusChanging =
                                _statusChangingUsers
                                    .contains(
                                        userId);

                            // إنشاء بطاقة المستخدم
                            return _userCard(

                              // معرف المستخدم
                              userId: userId,

                              // الاسم
                              fullName: fullName,

                              // البريد الإلكتروني
                              email: email,

                              // الدور المحدد
                              selectedRole:
                                  selectedRole,

                              // القسم المحدد
                              selectedDepartment:
                                  selectedDepartment,

                              // حالة الحفظ
                              isSaving: isSaving,

                              // حالة التفعيل
                              isActive: isActive,

                              // حالة تغيير التفعيل
                              isStatusChanging:
                                  isStatusChanging,
                            );
                          }),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),

      // نهاية Scaffold
    );
  }

    // بطاقة إضافة موظف جديد
  Widget _addEmployeeCard() {

    return Container(

      // عرض البطاقة بكامل المساحة المتاحة
      width: double.infinity,

      // الحواف الداخلية
      padding: const EdgeInsets.all(14),

      // تنسيق البطاقة
      decoration: BoxDecoration(

        // لون الخلفية
        color: AppColors.lightCardGreen,

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(14),
      ),

      child: Column(

        // محاذاة العناصر للبداية
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // عنوان البطاقة
          const Text(
            'إضافة موظف جديد',

            style: TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
              color:
                  AppColors.primaryGreen,
              fontFamily: 'Cairo',
            ),
          ),

          // مسافة
          const SizedBox(height: 12),

          // حقل اسم الموظف
          _textField(

            // Controller الاسم
            controller:
                _employeeNameController,

            // النص الإرشادي
            hint: 'اسم الموظف',
          ),

          // مسافة
          const SizedBox(height: 10),

          // حقل البريد الإلكتروني
          _textField(

            // Controller البريد الإلكتروني
            controller:
                _employeeEmailController,

            // النص الإرشادي
            hint: 'البريد الإلكتروني',
          ),

          // مسافة
          const SizedBox(height: 10),

          // قائمة اختيار الدور
          _dropdown(

            // القيمة الحالية
            value: _newEmployeeRole,

            // الأدوار المتاحة
            items: _employeeRoles,

            // عند تغيير الدور
            onChanged: (value) {

              // التأكد من وجود قيمة
              if (value == null) return;

              setState(() {

                // تحديث الدور
                _newEmployeeRole = value;

                // تعيين أول مسمى وظيفي للدور المختار
                _newEmployeeJobTitle =
                    _jobTitles[value]!.first;

                // إذا لم يكن المستخدم من الصيانة
                if (value != 'maintenance') {

                  // إعادة القسم الافتراضي
                  _newEmployeeDepartment =
                      'electrical';
                }
              });
            },
          ),

          // مسافة
          const SizedBox(height: 10),

          // قائمة اختيار المسمى الوظيفي
          _dropdown(

            // المسمى الوظيفي الحالي
            value: _newEmployeeJobTitle,

            // المسميات الخاصة بالدور المحدد
            items: _jobTitles[
                _newEmployeeRole]!,

            // عند تغيير المسمى الوظيفي
            onChanged: (value) {

              // التأكد من وجود قيمة
              if (value == null) return;

              setState(() {

                // تحديث المسمى الوظيفي
                _newEmployeeJobTitle =
                    value;
              });
            },
          ),

          // إذا كان الدور صيانة
          if (_newEmployeeRole ==
              'maintenance') ...[

            // مسافة
            const SizedBox(height: 10),

            // قائمة اختيار القسم
            _dropdown(

              // القسم الحالي
              value:
                  _newEmployeeDepartment,

              // الأقسام المتاحة
              items: _departments,

              // عند تغيير القسم
              onChanged: (value) {

                // التأكد من وجود قيمة
                if (value == null) return;

                setState(() {

                  // تحديث القسم
                  _newEmployeeDepartment =
                      value;
                });
              },
            ),
          ],

          // مسافة قبل الزر
          const SizedBox(height: 14),

          // تحديد حجم الزر
          SizedBox(

            width: double.infinity,
            height: 46,

            // زر إنشاء الموظف
            child: ElevatedButton(

              // تنسيق الزر
              style:
                  ElevatedButton.styleFrom(

                // لون الخلفية
                backgroundColor:
                    AppColors.primaryGreen,

                // إزالة الظل
                elevation: 0,

                // شكل الزر
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                          24),
                ),
              ),

              // تعطيل الزر أثناء الإنشاء
              onPressed:
                  _creatingEmployee
                      ? null
                      : _createEmployee,

              // عرض مؤشر تحميل أثناء الإنشاء
              child: _creatingEmployee

                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )

                  // نص الزر بالحالة الطبيعية
                  : const Text(
                      'إنشاء موظف',

                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                        fontWeight:
                            FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

    // بطاقة عرض بيانات المستخدم وإدارة صلاحياته
  Widget _userCard({

    // معرف المستخدم
    required String userId,

    // الاسم الكامل
    required String fullName,

    // البريد الإلكتروني
    required String email,

    // الدور المحدد حالياً
    required String selectedRole,

    // القسم المحدد حالياً
    required String selectedDepartment,

    // هل يتم حفظ البيانات حالياً
    required bool isSaving,

    // هل الحساب نشط
    required bool isActive,

    // هل يتم تغيير حالة الحساب حالياً
    required bool isStatusChanging,
  }) {

    return Container(

      // عرض البطاقة بكامل المساحة
      width: double.infinity,

      // هامش سفلي بين البطاقات
      margin: const EdgeInsets.only(
        bottom: 16,
      ),

      // الحواف الداخلية
      padding: const EdgeInsets.all(14),

      // تصميم البطاقة
      decoration: BoxDecoration(

        // تغيير اللون حسب حالة الحساب
        color: isActive
            ? AppColors.lightCardGreen
            : Colors.grey.shade200,

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(14),
      ),

      child: Column(

        // محاذاة العناصر للبداية
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // صف الاسم والحالة
          Row(
            children: [

              // الاسم الكامل
              Expanded(
                child: Text(
                  fullName,

                  style: TextStyle(
                    fontSize: 17,
                    fontWeight:
                        FontWeight.bold,

                    // تغيير لون الاسم إذا كان الحساب معطلاً
                    color: isActive
                        ? Colors.black
                        : Colors.grey,

                    fontFamily: 'Cairo',
                  ),
                ),
              ),

              // شارة حالة الحساب
              Container(

                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),

                decoration: BoxDecoration(

                  // لون الخلفية حسب الحالة
                  color: isActive
                      ? AppColors.primaryGreen
                          .withOpacity(0.12)
                      : Colors.red
                          .withOpacity(0.10),

                  borderRadius:
                      BorderRadius.circular(
                    20,
                  ),
                ),

                child: Text(

                  // نص الحالة
                  isActive
                      ? 'نشط'
                      : 'معطل',

                  style: TextStyle(
                    fontSize: 12,

                    // لون النص حسب الحالة
                    color: isActive
                        ? AppColors
                            .primaryGreen
                        : Colors.red,

                    fontWeight:
                        FontWeight.bold,

                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ],
          ),

          // مسافة
          const SizedBox(height: 6),

          // البريد الإلكتروني
          Text(
            email,

            style: TextStyle(
              fontSize: 13,
              fontWeight:
                  FontWeight.w600,

              // تغيير اللون إذا كان الحساب معطلاً
              color: isActive
                  ? AppColors.darkGreyText
                  : Colors.grey,

              fontFamily: 'Cairo',
            ),
          ),

          // مسافة
          const SizedBox(height: 14),

          // عنوان الدور
          const Text(
            'الدور',

            style: TextStyle(
              fontWeight:
                  FontWeight.bold,
              color: Colors.black,
              fontFamily: 'Cairo',
            ),
          ),

          // مسافة
          const SizedBox(height: 6),

          // قائمة اختيار الدور
          _dropdown(

            // الدور الحالي
            value: selectedRole,

            // جميع الأدوار المتاحة
            items: _roles,

            // عند تغيير الدور
            onChanged: isActive
                ? (value) {

                    // التحقق من وجود قيمة
                    if (value == null) return;

                    setState(() {

                      // حفظ الدور الجديد
                      _selectedRoles[userId] =
                          value;

                      // إذا كان الدور صيانة
                      if (value ==
                          'maintenance') {

                        // حفظ القسم الحالي
                        _selectedDepartments[
                                userId] =
                            selectedDepartment;

                      } else {

                        // إزالة القسم لباقي الأدوار
                        _selectedDepartments[
                                userId] =
                            '';
                      }
                    });
                  }

                // تعطيل التعديل إذا كان الحساب معطلاً
                : null,
          ),

          // إظهار قسم الصيانة فقط إذا كان الدور صيانة
          if (selectedRole ==
              'maintenance') ...[

            // مسافة
            const SizedBox(height: 14),

            // عنوان القسم
            const Text(
              'فريق الصيانة',

              style: TextStyle(
                fontWeight:
                    FontWeight.bold,
                color: Colors.black,
                fontFamily: 'Cairo',
              ),
            ),
                        // مسافة بين العناصر
            const SizedBox(height: 6),

            // قائمة اختيار قسم الصيانة
            _dropdown(

              // القسم المحدد حالياً
              value: selectedDepartment,

              // الأقسام المتاحة
              items: _departments,

              // عند تغيير القسم
              onChanged: isActive
                  ? (value) {

                      // التحقق من وجود قيمة
                      if (value == null) return;

                      setState(() {

                        // حفظ القسم الجديد
                        _selectedDepartments[userId] = value;
                      });
                    }

                  // تعطيل القائمة إذا كان الحساب غير نشط
                  : null,
            ),
          ],

          // مسافة
          const SizedBox(height: 16),

          // زر حفظ التعديلات
          SizedBox(

            // عرض الزر كامل
            width: double.infinity,

            // ارتفاع الزر
            height: 46,

            child: ElevatedButton(

              // تنسيق الزر
              style: ElevatedButton.styleFrom(

                // لون الزر حسب حالة الحساب
                backgroundColor:
                    isActive
                        ? AppColors.primaryGreen
                        : Colors.grey,

                elevation: 0,

                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(24),
                ),
              ),

              // عند الضغط على الزر
              onPressed: !isActive || isSaving
                  ? null
                  : () {

                      // حفظ بيانات المستخدم
                      _saveUser(
                        userId: userId,
                        role: selectedRole,
                        department: selectedDepartment,
                      );
                    },

              child: isSaving

                  // مؤشر تحميل أثناء الحفظ
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )

                  // نص الزر
                  : const Text(
                      'حفظ التعديلات',

                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
            ),
          ),

          // مسافة
          const SizedBox(height: 10),

          // زر تفعيل أو تعطيل المستخدم
          SizedBox(

            // عرض كامل
            width: double.infinity,

            // ارتفاع الزر
            height: 44,

            child: OutlinedButton(

              // تنسيق الزر
              style: OutlinedButton.styleFrom(

                side: BorderSide(

                  // تغيير اللون حسب حالة الحساب
                  color: isActive
                      ? Colors.red
                      : AppColors.primaryGreen,

                  width: 1.5,
                ),

                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(24),
                ),
              ),

              // عند الضغط على الزر
              onPressed: isStatusChanging
                  ? null
                  : () {

                      // تغيير حالة المستخدم
                      _changeUserStatus(
                        userId: userId,
                        fullName: fullName,
                        isActive: isActive,
                      );
                    },

              child: isStatusChanging

                  // مؤشر تحميل أثناء تغيير الحالة
                  ? const SizedBox(
                      width: 20,
                      height: 20,

                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )

                  // نص الزر
                  : Text(

                      // تحديد النص حسب الحالة الحالية
                      isActive
                          ? 'تعطيل المستخدم'
                          : 'تفعيل المستخدم',

                      style: TextStyle(
                        fontSize: 14,

                        // لون النص حسب الحالة
                        color: isActive
                            ? Colors.red
                            : AppColors.primaryGreen,

                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // حقل إدخال نصي مخصص
  Widget _textField({

    // المتحكم بالحقل
    required TextEditingController controller,

    // النص الإرشادي
    required String hint,
  }) {

    return TextField(

      // ربط المتحكم بالحقل
      controller: controller,

      // اتجاه الكتابة من اليمين لليسار
      textDirection: TextDirection.rtl,

      // تنسيق الحقل
      decoration: InputDecoration(

        // النص الإرشادي
        hintText: hint,

        // تنسيق النص الإرشادي
        hintStyle: const TextStyle(
          fontFamily: 'Cairo',
        ),

        // تفعيل لون الخلفية
        filled: true,

        // لون الخلفية
        fillColor: Colors.white,

        // المسافات الداخلية
        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),

        // شكل الحدود الأساسية
        border: OutlineInputBorder(

          borderRadius:
              BorderRadius.circular(20),

          borderSide: BorderSide(
            color: Colors.grey.shade300,
            width: 1.5,
          ),
        ),

        // شكل الحدود عند التفعيل
        enabledBorder: OutlineInputBorder(

          borderRadius:
              BorderRadius.circular(20),

          borderSide: BorderSide(
            color: Colors.grey.shade300,
            width: 1.5,
          ),
        ),
      ),
    );
  }

   // قائمة منسدلة مخصصة للاختيار بين القيم
  Widget _dropdown({

    // القيمة المحددة حالياً
    required String value,

    // العناصر المتاحة داخل القائمة
    required List<String> items,

    // الدالة التي تعمل عند تغيير القيمة
    required ValueChanged<String?>? onChanged,
  }) {

    return Container(

      // مسافة داخلية أفقية
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
      ),

      // تصميم الحاوية
      decoration: BoxDecoration(

        // تغيير اللون إذا كانت القائمة معطلة
        color: onChanged == null
            ? Colors.grey.shade100
            : Colors.white,

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(20),

        // إطار الحاوية
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.5,
        ),
      ),

      // إخفاء الخط السفلي الافتراضي للقائمة
      child: DropdownButtonHideUnderline(

        child: DropdownButton<String>(

          // القيمة الحالية المعروضة
          value: items.contains(value)
              ? value
              : items.first,

          // جعل القائمة تأخذ كامل العرض
          isExpanded: true,

          // إنشاء عناصر القائمة
          items: items.map((item) {

            return DropdownMenuItem<String>(

              // قيمة العنصر
              value: item,

              // النص المعروض
              child: Text(
                item,

                style: TextStyle(
                  fontWeight:
                      FontWeight.w600,

                  // تغيير اللون إذا كانت القائمة معطلة
                  color: onChanged == null
                      ? Colors.grey
                      : Colors.black,

                  fontFamily: 'Cairo',
                ),
              ),
            );

          }).toList(),

          // تنفيذ الدالة عند تغيير العنصر
          onChanged: onChanged,
        ),
      ),
    );
  }
}