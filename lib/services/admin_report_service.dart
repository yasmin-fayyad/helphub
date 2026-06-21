// استيراد Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// Service مسؤول عن إدارة وعرض البلاغات للمدير
class AdminReportService {

  // كائن Firestore المستخدم للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // Constructor لإنشاء Service
  AdminReportService({

    // السماح بتمرير Firestore مخصص عند الحاجة
    FirebaseFirestore? firestore,
  })

      // استخدام Firestore الممرر أو Firestore الافتراضي
      : firestore = firestore ?? FirebaseFirestore.instance;

  // Stream لجلب جميع البلاغات بشكل مباشر ومستمر
  Stream<List<Map<String, dynamic>>> getAllReportsStream() {

    // الاستماع المستمر لتغييرات Collection reports
    return firestore.collection('reports').snapshots().map((snapshot) {

      // تحويل جميع المستندات إلى List من Maps
      final reports = snapshot.docs.map((doc) {

        // جلب بيانات المستند
        final data = doc.data();

        // إضافة ID المستند داخل البيانات
        data['id'] = doc.id;

        // إرجاع البيانات بعد التعديل
        return data;

      })

      // تحويل النتائج إلى List
      .toList();

      // ترتيب البلاغات من الأحدث إلى الأقدم
      reports.sort((a, b) {

        // جلب تاريخ البلاغ الأول
        final aDate = a['createdAt'];

        // جلب تاريخ البلاغ الثاني
        final bDate = b['createdAt'];

        // التأكد أن التاريخين من نوع Timestamp
        if (aDate is Timestamp &&
            bDate is Timestamp) {

          // ترتيب تنازلي بحيث يظهر الأحدث أولاً
          return bDate.compareTo(aDate);
        }

        // عدم تغيير الترتيب إذا لم تكن التواريخ صالحة
        return 0;
      });

      // إرجاع القائمة النهائية بعد الترتيب
      return reports;
    });
  }
}