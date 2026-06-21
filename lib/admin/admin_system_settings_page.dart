// استيراد مكتبة Flutter الخاصة ببناء الواجهات
import 'package:flutter/material.dart';

// استيراد ألوان التطبيق
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد خدمة إعدادات النظام
import '../services/system_settings_service.dart';

// صفحة إعدادات النظام الخاصة بالمدير
class AdminSystemSettingsPage extends StatefulWidget {

  // Constructor
  const AdminSystemSettingsPage({super.key});

  @override
  State<AdminSystemSettingsPage> createState() =>
      _AdminSystemSettingsPageState();
}

// State الخاص بالصفحة
class _AdminSystemSettingsPageState
    extends State<AdminSystemSettingsPage> {

  // كائن خدمة إعدادات النظام
  final SystemSettingsService _settingsService =
      SystemSettingsService();

  // وضع الصيانة
  bool maintenanceMode = false;

  // السماح بإنشاء بلاغات جديدة
  bool allowNewReports = true;

  // السماح بتسجيل مستخدمين جدد
  bool allowNewRegistrations = true;

  // حالة تحميل البيانات
  bool _isLoading = true;

  // المفتاح الجاري حفظه حالياً
  String? _savingKey;

  @override
  void initState() {
    super.initState();

    // تحميل الإعدادات عند فتح الصفحة
    _loadSettings();
  }

  // تحميل إعدادات النظام من قاعدة البيانات
  Future<void> _loadSettings() async {
    try {

      // جلب الإعدادات
      final settings =
          await _settingsService.getSystemSettings();

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      setState(() {

        // تحميل وضع الصيانة
        maintenanceMode =
            settings['maintenanceMode'] ?? false;

        // تحميل إعداد السماح بالبلاغات
        allowNewReports =
            settings['allowNewReports'] ?? true;

        // تحميل إعداد السماح بالتسجيل
        allowNewRegistrations =
            settings['allowNewRegistrations'] ?? true;

        // انتهاء التحميل
        _isLoading = false;
      });

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      setState(() {

        // إيقاف التحميل عند الخطأ
        _isLoading = false;
      });

      // عرض رسالة خطأ
      _showMessage('فشل تحميل إعدادات النظام');
    }
  }

  // إرجاع القيمة الحالية للإعداد المطلوب
  bool _getValue(String key) {

    // وضع الصيانة
    if (key == 'maintenanceMode') {
      return maintenanceMode;
    }

    // السماح بالبلاغات
    if (key == 'allowNewReports') {
      return allowNewReports;
    }

    // السماح بالتسجيل
    if (key == 'allowNewRegistrations') {
      return allowNewRegistrations;
    }

    // قيمة افتراضية
    return false;
  }

  // تعديل القيمة محلياً داخل الصفحة
  void _setValue(String key, bool value) {

    // تحديث وضع الصيانة
    if (key == 'maintenanceMode') {

      maintenanceMode = value;

    // تحديث السماح بالبلاغات
    } else if (key == 'allowNewReports') {

      allowNewReports = value;

    // تحديث السماح بالتسجيل
    } else if (key == 'allowNewRegistrations') {

      allowNewRegistrations = value;
    }
  }

  // تحديث الإعداد في قاعدة البيانات
  Future<void> _updateSetting(
    String key,
    bool value,
  ) async {

    // حفظ القيمة القديمة
    final oldValue = _getValue(key);

    setState(() {

      // تحديث القيمة مباشرة في الواجهة
      _setValue(key, value);

      // تحديد الإعداد الجاري حفظه
      _savingKey = key;
    });

    try {

      // حفظ التعديل في قاعدة البيانات
      await _settingsService.updateSystemSetting(
        key: key,
        value: value,
      );

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      setState(() {

        // استرجاع القيمة القديمة عند الفشل
        _setValue(key, oldValue);
      });

      // عرض رسالة خطأ
      _showMessage('فشل حفظ الإعداد');

    } finally {

      // التأكد أن الصفحة ما زالت موجودة
      if (mounted) {

        setState(() {

          // إنهاء حالة الحفظ
          _savingKey = null;
        });
      }
    }
  }

    // عرض رسالة للمستخدم باستخدام SnackBar
  void _showMessage(String message) {

    // إظهار SnackBar في أسفل الشاشة
    ScaffoldMessenger.of(context).showSnackBar(

      // محتوى الرسالة
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    // بناء واجهة الصفحة
    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // شريط التطبيق العلوي
      appBar: AppBar(

        // لون الخلفية
        backgroundColor: AppColors.white,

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
          onPressed: () => Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(
          'إعدادات النظام',

          // تنسيق العنوان
          style: TextStyle(
            color: AppColors.primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        // تطبيق تخطيط الصفحة الموحد
        child: LayoutConfig.centerLayout(

          // إذا كانت البيانات قيد التحميل
          child: _isLoading

              // إظهار مؤشر تحميل
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryGreen,
                  ),
                )

              // بعد انتهاء التحميل
              : SingleChildScrollView(

                  // حواف داخلية
                  padding: const EdgeInsets.all(25),

                  child: Column(
                    children: [

                      // أيقونة الإعدادات
                      const Icon(
                        Icons.settings,
                        size: 90,
                        color: AppColors.primaryGreen,
                      ),

                      // مسافة
                      const SizedBox(height: 25),

                      // عنوان القسم
                      const Text(
                        'إدارة إعدادات النظام',

                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreyText,
                          fontFamily: 'Cairo',
                        ),
                      ),

                      // مسافة
                      const SizedBox(height: 10),

                      // وصف الصفحة
                      const Text(
                        'يمكنك التحكم بسلوك التطبيق العام من هنا.',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: AppColors.greyText,
                          fontFamily: 'Cairo',
                        ),
                      ),

                      // مسافة
                      const SizedBox(height: 30),

                      // مفتاح وضع الصيانة
                      _buildSwitchTile(

                        // اسم الإعداد
                        title: 'وضع الصيانة',

                        // شرح الإعداد
                        subtitle:
                            'اعتبار النظام تحت الصيانة بشكل مؤقت.',

                        // القيمة الحالية
                        value: maintenanceMode,

                        // اسم المفتاح في قاعدة البيانات
                        keyName: 'maintenanceMode',
                      ),

                      // مسافة
                      const SizedBox(height: 15),

                      // مفتاح السماح بالبلاغات الجديدة
                      _buildSwitchTile(

                        // اسم الإعداد
                        title: 'السماح بالبلاغات الجديدة',

                        // شرح الإعداد
                        subtitle:
                            'السماح للمواطنين بإرسال بلاغات جديدة.',

                        // القيمة الحالية
                        value: allowNewReports,

                        // اسم المفتاح
                        keyName: 'allowNewReports',
                      ),

                                           // مسافة بين عناصر الإعدادات
                      const SizedBox(height: 15),

                      // خيار السماح بإنشاء حسابات جديدة
                      _buildSwitchTile(

                        // عنوان الإعداد
                        title: 'السماح بالتسجيل الجديد',

                        // وصف الإعداد
                        subtitle:
                            'السماح للمستخدمين الجدد بإنشاء حسابات.',

                        // القيمة الحالية للإعداد
                        value: allowNewRegistrations,

                        // اسم المفتاح المستخدم في قاعدة البيانات
                        keyName: 'allowNewRegistrations',
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // بناء عنصر إعداد يحتوي على عنوان ووصف ومفتاح تشغيل/إيقاف
  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required String keyName,
  }) {

    // التحقق إذا كان هذا الإعداد قيد الحفظ حالياً
    final isSaving = _savingKey == keyName;

    return Container(

      // جعل العنصر بعرض كامل الحاوية
      width: double.infinity,

      // إضافة حواف داخلية
      padding: const EdgeInsets.all(16),

      // تنسيق الخلفية والشكل
      decoration: BoxDecoration(
        color: AppColors.lightCardGreen,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        children: [

          // قسم النصوص
          Expanded(
            child: Column(

              // محاذاة النصوص للبداية
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                // عنوان الإعداد
                Text(
                  title,

                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreyText,
                    fontFamily: 'Cairo',
                  ),
                ),

                // مسافة بين العنوان والوصف
                const SizedBox(height: 5),

                // وصف الإعداد
                Text(
                  subtitle,

                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.greyText,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),

          // إذا كان الإعداد قيد الحفظ
          isSaving

              // عرض مؤشر تحميل
              ? const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryGreen,
                  ),
                )

              // وإلا عرض زر التبديل
              : Switch(

                  // القيمة الحالية للمفتاح
                  value: value,

                  // لون المفتاح عند التفعيل
                  activeThumbColor:
                      AppColors.primaryGreen,

                  // عند تغيير القيمة
                  onChanged: (newValue) {

                    // تحديث الإعداد في قاعدة البيانات
                    _updateSetting(
                      keyName,
                      newValue,
                    );
                  },
                ),
        ],
      ),
    );
  }
}