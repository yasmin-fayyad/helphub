// استيراد مكتبة Uint8List للتعامل مع بيانات الصور الثنائية
import 'dart:typed_data';

// استيراد Firebase Authentication للحصول على المستخدم الحالي
import 'package:firebase_auth/firebase_auth.dart';

// استيراد عناصر Flutter الخاصة بالواجهات
import 'package:flutter/material.dart';

// استيراد مكتبة اختيار الصور
import 'package:image_picker/image_picker.dart';

// استيراد مكتبة تحديد الموقع الجغرافي
import 'package:geolocator/geolocator.dart';

// استيراد ألوان التطبيق
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط
import '../core/layout_config.dart';

// استيراد إطار التصميم الأخضر
import '../core/green_frame_page.dart';

// استيراد صفحة نجاح إنشاء البلاغ
import 'success_page.dart';

// استيراد خدمة البلاغات
import '../services/report_service.dart';

// استيراد خدمة حفظ الصور داخل Firestore
import '../services/firestore_image_service.dart';

// استيراد خدمة تحليل الذكاء الاصطناعي
import '../services/report_ai_service.dart';

// صفحة إنشاء بلاغ جديد
class CreateReportPage extends StatefulWidget {

  // Constructor
  const CreateReportPage({
    super.key,
  });

  @override
  State<CreateReportPage> createState() =>
      _CreateReportPageState();
}

// State الخاص بالصفحة
class _CreateReportPageState
    extends State<CreateReportPage> {

  // Controller لحقل عنوان البلاغ
  final TextEditingController
      _titleController =
      TextEditingController();

  // Controller لحقل الموقع
  final TextEditingController
      _locationController =
      TextEditingController();

  // Controller لحقل الوصف
  final TextEditingController
      _descriptionController =
      TextEditingController();

  // كائن لاختيار الصور
  final ImagePicker _picker =
      ImagePicker();

  // خدمة حفظ الصور
  final FirestoreImageService
      _firestoreImageService =
      FirestoreImageService();

  // خدمة تحليل البلاغ بالذكاء الاصطناعي
  final ReportAiService
      _reportAiService =
      ReportAiService();

  // الصورة المختارة
  XFile? _selectedImage;

  // بيانات الصورة المختارة
  Uint8List? _selectedImageBytes;

  // متغير لمنع التكرار أثناء الإرسال
  bool _isSubmitting = false;

  // اختيار صورة من المعرض
  Future<void> pickFromGallery() async {

    // فتح المعرض واختيار صورة
    final picked =
        await _picker.pickImage(

      source: ImageSource.gallery,

      // تصغير العرض لتقليل الحجم
      maxWidth: 600,

      // تقليل الجودة لتوفير المساحة
      imageQuality: 35,
    );

    // إذا تم اختيار صورة
    if (picked != null) {

      // قراءة بيانات الصورة
      final bytes =
          await picked.readAsBytes();

      // تحديث الواجهة
      setState(() {

        // حفظ الصورة المختارة
        _selectedImage = picked;

        // حفظ بيانات الصورة
        _selectedImageBytes = bytes;
      });
    }
  }

  // التقاط صورة من الكاميرا
  Future<void> pickFromCamera() async {

    // فتح الكاميرا
    final picked =
        await _picker.pickImage(

      source: ImageSource.camera,

      // تصغير العرض
      maxWidth: 600,

      // تقليل الجودة
      imageQuality: 35,
    );

    // إذا تم التقاط صورة
    if (picked != null) {

      // قراءة بيانات الصورة
      final bytes =
          await picked.readAsBytes();

      // تحديث الواجهة
      setState(() {

        // حفظ الصورة
        _selectedImage = picked;

        // حفظ بيانات الصورة
        _selectedImageBytes = bytes;
      });
    }
  }

  // جلب الموقع الحالي للمستخدم
  Future<void> getLocation() async {

    // متغير للتحقق من تشغيل GPS
    bool serviceEnabled;

    // متغير لصلاحيات الموقع
    LocationPermission permission;

    // التحقق من تشغيل خدمة الموقع
    serviceEnabled =
        await Geolocator
            .isLocationServiceEnabled();

    // إذا كانت الخدمة مغلقة
    if (!serviceEnabled) {

      // إظهار رسالة للمستخدم
      _showMessage(
        'خدمة الموقع غير مفعلة',
      );

      return;
    }

    // التحقق من الصلاحيات الحالية
    permission =
        await Geolocator
            .checkPermission();

    // إذا لم يتم منح الصلاحية
    if (permission ==
        LocationPermission.denied) {

      // طلب الصلاحية من المستخدم
      permission =
          await Geolocator
              .requestPermission();

      // إذا رفض المستخدم
      if (permission ==
          LocationPermission.denied) {

        // إظهار رسالة
        _showMessage(
          'تم رفض صلاحية الموقع',
        );

        return;
      }
    }

    // إذا تم رفض الصلاحية بشكل دائم
    if (permission ==
        LocationPermission
            .deniedForever) {

      // إظهار رسالة
      _showMessage(
        'تم رفض صلاحية الموقع بشكل دائم',
      );

      return;
    }

    // جلب الإحداثيات الحالية
    final position =
        await Geolocator
            .getCurrentPosition(

      locationSettings:
          const LocationSettings(

        // استخدام أعلى دقة متاحة
        accuracy:
            LocationAccuracy.high,
      ),
    );

    // تحديث حقل الموقع
    setState(() {

      // حفظ خط العرض وخط الطول
      _locationController.text =
          '${position.latitude}, ${position.longitude}';
    });
  }

    // دالة إرسال البلاغ إلى قاعدة البيانات
  Future<void> _submitReport() async {

    // جلب عنوان البلاغ بعد حذف الفراغات
    final title =
        _titleController.text.trim();

    // جلب وصف البلاغ بعد حذف الفراغات
    final description =
        _descriptionController.text.trim();

    // جلب الموقع بعد حذف الفراغات
    final location =
        _locationController.text.trim();

    // التحقق من أن جميع الحقول المطلوبة معبأة
    if (
        title.isEmpty ||
        description.isEmpty ||
        location.isEmpty
    ) {

      // إظهار رسالة للمستخدم
      _showMessage(
        'يرجى تعبئة عنوان البلاغ والوصف والموقع',
      );

      return;
    }

    // الحصول على المستخدم الحالي
    final user =
        FirebaseAuth.instance.currentUser;

    // التحقق من وجود مستخدم مسجل دخول
    if (user == null) {

      // إظهار رسالة خطأ
      _showMessage(
        'يجب تسجيل الدخول أولاً',
      );

      return;
    }

    // تشغيل مؤشر التحميل
    setState(() {
      _isSubmitting = true;
    });

    try {

      // إنشاء كائن من خدمة البلاغات
      final reportService =
          ReportService();

      // إنشاء البلاغ داخل Firestore
      final reportId =
          await reportService.createReport(

        // عنوان البلاغ
        title: title,

        // وصف البلاغ
        description: description,

        // موقع البلاغ
        locationText: location,

        // اسم الصورة المختارة إن وجدت
        imagePath:
            _selectedImage?.name ?? '',
      );

      // تحليل البلاغ باستخدام الذكاء الاصطناعي
      final aiAnalysis =
          await _reportAiService.analyzeReport(

        // عنوان البلاغ
        title: title,

        // وصف البلاغ
        description: description,

        // موقع البلاغ
        locationText: location,

        // استثناء البلاغ الحالي من المقارنة
        excludeReportId: reportId,
      );

      // حفظ نتائج التحليل داخل البلاغ
      await _reportAiService
          .saveAnalysisToReport(

        // رقم البلاغ
        reportId: reportId,

        // بيانات التحليل
        analysis: aiAnalysis,
      );

      // التحقق من وجود صورة مرفقة
      if (_selectedImageBytes != null) {

        // حفظ الصورة داخل Firestore
        await _firestoreImageService
            .saveReportImage(

          // رقم البلاغ
          reportId: reportId,

          // رقم المستخدم
          userId: user.uid,

          // بيانات الصورة
          imageBytes:
              _selectedImageBytes!,
        );
      }

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // الانتقال إلى صفحة النجاح
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const SuccessPage(),
        ),
      );

    } catch (e) {

      // التحقق إذا كان البلاغ مشابهاً لبلاغ آخر
      if (
          e.toString().contains(
            'Possible duplicate',
          )
      ) {

        // رسالة وجود بلاغ مشابه
        _showMessage(
          'يوجد بلاغ مشابه بالقرب من هذا الموقع',
        );

      } else {

        // رسالة خطأ عامة
        _showMessage(
          'فشل إرسال البلاغ',
        );
      }

    } finally {

      // إيقاف مؤشر التحميل
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // دالة عرض رسالة SnackBar للمستخدم
  void _showMessage(
    String message,
  ) {

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  void dispose() {

    // تحرير Controller العنوان
    _titleController.dispose();

    // تحرير Controller الموقع
    _locationController.dispose();

    // تحرير Controller الوصف
    _descriptionController.dispose();

    super.dispose();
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

        backgroundColor:
            AppColors.white,

        elevation: 0,

        // زر الرجوع
        leading: IconButton(

          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),

          // منع الرجوع أثناء الإرسال
          onPressed:
              _isSubmitting
                  ? null
                  : () =>
                      Navigator.pop(
                        context,
                      ),
        ),

        centerTitle: true,

        // عنوان الصفحة
        title: const Text(
          'إنشاء بلاغ',

          style: TextStyle(
            color:
                AppColors.primaryGreen,

            fontWeight:
                FontWeight.bold,

            fontSize: 24,

            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        child:
            LayoutConfig.centerLayout(

          child: SingleChildScrollView(

            child: Center(

              child: ConstrainedBox(

                // تحديد أقصى عرض للنموذج
                constraints:
                    const BoxConstraints(
                  maxWidth: 360,
                ),

                child: Padding(

                  padding:
                      const EdgeInsets.symmetric(

                    horizontal: 25,

                    vertical: 20,
                  ),

                  child: Column(

                    children: [

                      // عنوان قسم عنوان البلاغ
                      _buildSectionTitle(
                        'عنوان البلاغ',
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      // حقل إدخال عنوان البلاغ
                      _buildInputField(

                        controller:
                            _titleController,

                        hint:
                            'أدخل عنوان البلاغ',
                      ),

                                            // مسافة بين الأقسام
                      const SizedBox(height: 20),

                      // عنوان قسم وصف البلاغ
                      _buildSectionTitle(
                        'وصف البلاغ',
                      ),

                      // مسافة صغيرة
                      const SizedBox(height: 10),

                      // حقل إدخال وصف البلاغ
                      _buildInputField(

                        // Controller الخاص بالوصف
                        controller:
                            _descriptionController,

                        // النص الإرشادي داخل الحقل
                        hint:
                            'اكتب تفاصيل البلاغ',

                        // ارتفاع الحقل
                        height: 120,

                        // لون خلفية الحقل
                        fillColor:
                            AppColors.lightCardGreen,

                        // عدد الأسطر المسموح بها
                        maxLines: 4,
                      ),

                      // مسافة بين الأقسام
                      const SizedBox(height: 20),

                      // عنوان قسم الموقع
                      _buildSectionTitle(
                        'الموقع',
                      ),

                      // مسافة صغيرة
                      const SizedBox(height: 10),

                      // جعل حقل الموقع قابلاً للضغط
                      GestureDetector(

                        // عند الضغط يتم جلب الموقع الحالي
                        onTap:
                            _isSubmitting
                                ? null
                                : getLocation,

                        child: AbsorbPointer(

                          // منع الكتابة اليدوية داخل الحقل
                          child: _buildInputField(

                            // Controller الخاص بالموقع
                            controller:
                                _locationController,

                            // نص إرشادي
                            hint:
                                'اضغط لتحديد الموقع',

                            // أيقونة الموقع
                            suffixIcon:
                                const Icon(
                              Icons.location_on,

                              color: Colors.red,

                              size: 32,
                            ),
                          ),
                        ),
                      ),

                      // مسافة بعد الموقع
                      const SizedBox(height: 18),

                      // صف يحتوي أزرار الصور
                      Row(

                        // توسيط العناصر
                        mainAxisAlignment:
                            MainAxisAlignment.center,

                        children: [

                          // زر اختيار صورة من المعرض
                          GestureDetector(

                            onTap:
                                _isSubmitting
                                    ? null
                                    : pickFromGallery,

                            child: const Icon(
                              Icons.upload,

                              color: Colors.blue,

                              size: 28,
                            ),
                          ),

                          // مسافة
                          const SizedBox(width: 12),

                          // زر عرض حالة الصورة
                          _buildPhotoButton(),

                          // مسافة
                          const SizedBox(width: 12),

                          // زر فتح الكاميرا
                          GestureDetector(

                            onTap:
                                _isSubmitting
                                    ? null
                                    : pickFromCamera,

                            child: const Icon(
                              Icons.camera_alt,

                              color:
                                  AppColors.darkGreyText,

                              size: 28,
                            ),
                          ),
                        ],
                      ),

                      // مسافة بعد أزرار الصور
                      const SizedBox(height: 15),

                      // عرض الصورة المختارة إذا كانت موجودة
                      if (_selectedImageBytes != null)

                        ClipRRect(

                          // تدوير زوايا الصورة
                          borderRadius:
                              BorderRadius.circular(16),

                          child: Image.memory(

                            // بيانات الصورة المخزنة بالذاكرة
                            _selectedImageBytes!,

                            // ارتفاع الصورة
                            height: 120,

                            // عرض الصورة
                            width: double.infinity,

                            // جعل الصورة تملأ المساحة
                            fit: BoxFit.cover,
                          ),
                        ),

                      // مسافة قبل زر الإرسال
                      const SizedBox(height: 35),

                      // تحديد حجم زر الإرسال
                      SizedBox(

                        width: 220,

                        height: 58,

                        child: ElevatedButton(

                          // تنسيق الزر
                          style:
                              ElevatedButton.styleFrom(

                            backgroundColor:
                                AppColors.primaryGreen,

                            elevation: 0,

                            shape:
                                RoundedRectangleBorder(

                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),
                            ),
                          ),

                          // عند الضغط يتم إرسال البلاغ
                          onPressed:
                              _isSubmitting
                                  ? null
                                  : _submitReport,

                          // إذا كان الإرسال جارياً
                          child: _isSubmitting

                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )

                              // نص الزر
                              : const Text(
                                  'إرسال البلاغ',

                                  style: TextStyle(
                                    fontSize: 20,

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
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // دالة إنشاء عنوان للأقسام داخل الصفحة
  Widget _buildSectionTitle(
    String title,
  ) {

    return Text(

      // النص المرسل للدالة
      title,

      style: const TextStyle(

        // حجم الخط
        fontSize: 18,

        // سماكة الخط
        fontWeight: FontWeight.bold,

        // لون النص
        color:
            AppColors.darkGreyText,

        // نوع الخط
        fontFamily: 'Cairo',
      ),
    );
  }

    // دالة إنشاء حقل إدخال مخصص
  Widget _buildInputField({

    // Controller المسؤول عن الحقل
    required TextEditingController controller,

    // النص الإرشادي داخل الحقل
    required String hint,

    // ارتفاع الحقل (اختياري)
    double? height,

    // عدد الأسطر الافتراضي
    int maxLines = 1,

    // لون الخلفية الافتراضي
    Color fillColor = Colors.white,

    // أيقونة إضافية داخل الحقل (اختيارية)
    Widget? suffixIcon,
  }) {

    return Container(

      // جعل عرض الحقل بعرض الشاشة المتاح
      width: double.infinity,

      // تحديد ارتفاع الحقل
      height: height,

      decoration: BoxDecoration(

        // لون الخلفية
        color: fillColor,

        // تدوير الزوايا
        borderRadius:
            BorderRadius.circular(30),

        // إضافة حدود إذا كان اللون أبيض
        border:
            fillColor == Colors.white

                ? Border.all(
                    color: Colors.grey,
                    width: 3,
                  )

                : null,
      ),

      child: TextField(

        // ربط الحقل بالـ Controller
        controller: controller,

        // عدد الأسطر
        maxLines: maxLines,

        // توسيط النص داخل الحقل
        textAlign: TextAlign.center,

        // تعطيل الحقل أثناء الإرسال
        enabled: !_isSubmitting,

        decoration: InputDecoration(

          // النص الإرشادي
          hintText: hint,

          // تنسيق النص الإرشادي
          hintStyle: const TextStyle(

            color:
                AppColors.greyText,

            fontWeight:
                FontWeight.bold,

            fontFamily: 'Cairo',
          ),

          // الأيقونة الجانبية
          suffixIcon: suffixIcon,

          // المسافات الداخلية
          contentPadding:
              const EdgeInsets.symmetric(

            vertical: 18,

            horizontal: 16,
          ),

          // إزالة حدود TextField الافتراضية
          border: InputBorder.none,
        ),
      ),
    );
  }

  // دالة إنشاء زر إضافة صورة
  Widget _buildPhotoButton() {

    return GestureDetector(

      // عند الضغط يتم فتح المعرض
      onTap:
          _isSubmitting
              ? null
              : pickFromGallery,

      child: Container(

        // عرض الزر
        width: 150,

        // ارتفاع الزر
        height: 60,

        decoration: BoxDecoration(

          // لون الخلفية
          color:
              AppColors.lightCardGreen,

          // تدوير الزوايا
          borderRadius:
              BorderRadius.circular(20),
        ),

        child: const Center(

          child: Text(

            // نص الزر
            'إضافة صورة',

            // توسيط النص
            textAlign: TextAlign.center,

            style: TextStyle(

              // لون النص
              color:
                  AppColors.greyText,

              // سماكة الخط
              fontWeight:
                  FontWeight.bold,

              // حجم الخط
              fontSize: 16,

              // نوع الخط
              fontFamily: 'Cairo',
            ),
          ),
        ),
      ),
    );
  }
}