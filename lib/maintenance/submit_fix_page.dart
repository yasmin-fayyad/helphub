// استيراد مكتبة Flutter لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد مكتبة اختيار الصور
import 'package:image_picker/image_picker.dart';

// استيراد مكتبة التعامل مع الملفات
import 'dart:io';

// استيراد ألوان المشروع
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد خدمة البلاغات والمهام
import '../services/report_service.dart';

// صفحة إنهاء المهمة
class SubmitFixPage extends StatefulWidget {

  // رقم المهمة
  final String taskId;

  // رقم البلاغ المرتبط بالمهمة
  final String reportId;

  // Constructor
  const SubmitFixPage({
    super.key,
    required this.taskId,
    required this.reportId,
  });

  @override
  State<SubmitFixPage> createState() => _SubmitFixPageState();
}

class _SubmitFixPageState extends State<SubmitFixPage> {

  // الصورة المختارة بعد الإصلاح
  File? _image;

  // كائن اختيار الصور
  final ImagePicker _picker = ImagePicker();

  // متغير لمعرفة هل العملية جارية أم لا
  bool _isSubmitting = false;

  // دالة اختيار صورة من المعرض
  Future<void> _pickImage() async {

    // فتح المعرض واختيار صورة
    final XFile? pickedFile = await _picker.pickImage(

      // مصدر الصورة من المعرض
      source: ImageSource.gallery,

      // جودة الصورة
      imageQuality: 70,
    );

    // إذا تم اختيار صورة
    if (pickedFile != null) {

      setState(() {

        // حفظ الصورة داخل المتغير
        _image = File(pickedFile.path);
      });
    }
  }

  // دالة إنهاء المهمة
  Future<void> _markAsResolved() async {

    // التأكد من وجود رقم المهمة ورقم البلاغ
    if (widget.taskId.trim().isEmpty ||
        widget.reportId.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          // رسالة خطأ
          content: Text('بيانات المهمة غير مكتملة'),
        ),
      );

      return;
    }

    // تشغيل مؤشر التحميل
    setState(() {
      _isSubmitting = true;
    });

    try {

      // إنشاء كائن من خدمة البلاغات
      final reportService = ReportService();

      // تحديث المهمة كمنجزة
      await reportService.completeMaintenanceTask(

        // رقم المهمة
        taskId: widget.taskId,

        // رقم البلاغ
        reportId: widget.reportId,

        // مسار صورة الإصلاح
        completionImagePath: _image?.path ?? '',
      );

      if (!mounted) return;

      // رسالة نجاح
      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text('تم إنهاء المهمة بنجاح'),
        ),
      );

      // العودة لأول صفحة في التطبيق
      Navigator.of(context).popUntil(
        (route) => route.isFirst,
      );

    } catch (e) {

      if (!mounted) return;

      // رسالة فشل
      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text(
            'فشل إنهاء المهمة، حاول مرة أخرى',
          ),
        ),
      );

    } finally {

      // إيقاف التحميل
      if (mounted) {

        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      // لون الخلفية
      backgroundColor: AppColors.white,

      appBar: AppBar(

        // لون خلفية AppBar
        backgroundColor: AppColors.white,

        // إزالة الظل
        elevation: 0,

        // توسيط العنوان
        centerTitle: true,

        // زر الرجوع
        leading: IconButton(

          icon: const Icon(
            Icons.arrow_back,

            // لون الأيقونة
            color: Colors.black,
          ),

          // الرجوع للصفحة السابقة
          onPressed: () => Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(
          'إنهاء المهمة',

          style: TextStyle(

            // لون النص
            color: AppColors.primaryGreen,

            // سماكة الخط
            fontWeight: FontWeight.bold,

            // حجم الخط
            fontSize: 24,

            // نوع الخط
            fontFamily: 'Cairo',
          ),
        ),
      ),
            // محتوى الصفحة داخل الإطار الأخضر
      body: GreenFramePage(

        child: LayoutConfig.centerLayout(

          child: SingleChildScrollView(

            child: Center(

              child: ConstrainedBox(

                // تحديد أقصى عرض للمحتوى
                constraints:
                    const BoxConstraints(maxWidth: 360),

                child: Padding(

                  // هوامش داخلية
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),

                  child: Column(

                    // توسيط العناصر أفقياً
                    crossAxisAlignment:
                        CrossAxisAlignment.center,

                    children: [

                      // مسافة علوية
                      const SizedBox(height: 10),

                      // أيقونة تمثل صفحة إنهاء المهمة
                      const Icon(
                        Icons.settings,

                        // حجم الأيقونة
                        size: 90,

                        // لون الأيقونة
                        color: AppColors.primaryGreen,
                      ),

                      // مسافة بعد الأيقونة
                      const SizedBox(height: 20),

                      // عند الضغط يتم اختيار صورة
                      GestureDetector(

                        // استدعاء دالة اختيار الصورة
                        onTap: _pickImage,

                        child: Container(

                          // عرض كامل
                          width: double.infinity,

                          // هوامش داخلية
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 36,
                          ),

                          decoration: BoxDecoration(

                            // لون الخلفية
                            color:
                                AppColors.lightCardGreen,

                            // تدوير الحواف
                            borderRadius:
                                BorderRadius.circular(12),
                          ),

                          child: const Column(

                            children: [

                              // أيقونة الكاميرا
                              Icon(
                                Icons.camera_alt,

                                // حجم الأيقونة
                                size: 28,
                              ),

                              // مسافة
                              SizedBox(height: 8),

                              // عنوان القسم
                              Text(
                                'إرفاق صورة بعد الإصلاح',

                                // توسيط النص
                                textAlign:
                                    TextAlign.center,

                                style: TextStyle(

                                  // حجم الخط
                                  fontSize: 17,

                                  // سماكة الخط
                                  fontWeight:
                                      FontWeight.bold,

                                  // لون النص
                                  color: Colors.black,

                                  // نوع الخط
                                  fontFamily:
                                      'Cairo',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // مسافة بعد مربع رفع الصورة
                      const SizedBox(height: 12),

                      // عرض الصورة المختارة إذا كانت موجودة
                      if (_image != null)

                        ClipRRect(

                          // تدوير حواف الصورة
                          borderRadius:
                              BorderRadius.circular(12),

                          child: Image.file(

                            // الصورة المختارة
                            _image!,

                            // ارتفاع الصورة
                            height: 150,

                            // عرض الصورة
                            width: double.infinity,

                            // طريقة عرض الصورة
                            fit: BoxFit.cover,
                          ),
                        ),

                      // مسافة قبل الزر
                      const SizedBox(height: 26),

                      // حاوية الزر
                      SizedBox(

                        // عرض الزر
                        width: 220,

                        // ارتفاع الزر
                        height: 58,

                        child: ElevatedButton(

                          style:
                              ElevatedButton.styleFrom(

                            // لون الزر
                            backgroundColor:
                                AppColors.primaryGreen,

                            // إزالة الظل
                            elevation: 0,

                            // شكل الزر
                            shape:
                                RoundedRectangleBorder(

                              borderRadius:
                                  BorderRadius.circular(
                                      18),
                            ),
                          ),

                          // تعطيل الزر أثناء الإرسال
                          onPressed: _isSubmitting
                              ? null
                              : _markAsResolved,

                          child: _isSubmitting

                              // دائرة تحميل أثناء التنفيذ
                              ? const CircularProgressIndicator(
                                  color:
                                      Colors.white,
                                )

                              // النص الطبيعي للزر
                              : const Text(
                                  'تأكيد الإصلاح',

                                  style: TextStyle(

                                    // حجم الخط
                                    fontSize: 20,

                                    // لون النص
                                    color:
                                        Colors.white,

                                    // سماكة الخط
                                    fontWeight:
                                        FontWeight.bold,

                                    // نوع الخط
                                    fontFamily:
                                        'Cairo',
                                  ),
                                ),
                        ),
                      ),
                                            // مسافة بين الزر والنص السفلي
                      const SizedBox(height: 18),

                      // رسالة توضيحية للمستخدم
                      const Text(
                        'سيتم إغلاق المهمة وتحديث حالة البلاغ بعد التأكيد',

                        // توسيط النص
                        textAlign: TextAlign.center,

                        style: TextStyle(

                          // حجم الخط
                          fontSize: 14,

                          // لون النص
                          color:
                              AppColors.darkGreyText,

                          // سماكة الخط
                          fontWeight:
                              FontWeight.w600,

                          // نوع الخط
                          fontFamily: 'Cairo',
                        ),
                      ),

                      // مسافة سفلية أخيرة
                      const SizedBox(height: 20),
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