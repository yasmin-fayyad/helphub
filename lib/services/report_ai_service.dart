// استيراد Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// Model يمثل نتيجة تحليل الذكاء الاصطناعي للبلاغ
class ReportAiAnalysis {

  // التصنيف المتوقع للبلاغ
  final String category;

  // الأولوية النهائية للبلاغ
  final String priority;

  // الفريق المقترح لمعالجة البلاغ
  final String suggestedTeam;

  // عدد البلاغات المشابهة
  final int similarReportsCount;

  // عدد التأكيدات أو التكرارات
  final int confirmationCount;

  // هل تم اكتشاف نمط متكرر
  final bool patternDetected;

  // هل تم رفع أولوية البلاغ تلقائياً
  final bool priorityEscalated;

  // سبب رفع الأولوية
  final String escalationReason;

  // Constructor لإنشاء كائن التحليل
  ReportAiAnalysis({

    // التصنيف
    required this.category,

    // الأولوية
    required this.priority,

    // الفريق المقترح
    required this.suggestedTeam,

    // عدد البلاغات المشابهة
    required this.similarReportsCount,

    // عدد التأكيدات
    this.confirmationCount = 0,

    // حالة اكتشاف النمط
    this.patternDetected = false,

    // حالة رفع الأولوية
    this.priorityEscalated = false,

    // سبب رفع الأولوية
    this.escalationReason = '',
  });

  // تحويل بيانات التحليل إلى Map لحفظها في Firestore
  Map<String, dynamic> toMap() {

    // إرجاع البيانات على شكل Map
    return {

      // حفظ التصنيف الناتج عن AI
      'aiCategory': category,

      // حفظ الأولوية الناتجة عن AI
      'aiPriority': priority,

      // حفظ الفريق المقترح من AI
      'aiSuggestedTeam': suggestedTeam,

      // حفظ عدد البلاغات المشابهة
      'similarReportsCount':
          similarReportsCount,

      // حفظ عدد التأكيدات
      'confirmationCount':
          confirmationCount,

      // حفظ حالة اكتشاف النمط
      'patternDetected':
          patternDetected,

      // حفظ حالة رفع الأولوية
      'priorityEscalated':
          priorityEscalated,

      // حفظ سبب رفع الأولوية
      'escalationReason':
          escalationReason,

      // حفظ وقت تنفيذ التحليل
      'aiAnalyzedAt':
          FieldValue.serverTimestamp(),

      // إبقاء الحقول القديمة متزامنة مع نتائج AI

      // تحديث أولوية البلاغ الأساسية
      'priority': priority,

      // تحديث تصنيف البلاغ الأساسي
      'category': category,

      // تحديث مستوى الاستعجال
      'urgencyLevel': priority,
    };
  }
}

// Service مسؤول عن تحليل البلاغات بالذكاء الاصطناعي
class ReportAiService {

  // كائن Firestore المستخدم للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // Constructor لإنشاء Service
  ReportAiService({

    // السماح بتمرير Firestore مخصص عند الحاجة
    FirebaseFirestore? firestore,
  })

      // استخدام Firestore الممرر أو الافتراضي
      : firestore =
            firestore ??
            FirebaseFirestore.instance;

  // دالة تحليل البلاغ
  Future<ReportAiAnalysis> analyzeReport({

    // عنوان البلاغ
    required String title,

    // وصف البلاغ
    required String description,

    // الموقع النصي للبلاغ
    String locationText = '',

    // معرف بلاغ يتم استثناؤه من المقارنة
    String excludeReportId = '',
  }) async {

    // دمج العنوان والوصف وتحويلهما إلى حروف صغيرة
    final combinedText =
        '$title $description'
            .toLowerCase()
            .trim();

    // التحقق من وجود نص للتحليل
    if (combinedText.isEmpty) {

      // رمي خطأ إذا كان النص فارغاً
      throw ArgumentError(
        'Report text cannot be empty.',
      );
    }

    // تحديد تصنيف البلاغ
    final category =
        _classifyCategory(
          combinedText,
        );

    // تحديد الأولوية الأولية
    final basePriority =
        _detectPriority(
          combinedText,
        );

    // اقتراح الفريق المناسب
    final suggestedTeam =
        _suggestTeam(
          category,
        );

    // حساب عدد البلاغات المشابهة
    final similarReportsCount =
        await _countSimilarReports(

      // تمرير عنوان البلاغ
      title: title,

      // تمرير وصف البلاغ
      description: description,

      // تمرير الموقع
      locationText: locationText,

      // تمرير التصنيف
      category: category,

      // تمرير البلاغ المستثنى
      excludeReportId:
          excludeReportId,
    );

    // حساب عدد البلاغات المشابهة الحديثة
    final recentSimilarReportsCount =
        await _countRecentSimilarReports(

      // تمرير عنوان البلاغ
      title: title,

      // تمرير وصف البلاغ
      description: description,

      // تمرير الموقع
      locationText: locationText,

      // تمرير التصنيف
      category: category,

      // تمرير البلاغ المستثنى
      excludeReportId:
          excludeReportId,
    );

    // تطبيق قواعد رفع الأولوية
    final escalationResult =
        _applyPriorityEscalation(

      // الأولوية الأساسية
      basePriority:
          basePriority,

      // عدد البلاغات الحديثة المشابهة
      recentSimilarReportsCount:
          recentSimilarReportsCount,
    );

    // إرجاع نتيجة التحليل النهائية
    return ReportAiAnalysis(

      // التصنيف النهائي
      category: category,

      // الأولوية النهائية
      priority:
          escalationResult['priority']
              as String,

      // الفريق المقترح
      suggestedTeam:
          suggestedTeam,

      // عدد البلاغات المشابهة
      similarReportsCount:
          similarReportsCount,

      // عدد التأكيدات
      confirmationCount:
          similarReportsCount,

      // تحديد إذا تم اكتشاف نمط
      patternDetected:
          recentSimilarReportsCount >
          0,

      // تحديد إذا تم رفع الأولوية
      priorityEscalated:
          escalationResult['priorityEscalated']
              as bool,

      // سبب رفع الأولوية
      escalationReason:
          escalationResult['escalationReason']
              as String,
    );
  }

  // دالة حفظ نتائج التحليل داخل البلاغ
  Future<void> saveAnalysisToReport({

    // ID البلاغ
    required String reportId,

    // نتيجة التحليل
    required ReportAiAnalysis
        analysis,
  }) async {

    // التحقق من أن Report ID غير فارغ
    if (reportId.trim().isEmpty) {

      // رمي خطأ إذا كان المعرف فارغاً
      throw ArgumentError(
        'Report ID cannot be empty.',
      );
    }

    // حفظ نتائج التحليل داخل مستند البلاغ
    await firestore
        .collection('reports')
        .doc(reportId)
        .set(

          // تحويل التحليل إلى Map
          analysis.toMap(),

          // دمج البيانات مع المستند الحالي
          SetOptions(
            merge: true,
          ),
        );
  }

 // دالة لتحديد تصنيف البلاغ بناءً على الكلمات الموجودة بالنص
String _classifyCategory(
  String text,
) {

  // التحقق إذا كان النص يحتوي على كلمات مرتبطة بالكهرباء
  if (_containsAny(text, [

    // كلمات إنجليزية مرتبطة بالكهرباء
    'electric',
    'electricity',
    'light',
    'street light',
    'streetlight',
    'lamp',
    'wire',
    'power',

    // كلمات عربية مرتبطة بالكهرباء
    'كهرباء',
    'ضو',
    'إنارة',
    'انارة',
    'سلك',
    'عمود',
    'لمبة',
  ])) {

    // إرجاع تصنيف الكهرباء
    return 'electrical';
  }

  // التحقق إذا كان النص يحتوي على كلمات مرتبطة بالمياه
  if (_containsAny(text, [

    // كلمات إنجليزية مرتبطة بالمياه
    'water',
    'leak',
    'pipe',
    'sewage',
    'flood',
    'drain',

    // كلمات عربية مرتبطة بالمياه
    'مياه',
    'ماء',
    'تسريب',
    'ماسورة',
    'مجاري',
    'صرف',
    'فيضان',
  ])) {

    // إرجاع تصنيف المياه
    return 'water';
  }

  // التحقق إذا كان النص يحتوي على كلمات مرتبطة بالطرق
  if (_containsAny(text, [

    // كلمات إنجليزية مرتبطة بالطرق
    'hole',
    'pothole',
    'road',
    'asphalt',
    'sidewalk',
    'pavement',
    'traffic',

    // كلمات عربية مرتبطة بالطرق
    'حفرة',
    'شارع مكسور',
    'طريق',
    'رصيف',
    'اسفلت',
    'زفت',
  ])) {

    // إرجاع تصنيف الطرق
    return 'road';
  }

  // إرجاع تصنيف عام إذا لم يتم العثور على أي تصنيف مناسب
  return 'general';
}

// دالة لتحديد أولوية البلاغ بناءً على محتواه
String _detectPriority(
  String text,
) {

  // التحقق إذا كان النص يحتوي على كلمات تدل على خطورة عالية
  if (_containsAny(text, [

    // كلمات إنجليزية تدل على خطورة عالية
    'danger',
    'dangerous',
    'urgent',
    'fire',
    'accident',
    'injury',
    'exposed wire',
    'flood',
    'blocked road',

    // كلمات عربية تدل على خطورة عالية
    'خطر',
    'خطير',
    'طارئ',
    'حريق',
    'حادث',
    'إصابة',
    'اصابة',
    'سلك مكشوف',
    'فيضان',
    'مغلق',
  ])) {

    // إرجاع أولوية عالية
    return 'high';
  }

  // التحقق إذا كان النص يحتوي على كلمات تدل على خطورة متوسطة
  if (_containsAny(text, [

    // كلمات إنجليزية تدل على أولوية متوسطة
    'leak',
    'pothole',
    'streetlight',
    'street light',
    'not working',
    'broken',

    // كلمات عربية تدل على أولوية متوسطة
    'تسريب',
    'حفرة',
    'معطل',
    'خربان',
    'لا يعمل',
    'مش شغال',
  ])) {

    // إرجاع أولوية متوسطة
    return 'medium';
  }

  // إرجاع أولوية منخفضة إذا لم يتم العثور على كلمات مهمة
  return 'low';
}
 // دالة لتحديد الفريق المناسب بناءً على تصنيف البلاغ
String _suggestTeam(
  String category,
) {

  // التحقق إذا كان التصنيف متعلقاً بالطرق
  if (category == 'road')

    // إرجاع فريق الطرق
    return 'road';

  // التحقق إذا كان التصنيف متعلقاً بالمياه
  if (category == 'water')

    // إرجاع فريق المياه
    return 'water';

  // التحقق إذا كان التصنيف متعلقاً بالكهرباء
  if (category == 'electrical')

    // إرجاع فريق الكهرباء
    return 'electrical';

  // إرجاع الفريق العام إذا لم يتم التعرف على التصنيف
  return 'general';
}

// دالة لحساب عدد البلاغات المشابهة
Future<int> _countSimilarReports({

  // عنوان البلاغ الحالي
  required String title,

  // وصف البلاغ الحالي
  required String description,

  // موقع البلاغ الحالي
  required String locationText,

  // تصنيف البلاغ الحالي
  required String category,

  // معرف البلاغ المستثنى من المقارنة
  required String excludeReportId,
}) async {

  // جلب أول 50 بلاغ من قاعدة البيانات
  final snapshot =
      await firestore
          .collection('reports')
          .limit(50)
          .get();

  // دمج العنوان والوصف في نص واحد
  final currentText =
      '$title $description';

  // استخراج الكلمات المهمة من النص الحالي
  final currentTokens =
      _tokens(currentText);

  // توحيد صيغة الموقع الحالي
  final normalizedLocation =
      locationText
          .trim()
          .toLowerCase();

  // عداد البلاغات المشابهة
  int count = 0;

  // المرور على جميع البلاغات
  for (final doc in snapshot.docs) {

    // التحقق إذا كان هذا البلاغ هو البلاغ المستثنى
    if (excludeReportId.isNotEmpty &&
        doc.id == excludeReportId) {

      // تجاهل البلاغ الحالي
      continue;
    }

    // جلب بيانات البلاغ
    final data = doc.data();

    // جلب عنوان البلاغ الآخر
    final otherTitle =
        (data['title'] ?? '')
            .toString();

    // جلب وصف البلاغ الآخر
    final otherDescription =
        (data['description'] ?? '')
            .toString();

    // جلب تصنيف البلاغ الآخر
    final otherCategory =
        (data['aiCategory'] ??
                data['category'] ??
                '')
            .toString();

    // جلب موقع البلاغ الآخر
    final otherLocation =
        (data['locationText'] ?? '')
            .toString()
            .toLowerCase();

    // استخراج كلمات البلاغ الآخر
    final otherTokens =
        _tokens(
          '$otherTitle $otherDescription',
        );

    // حساب نسبة التشابه بين البلاغين
    final similarity =
        _jaccardSimilarity(
      currentTokens,
      otherTokens,
    );

    // التحقق إذا كان التصنيف متشابهاً
    final sameCategory =
        otherCategory == category;

    // التحقق إذا كان الموقع متشابهاً
    final sameLocation =
        _isSameLocation(
      normalizedLocation,
      otherLocation,
    );

    // التحقق إذا كان البلاغ مشابهاً
    if (similarity >= 0.25 ||
        (sameCategory &&
            sameLocation)) {

      // زيادة عدد البلاغات المشابهة
      count++;
    }
  }

  // إرجاع العدد النهائي
  return count;
}

// دالة لحساب عدد البلاغات المشابهة خلال آخر 24 ساعة
Future<int> _countRecentSimilarReports({

  // عنوان البلاغ الحالي
  required String title,

  // وصف البلاغ الحالي
  required String description,

  // موقع البلاغ الحالي
  required String locationText,

  // تصنيف البلاغ الحالي
  required String category,

  // معرف البلاغ المستثنى من المقارنة
  required String excludeReportId,
}) async {

  // جلب أول 100 بلاغ من قاعدة البيانات
  final snapshot =
      await firestore
          .collection('reports')
          .limit(100)
          .get();

  // دمج العنوان والوصف في نص واحد
  final currentText =
      '$title $description';

  // استخراج الكلمات المهمة من النص الحالي
  final currentTokens =
      _tokens(currentText);

  // توحيد صيغة الموقع الحالي
  final normalizedLocation =
      locationText
          .trim()
          .toLowerCase();

  // تحديد وقت آخر 24 ساعة
  final cutoffTime =
      DateTime.now().subtract(
    const Duration(hours: 24),
  );

  // عداد البلاغات الحديثة المشابهة
  int count = 0;

  // المرور على جميع البلاغات
  for (final doc in snapshot.docs) {

    // التحقق إذا كان البلاغ هو البلاغ المستثنى
    if (excludeReportId.isNotEmpty &&
        doc.id == excludeReportId) {

      // تجاهل البلاغ الحالي
      continue;
    }

    // جلب بيانات البلاغ
    final data = doc.data();

    // جلب تاريخ إنشاء البلاغ
    final createdAt =
        data['createdAt'];

    // التحقق أن التاريخ من نوع Timestamp
    if (createdAt
        is! Timestamp) {

      // تجاهل البلاغ إذا لم يكن التاريخ صالحاً
      continue;
    }

    // تحويل Timestamp إلى DateTime
    final createdDate =
        createdAt.toDate();

    // التحقق إذا كان البلاغ أقدم من 24 ساعة
    if (createdDate.isBefore(
        cutoffTime)) {

      // تجاهل البلاغ القديم
      continue;
    }

    // جلب عنوان البلاغ الآخر
    final otherTitle =
        (data['title'] ?? '')
            .toString();

    // جلب وصف البلاغ الآخر
    final otherDescription =
        (data['description'] ?? '')
            .toString();

    // جلب تصنيف البلاغ الآخر
    final otherCategory =
        (data['aiCategory'] ??
                data['category'] ??
                '')
            .toString();

    // جلب موقع البلاغ الآخر
    final otherLocation =
        (data['locationText'] ?? '')
            .toString()
            .toLowerCase();

    // استخراج كلمات البلاغ الآخر
    final otherTokens =
        _tokens(
          '$otherTitle $otherDescription',
        );

    // حساب نسبة التشابه
    final similarity =
        _jaccardSimilarity(
      currentTokens,
      otherTokens,
    );

    // التحقق من تطابق التصنيف
    final sameCategory =
        otherCategory == category;

    // التحقق من تطابق الموقع
    final sameLocation =
        _isSameLocation(
      normalizedLocation,
      otherLocation,
    );
     // التحقق إذا كان الموقع متشابهاً وكان التصنيف أو نسبة التشابه متطابقين
if (sameLocation &&
    (sameCategory ||
        similarity >= 0.25)) {

  // زيادة عداد البلاغات المشابهة الحديثة
  count++;
}
    }

    // إرجاع عدد البلاغات المشابهة الحديثة
    return count;
  }

  // دالة لتطبيق قواعد رفع الأولوية بناءً على عدد البلاغات المشابهة الحديثة
  Map<String, dynamic>
      _applyPriorityEscalation({

    // الأولوية الأساسية قبل التحليل
    required String basePriority,

    // عدد البلاغات المشابهة خلال آخر 24 ساعة
    required int
        recentSimilarReportsCount,
  }) {

    // التحقق إذا كان هناك بلاغان أو أكثر من نفس الموقع ولم تكن الأولوية عالية
    if (recentSimilarReportsCount >=
            2 &&
        basePriority != 'high') {

      // إرجاع بيانات رفع الأولوية إلى عالية
      return {

        // الأولوية الجديدة
        'priority': 'high',

        // تحديد أن الأولوية تم رفعها
        'priorityEscalated': true,

        // سبب رفع الأولوية
        'escalationReason':
            'Multiple similar reports from the same location within 24 hours.',
      };
    }

    // التحقق إذا كان هناك بلاغ مشابه واحد على الأقل وكانت الأولوية منخفضة
    if (recentSimilarReportsCount >=
            1 &&
        basePriority == 'low') {

      // إرجاع بيانات رفع الأولوية إلى متوسطة
      return {

        // الأولوية الجديدة
        'priority': 'medium',

        // تحديد أن الأولوية تم رفعها
        'priorityEscalated': true,

        // سبب رفع الأولوية
        'escalationReason':
            'A similar report was confirmed from the same location within 24 hours.',
      };
    }

    // إرجاع البيانات الأصلية إذا لم يتم رفع الأولوية
    return {

      // الإبقاء على الأولوية الحالية
      'priority': basePriority,

      // عدم وجود رفع للأولوية
      'priorityEscalated': false,

      // عدم وجود سبب للرفع
      'escalationReason': '',
    };
  }

  // دالة للتحقق إذا كان موقعان يمثلان نفس المكان
  bool _isSameLocation(
    String firstLocation,
    String secondLocation,
  ) {

    // تنظيف الموقع الأول وتحويله لحروف صغيرة
    final first =
        firstLocation
            .trim()
            .toLowerCase();

    // تنظيف الموقع الثاني وتحويله لحروف صغيرة
    final second =
        secondLocation
            .trim()
            .toLowerCase();

    // التحقق إذا كان أحد الموقعين فارغاً
    if (first.isEmpty ||
        second.isEmpty) {

      // اعتبار الموقعين غير متطابقين
      return false;
    }

    // التحقق إذا كان النصان متطابقين تماماً
    if (first == second) {

      // اعتبار الموقعين متطابقين
      return true;
    }

    // محاولة استخراج الإحداثيات من الموقع الأول
    final firstCoordinates =
        _parseCoordinates(first);

    // محاولة استخراج الإحداثيات من الموقع الثاني
    final secondCoordinates =
        _parseCoordinates(second);

    // التحقق من نجاح استخراج الإحداثيات
    if (firstCoordinates == null ||
        secondCoordinates == null) {

      // اعتبار الموقعين غير متطابقين
      return false;
    }

    // حساب فرق خطوط العرض
    final latitudeDifference =
        (firstCoordinates[0] -
                secondCoordinates[0])
            .abs();

    // حساب فرق خطوط الطول
    final longitudeDifference =
        (firstCoordinates[1] -
                secondCoordinates[1])
            .abs();

    // التحقق إذا كانت الإحداثيات متقاربة جداً
    return latitudeDifference <=
            0.001 &&
        longitudeDifference <= 0.001;
  }

  // دالة لتحويل نص الإحداثيات إلى قائمة أرقام
  List<double>? _parseCoordinates(
    String location,
  ) {

    // تقسيم النص باستخدام الفاصلة
    final parts =
        location.split(',');

    // التحقق من وجود جزأين على الأقل
    if (parts.length < 2) {

      // إرجاع null إذا لم تكن الصيغة صحيحة
      return null;
    }

    // تحويل الجزء الأول إلى Latitude
    final latitude =
        double.tryParse(
      parts[0].trim(),
    );

    // تحويل الجزء الثاني إلى Longitude
    final longitude =
        double.tryParse(
      parts[1].trim(),
    );

    // التحقق من نجاح التحويل
    if (latitude == null ||
        longitude == null) {

      // إرجاع null عند فشل التحويل
      return null;
    }

    // إرجاع الإحداثيات ضمن List
    return [
      latitude,
      longitude,
    ];
  }

  // دالة للتحقق إذا كان النص يحتوي على أي كلمة من الكلمات المحددة
  bool _containsAny(
    String text,
    List<String> keywords,
  ) {

    // البحث عن أي كلمة موجودة داخل النص
    return keywords.any(
      (keyword) => text.contains(
        keyword.toLowerCase(),
      ),
    );
  }

  // دالة لاستخراج الكلمات المهمة من النص
  Set<String> _tokens(
    String text,
  ) {

    // تنظيف النص وتحويله إلى حروف صغيرة
    final cleaned = text

        // تحويل النص إلى حروف صغيرة
        .toLowerCase()

        // إزالة الرموز الخاصة والإبقاء على الأحرف والأرقام فقط
        .replaceAll(
          RegExp(
            r'[^a-z0-9\u0600-\u06FF\s]',
          ),
          ' ',
        );

    // تقسيم النص إلى كلمات وإرجاعها كمجموعة فريدة
    return cleaned

        // تقسيم النص حسب المسافات
        .split(
          RegExp(r'\s+'),
        )

        // حذف الكلمات القصيرة جداً
        .where(
          (word) =>
              word.trim().length > 2,
        )

        // تحويل النتائج إلى Set لمنع التكرار
        .toSet();
  }

  // دالة لحساب نسبة التشابه باستخدام Jaccard Similarity
  double _jaccardSimilarity(
    Set<String> a,
    Set<String> b,
  ) {

    // التحقق إذا كانت إحدى المجموعتين فارغة
    if (a.isEmpty || b.isEmpty)

      // إرجاع صفر عند عدم وجود كلمات للمقارنة
      return 0;

    // حساب عدد الكلمات المشتركة
    final intersection =
        a.intersection(b).length;

    // حساب عدد الكلمات الكلية
    final union =
        a.union(b).length;

    // إرجاع نسبة التشابه
    return intersection / union;
  }
}