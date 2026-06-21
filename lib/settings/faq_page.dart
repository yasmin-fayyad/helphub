// استيراد مكتبة Flutter الأساسية لبناء الواجهات
import 'package:flutter/material.dart';

// استيراد ملف الألوان المخصصة بالمشروع
import '../core/app_colors.dart';

// استيراد إعدادات Layout الموحدة بالمشروع
import '../core/layout_config.dart';

// استيراد GreenFramePage لعرض الإطار الأخضر الموحد
import '../core/green_frame_page.dart';

// واجهة الأسئلة الشائعة
class FaqPage extends StatelessWidget {

  // Role المستخدم الحالي
  final String role;

  // Constructor للصفحة
  const FaqPage({
    super.key,

    // تمرير Role المستخدم بشكل إجباري
    required this.role,
  });

  @override

  // بناء واجهة الصفحة
  Widget build(BuildContext context) {

    // جلب قائمة الأسئلة المناسبة حسب Role المستخدم
    final List<Map<String, String>> faqList = _getFaqsByRole();

    // إنشاء Scaffold رئيسي للصفحة
    return Scaffold(

      // تحديد لون خلفية الصفحة
      backgroundColor: AppColors.white,

      // إنشاء AppBar أعلى الصفحة
      appBar: AppBar(

        // لون خلفية AppBar
        backgroundColor: AppColors.white,

        // إزالة الظل
        elevation: 0,

        // جعل العنوان بالمنتصف
        centerTitle: true,

        // عنوان الصفحة
        title: const Text(

          // النص الظاهر داخل AppBar
          'الأسئلة الشائعة',

          // تنسيق النص
          style: TextStyle(

            // لون النص
            color: AppColors.primaryGreen,

            // جعل الخط عريض
            fontWeight: FontWeight.bold,

            // استخدام خط Cairo
            fontFamily: 'Cairo',
          ),
        ),

        // إنشاء زر الرجوع
        leading: IconButton(

          // أيقونة الرجوع
          icon: const Icon(

            // شكل الأيقونة
            Icons.arrow_back,

            // لون الأيقونة
            color: Colors.black,
          ),

          // الرجوع للصفحة السابقة
          onPressed: () => Navigator.pop(context),
        ),
      ),

      // محتوى الصفحة
      body: GreenFramePage(

        // وضع المحتوى داخل Layout موحد
        child: LayoutConfig.centerLayout(

          // إضافة إمكانية التمرير عند الحاجة
          child: SingleChildScrollView(

            // إضافة Padding حول المحتوى
            padding: const EdgeInsets.all(25),

            // ترتيب العناصر بشكل عمودي
            child: Column(

              // عناصر الصفحة
              children: [

                // عرض أيقونة المساعدة
                const Icon(

                  // نوع الأيقونة
                  Icons.help_outline,

                  // حجم الأيقونة
                  size: 90,

                  // لون الأيقونة
                  color: AppColors.primaryGreen,
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 25),

                // عرض عنوان الصفحة
                const Text(

                  // النص الظاهر للمستخدم
                  'الأسئلة الشائعة',

                  // تنسيق النص
                  style: TextStyle(

                    // حجم الخط
                    fontSize: 22,

                    // جعل الخط عريض
                    fontWeight: FontWeight.bold,

                    // لون النص
                    color: AppColors.darkGreyText,

                    // استخدام خط Cairo
                    fontFamily: 'Cairo',
                  ),
                ),

                // إضافة فراغ عمودي
                const SizedBox(height: 25),

                // إنشاء جميع عناصر الأسئلة الشائعة الموجودة بالقائمة
                ...faqList.map(

                  // تحويل كل عنصر سؤال وجواب إلى Widget
                  (faq) => _buildFaqItem(

                    // تمرير السؤال
                    faq["question"]!,

                    // تمرير الجواب
                    faq["answer"]!,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

    // دالة لإرجاع قائمة الأسئلة الشائعة حسب Role المستخدم
  List<Map<String, String>> _getFaqsByRole() {

    // التحقق إذا كان المستخدم Admin
    if (role == 'admin') {

      // إرجاع أسئلة المدير
      return [

        // سؤال خاص بإدارة المستخدمين
        {
          "question": "كيف يمكنني إدارة المستخدمين؟",

          // إجابة السؤال
          "answer": "يمكنك إدارة المستخدمين من صفحة إعدادات المدير وتعديل أدوارهم وصلاحياتهم.",
        },

        // سؤال خاص بمتابعة البلاغات
        {
          "question": "كيف أتابع البلاغات؟",

          // إجابة السؤال
          "answer": "يمكنك متابعة جميع البلاغات من لوحة المدير وعرض حالتها وتفاصيلها.",
        },

        // سؤال خاص بإنشاء الإعلانات
        {
          "question": "كيف أنشئ إعلاناً؟",

          // إجابة السؤال
          "answer": "من لوحة المدير يمكنك الدخول إلى صفحة إنشاء إعلان وإرسال الإعلان للمستخدمين.",
        },

        // سؤال خاص بإعدادات النظام
        {
          "question": "كيف أتحكم بإعدادات النظام؟",

          // إجابة السؤال
          "answer": "يمكنك التحكم بإعدادات النظام من صفحة إعدادات النظام داخل لوحة المدير.",
        },
      ];

    // التحقق إذا كان المستخدم Employee
    } else if (role == 'employee') {

      // إرجاع أسئلة الموظف
      return [

        // سؤال خاص بمراجعة البلاغات الجديدة
        {
          "question": "كيف أراجع البلاغات الجديدة؟",

          // إجابة السؤال
          "answer": "تظهر البلاغات الجديدة في لوحة الموظف ويمكنك فتح كل بلاغ لمراجعة تفاصيله.",
        },

        // سؤال خاص بإسناد البلاغات للصيانة
        {
          "question": "كيف أسند بلاغاً لفريق الصيانة؟",

          // إجابة السؤال
          "answer": "افتح تفاصيل البلاغ ثم اضغط على زر إسناد للصيانة واختر الفريق المناسب.",
        },

        // سؤال خاص بتحديث حالة البلاغ
        {
          "question": "كيف أغير حالة البلاغ؟",

          // إجابة السؤال
          "answer": "من صفحة تفاصيل البلاغ يمكنك الضغط على تحديث الحالة واختيار الحالة المناسبة.",
        },

        // سؤال خاص بأولوية البلاغات
        {
          "question": "ما معنى أولوية البلاغ؟",

          // إجابة السؤال
          "answer": "الأولوية تساعدك على معرفة مدى أهمية البلاغ وترتيب التعامل معه.",
        },
      ];

    // التحقق إذا كان المستخدم Maintenance
    } else if (role == 'maintenance') {

      // إرجاع أسئلة فريق الصيانة
      return [

        // سؤال خاص بالمهام المسندة
        {
          "question": "كيف أرى المهام المسندة لي؟",

          // إجابة السؤال
          "answer": "تظهر المهام المسندة لك في لوحة الصيانة مع تفاصيل كل مهمة.",
        },

        // سؤال خاص بتأكيد الوصول
        {
          "question": "كيف أؤكد الوصول للموقع؟",

          // إجابة السؤال
          "answer": "افتح تفاصيل المهمة ثم اضغط على تأكيد الوصول ليتم تسجيل موقعك.",
        },

        // سؤال خاص برفع صورة الإصلاح
        {
          "question": "كيف أرفع صورة بعد الإصلاح؟",

          // إجابة السؤال
          "answer": "بعد تأكيد الوصول يمكنك الدخول إلى صفحة إنهاء المهمة ورفع صورة الإصلاح.",
        },

        // سؤال خاص بالمشاكل التقنية
        {
          "question": "ماذا أفعل إذا واجهت مشكلة تقنية؟",

          // إجابة السؤال
          "answer": "يمكنك استخدام صفحة المساعدة الفنية لإرسال طلب دعم لفريق النظام.",
        },
      ];

    // تنفيذ هذا الجزء إذا كان المستخدم Resident أو أي Role آخر
    } else {

      // إرجاع أسئلة المستخدم العادي
      return [

        // سؤال خاص بإنشاء بلاغ جديد
        {
          "question": "كيف أرسل بلاغاً جديداً؟",

          // إجابة السؤال
          "answer": "من الصفحة الرئيسية اضغط على إنشاء بلاغ ثم أدخل العنوان والوصف والموقع والصورة إن وجدت.",
        },

        // سؤال خاص بمتابعة حالة البلاغ
        {
          "question": "كيف أتابع حالة بلاغي؟",

          // إجابة السؤال
          "answer": "يمكنك متابعة حالة البلاغ من صفحة بلاغاتي.",
        },

        // سؤال خاص بإرفاق الصور
        {
          "question": "هل يمكنني إضافة صورة للبلاغ؟",

          // إجابة السؤال
          "answer": "نعم، يمكنك إرفاق صورة من المعرض أو الكاميرا أثناء إنشاء البلاغ.",
        },

        // سؤال خاص بوقت معالجة البلاغ
        {
          "question": "متى يتم حل البلاغ؟",

          // إجابة السؤال
          "answer": "يعتمد ذلك على نوع البلاغ وأولويته، وسيتم تحديث الحالة عند معالجته.",
        },
      ];
    }
  }

    // Widget مخصصة لإنشاء عنصر سؤال وجواب داخل قائمة الأسئلة الشائعة
  Widget _buildFaqItem(

    // نص السؤال
    String question,

    // نص الإجابة
    String answer,
  ) {

    // إنشاء Container يحتوي عنصر السؤال والإجابة
    return Container(

      // إضافة هامش سفلي بين العناصر
      margin: const EdgeInsets.only(bottom: 15),

      // تنسيق شكل الحاوية
      decoration: BoxDecoration(

        // لون الخلفية
        color: AppColors.lightCardGreen,

        // جعل الحواف دائرية
        borderRadius: BorderRadius.circular(18),
      ),

      // إنشاء ExpansionTile لعرض وإخفاء الإجابة
      child: ExpansionTile(

        // تحديد المسافات الداخلية لعنوان العنصر
        tilePadding: const EdgeInsets.symmetric(

          // مسافة أفقية
          horizontal: 15,
        ),

        // تحديد المسافات الداخلية لمحتوى العنصر بعد الفتح
        childrenPadding: const EdgeInsets.symmetric(

          // مسافة أفقية
          horizontal: 15,

          // مسافة عمودية
          vertical: 10,
        ),

        // لون أيقونة السهم عند فتح العنصر
        iconColor: AppColors.primaryGreen,

        // لون أيقونة السهم عند إغلاق العنصر
        collapsedIconColor: AppColors.primaryGreen,

        // عنوان العنصر
        title: Text(

          // نص السؤال
          question,

          // تنسيق النص
          style: const TextStyle(

            // جعل الخط عريض
            fontWeight: FontWeight.bold,

            // لون النص
            color: AppColors.darkGreyText,

            // استخدام خط Cairo
            fontFamily: 'Cairo',
          ),
        ),

        // العناصر التي ستظهر عند فتح السؤال
        children: [

          // عرض نص الإجابة
          Text(

            // نص الإجابة
            answer,

            // تنسيق النص
            style: const TextStyle(

              // لون النص
              color: AppColors.greyText,

              // حجم الخط
              fontSize: 14,

              // استخدام خط Cairo
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }
}