// استيراد مكتبة Flutter الخاصة بالواجهات
import 'package:flutter/material.dart';

// استيراد ألوان التطبيق المخصصة
import '../core/app_colors.dart';

// استيراد إعدادات التخطيط المركزي للواجهات
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد المستخدم في الصفحات
import '../core/green_frame_page.dart';

// استيراد خدمة التعامل مع البلاغات
import '../services/report_service.dart';

// صفحة تحديث حالة البلاغ
class UpdateStatusPage extends StatefulWidget {

  // رقم البلاغ المراد تحديثه
  final String reportId;

  // الحالة الحالية للبلاغ
  final String initialStatus;

  // المُنشئ
  const UpdateStatusPage({
    super.key,

    required this.reportId,
    required this.initialStatus,
  });

  @override
  State<UpdateStatusPage> createState() =>
      _UpdateStatusPageState();
}

// State الخاص بصفحة تحديث الحالة
class _UpdateStatusPageState
    extends State<UpdateStatusPage> {

  // الحالة الحالية للبلاغ
  late String currentStatus;

  // الحالة التي سيختارها الموظف
  late String selectedStatus;

  // متحكم حقل الملاحظات
  final TextEditingController _notesController =
      TextEditingController();

  // متغير لمعرفة هل عملية الحفظ جارية أم لا
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    // تحويل الحالة القادمة من الصفحة السابقة
    // إلى الصيغة الموحدة داخل النظام
    currentStatus =
        _normalizeStatus(widget.initialStatus);

    // جعل الحالة المختارة تساوي الحالة الحالية مبدئياً
    selectedStatus = currentStatus;
  }

  // توحيد أسماء الحالات المختلفة
  String _normalizeStatus(String status) {

    // تحويل النص إلى أحرف صغيرة للمقارنة
    final normalized = status.toLowerCase();

    // حالات الانتظار
    if (normalized == 'pending' ||
        normalized == 'underreview') {
      return 'pending';
    }

    // حالات المعالجة
    if (normalized == 'in progress' ||
        normalized == 'inprogress') {
      return 'inProgress';
    }

    // حالة المهمة المسندة
    if (normalized == 'assigned') {
      return 'assigned';
    }

    // حالة البلاغ المنتهي
    if (normalized == 'resolved') {
      return 'resolved';
    }

    // القيمة الافتراضية
    return 'inProgress';
  }

  // حفظ الحالة الجديدة
  Future<void> _saveStatus() async {

    // التحقق من وجود رقم البلاغ
    if (widget.reportId.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('رقم البلاغ غير موجود'),
        ),
      );

      return;
    }

    // تشغيل حالة التحميل
    setState(() {
      _isSaving = true;
    });

    try {

      // إنشاء كائن من خدمة البلاغات
      final reportService = ReportService();

      // تحديث حالة البلاغ داخل قاعدة البيانات
      await reportService.updateReportStatus(

        // رقم البلاغ
        reportId: widget.reportId,

        // الحالة الجديدة
        status: selectedStatus,

        // ملاحظات الموظف
        employeeNotes: _notesController.text,
      );

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // تحديث الحالة الحالية محلياً
      setState(() {
        currentStatus = selectedStatus;
      });

      // إظهار رسالة نجاح
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم تحديث الحالة بنجاح',
          ),
        ),
      );

      // العودة للصفحة السابقة
      Navigator.pop(context);

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // إظهار رسالة فشل
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'فشل تحديث الحالة، حاول مرة أخرى',
          ),
        ),
      );

    } finally {

      // إيقاف حالة التحميل
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

    @override
  Widget build(BuildContext context) {

    // بناء واجهة صفحة تحديث الحالة
    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // شريط التطبيق العلوي
      appBar: AppBar(

        // لون خلفية AppBar
        backgroundColor: AppColors.white,

        // إزالة الظل
        elevation: 0,

        // توسيط العنوان
        centerTitle: true,

        // زر الرجوع للصفحة السابقة
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),

          onPressed: () => Navigator.pop(context),
        ),

        // عنوان الصفحة
        title: const Text(
          'تحديث الحالة',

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

        // توسيط المحتوى حسب إعدادات التطبيق
        child: LayoutConfig.centerLayout(

          child: SingleChildScrollView(

            child: Center(

              child: ConstrainedBox(

                // تحديد أقصى عرض للواجهة
                constraints:
                    const BoxConstraints(maxWidth: 360),

                child: Padding(

                  // مسافات داخلية حول المحتوى
                  padding: const EdgeInsets.all(20),

                  child: Column(

                    children: [

                      // بطاقة عرض الحالة الحالية
                      _greenCard(

                        child: Column(

                          children: [

                            // عنوان القسم
                            const Text(
                              'الحالة الحالية',

                              style: TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                fontSize: 16,
                                fontFamily:
                                    'Cairo',
                              ),
                            ),

                            const SizedBox(
                                height: 28),

                            // عرض الحالة الحالية للبلاغ
                            Text(

                              _statusText(
                                  currentStatus),

                              style: TextStyle(
                                fontSize: 18,

                                fontWeight:
                                    FontWeight.bold,

                                color:
                                    _getStatusColor(
                                  currentStatus,
                                ),

                                fontFamily:
                                    'Cairo',
                              ),
                            ),

                            const SizedBox(
                                height: 20),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      // بطاقة اختيار الحالة الجديدة
                      _greenCard(

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            // عنوان القسم
                            const Text(
                              'تحديث الحالة',

                              style: TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                fontSize: 16,
                                fontFamily:
                                    'Cairo',
                              ),
                            ),

                            const SizedBox(
                                height: 14),

                            // خيار قيد الانتظار
                            _statusOption(
                              "pending",
                              "قيد الانتظار",
                              AppColors
                                  .pendingOrange,
                            ),

                            const SizedBox(
                                height: 8),

                            // خيار قيد المعالجة
                            _statusOption(
                              "inProgress",
                              "قيد المعالجة",
                              AppColors
                                  .inProgressBlue,
                            ),
                                                        const SizedBox(
                                height: 8),

                            // خيار تغيير الحالة إلى "مُسندة"
                            _statusOption(
                              "assigned",
                              "مُسندة",
                              Colors
                                  .purpleAccent,
                            ),

                            const SizedBox(
                                height: 8),

                            // خيار تغيير الحالة إلى "تم الحل"
                            _statusOption(
                              "resolved",
                              "تم الحل",
                              AppColors
                                  .resolvedGreen,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      // بطاقة الملاحظات الإضافية
                      _greenCard(
                        child: Column(
                          children: [

                            // عنوان القسم
                            const Text(
                              'ملاحظات إضافية',
                              style: TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                fontSize: 16,
                                fontFamily:
                                    'Cairo',
                              ),
                              textAlign:
                                  TextAlign.center,
                            ),

                            const SizedBox(
                                height: 14),

                            // حاوية حقل إدخال الملاحظات
                            Container(
                              decoration:
                                  BoxDecoration(
                                color: Colors
                                    .green
                                    .shade400,

                                borderRadius:
                                    BorderRadius
                                        .circular(
                                            12),
                              ),

                              // حقل كتابة الملاحظات
                              child: TextField(
                                controller:
                                    _notesController,

                                maxLines: 3,

                                style:
                                    const TextStyle(
                                  color:
                                      Colors.white,
                                  fontFamily:
                                      'Cairo',
                                ),

                                decoration:
                                    const InputDecoration(

                                  // النص الافتراضي
                                  hintText:
                                      'أدخل ملاحظات إضافية',

                                  hintStyle:
                                      TextStyle(
                                    color: Colors
                                        .white70,
                                    fontFamily:
                                        'Cairo',
                                  ),

                                  // المسافات الداخلية
                                  contentPadding:
                                      EdgeInsets
                                          .all(
                                              14),

                                  // إزالة حدود الحقل
                                  border:
                                      InputBorder
                                          .none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // زر حفظ الحالة الجديدة
                      SizedBox(
                        width: double.infinity,
                        height: 60,

                        child: ElevatedButton(

                          style:
                              ElevatedButton.styleFrom(

                            backgroundColor:
                                AppColors.primaryGreen,

                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                      30),
                            ),
                          ),

                          // تعطيل الزر أثناء الحفظ
                          onPressed:
                              _isSaving
                                  ? null
                                  : _saveStatus,

                          child: _isSaving

                              // مؤشر تحميل أثناء الحفظ
                              ? const CircularProgressIndicator(
                                  color:
                                      Colors.white,
                                )
                                                            // نص الزر عندما لا تكون عملية الحفظ جارية
                              : const Text(
                                  'حفظ الحالة',

                                  style: TextStyle(
                                    fontSize: 18,

                                    color:
                                        Colors.white,

                                    fontWeight:
                                        FontWeight.bold,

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

  // تحويل قيمة الحالة الداخلية إلى نص عربي ظاهر للمستخدم
  String _statusText(String status) {

    if (status == "pending") {
      return "قيد الانتظار";
    }

    if (status == "inProgress") {
      return "قيد المعالجة";
    }

    if (status == "assigned") {
      return "مُسندة";
    }

    // الحالة الافتراضية هي تم الحل
    return "تم الحل";
  }

  // إنشاء بطاقة خضراء موحدة التصميم داخل الصفحة
  Widget _greenCard({
    required Widget child,
  }) {

    return Container(

      width: double.infinity,

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(

        color: AppColors.lightCardGreen,

        borderRadius:
            BorderRadius.circular(12),
      ),

      child: child,
    );
  }

  // عنصر اختيار حالة معينة من الحالات المتاحة
  Widget _statusOption(
    String value,
    String text,
    Color color,
  ) {

    // التحقق إذا كانت هذه الحالة هي المحددة حالياً
    final isSelected =
        selectedStatus == value;

    return GestureDetector(

      // عند الضغط يتم تغيير الحالة المختارة
      onTap: () {
        setState(() {
          selectedStatus = value;
        });
      },

      child: Row(
        children: [

          // نقطة ملونة تدل على نوع الحالة
          Text(
            "•",

            style: TextStyle(
              color: color,

              fontSize: 28,

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(width: 6),

          // اسم الحالة
          Text(
            text,

            style: TextStyle(

              color: isSelected
                  ? Colors.black
                  : Colors.black87,

              fontWeight:
                  FontWeight.bold,

              fontSize: 16,

              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  // إرجاع اللون المناسب لكل حالة
  Color _getStatusColor(
    String status,
  ) {

    // لون قيد الانتظار
    if (status == "pending") {
      return AppColors.pendingOrange;
    }

    // لون قيد المعالجة
    else if (status == "inProgress") {
      return AppColors.inProgressBlue;
    }

    // لون المهمة المسندة
    else if (status == "assigned") {
      return Colors.purpleAccent;
    }

    // لون تم الحل
    else {
      return AppColors.resolvedGreen;
    }
  }

  // التخلص من الـ Controller عند إغلاق الصفحة
  @override
  void dispose() {

    _notesController.dispose();

    super.dispose();
  }
}