// استيراد نوع البيانات الثنائية للصور
import 'dart:typed_data';

// استيراد مكتبة Flutter الأساسية
import 'package:flutter/material.dart';

// استيراد ألوان التطبيق
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// استيراد صفحة إسناد المهمة
import 'assign_task_page.dart';

// استيراد صفحة تحديث الحالة
import 'update_status_page.dart';

// استيراد خدمة تحميل الصور من Firestore
import '../services/firestore_image_service.dart';

// صفحة تفاصيل البلاغ للموظف
class EmployeeReportDetailsPage extends StatelessWidget {

  // رقم البلاغ
  final String reportId;

  // حالة البلاغ
  final String status;

  // عنوان البلاغ
  final String title;

  // موقع البلاغ
  final String location;

  // وصف البلاغ
  final String description;

  // تصنيف البلاغ
  final String category;

  // مستوى الخطورة
  final String urgencyLevel;

  // عدد البلاغات المشابهة
  final int similarReportsCount;

  // مسار الصورة
  final String imagePath;

  // رابط الصورة
  final String imageUrl;

  // معرف الصورة داخل Firestore
  final String reportImageId;

  // المُنشئ
  const EmployeeReportDetailsPage({
    super.key,

    // قيم افتراضية للبيانات
    this.reportId = '',
    this.status = "Pending",
    this.title = "Street light not working",
    this.location = "Main Street – City Center",
    this.description =
        "The street light has not been working for two days, causing poor visibility at night.",
    this.category = "general",
    this.urgencyLevel = "Low",
    this.similarReportsCount = 1,
    this.imagePath = '',
    this.imageUrl = '',
    this.reportImageId = '',
  });

  @override
  Widget build(BuildContext context) {

    // بناء واجهة الصفحة
    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // شريط التطبيق العلوي
      appBar: AppBar(

        backgroundColor: AppColors.white,

        elevation: 0,

        centerTitle: true,

        // زر الرجوع
        leading: IconButton(

          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),

          onPressed: () => Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(
          'تفاصيل البلاغ',

          style: TextStyle(
            color: AppColors.primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        child: LayoutConfig.centerLayout(

          child: SingleChildScrollView(

            child: Center(

              child: ConstrainedBox(

                // أقصى عرض للواجهة
                constraints: const BoxConstraints(
                  maxWidth: 360,
                ),

                child: Padding(

                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment.center,

                    children: [

                      // عرض حالة البلاغ
                      _buildStatusBadge(

                        _formatStatus(status),

                        _getStatusColor(status),
                      ),

                      // مسافة
                      const SizedBox(height: 14),

                      // بطاقة معلومات البلاغ
                      Container(

                        width: double.infinity,

                        padding: const EdgeInsets.all(14),

                        decoration: BoxDecoration(

                          color: AppColors.lightCardGreen,

                          borderRadius:
                              BorderRadius.circular(10),
                        ),

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [

                            // عنوان البلاغ
                            Text(

                              title,

                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                fontFamily: 'Cairo',
                              ),
                            ),

                                                        // مسافة بين العناصر
                            const SizedBox(height: 8),

                            // صف يحتوي على أيقونة الموقع ونص الموقع
                            Row(
                              children: [

                                // أيقونة الموقع
                                const Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: Colors.redAccent,
                                ),

                                // مسافة صغيرة بعد الأيقونة
                                const SizedBox(width: 4),

                                // جعل نص الموقع يتمدد ضمن المساحة المتاحة
                                Expanded(
                                  child: Text(

                                    // عرض موقع البلاغ
                                    location,

                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // مسافة بين الموقع والتصنيف
                            const SizedBox(height: 10),

                            // عرض تصنيف البلاغ
                            Text(

                              // تحويل قيمة التصنيف إلى نص عربي مفهوم
                              'التصنيف: ${_categoryText(category)}',

                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueGrey,
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // مسافة بين التصنيف والأولوية
                            const SizedBox(height: 10),

                            // عرض مستوى الأولوية أو الخطورة
                            Text(

                              // تحويل قيمة الأولوية إلى نص عربي
                              'الأولوية: ${_urgencyText(urgencyLevel)}',

                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // مسافة صغيرة
                            const SizedBox(height: 4),

                            // عرض عدد البلاغات المشابهة
                            Text(

                              // إظهار عدد البلاغات المشابهة
                              'البلاغات المشابهة: $similarReportsCount',

                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple,
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // مسافة قبل قسم الوصف
                            const SizedBox(height: 12),

                            // عنوان قسم الوصف
                            const Text(
                              'الوصف',

                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // مسافة بين العنوان والوصف
                            const SizedBox(height: 8),

                            // عرض وصف البلاغ
                            Text(

                              // نص الوصف القادم من قاعدة البيانات
                              description,

                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),

                      // مسافة بين بطاقة البيانات والصورة
                      const SizedBox(height: 20),

                      // عرض الصورة المرفقة بالبلاغ
                      _buildPhotoCard(),

                      // مسافة بعد الصورة
                      const SizedBox(height: 12),

                      // عنوان قسم الإجراءات
                      const Text(
                        'الإجراءات',

                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreyText,
                          fontFamily: 'Cairo',
                        ),
                      ),
                                            // مسافة بين عنوان الإجراءات وبطاقة الأزرار
                      const SizedBox(height: 8),

                      // بطاقة تحتوي على أزرار الإجراءات الخاصة بالبلاغ
                      Container(

                        // جعل البطاقة تمتد على كامل العرض
                        width: double.infinity,

                        // إضافة مسافات داخلية
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),

                        // تنسيق البطاقة
                        decoration: BoxDecoration(
                          color: AppColors.lightCardGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),

                        child: Column(
                          children: [

                            // زر إسناد البلاغ إلى فريق الصيانة
                            SizedBox(
                              width: 175,
                              height: 55,

                              child: ElevatedButton(

                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryGreen,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),

                                // الانتقال إلى صفحة إسناد المهمة
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(

                                      builder: (context) => AssignTaskPage(

                                        // تمرير رقم البلاغ
                                        reportId: reportId,

                                        // تمرير عنوان البلاغ
                                        title: title,

                                        // تمرير وصف البلاغ
                                        description: description,

                                        // تمرير موقع البلاغ
                                        locationText: location,

                                        // تمرير التصنيف
                                        category: category,

                                        // اقتراح فريق الصيانة المناسب بناءً على التصنيف
                                        aiSuggestedTeam:
                                            _mapCategoryToTeam(category),

                                        // اقتراح مستوى الأولوية بناءً على درجة الخطورة
                                        aiPriority:
                                            _mapUrgencyToPriority(
                                              urgencyLevel,
                                            ),
                                      ),
                                    ),
                                  );
                                },

                                child: const Text(
                                  'إسناد للصيانة',

                                  textAlign: TextAlign.center,

                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ),
                            ),

                            // مسافة بين الزرين
                            const SizedBox(height: 14),

                            // زر تحديث حالة البلاغ
                            SizedBox(
                              width: 175,
                              height: 55,

                              child: ElevatedButton(

                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      AppColors.inProgressBlue,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),

                                // الانتقال إلى صفحة تحديث الحالة
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(

                                      builder: (context) =>
                                          UpdateStatusPage(

                                        // تمرير رقم البلاغ
                                        reportId: reportId,

                                        // تمرير الحالة الحالية للبلاغ
                                        initialStatus: status,
                                      ),
                                    ),
                                  );
                                },

                                child: const Text(
                                  'تحديث الحالة',

                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ),
                            ),
                          ],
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
   // تحويل تصنيف البلاغ إلى فريق الصيانة المناسب
  String _mapCategoryToTeam(String category) {

    // تحويل النص إلى أحرف صغيرة لتسهيل المقارنة
    final value = category.toLowerCase();

    // التحقق إذا كان التصنيف متعلق بالكهرباء
    if (value.contains('electrical') ||
        value.contains('electric') ||
        value.contains('light') ||
        value.contains('streetlight')) {

      // إرجاع فريق الكهرباء
      return 'electrical';
    }

    // التحقق إذا كان التصنيف متعلق بالمياه
    if (value.contains('water') ||
        value.contains('leak') ||
        value.contains('pipe') ||
        value.contains('sewage')) {

      // إرجاع فريق المياه
      return 'water';
    }

    // التحقق إذا كان التصنيف متعلق بالطرق
    if (value.contains('road') ||
        value.contains('pothole') ||
        value.contains('hole') ||
        value.contains('street')) {

      // إرجاع فريق الطرق
      return 'road';
    }

    // التحقق إذا كان التصنيف متعلق بالنظافة
    if (value.contains('clean')) {

      // إرجاع فريق النظافة
      return 'cleaning';
    }

    // التحقق إذا كان التصنيف متعلق بالمرور
    if (value.contains('traffic')) {

      // إرجاع فريق المرور
      return 'traffic';
    }

    // التحقق إذا كان التصنيف متعلق بالسلامة
    if (value.contains('safety')) {

      // إرجاع فريق السلامة
      return 'safety';
    }

    // في حال لم يتم العثور على تصنيف مطابق
    return 'general';
  }

  // تحويل مستوى الخطورة إلى مستوى أولوية
  String _mapUrgencyToPriority(String urgency) {

    // تحويل النص إلى أحرف صغيرة
    final value = urgency.toLowerCase();

    // إذا كانت الخطورة عالية
    if (value.contains('high')) {

      // إرجاع أولوية عالية
      return 'high';
    }

    // إذا كانت الخطورة متوسطة
    if (value.contains('medium')) {

      // إرجاع أولوية متوسطة
      return 'medium';
    }

    // القيمة الافتراضية
    return 'low';
  }

  // تحويل اسم التصنيف إلى نص عربي مفهوم
  String _categoryText(String value) {

    // تحويل النص إلى أحرف صغيرة
    final categoryValue = value.toLowerCase();

    // تصنيف الكهرباء
    if (categoryValue.contains('electrical') ||
        categoryValue.contains('electric')) {
      return 'كهرباء';
    }

    // تصنيف المياه
    if (categoryValue.contains('water')) {
      return 'مياه';
    }

    // تصنيف الطرق
    if (categoryValue.contains('road')) {
      return 'طرق';
    }

    // تصنيف النظافة
    if (categoryValue.contains('clean')) {
      return 'نظافة';
    }

    // تصنيف المرور
    if (categoryValue.contains('traffic')) {
      return 'مرور';
    }

    // تصنيف السلامة
    if (categoryValue.contains('safety')) {
      return 'سلامة';
    }

    // التصنيف العام
    if (categoryValue.contains('general')) {
      return 'عام';
    }

    // إرجاع القيمة الأصلية إذا لم يتم التعرف عليها
    return value;
  }

  // تحويل مستوى الخطورة إلى نص عربي
  String _urgencyText(String value) {

    // تحويل النص إلى أحرف صغيرة
    final urgencyValue = value.toLowerCase();

    // أولوية عالية
    if (urgencyValue.contains('high')) {
      return 'عالية';
    }

    // أولوية متوسطة
    if (urgencyValue.contains('medium')) {
      return 'متوسطة';
    }

    // أولوية منخفضة
    if (urgencyValue.contains('low')) {
      return 'منخفضة';
    }

    // إرجاع القيمة الأصلية
    return value;
  }

  // تحويل حالة البلاغ من الإنجليزية إلى العربية
  String _formatStatus(String status) {

    // تحويل النص إلى أحرف صغيرة
    final value = status.toLowerCase();

    // حالة قيد الانتظار
    if (value == 'pending' ||
        value == 'underreview') {
      return 'قيد الانتظار';
    }

    // حالة قيد المعالجة
    if (value == 'inprogress' ||
        value == 'in progress') {
      return 'قيد المعالجة';
    }

    // حالة تم الحل
    if (value == 'resolved') {
      return 'تم الحل';
    }

    // حالة مرفوض
    if (value == 'rejected') {
      return 'مرفوض';
    }

    // حالة مُسندة لفريق
    if (value == 'assigned') {
      return 'مُسندة';
    }

    // إرجاع الحالة الأصلية إذا لم تتم مطابقتها
    return status;
  }
    // بناء بطاقة الصورة المرفقة بالبلاغ
  Widget _buildPhotoCard() {

    // التحقق إذا لم يكن هناك صورة مرتبطة بالبلاغ
    if (reportImageId.isEmpty) {

      // عرض بطاقة افتراضية بدون صورة
      return Container(

        width: double.infinity,

        padding: const EdgeInsets.symmetric(
          vertical: 18,
        ),

        decoration: BoxDecoration(
          color: AppColors.lightCardGreen,
          borderRadius: BorderRadius.circular(10),
        ),

        child: const Column(
          children: [

            // أيقونة الصورة الافتراضية
            Icon(
              Icons.image,
              size: 52,
              color: AppColors.greyText,
            ),

            // مسافة
            SizedBox(height: 10),

            // عنوان القسم
            Text(
              'الصورة المرفقة',

              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      );
    }

    // تحميل الصورة من Firestore
    return FutureBuilder<Uint8List?>(
      future: FirestoreImageService().getReportImageBytes(

        // تمرير معرف الصورة
        imageId: reportImageId,
      ),

      builder: (context, snapshot) {

        // أثناء تحميل الصورة
        if (snapshot.connectionState ==
            ConnectionState.waiting) {

          return Container(

            width: double.infinity,
            height: 180,

            decoration: BoxDecoration(
              color: AppColors.lightCardGreen,
              borderRadius: BorderRadius.circular(10),
            ),

            child: const Center(

              // مؤشر التحميل
              child: CircularProgressIndicator(
                color: AppColors.primaryGreen,
              ),
            ),
          );
        }

        // تخزين بيانات الصورة
        final bytes = snapshot.data;

        // إذا فشل تحميل الصورة
        if (bytes == null) {

          return Container(

            width: double.infinity,

            padding: const EdgeInsets.symmetric(
              vertical: 18,
            ),

            decoration: BoxDecoration(
              color: AppColors.lightCardGreen,
              borderRadius: BorderRadius.circular(10),
            ),

            child: const Column(
              children: [

                // أيقونة صورة تالفة
                Icon(
                  Icons.broken_image,
                  size: 52,
                  color: AppColors.greyText,
                ),

                // مسافة
                SizedBox(height: 10),

                // رسالة الخطأ
                Text(
                  'تعذر تحميل الصورة',

                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          );
        }

        // عرض الصورة بنجاح
        return Column(
          children: [

            // قص الصورة بزوايا دائرية
            ClipRRect(

              borderRadius: BorderRadius.circular(10),

              child: Image.memory(

                // بيانات الصورة القادمة من Firestore
                bytes,

                height: 180,
                width: double.infinity,

                // جعل الصورة تغطي كامل المساحة
                fit: BoxFit.cover,
              ),
            ),

            // مسافة بعد الصورة
            const SizedBox(height: 10),

            // عنوان الصورة
            const Text(
              'الصورة المرفقة',

              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        );
      },
    );
  }

  // بناء شارة حالة البلاغ
  Widget _buildStatusBadge(
    String text,
    Color color,
  ) {

    return Container(

      // مسافات داخلية للشارة
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),

      // تنسيق الشارة
      decoration: BoxDecoration(

        // لون شفاف حسب الحالة
        color: color.withValues(alpha: 0.12),

        borderRadius: BorderRadius.circular(8),
      ),

      // نص الحالة
      child: Text(

        text,

        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 13,
          fontFamily: 'Cairo',
        ),
      ),
    );
  }

  // تحديد لون الحالة حسب قيمتها
  Color _getStatusColor(String status) {

    // تحويل النص إلى أحرف صغيرة للمقارنة
    final value = status.toLowerCase();

    // حالة قيد الانتظار
    if (value == "pending" ||
        value == "underreview") {

      return AppColors.pendingOrange;

    // حالة قيد المعالجة
    } else if (value == "inprogress" ||
        value == "in progress") {

      return AppColors.inProgressBlue;

    // أي حالة أخرى تعتبر منجزة
    } else {

      return AppColors.resolvedGreen;
    }
  }
}