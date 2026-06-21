// استيراد مكتبة واجهات Flutter
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
// استيراد Firestore للتعامل مع البيانات القادمة من Firebase
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد ألوان المشروع
import '../core/app_colors.dart';

// استيراد الإطار الأخضر الموحد للتصميم
import '../core/green_frame_page.dart';



// الواجهة رقم 9: صفحة الإشعارات
class NotificationsPage extends StatelessWidget {

  // Constructor للصفحة
  const NotificationsPage({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    // إنشاء كائن من خدمة الإعلانات
   
// حفظ عدد الإشعارات المعروضة

    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor:
          AppColors.white,

      // شريط العنوان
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

          'الإشعارات',

          style: TextStyle(

            // لون النص
            color:
                AppColors.primaryGreen,

            // سماكة الخط
            fontWeight:
                FontWeight.bold,

            // حجم الخط
            fontSize: 24,

            // نوع الخط
            fontFamily: 'Cairo',
          ),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        child: SafeArea(

          // السماح بالتمرير
          child: SingleChildScrollView(

            child: Align(

              // محاذاة المحتوى للأعلى والمنتصف
              alignment:
                  Alignment.topCenter,

              child: ConstrainedBox(

                // تحديد أقصى عرض للمحتوى
                constraints:
                    const BoxConstraints(
                  maxWidth: 360,
                ),

                child: Padding(

                  // مسافة داخلية
                  padding:
                      const EdgeInsets.all(
                    20.0,
                  ),

                  child: Column(

                    children: [

                      // الاستماع المباشر للإعلانات من Firestore
                     StreamBuilder<QuerySnapshot>(

                        // Stream الإعلانات النشطة
                       stream: FirebaseFirestore.instance
    .collection('notifications')
    .where(
      'userId',
      isEqualTo:
          FirebaseAuth.instance.currentUser?.uid,
    )
    .orderBy(
      'createdAt',
      descending: true,
    )
    .snapshots(),

                        builder:
                            (context, snapshot) {

                          // أثناء تحميل البيانات
                          if (snapshot
                                  .connectionState ==
                              ConnectionState
                                  .waiting) {

                            return const Center(

                              child:
                                  CircularProgressIndicator(

                                color: AppColors
                                    .primaryGreen,
                              ),
                            );
                          }

                          // في حال وجود خطأ
                          if (snapshot.hasError) {

                            return const Center(

                              child: Text(

                                'فشل تحميل الإشعارات',

                                style: TextStyle(

                                  color:
                                      Colors.red,

                                  fontWeight:
                                      FontWeight
                                          .bold,

                                  fontFamily:
                                      'Cairo',
                                ),
                              ),
                            );
                          }

                          // جلب الإشعارات أو قائمة فارغة
                          final notifications =
    snapshot.data?.docs ?? [];

                          // إذا لم توجد إشعارات
                          if (notifications.isEmpty) {

                            return const Center(

                              child: Padding(

                                padding:
                                    EdgeInsets.only(
                                  top: 40,
                                ),

                                child: Text(

                                  'لا توجد إشعارات حالياً',

                                  style:
                                      TextStyle(

                                    fontSize: 16,

                                    color: AppColors
                                        .darkGreyText,

                                    fontWeight:
                                        FontWeight
                                            .bold,

                                    fontFamily:
                                        'Cairo',
                                  ),
                                ),
                              ),
                            );
                          }

                          // عرض جميع الإشعارات
                          return Column(

                            children:
                                notifications.map(
                                  
                              (doc) {
                               final notification =
    doc.data()
        as Map<String, dynamic>;

final title =
    (notification['title'] ?? '')
        .toString();

final body =
    (notification['message'] ?? '')
        .toString();

final createdAt =
    notification['createdAt'];

                                // إنشاء عنصر إشعار
                                return _notificationItem(

                                  // العنوان
                                  title,

                                  // النص
                                  body,

                                  // الوقت المنسق
                                  _formatTime(
                                    createdAt,
                                  ),
                                );
                              },
                            ).toList(),
                          );
                        },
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

    // تحويل قيمة التاريخ القادمة من Firestore إلى نص قابل للعرض
  String _formatTime(
    dynamic createdAt,
  ) {

    // التحقق أن القيمة من نوع Timestamp
    if (createdAt is Timestamp) {

      // تحويل Timestamp إلى DateTime
      final date =
          createdAt.toDate();

      // إرجاع التاريخ بصيغة سنة-شهر-يوم
      return '${date.year}-${date.month}-${date.day}';
    }

    // إذا لم يوجد تاريخ يتم عرض "الآن"
    return 'الآن';
  }

  // إنشاء بطاقة إشعار واحدة
  Widget _notificationItem(

    // عنوان الإشعار
    String title,

    // محتوى الإشعار
    String body,

    // وقت الإشعار
    String time,
  ) {

    return Container(

      // جعل العرض يأخذ كامل المساحة المتاحة
      width: double.infinity,

      // إضافة مسافة أسفل البطاقة
      margin: const EdgeInsets.only(
        bottom: 18,
      ),

      // إضافة مسافة داخلية للبطاقة
      padding: const EdgeInsets.all(
        16,
      ),

      // تصميم البطاقة
      decoration: BoxDecoration(

        // لون الخلفية
        color:
            AppColors.lightCardGreen,

        // تدوير الحواف
        borderRadius:
            BorderRadius.circular(
          22,
        ),
      ),

      child: Column(

        // محاذاة العناصر لليسار
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // صف يحتوي الأيقونة والوقت
          Row(

            children: [

              // أيقونة الإشعار
              const Icon(

                Icons.notifications,

                color: Colors.orange,

                size: 28,
              ),

              // دفع الوقت إلى أقصى اليمين
              const Spacer(),

              // عرض وقت الإشعار
              Text(

                time,

                style: const TextStyle(

                  color: AppColors
                      .darkGreyText,

                  fontSize: 13,

                  fontWeight:
                      FontWeight.w600,

                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),

          // مسافة بين الصف والعنوان
          const SizedBox(
            height: 20,
          ),

          // عنوان الإشعار
          Text(

            title,

            style: const TextStyle(

              fontWeight:
                  FontWeight.bold,

              fontSize: 17,

              color: Colors.black,

              fontFamily: 'Cairo',
            ),
          ),

          // مسافة بين العنوان والمحتوى
          const SizedBox(
            height: 6,
          ),

          // نص الإشعار
          Text(

            body,

            style: const TextStyle(

              color: Colors.black,

              fontSize: 14,

              fontWeight:
                  FontWeight.w600,

              // تباعد الأسطر
              height: 1.4,

              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }
}