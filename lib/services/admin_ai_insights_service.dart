// استيراد Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// Service مسؤول عن تحليل وعرض مؤشرات الذكاء الاصطناعي للمدير
class AdminAiInsightsService {

  // كائن Firestore المستخدم للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // Constructor لإنشاء Service
  AdminAiInsightsService({

    // السماح بتمرير Firestore مخصص عند الحاجة
    FirebaseFirestore? firestore,
  })

      // استخدام Firestore الممرر أو Firestore الافتراضي
      : firestore = firestore ?? FirebaseFirestore.instance;

  // Stream لجلب البلاغات التي تحتوي على مؤشرات AI
  Stream<List<Map<String, dynamic>>> getAiInsightReportsStream() {

    // الاستماع المستمر لتغييرات Collection reports
    return firestore.collection('reports').snapshots().map((snapshot) {

      // تحويل المستندات إلى List من Maps
      final reports = snapshot.docs.map((doc) {

        // جلب بيانات المستند
        final data = doc.data();

        // إضافة ID المستند داخل البيانات
        data['id'] = doc.id;

        // إرجاع البيانات بعد التعديل
        return data;

      })

      // فلترة البلاغات التي تحتوي على مؤشرات مهمة
      .where((report) {

        // التحقق إذا تم اكتشاف Pattern
        final patternDetected =
            report['patternDetected'] == true;

        // التحقق إذا تم تصعيد الأولوية
        final priorityEscalated =
            report['priorityEscalated'] == true;

        // جلب عدد التأكيدات
        final confirmationCount =
            report['confirmationCount'];

        // التحقق إذا كان يوجد تأكيدات
        final hasConfirmations =
            confirmationCount is int &&
            confirmationCount > 0;

        // الاحتفاظ فقط بالبلاغات التي تحتوي على أي مؤشر AI
        return patternDetected ||
            priorityEscalated ||
            hasConfirmations;
      })

      // تحويل النتائج إلى List
      .toList();

      // ترتيب البلاغات من الأحدث إلى الأقدم
      reports.sort((a, b) {

        // جلب تاريخ البلاغ الأول
        final aCreatedAt = a['createdAt'];

        // جلب تاريخ البلاغ الثاني
        final bCreatedAt = b['createdAt'];

        // التأكد أن القيمتين من نوع Timestamp
        if (aCreatedAt is Timestamp &&
            bCreatedAt is Timestamp) {

          // ترتيب تنازلي حسب التاريخ
          return bCreatedAt.compareTo(aCreatedAt);
        }

        // عدم تغيير الترتيب إذا لم يكن التاريخ صالحاً
        return 0;
      });

      // إرجاع القائمة النهائية
      return reports;
    });
  }

  // دالة لحساب عدد البلاغات التي تم تصعيد أولويتها
  int countEscalatedReports(
    List<Map<String, dynamic>> reports,
  ) {

    // عد البلاغات التي تحتوي على priorityEscalated = true
    return reports.where((report) {

      // التحقق من حالة التصعيد
      return report['priorityEscalated'] == true;

    }).length;
  }

  // دالة لحساب عدد البلاغات التي تم اكتشاف Pattern فيها
  int countPatternDetectedReports(
    List<Map<String, dynamic>> reports,
  ) {

    // عد البلاغات التي تحتوي على patternDetected = true
    return reports.where((report) {

      // التحقق من وجود Pattern
      return report['patternDetected'] == true;

    }).length;
  }

  // دالة لحساب إجمالي عدد التأكيدات في جميع البلاغات
  int totalConfirmations(
    List<Map<String, dynamic>> reports,
  ) {

    // متغير لتجميع عدد التأكيدات
    int total = 0;

    // المرور على جميع البلاغات
    for (final report in reports) {

      // جلب عدد التأكيدات للبلاغ الحالي
      final confirmationCount =
          report['confirmationCount'];

      // التأكد أن القيمة Integer
      if (confirmationCount is int) {

        // إضافة عدد التأكيدات للمجموع الكلي
        total += confirmationCount;
      }
    }

    // إرجاع العدد الإجمالي للتأكيدات
    return total;
  }
}