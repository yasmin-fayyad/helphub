// استيراد مكتبة Flutter الخاصة بالواجهات
import 'package:flutter/material.dart';

// استيراد ألوان المشروع
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط العامة
import '../core/layout_config.dart';

// استيراد الإطار الأخضر المستخدم في الصفحات
import '../core/green_frame_page.dart';

// استيراد خدمة تفضيلات العمل
import '../services/work_preferences_service.dart';

// صفحة تفضيلات العمل
class WorkPreferencesPage extends StatefulWidget {

  // Constructor للصفحة
  const WorkPreferencesPage({super.key});

  @override

  // إنشاء الـ State الخاص بالصفحة
  State<WorkPreferencesPage> createState() =>
      _WorkPreferencesPageState();
}

// State الخاص بصفحة تفضيلات العمل
class _WorkPreferencesPageState
    extends State<WorkPreferencesPage> {

  // إنشاء كائن من خدمة تفضيلات العمل
  final WorkPreferencesService _preferencesService =
      WorkPreferencesService();

  // هل المستخدم يريد استقبال الإشعارات؟
  bool receiveNotifications = true;

  // هل المستخدم متاح لاستقبال المهام؟
  bool availableForTasks = true;

  // حالة تحميل البيانات
  bool _isLoading = true;

  // المفتاح الذي يتم حفظه حالياً
  String? _savingKey;

  @override
  void initState() {

    // استدعاء initState الأساسي
    super.initState();

    // تحميل التفضيلات عند فتح الصفحة
    _loadPreferences();
  }

  // دالة جلب التفضيلات من Firestore
  Future<void> _loadPreferences() async {

    try {

      // الحصول على التفضيلات من الخدمة
      final preferences =
          await _preferencesService.getPreferences();

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // تحديث الواجهة
      setState(() {

        // تحميل قيمة الإشعارات
        receiveNotifications =
            preferences['receiveNotifications'] ?? true;

        // تحميل قيمة استقبال المهام
        availableForTasks =
            preferences['availableForTasks'] ?? true;

        // إنهاء حالة التحميل
        _isLoading = false;
      });

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // إيقاف التحميل عند حدوث خطأ
      setState(() {
        _isLoading = false;
      });

      // عرض رسالة خطأ
      _showMessage(
        'فشل تحميل تفضيلات العمل',
      );
    }
  }

  // إرجاع القيمة الحالية محلياً حسب المفتاح
  bool _getLocalValue(String key) {

    // إذا كان المفتاح خاص بالإشعارات
    if (key == 'receiveNotifications') {
      return receiveNotifications;
    }

    // إذا كان المفتاح خاص بالمهام
    if (key == 'availableForTasks') {
      return availableForTasks;
    }

    // قيمة افتراضية
    return false;
  }

  // تحديث القيمة محلياً
  void _setLocalValue(
    String key,
    bool value,
  ) {

    // تحديث حالة الإشعارات
    if (key == 'receiveNotifications') {

      receiveNotifications = value;

    // تحديث حالة استقبال المهام
    } else if (
        key == 'availableForTasks') {

      availableForTasks = value;
    }
  }

  // حفظ التفضيل الجديد
  Future<void> _updatePreference(
    String key,
    bool value,
  ) async {

    // حفظ القيمة القديمة في حال فشل الحفظ
    final oldValue =
        _getLocalValue(key);

    // تحديث الواجهة مباشرة
    setState(() {

      // تحديث القيمة محلياً
      _setLocalValue(key, value);

      // تحديد العنصر الجاري حفظه
      _savingKey = key;
    });

    try {

      // حفظ القيمة في Firestore
      await _preferencesService.updatePreference(
        key: key,
        value: value,
      );

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // استرجاع القيمة القديمة عند الفشل
      setState(() {
        _setLocalValue(
          key,
          oldValue,
        );
      });

      // عرض رسالة خطأ
      _showMessage(
        'فشل حفظ الإعداد',
      );

    } finally {

      // إزالة مؤشر الحفظ
      if (mounted) {
        setState(() {
          _savingKey = null;
        });
      }
    }
  }

  // دالة عرض رسالة SnackBar
  void _showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(

        // محتوى الرسالة
        content: Text(message),
      ),
    );
  }

    @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // إنشاء الصفحة الرئيسية
    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // شريط العنوان العلوي
      appBar: AppBar(

        // لون خلفية AppBar
        backgroundColor: AppColors.white,

        // إزالة الظل
        elevation: 0,

        // توسيط العنوان
        centerTitle: true,

        // عنوان الصفحة
        title: const Text(

          // نص العنوان
          'تفضيلات العمل',

          // تنسيق العنوان
          style: TextStyle(
            color: AppColors.primaryGreen,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        child: LayoutConfig.centerLayout(

          // إذا كانت البيانات قيد التحميل
          child: _isLoading

              // عرض مؤشر تحميل
              ? const Center(

                  child: CircularProgressIndicator(

                    // لون مؤشر التحميل
                    color: AppColors.primaryGreen,
                  ),
                )

              // بعد انتهاء التحميل
              : Padding(

                  // مسافة داخلية
                  padding: const EdgeInsets.all(25),

                  child: Column(

                    children: [

                      // خيار استقبال إشعارات المهام
                      _buildSwitchTile(

                        // عنوان الخيار
                        title: 'استقبال إشعارات المهام',

                        // القيمة الحالية
                        value: receiveNotifications,

                        // المفتاح المستخدم للحفظ
                        keyName: 'receiveNotifications',
                      ),

                      // فراغ بين العناصر
                      const SizedBox(height: 10),

                      // خيار استقبال المهام الجديدة
                      _buildSwitchTile(

                        // عنوان الخيار
                        title: 'متاح لاستلام المهام',

                        // القيمة الحالية
                        value: availableForTasks,

                        // المفتاح المستخدم للحفظ
                        keyName: 'availableForTasks',
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // عنصر Switch مخصص
  Widget _buildSwitchTile({

    // عنوان العنصر
    required String title,

    // قيمة التفعيل الحالية
    required bool value,

    // اسم المفتاح داخل قاعدة البيانات
    required String keyName,
  }) {

    // هل هذا العنصر يتم حفظه الآن؟
    final isSaving =
        _savingKey == keyName;

    return Container(

      // تصميم الحاوية
      decoration: BoxDecoration(

        // لون الخلفية
        color: AppColors.lightCardGreen,

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(18),
      ),

      // إذا كان الحفظ جارياً
      child: isSaving

          // عرض مؤشر تحميل بدلاً من Switch
          ? ListTile(

              // عنوان العنصر
              title: Text(

                title,

                style: const TextStyle(
                  fontFamily: 'Cairo',
                ),
              ),

              // مؤشر تحميل صغير
              trailing: const SizedBox(

                width: 26,
                height: 26,

                child: CircularProgressIndicator(

                  // سماكة الخط
                  strokeWidth: 2,

                  // لون المؤشر
                  color: AppColors.primaryGreen,
                ),
              ),
            )

          // إذا لم يكن هناك حفظ جارٍ
          : SwitchListTile(

              // عنوان العنصر
              title: Text(

                title,

                style: const TextStyle(
                  fontFamily: 'Cairo',
                ),
              ),

              // قيمة الـ Switch الحالية
              value: value,

              // لون زر التفعيل
              activeThumbColor:
                  AppColors.primaryGreen,

              // عند تغيير القيمة
              onChanged: (newValue) {

                // حفظ القيمة الجديدة
                _updatePreference(

                  // اسم الإعداد
                  keyName,

                  // القيمة الجديدة
                  newValue,
                );
              },
            ),
    );
  }
}