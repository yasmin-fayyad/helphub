// استيراد مكتبة Flutter لبناء واجهات المستخدم
import 'package:flutter/material.dart';

// استيراد ملف الألوان الموحدة للتطبيق
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط الموحد
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد للصفحات
import '../core/green_frame_page.dart';

// استيراد خدمة الإعلانات
import '../services/announcement_service.dart';

// صفحة إنشاء إعلان جديد
class CreateAnnouncementPage extends StatefulWidget {

  // Constructor
  const CreateAnnouncementPage({super.key});

  @override
  State<CreateAnnouncementPage> createState() =>
      _CreateAnnouncementPageState();
}

// State الخاص بصفحة إنشاء الإعلان
class _CreateAnnouncementPageState
    extends State<CreateAnnouncementPage> {

  // Controller لحقل عنوان الإعلان
  final TextEditingController _titleController =
      TextEditingController();

  // Controller لحقل وصف الإعلان
  final TextEditingController _descriptionController =
      TextEditingController();

  // كائن خدمة الإعلانات للتعامل مع Firestore
  final AnnouncementService _announcementService =
      AnnouncementService();

  // متغير لتتبع حالة النشر
  bool _isPublishing = false;

  // دالة نشر الإعلان
  Future<void> _publishAnnouncement() async {

    // طباعة رسالة في Debug عند الضغط على زر النشر
    debugPrint('PUBLISH BUTTON CLICKED');

    // الحصول على عنوان الإعلان بعد إزالة الفراغات
    final title = _titleController.text.trim();

    // الحصول على وصف الإعلان بعد إزالة الفراغات
    final description =
        _descriptionController.text.trim();

    // طباعة العنوان في Debug
    debugPrint('TITLE: $title');

    // طباعة الوصف في Debug
    debugPrint('DESCRIPTION: $description');

    // التحقق من أن الحقول غير فارغة
    if (title.isEmpty || description.isEmpty) {

      // عرض رسالة تنبيه للمستخدم
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى إدخال عنوان الإعلان والتفاصيل',
          ),
        ),
      );

      // إيقاف تنفيذ الدالة
      return;
    }

    // تفعيل حالة التحميل
    setState(() {
      _isPublishing = true;
    });

    try {

      // رسالة Debug قبل استدعاء خدمة الإعلانات
      debugPrint('CALLING ANNOUNCEMENT SERVICE');

      // إنشاء الإعلان في قاعدة البيانات
      final id =
          await _announcementService.createAnnouncement(
        title: title,
        description: description,
      );

      // طباعة معرف الإعلان الذي تم إنشاؤه
      debugPrint(
        'ANNOUNCEMENT CREATED WITH ID: $id',
      );

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة نجاح
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم نشر الإعلان بنجاح',
          ),
        ),
      );

      // العودة للصفحة السابقة
      Navigator.pop(context);

    } catch (e) {

      // طباعة الخطأ في Debug
      debugPrint('ANNOUNCEMENT ERROR: $e');

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض نافذة الخطأ
      showDialog(

        context: context,

        builder: (context) => AlertDialog(

          // عنوان نافذة الخطأ
          title: const Text(
            'خطأ في الإعلان',
          ),

          // نص الخطأ
          content: Text(e.toString()),

          // أزرار النافذة
          actions: [

            // زر الإغلاق
            TextButton(

              // إغلاق نافذة الخطأ
              onPressed: () =>
                  Navigator.pop(context),

              // نص الزر
              child: const Text('موافق'),
            ),
          ],
        ),
      );

    } finally {

      // بعد انتهاء العملية سواء نجحت أو فشلت
      if (mounted) {

        setState(() {

          // إيقاف حالة التحميل
          _isPublishing = false;
        });
      }
    }
  }

    @override
  void dispose() {

    // تحرير Controller الخاص بعنوان الإعلان
    _titleController.dispose();

    // تحرير Controller الخاص بوصف الإعلان
    _descriptionController.dispose();

    // استدعاء dispose الخاص بالأب
    super.dispose();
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
          onPressed: () =>
              Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(
          'إنشاء إعلان',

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

        // تطبيق التخطيط الموحد
        child: LayoutConfig.centerLayout(

          child: SingleChildScrollView(

            child: Center(

              child: ConstrainedBox(

                // تحديد أقصى عرض للمحتوى
                constraints:
                    const BoxConstraints(
                  maxWidth: 360,
                ),

                child: Padding(

                  // الحواف الداخلية
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),

                  child: Column(

                    // محاذاة العناصر للبداية
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      // أيقونة الإعلان
                      const Center(
                        child: Icon(
                          Icons.campaign,
                          size: 70,
                          color: AppColors
                              .primaryGreen,
                        ),
                      ),

                      // مسافة
                      const SizedBox(height: 20),

                      // عنوان حقل عنوان الإعلان
                      const Text(
                        'عنوان الإعلان',

                        style: TextStyle(
                          fontSize: 17,
                          fontWeight:
                              FontWeight.bold,
                          color: AppColors
                              .darkGreyText,
                          fontFamily: 'Cairo',
                        ),
                      ),

                      // مسافة
                      const SizedBox(height: 10),

                      // حاوية حقل العنوان
                      Container(

                        decoration: BoxDecoration(

                          // لون الخلفية
                          color: AppColors
                              .lightCardGreen,

                          // تدوير الحواف
                          borderRadius:
                              BorderRadius
                                  .circular(18),
                        ),

                        child: TextField(

                          // Controller الخاص بالعنوان
                          controller:
                              _titleController,

                          // تنسيق النص المدخل
                          style:
                              const TextStyle(
                            fontFamily:
                                'Cairo',
                          ),

                          // تنسيق الحقل
                          decoration:
                              const InputDecoration(

                            // النص الإرشادي
                            hintText:
                                'أدخل عنوان الإعلان',

                            // إزالة حدود الحقل
                            border:
                                InputBorder
                                    .none,

                            // الحواف الداخلية
                            contentPadding:
                                EdgeInsets.all(
                                    16),
                          ),
                        ),
                      ),

                                           // مسافة بين حقل العنوان وحقل التفاصيل
                      const SizedBox(height: 22),

                      // عنوان قسم تفاصيل الإعلان
                      const Text(
                        'تفاصيل الإعلان',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight:
                              FontWeight.bold,
                          color: AppColors
                              .darkGreyText,
                          fontFamily: 'Cairo',
                        ),
                      ),

                      // مسافة بين العنوان وحقل الإدخال
                      const SizedBox(height: 10),

                      // حاوية حقل تفاصيل الإعلان
                      Container(
                        decoration: BoxDecoration(

                          // لون خلفية الحقل
                          color: AppColors
                              .lightCardGreen,

                          // تدوير زوايا الحقل
                          borderRadius:
                              BorderRadius
                                  .circular(18),
                        ),

                        // حقل إدخال تفاصيل الإعلان
                        child: TextField(

                          // Controller الخاص بالتفاصيل
                          controller:
                              _descriptionController,

                          // السماح بعدة أسطر
                          maxLines: 6,

                          // تنسيق النص المدخل
                          style:
                              const TextStyle(
                            fontFamily:
                                'Cairo',
                          ),

                          // إعدادات الحقل
                          decoration:
                              const InputDecoration(

                            // نص إرشادي داخل الحقل
                            hintText:
                                'أدخل تفاصيل الإعلان',

                            // إزالة حدود الحقل
                            border:
                                InputBorder
                                    .none,

                            // الحواف الداخلية للنص
                            contentPadding:
                                EdgeInsets.all(
                                    16),
                          ),
                        ),
                      ),

                      // مسافة قبل زر النشر
                      const SizedBox(height: 30),

                      // تحديد حجم زر النشر
                      SizedBox(
                        width: double.infinity,
                        height: 56,

                        // زر نشر الإعلان
                        child: ElevatedButton(

                          // تنسيق الزر
                          style:
                              ElevatedButton.styleFrom(

                            // لون الزر
                            backgroundColor:
                                AppColors
                                    .primaryGreen,

                            // شكل الزر
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                          28),
                            ),
                          ),

                          // إذا كان النشر جارياً يتم تعطيل الزر
                          onPressed:
                              _isPublishing
                                  ? null
                                  : _publishAnnouncement,

                          // عرض مؤشر تحميل أثناء النشر
                          child: _isPublishing
                              ? const CircularProgressIndicator(
                                  color:
                                      Colors
                                          .white,
                                )

                              // نص الزر عند عدم النشر
                              : const Text(
                                  'نشر الإعلان',
                                  style:
                                      TextStyle(
                                    fontSize:
                                        18,
                                    color: Colors
                                        .white,
                                    fontWeight:
                                        FontWeight
                                            .bold,
                                    fontFamily:
                                        'Cairo',
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}