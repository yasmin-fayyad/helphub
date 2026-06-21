// استيراد مكتبة Flutter الخاصة ببناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المستخدم في المشروع
import '../core/app_colors.dart';

// استيراد نظام التخطيط Layout الخاص بالمشروع
import '../core/layout_config.dart';

// استيراد الإطار الأخضر الموحد للصفحات
import '../core/green_frame_page.dart';

// استيراد خدمة البلاغات للتعامل مع Firestore
import '../services/report_service.dart';

// الواجهة رقم 14: صفحة إسناد مهمة لفريق الصيانة
class AssignTaskPage extends StatefulWidget {

  // رقم البلاغ
  final String reportId;

  // عنوان البلاغ
  final String title;

  // وصف البلاغ
  final String description;

  // موقع البلاغ
  final String locationText;

  // تصنيف البلاغ
  final String category;

  // الفريق المقترح من الذكاء الاصطناعي
  final String aiSuggestedTeam;

  // الأولوية المقترحة من الذكاء الاصطناعي
  final String aiPriority;

  // Constructor للواجهة
  const AssignTaskPage({
    super.key,

    // تمرير رقم البلاغ
    required this.reportId,

    // تمرير العنوان
    required this.title,

    // تمرير الوصف
    required this.description,

    // تمرير الموقع
    required this.locationText,

    // تمرير التصنيف
    required this.category,

    // قيمة افتراضية للفريق المقترح
    this.aiSuggestedTeam = '',

    // قيمة افتراضية للأولوية
    this.aiPriority = 'low',
  });

  @override

  // إنشاء الـ State الخاص بالواجهة
  State<AssignTaskPage> createState() =>
      _AssignTaskPageState();
}

// State الخاص بواجهة إسناد المهمة
class _AssignTaskPageState
    extends State<AssignTaskPage> {

  // الفريق المختار حالياً
  String selectedTeam = "select";

  // الأولوية المختارة حالياً
  String selectedPriority = "low";

  // Controller لحقل الملاحظات
  final TextEditingController
      _notesController =
          TextEditingController();

  // لمعرفة إذا كانت عملية الإسناد جارية
  bool _isAssigning = false;

  @override
  void initState() {

    // استدعاء initState الأساسي
    super.initState();

    // قائمة الفرق المسموح استخدامها
    final validTeams = [

      // فريق الكهرباء
      'electrical',

      // فريق المياه
      'water',

      // فريق الطرق
      'road',

      // فريق النظافة
      'cleaning',

      // فريق المرور
      'traffic',

      // فريق السلامة
      'safety',

      // فريق عام
      'general',
    ];

    // قائمة الأولويات المسموحة
    final validPriorities = [

      // منخفضة
      'low',

      // متوسطة
      'medium',

      // عالية
      'high',
    ];

    // إذا كان الفريق المقترح صالحاً
    if (validTeams.contains(
        widget.aiSuggestedTeam)) {

      // اختياره تلقائياً
      selectedTeam =
          widget.aiSuggestedTeam;
    }

    // إذا كانت الأولوية المقترحة صالحة
    if (validPriorities.contains(
        widget.aiPriority)) {

      // اختيارها تلقائياً
      selectedPriority =
          widget.aiPriority;
    }
  }

  // دالة إسناد المهمة
  Future<void> _assignTask() async {

    // التأكد من اختيار فريق
    if (selectedTeam == "select") {

      // عرض رسالة تنبيه
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى اختيار فريق الصيانة',
          ),
        ),
      );

      // إيقاف تنفيذ الدالة
      return;
    }

    // تشغيل مؤشر التحميل
    setState(() {
      _isAssigning = true;
    });

    try {

      // إنشاء كائن من خدمة البلاغات
      final reportService =
          ReportService();

      // إنشاء المهمة وإسنادها
      await reportService
          .assignReportToMaintenance(

        // رقم البلاغ
        reportId: widget.reportId,

        // عنوان البلاغ
        title: widget.title,

        // وصف البلاغ
        description:
            widget.description,

        // موقع البلاغ
        locationText:
            widget.locationText,

        // الفريق المختار
        maintenanceTeamId:
            selectedTeam,

        // الأولوية المختارة
        priority:
            selectedPriority,

        // ملاحظات الموظف
        employeeNotes:
            _notesController.text,
      );

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة نجاح
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'تم إسناد المهمة بنجاح',
          ),
        ),
      );

      // العودة للصفحة السابقة
      Navigator.pop(context);

    } catch (e) {

      // التأكد أن الصفحة ما زالت موجودة
      if (!mounted) return;

      // عرض رسالة فشل
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'فشل إسناد المهمة، حاول مرة أخرى',
          ),
        ),
      );

    } finally {

      // إيقاف التحميل مهما كانت النتيجة
      if (mounted) {
        setState(() {
          _isAssigning = false;
        });
      }
    }
  }

   @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // قائمة فرق الصيانة المتاحة
    final List<Map<String, String>> teams = [

      // فريق الكهرباء
      {
        "value": "electrical",
        "label": "فريق الكهرباء",
      },

      // فريق المياه
      {
        "value": "water",
        "label": "فريق المياه",
      },

      // فريق الطرق
      {
        "value": "road",
        "label": "فريق الطرق",
      },

      // فريق النظافة
      {
        "value": "cleaning",
        "label": "فريق النظافة",
      },

      // فريق المرور
      {
        "value": "traffic",
        "label": "فريق المرور",
      },

      // فريق السلامة
      {
        "value": "safety",
        "label": "فريق السلامة",
      },

      // الفريق العام
      {
        "value": "general",
        "label": "الفريق العام",
      },
    ];

    // النص الذي سيظهر للفريق المختار
    String selectedTeamText =

        // إذا لم يتم اختيار فريق بعد
        selectedTeam == "select"

            // عرض رسالة افتراضية
            ? "اختر فريق الصيانة"

            // عرض اسم الفريق المختار
            : teams.firstWhere(
                (team) =>
                    team["value"] ==
                    selectedTeam,
              )["label"]!;

    // الصفحة الرئيسية
    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor:
          AppColors.white,

      // شريط العنوان العلوي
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

          // نص العنوان
          'إسناد المهمة',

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

      // محتوى الصفحة
      body: GreenFramePage(

        child: LayoutConfig.centerLayout(

          child: SingleChildScrollView(

            child: Center(

              child: ConstrainedBox(

                // أقصى عرض للمحتوى
                constraints:
                    const BoxConstraints(
                  maxWidth: 360,
                ),

                child: Padding(

                  // هوامش داخلية
                  padding:
                      const EdgeInsets.all(
                    20,
                  ),

                  child: Column(

                    children: [

                      // بطاقة اقتراحات الذكاء الاصطناعي
                      _aiSuggestionCard(),

                      // مسافة
                      const SizedBox(
                        height: 15,
                      ),

                      // بطاقة اختيار فريق الصيانة
                      _greenCard(

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            // عنوان القسم
                            const Text(

                              'فريق الصيانة',

                              style: TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                fontSize: 16,
                                fontFamily:
                                    'Cairo',
                              ),
                            ),

                            // مسافة
                            const SizedBox(
                              height: 10,
                            ),

                            // صندوق اختيار الفريق
                            Container(

                              padding:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),

                              decoration:
                                  BoxDecoration(

                                color: Colors
                                    .grey
                                    .shade300,

                                borderRadius:
                                    BorderRadius
                                        .circular(
                                  20,
                                ),
                              ),

                              child: Row(

                                mainAxisAlignment:
                                    MainAxisAlignment
                                        .spaceBetween,

                                children: [

                                  // اسم الفريق المختار
                                  Text(

                                    selectedTeamText,

                                    style:
                                        const TextStyle(
                                      fontFamily:
                                          'Cairo',
                                    ),
                                  ),

                                  // قائمة اختيار الفرق
                                  PopupMenuButton<
                                      String>(

                                    // عند اختيار فريق
                                    onSelected:
                                        (value) {

                                      // تحديث الواجهة
                                      setState(() {

                                        // حفظ الفريق المختار
                                        selectedTeam =
                                            value;
                                      });
                                    },
                                                                        // بناء عناصر القائمة المنسدلة
                                    itemBuilder: (context) {

                                      // تحويل قائمة الفرق إلى عناصر PopupMenuItem
                                      return teams.map((team) {

                                        // عنصر واحد داخل القائمة
                                        return PopupMenuItem(

                                          // القيمة التي سيتم إرجاعها عند الاختيار
                                          value: team["value"],

                                          // النص الظاهر للمستخدم
                                          child: Text(

                                            // اسم الفريق
                                            team["label"]!,

                                            // تنسيق النص
                                            style: const TextStyle(
                                              fontFamily: 'Cairo',
                                            ),
                                          ),
                                        );

                                      // تحويل النتائج إلى List
                                      }).toList();
                                    },

                                    // أيقونة فتح القائمة
                                    icon: const Icon(
                                      Icons.arrow_drop_down,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // مسافة
                            const SizedBox(height: 10),

                            // عرض فريق الكهرباء
                            const Text(
                              "• فريق الكهرباء",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // عرض فريق المياه
                            const Text(
                              "• فريق المياه",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // عرض فريق الطرق
                            const Text(
                              "• فريق الطرق",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // عرض فريق النظافة
                            const Text(
                              "• فريق النظافة",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // عرض فريق المرور
                            const Text(
                              "• فريق المرور",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // عرض فريق السلامة
                            const Text(
                              "• فريق السلامة",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // عرض الفريق العام
                            const Text(
                              "• الفريق العام",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),

                      // مسافة بين البطاقات
                      const SizedBox(height: 15),

                      // بطاقة اختيار الأولوية
                      _greenCard(

                        child: Column(

                          children: [

                            // عنوان القسم
                            const Text(

                              'مستوى الأولوية',

                              style: TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),

                            // مسافة
                            const SizedBox(height: 12),

                            // صف أزرار الأولوية
                            Row(

                              mainAxisAlignment:
                                  MainAxisAlignment
                                      .spaceEvenly,

                              children: [

                                // زر أولوية منخفضة
                                _priorityButton(
                                  'منخفضة',
                                  "low",
                                  Colors.green,
                                ),

                                // زر أولوية متوسطة
                                _priorityButton(
                                  'متوسطة',
                                  "medium",
                                  Colors.orange,
                                ),

                                // زر أولوية عالية
                                _priorityButton(
                                  'عالية',
                                  "high",
                                  Colors.red,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // مسافة بين البطاقات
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
                                fontFamily: 'Cairo',
                              ),
                            ),

                                                        // مسافة بين العنوان وحقل الإدخال
                            const SizedBox(height: 12),

                            // حاوية حقل الملاحظات
                            Container(

                              // تصميم الحاوية
                              decoration: BoxDecoration(

                                // لون الخلفية
                                color: Colors.green.shade400,

                                // تدوير الحواف
                                borderRadius:
                                    BorderRadius.circular(
                                  12,
                                ),
                              ),

                              // حقل إدخال الملاحظات
                              child: TextField(

                                // Controller الخاص بالملاحظات
                                controller:
                                    _notesController,

                                // عدد الأسطر المسموح بها
                                maxLines: 3,

                                // تنسيق النص المكتوب
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Cairo',
                                ),

                                // تنسيق الحقل
                                decoration:
                                    const InputDecoration(

                                  // النص الافتراضي
                                  hintText:
                                      'أدخل تعليمات لفريق الصيانة',

                                  // تنسيق النص الافتراضي
                                  hintStyle:
                                      TextStyle(
                                    color:
                                        Colors.white70,
                                    fontFamily:
                                        'Cairo',
                                  ),

                                  // المسافات الداخلية
                                  contentPadding:
                                      EdgeInsets.all(
                                    14,
                                  ),

                                  // إزالة إطار الإدخال
                                  border:
                                      InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // مسافة قبل زر الإسناد
                      const SizedBox(height: 30),

                      // حاوية زر الإسناد
                      SizedBox(

                        // عرض الزر
                        width: double.infinity,

                        // ارتفاع الزر
                        height: 60,

                        child: ElevatedButton(

                          // تصميم الزر
                          style:
                              ElevatedButton.styleFrom(

                            // لون الخلفية
                            backgroundColor:
                                AppColors.primaryGreen,

                            // شكل الزر
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                30,
                              ),
                            ),
                          ),

                          // عند الضغط على الزر
                          onPressed:
                              _isAssigning
                                  ? null
                                  : _assignTask,

                          // محتوى الزر
                          child: _isAssigning

                              // عرض تحميل أثناء الإسناد
                              ? const CircularProgressIndicator(
                                  color:
                                      Colors.white,
                                )

                              // النص الطبيعي للزر
                              : const Text(

                                  'إسناد المهمة',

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

  // بطاقة خضراء موحدة التصميم
  Widget _greenCard({

    // المحتوى الداخلي للبطاقة
    required Widget child,
  }) {

    return Container(

      // عرض البطاقة
      width: double.infinity,

      // المسافات الداخلية
      padding:
          const EdgeInsets.all(14),

      // تصميم البطاقة
      decoration: BoxDecoration(

        // لون الخلفية
        color:
            AppColors.lightCardGreen,

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(12),
      ),

      // المحتوى المرسل للبطاقة
      child: child,
    );
  }

  // بطاقة اقتراحات الذكاء الاصطناعي
  Widget _aiSuggestionCard() {

    // تحديد اسم الفريق المقترح
    final suggestedTeam =
        widget.aiSuggestedTeam.isEmpty

            // إذا لم يوجد اقتراح
            ? 'غير محدد'

            // تحويل القيمة إلى اسم عربي
            : _teamText(
                widget.aiSuggestedTeam,
              );

    // تحديد نص الأولوية المقترحة
    final suggestedPriority =
        widget.aiPriority.isEmpty

            // إذا لم يوجد اقتراح
            ? 'غير محددة'

            // تحويل القيمة إلى نص عربي
            : _priorityText(
                widget.aiPriority,
              );

    return Container(

      // عرض البطاقة
      width: double.infinity,

      // المسافات الداخلية
      padding:
          const EdgeInsets.all(14),

      // تصميم البطاقة
      decoration: BoxDecoration(

        // لون الخلفية
        color:
            AppColors.lightCardGreen,

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(12),

        // إطار البطاقة
        border: Border.all(

          // لون الإطار
          color: AppColors.primaryGreen
              .withValues(
            alpha: 0.35,
          ),

          // سماكة الإطار
          width: 1.5,
        ),
      ),

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // عنوان قسم الذكاء الاصطناعي
          const Row(

            children: [

              // أيقونة الذكاء الاصطناعي
              Icon(
                Icons.auto_awesome,
                color:
                    AppColors.primaryGreen,
                size: 22,
              ),

              // مسافة
              SizedBox(width: 8),

              // عنوان البطاقة
              Text(
                'اقتراح الذكاء الاصطناعي',

                style: TextStyle(
                  fontWeight:
                      FontWeight.bold,
                  color:
                      AppColors.primaryGreen,
                  fontSize: 16,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),

                    // مسافة بين عنوان البطاقة والمعلومات
          const SizedBox(height: 10),

          // عرض الفريق الذي اقترحه الذكاء الاصطناعي
          Text(
            'الفريق المقترح: $suggestedTeam',

            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.darkGreyText,
              fontFamily: 'Cairo',
            ),
          ),

          // مسافة بين الفريق والأولوية
          const SizedBox(height: 5),

          // عرض الأولوية التي اقترحها الذكاء الاصطناعي
          Text(
            'الأولوية المقترحة: $suggestedPriority',

            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.darkGreyText,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  // تحويل قيمة الفريق المخزنة إلى نص عربي مفهوم
  String _teamText(String value) {

    // فريق الكهرباء
    if (value == 'electrical') {
      return 'فريق الكهرباء';
    }

    // فريق المياه
    if (value == 'water') {
      return 'فريق المياه';
    }

    // فريق الطرق
    if (value == 'road') {
      return 'فريق الطرق';
    }

    // فريق النظافة
    if (value == 'cleaning') {
      return 'فريق النظافة';
    }

    // فريق المرور
    if (value == 'traffic') {
      return 'فريق المرور';
    }

    // فريق السلامة
    if (value == 'safety') {
      return 'فريق السلامة';
    }

    // الفريق العام
    if (value == 'general') {
      return 'الفريق العام';
    }

    // إرجاع القيمة كما هي إذا لم يتم التعرف عليها
    return value;
  }

  // تحويل قيمة الأولوية إلى نص عربي
  String _priorityText(String value) {

    // أولوية منخفضة
    if (value == 'low') {
      return 'منخفضة';
    }

    // أولوية متوسطة
    if (value == 'medium') {
      return 'متوسطة';
    }

    // أولوية عالية
    if (value == 'high') {
      return 'عالية';
    }

    // إرجاع القيمة الأصلية إذا لم يتم التعرف عليها
    return value;
  }

  // زر اختيار مستوى الأولوية
  Widget _priorityButton(

    // النص المعروض داخل الزر
    String text,

    // القيمة المخزنة للأولوية
    String value,

    // لون الأولوية
    Color color,
  ) {

    // التحقق إذا كانت هذه الأولوية هي المختارة حالياً
    final isSelected =
        selectedPriority == value;

    return GestureDetector(

      // عند الضغط على الزر
      onTap: () {

        setState(() {

          // تحديث الأولوية المختارة
          selectedPriority = value;
        });
      },

      child: Container(

        // المسافات الداخلية
        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),

        // تصميم الزر
        decoration: BoxDecoration(

          // لون الخلفية
          color: isSelected
              ? color
              : color.withValues(
                  alpha: 0.20,
                ),

          // تدوير الحواف
          borderRadius:
              BorderRadius.circular(10),

          // إطار الزر
          border: Border.all(

            // يظهر الإطار فقط إذا كان الزر محدداً
            color: isSelected
                ? color
                : Colors.transparent,

            width: 2,
          ),
        ),

        child: Text(

          // نص الأولوية
          text,

          style: TextStyle(

            // لون النص
            color: isSelected
                ? Colors.white
                : AppColors.darkGreyText,

            // تنسيق الخط
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {

    // تحرير الذاكرة الخاصة بحقل الملاحظات
    _notesController.dispose();

    super.dispose();
  }
}