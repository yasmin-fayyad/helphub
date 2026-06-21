// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import '../core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import '../core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد Service المسؤول عن حفظ وجلب إعدادات الإشعارات
import '../services/notification_settings_service.dart';

// واجهة إعدادات الإشعارات
class NotificationSettingsPage extends StatefulWidget {

  // Role المستخدم الحالي
  final String role;

  // Constructor للصفحة
  const NotificationSettingsPage({
    super.key,

    // تمرير Role المستخدم بشكل إجباري
    required this.role,
  });

  @override

  // ربط الصفحة بالـ State الخاص فيها
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

// إنشاء State الخاص بواجهة إعدادات الإشعارات
class _NotificationSettingsPageState extends State<NotificationSettingsPage> {

  // إنشاء كائن من NotificationSettingsService للتعامل مع الإعدادات
  final NotificationSettingsService _settingsService =
      NotificationSettingsService();

  // متغير لتحديد حالة إشعارات تحديثات البلاغات
  bool reportUpdates = true;

  // متغير لتحديد حالة إشعارات الإعلانات
  bool announcements = true;

  // متغير لتحديد حالة إشعارات الرسائل
  bool messages = false;

  // متغير لتحديد حالة إشعارات إسناد المهام
  bool taskAssignments = true;

  // متغير لتحديد حالة إشعارات تنبيهات النظام
  bool systemAlerts = true;

  // متغير لتحديد إذا كانت الصفحة ما زالت تحمل البيانات
  bool _isLoading = true;

  // متغير لتخزين اسم الإعداد الجاري حفظه حالياً
  String? _savingKey;

  @override

  // تُستدعى مرة واحدة عند إنشاء الصفحة
  void initState() {

    // استدعاء initState الأساسي
    super.initState();

    // تحميل إعدادات الإشعارات الحالية
    _loadSettings();
  }

  // دالة تحميل إعدادات الإشعارات من قاعدة البيانات
  Future<void> _loadSettings() async {

    try {

      // جلب إعدادات الإشعارات الخاصة بالمستخدم الحالي
      final settings = await _settingsService.getSettings(

        // إرسال Role المستخدم
        role: widget.role,
      );

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // تحديث الواجهة بالقيم القادمة من قاعدة البيانات
      setState(() {

        // تحميل قيمة إشعارات تحديثات البلاغات
        reportUpdates = settings['reportUpdates'] ?? true;

        // تحميل قيمة إشعارات الإعلانات
        announcements = settings['announcements'] ?? true;

        // تحميل قيمة إشعارات الرسائل
        messages = settings['messages'] ?? false;

        // تحميل قيمة إشعارات إسناد المهام
        taskAssignments = settings['taskAssignments'] ?? true;

        // تحميل قيمة إشعارات تنبيهات النظام
        systemAlerts = settings['systemAlerts'] ?? true;

        // إنهاء حالة التحميل
        _isLoading = false;
      });

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // تحديث الواجهة
      setState(() {

        // إنهاء حالة التحميل حتى في حال الفشل
        _isLoading = false;
      });

      // عرض رسالة خطأ للمستخدم
      _showMessage('فشل تحميل إعدادات الإشعارات');
    }
  }

  // دالة لإرجاع القيمة الحالية لأي إعداد حسب المفتاح
  bool _getLocalValue(String key) {

    // التحقق إذا كان المفتاح خاص بتحديثات البلاغات
    if (key == 'reportUpdates') return reportUpdates;

    // التحقق إذا كان المفتاح خاص بالإعلانات
    if (key == 'announcements') return announcements;

    // التحقق إذا كان المفتاح خاص بالرسائل
    if (key == 'messages') return messages;

    // التحقق إذا كان المفتاح خاص بإسناد المهام
    if (key == 'taskAssignments') return taskAssignments;

    // التحقق إذا كان المفتاح خاص بتنبيهات النظام
    if (key == 'systemAlerts') return systemAlerts;

    // إرجاع false إذا لم يتم العثور على المفتاح
    return false;
  }

  // دالة لتحديث القيمة المحلية لأي إعداد
  void _setLocalValue(String key, bool value) {

    // التحقق إذا كان المفتاح خاص بتحديثات البلاغات
    if (key == 'reportUpdates') {

      // تحديث القيمة
      reportUpdates = value;

    // التحقق إذا كان المفتاح خاص بالإعلانات
    } else if (key == 'announcements') {

      // تحديث القيمة
      announcements = value;

    // التحقق إذا كان المفتاح خاص بالرسائل
    } else if (key == 'messages') {

      // تحديث القيمة
      messages = value;

    // التحقق إذا كان المفتاح خاص بإسناد المهام
    } else if (key == 'taskAssignments') {

      // تحديث القيمة
      taskAssignments = value;

    // التحقق إذا كان المفتاح خاص بتنبيهات النظام
    } else if (key == 'systemAlerts') {

      // تحديث القيمة
      systemAlerts = value;
    }
  }

  // دالة تحديث إعداد إشعارات محدد
  Future<void> _updateSetting(String key, bool value) async {

    // حفظ القيمة القديمة للرجوع إليها عند الفشل
    final oldValue = _getLocalValue(key);

    // تحديث الواجهة مباشرة
    setState(() {

      // تحديث القيمة محلياً
      _setLocalValue(key, value);

      // تحديد الإعداد الجاري حفظه
      _savingKey = key;
    });

    try {

      // حفظ القيمة الجديدة في قاعدة البيانات
      await _settingsService.updateSetting(

        // اسم الإعداد
        key: key,

        // القيمة الجديدة
        value: value,
      );

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // تحديث الواجهة
      setState(() {

        // استرجاع القيمة القديمة عند الفشل
        _setLocalValue(key, oldValue);
      });

      // عرض رسالة خطأ
      _showMessage('فشل حفظ الإعداد');

    } finally {

      // التأكد أن الصفحة ما زالت موجودة
      if (mounted) {

        // تحديث الواجهة
        setState(() {

          // إزالة حالة الحفظ
          _savingKey = null;
        });
      }
    }
  }

  // دالة لعرض رسالة SnackBar
  void _showMessage(String message) {

    // عرض رسالة للمستخدم
    ScaffoldMessenger.of(context).showSnackBar(

      // إنشاء SnackBar
      SnackBar(

        // النص المعروض داخل الرسالة
        content: Text(message),
      ),
    );
  }

    @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // إنشاء Scaffold رئيسي للصفحة
    return Scaffold(

      // تحديد لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // إنشاء AppBar أعلى الصفحة
      appBar: AppBar(

        // لون خلفية AppBar
        backgroundColor: AppColors.white,

        // إزالة الظل
        elevation: 0,

        // جعل العنوان بالمنتصف
        centerTitle: true,

        // عنوان الصفحة
        title: const Text(

          // النص الظاهر داخل AppBar
          'إعدادات الإشعارات',

          // تنسيق النص
          style: TextStyle(

            // لون النص
            color: AppColors.primaryGreen,

            // جعل الخط عريض
            fontWeight: FontWeight.bold,

            // استخدام خط Cairo
            fontFamily: 'Cairo',
          ),
        ),

        // إنشاء زر الرجوع
        leading: IconButton(

          // أيقونة الرجوع
          icon: const Icon(

            // شكل الأيقونة
            Icons.arrow_back,

            // لون الأيقونة
            color: Colors.black,
          ),

          // الرجوع للصفحة السابقة
          onPressed: () => Navigator.pop(context),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        // وضع المحتوى داخل Layout موحد
        child: LayoutConfig.centerLayout(

          // التحقق إذا كانت البيانات ما زالت قيد التحميل
          child: _isLoading

              // عرض مؤشر تحميل أثناء جلب البيانات
              ? const Center(

                  // مؤشر التحميل
                  child: CircularProgressIndicator(

                    // لون المؤشر
                    color: AppColors.primaryGreen,
                  ),
                )

              // عرض المحتوى بعد انتهاء التحميل
              : SingleChildScrollView(

                  // إضافة Padding حول المحتوى
                  padding: const EdgeInsets.all(25.0),

                  // ترتيب العناصر بشكل عمودي
                  child: Column(

                    // عناصر الصفحة
                    children: [

                      // عرض أيقونة الإشعارات
                      const Icon(

                        // نوع الأيقونة
                        Icons.notifications_active_outlined,

                        // حجم الأيقونة
                        size: 90,

                        // لون الأيقونة
                        color: AppColors.primaryGreen,
                      ),

                      // إضافة فراغ عمودي
                      const SizedBox(height: 25),

                      // عرض عنوان الصفحة
                      const Text(

                        // النص الظاهر للمستخدم
                        'إدارة الإشعارات',

                        // تنسيق النص
                        style: TextStyle(

                          // حجم الخط
                          fontSize: 24,

                          // جعل الخط عريض
                          fontWeight: FontWeight.bold,

                          // لون النص
                          color: AppColors.darkGreyText,

                          // استخدام خط Cairo
                          fontFamily: 'Cairo',
                        ),
                      ),

                      // إضافة فراغ عمودي
                      const SizedBox(height: 10),

                      // عرض الوصف التوضيحي للصفحة
                      const Text(

                        // النص الظاهر للمستخدم
                        'اختر الإشعارات التي ترغب باستقبالها',

                        // توسيط النص
                        textAlign: TextAlign.center,

                        // تنسيق النص
                        style: TextStyle(

                          // حجم الخط
                          fontSize: 16,

                          // لون النص
                          color: AppColors.greyText,

                          // استخدام خط Cairo
                          fontFamily: 'Cairo',
                        ),
                      ),
                                           // إضافة فراغ عمودي قبل إعدادات الإشعارات
                      const SizedBox(height: 35),

                      // التحقق إذا كان المستخدم Resident
                      if (widget.role == 'resident') ...[

                        // إنشاء خيار تحديثات البلاغات
                        _buildSwitchTile(

                          // عنوان الخيار
                          'تحديثات البلاغات',

                          // وصف الخيار
                          'استقبال إشعارات عند تحديث حالة بلاغاتك',

                          // القيمة الحالية للخيار
                          reportUpdates,

                          // المفتاح المرتبط بهذا الإعداد
                          'reportUpdates',
                        ),

                        // إضافة فراغ عمودي
                        const SizedBox(height: 15),

                        // إنشاء خيار الإعلانات
                        _buildSwitchTile(

                          // عنوان الخيار
                          'الإعلانات',

                          // وصف الخيار
                          'استقبال إعلانات البلدية والتنبيهات العامة',

                          // القيمة الحالية للخيار
                          announcements,

                          // المفتاح المرتبط بهذا الإعداد
                          'announcements',
                        ),

                        // إضافة فراغ عمودي
                        const SizedBox(height: 15),

                        // إنشاء خيار الرسائل
                        _buildSwitchTile(

                          // عنوان الخيار
                          'الرسائل',

                          // وصف الخيار
                          'استقبال الرسائل والتنبيهات الخاصة',

                          // القيمة الحالية للخيار
                          messages,

                          // المفتاح المرتبط بهذا الإعداد
                          'messages',
                        ),
                      ],

                      // التحقق إذا كان المستخدم Employee
                      if (widget.role == 'employee') ...[

                        // إنشاء خيار البلاغات الجديدة
                        _buildSwitchTile(

                          // عنوان الخيار
                          'البلاغات الجديدة',

                          // وصف الخيار
                          'استقبال إشعارات عند وصول بلاغات جديدة',

                          // القيمة الحالية للخيار
                          reportUpdates,

                          // المفتاح المرتبط بهذا الإعداد
                          'reportUpdates',
                        ),

                        // إضافة فراغ عمودي
                        const SizedBox(height: 15),

                        // إنشاء خيار تحديثات المهام
                        _buildSwitchTile(

                          // عنوان الخيار
                          'تحديثات المهام',

                          // وصف الخيار
                          'استقبال إشعارات عند تحديث المهام',

                          // القيمة الحالية للخيار
                          taskAssignments,

                          // المفتاح المرتبط بهذا الإعداد
                          'taskAssignments',
                        ),

                        // إضافة فراغ عمودي
                        const SizedBox(height: 15),

                        // إنشاء خيار الإعلانات
                        _buildSwitchTile(

                          // عنوان الخيار
                          'الإعلانات',

                          // وصف الخيار
                          'استقبال الإعلانات الخاصة بالموظفين',

                          // القيمة الحالية للخيار
                          announcements,

                          // المفتاح المرتبط بهذا الإعداد
                          'announcements',
                        ),
                      ],

                      // التحقق إذا كان المستخدم Maintenance
                      if (widget.role == 'maintenance') ...[

                        // إنشاء خيار إسناد المهام
                        _buildSwitchTile(

                          // عنوان الخيار
                          'إسناد المهام',

                          // وصف الخيار
                          'استقبال إشعارات عند إسناد مهمة جديدة إليك',

                          // القيمة الحالية للخيار
                          taskAssignments,

                          // المفتاح المرتبط بهذا الإعداد
                          'taskAssignments',
                        ),

                        // إضافة فراغ عمودي
                        const SizedBox(height: 15),

                        // إنشاء خيار تحديثات تقدم المهام
                        _buildSwitchTile(

                          // عنوان الخيار
                          'تحديثات تقدم المهام',

                          // وصف الخيار
                          'استقبال إشعارات عند تحديث حالة المهام',

                          // القيمة الحالية للخيار
                          reportUpdates,

                          // المفتاح المرتبط بهذا الإعداد
                          'reportUpdates',
                        ),

                        // إضافة فراغ عمودي
                        const SizedBox(height: 15),

                        // إنشاء خيار الإعلانات
                        _buildSwitchTile(

                          // عنوان الخيار
                          'الإعلانات',

                          // وصف الخيار
                          'استقبال الإعلانات الخاصة بفريق الصيانة',

                          // القيمة الحالية للخيار
                          announcements,

                          // المفتاح المرتبط بهذا الإعداد
                          'announcements',
                        ),
                      ],

                      // التحقق إذا كان المستخدم Admin
                      if (widget.role == 'admin') ...[

                        // إنشاء خيار تنبيهات النظام
                        _buildSwitchTile(

                          // عنوان الخيار
                          'تنبيهات النظام',

                          // وصف الخيار
                          'استقبال تنبيهات مهمة متعلقة بالنظام',

                          // القيمة الحالية للخيار
                          systemAlerts,

                          // المفتاح المرتبط بهذا الإعداد
                          'systemAlerts',
                        ),

                        // إضافة فراغ عمودي
                        const SizedBox(height: 15),

                        // إنشاء خيار نشاط المستخدمين
                        _buildSwitchTile(

                          // عنوان الخيار
                          'نشاط المستخدمين',

                          // وصف الخيار
                          'استقبال إشعارات حول نشاط المستخدمين والبلاغات',

                          // القيمة الحالية للخيار
                          reportUpdates,

                          // المفتاح المرتبط بهذا الإعداد
                          'reportUpdates',
                        ),

                        // إضافة فراغ عمودي
                        const SizedBox(height: 15),

                        // إنشاء خيار الإعلانات
                        _buildSwitchTile(

                          // عنوان الخيار
                          'الإعلانات',

                          // وصف الخيار
                          'استقبال إشعارات عند إنشاء أو تحديث الإعلانات',

                          // القيمة الحالية للخيار
                          announcements,

                          // المفتاح المرتبط بهذا الإعداد
                          'announcements',
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );
  }

    // Widget مخصصة لإنشاء خيار إشعارات مع Switch
  Widget _buildSwitchTile(

    // عنوان الإعداد
    String title,

    // وصف الإعداد
    String subtitle,

    // القيمة الحالية للإعداد
    bool value,

    // المفتاح المرتبط بالإعداد
    String key,
  ) {

    // التحقق إذا كان هذا الإعداد قيد الحفظ حالياً
    final isSaving = _savingKey == key;

    // إنشاء Container يحتوي الإعداد
    return Container(

      // جعل العنصر يأخذ كامل العرض
      width: double.infinity,

      // إضافة Padding داخلي
      padding: const EdgeInsets.all(16),

      // تنسيق شكل الحاوية
      decoration: BoxDecoration(

        // لون الخلفية
        color: AppColors.lightCardGreen,

        // جعل الحواف دائرية
        borderRadius: BorderRadius.circular(18),
      ),

      // ترتيب العناصر بشكل أفقي
      child: Row(

        children: [

          // جعل المحتوى النصي يأخذ المساحة المتبقية
          Expanded(

            // ترتيب النصوص بشكل عمودي
            child: Column(

              // محاذاة النصوص لبداية السطر
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                // عرض عنوان الإعداد
                Text(

                  // النص المرسل للدالة
                  title,

                  // تنسيق النص
                  style: const TextStyle(

                    // حجم الخط
                    fontSize: 17,

                    // جعل الخط عريض
                    fontWeight: FontWeight.bold,

                    // لون النص
                    color: AppColors.darkGreyText,

                    // استخدام خط Cairo
                    fontFamily: 'Cairo',
                  ),
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 5),

                // عرض وصف الإعداد
                Text(

                  // النص المرسل للدالة
                  subtitle,

                  // تنسيق النص
                  style: const TextStyle(

                    // حجم الخط
                    fontSize: 14,

                    // لون النص
                    color: AppColors.greyText,

                    // استخدام خط Cairo
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),

          // التحقق إذا كان الإعداد قيد الحفظ
          isSaving

              // عرض مؤشر تحميل أثناء الحفظ
              ? const SizedBox(

                  // عرض المؤشر
                  width: 28,

                  // ارتفاع المؤشر
                  height: 28,

                  // إنشاء مؤشر التحميل
                  child: CircularProgressIndicator(

                    // سماكة المؤشر
                    strokeWidth: 2,

                    // لون المؤشر
                    color: AppColors.primaryGreen,
                  ),
                )

              // عرض Switch عند عدم وجود عملية حفظ
              : Switch(

                  // القيمة الحالية للـ Switch
                  value: value,

                  // لون الدائرة عند التفعيل
                  activeThumbColor: AppColors.primaryGreen,

                  // تنفيذ التحديث عند تغيير القيمة
                  onChanged: (newValue) {

                    // استدعاء دالة تحديث الإعداد
                    _updateSetting(key, newValue);
                  },
                ),
        ],
      ),
    );
  }
}