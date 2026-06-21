// استيراد Firestore للتعامل مع قاعدة البيانات
import 'package:cloud_firestore/cloud_firestore.dart';

// Service مسؤول عن جلب إحصائيات لوحة المدير
class AdminStatsService {

  // كائن Firestore المستخدم للوصول إلى قاعدة البيانات
  final FirebaseFirestore firestore;

  // Constructor لإنشاء Service
  AdminStatsService({

    // السماح بتمرير Firestore مخصص عند الحاجة
    FirebaseFirestore? firestore,
  })

      // استخدام Firestore الممرر أو Firestore الافتراضي
      : firestore = firestore ?? FirebaseFirestore.instance;

  // دالة لجلب جميع إحصائيات لوحة التحكم
  Future<Map<String, int>> getDashboardStats() async {

    // جلب جميع المستخدمين من Collection users
    final usersSnapshot =
        await firestore.collection('users').get();

    // جلب جميع البلاغات من Collection reports
    final reportsSnapshot =
        await firestore.collection('reports').get();

    // جلب جميع الإعلانات من Collection announcements
    final announcementsSnapshot =
        await firestore.collection('announcements').get();

    // عداد المستخدمين من نوع Resident
    int residents = 0;

    // عداد المستخدمين من نوع Employee
    int employees = 0;

    // عداد المستخدمين من نوع Maintenance
    int maintenance = 0;

    // عداد المستخدمين من نوع Admin
    int admins = 0;

    // المرور على جميع المستخدمين
    for (final doc in usersSnapshot.docs) {

      // جلب بيانات المستخدم
      final data = doc.data();

      // جلب Role المستخدم وتحويله لأحرف صغيرة
      final role =
          (data['role'] ?? 'resident')
              .toString()
              .toLowerCase();

      // التحقق إذا كان المستخدم Resident
      if (role == 'resident') {

        // زيادة عدد المقيمين
        residents++;

      // التحقق إذا كان المستخدم Employee
      } else if (role == 'employee') {

        // زيادة عدد الموظفين
        employees++;

      // التحقق إذا كان المستخدم Maintenance
      } else if (role == 'maintenance') {

        // زيادة عدد فنيي الصيانة
        maintenance++;

      // التحقق إذا كان المستخدم Admin
      } else if (role == 'admin') {

        // زيادة عدد المدراء
        admins++;
      }
    }

    // عداد البلاغات المعلقة
    int pending = 0;

    // عداد البلاغات المسندة
    int assigned = 0;

    // عداد البلاغات قيد التنفيذ
    int inProgress = 0;

    // عداد البلاغات المحلولة
    int resolved = 0;

    // المرور على جميع البلاغات
    for (final doc in reportsSnapshot.docs) {

      // جلب بيانات البلاغ
      final data = doc.data();

      // جلب حالة البلاغ وتحويلها لأحرف صغيرة
      final status =
          (data['status'] ?? '')
              .toString()
              .toLowerCase();

      // التحقق إذا كان البلاغ Pending أو UnderReview
      if (status == 'pending' ||
          status == 'underreview') {

        // زيادة عدد البلاغات المعلقة
        pending++;

      // التحقق إذا كان البلاغ Assigned
      } else if (status == 'assigned') {

        // زيادة عدد البلاغات المسندة
        assigned++;

      // التحقق إذا كان البلاغ InProgress
      } else if (status == 'inprogress') {

        // زيادة عدد البلاغات قيد التنفيذ
        inProgress++;

      // التحقق إذا كان البلاغ Resolved أو Completed
      } else if (status == 'resolved' ||
          status == 'completed') {

        // زيادة عدد البلاغات المنجزة
        resolved++;
      }
    }

    // إرجاع جميع الإحصائيات داخل Map
    return {

      // العدد الكلي للمستخدمين
      'totalUsers': usersSnapshot.docs.length,

      // عدد المقيمين
      'residents': residents,

      // عدد الموظفين
      'employees': employees,

      // عدد فنيي الصيانة
      'maintenance': maintenance,

      // عدد المدراء
      'admins': admins,

      // العدد الكلي للبلاغات
      'totalReports': reportsSnapshot.docs.length,

      // عدد البلاغات المعلقة
      'pending': pending,

      // عدد البلاغات المسندة
      'assigned': assigned,

      // عدد البلاغات قيد التنفيذ
      'inProgress': inProgress,

      // عدد البلاغات المحلولة
      'resolved': resolved,

      // العدد الكلي للإعلانات
      'announcements':
          announcementsSnapshot.docs.length,
    };
  }
}