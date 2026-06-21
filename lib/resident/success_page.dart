// استيراد عناصر واجهات Flutter
import 'package:flutter/material.dart';

// استيراد مكتبة مؤثرات الاحتفال Confetti
import 'package:confetti/confetti.dart';

// استيراد ألوان المشروع
import '../core/app_colors.dart';

// استيراد إطار التصميم الأخضر
import '../core/green_frame_page.dart';

// استيراد صفحة بلاغاتي
import 'my_reports_page.dart';

// صفحة نجاح إرسال البلاغ
class SuccessPage extends StatefulWidget {

  const SuccessPage({
    super.key,
  });

  @override
  State<SuccessPage> createState() =>
      _SuccessPageState();
}

// الحالة الخاصة بصفحة النجاح
class _SuccessPageState
    extends State<SuccessPage> {

  // متحكم الاحتفال الأيسر
  late ConfettiController
      _leftController;

  // متحكم الاحتفال الأيمن
  late ConfettiController
      _rightController;

  @override
  void initState() {

    super.initState();

    // إنشاء متحكم الاحتفال الأيسر لمدة 3 ثواني
    _leftController =
        ConfettiController(

      duration: const Duration(
        seconds: 3,
      ),
    );

    // إنشاء متحكم الاحتفال الأيمن لمدة 3 ثواني
    _rightController =
        ConfettiController(

      duration: const Duration(
        seconds: 3,
      ),
    );

    // تشغيل المؤثرات بعد تأخير بسيط
    Future.delayed(

      const Duration(
        milliseconds: 300,
      ),

      () {

        // تشغيل الاحتفال الأيسر
        _leftController.play();

        // تشغيل الاحتفال الأيمن
        _rightController.play();
      },
    );
  }

  @override
  void dispose() {

    // تحرير متحكم الاحتفال الأيسر
    _leftController.dispose();

    // تحرير متحكم الاحتفال الأيمن
    _rightController.dispose();

    super.dispose();
  }

  // رسم شكل قلب لاستخدامه في مؤثر Confetti
  Path drawHeart(Size size) {

    // عرض القلب
    double width =
        size.width;

    // ارتفاع القلب
    double height =
        size.height;

    final path = Path();

    // نقطة البداية
    path.moveTo(
      0.5 * width,
      height * 0.35,
    );

    // رسم الجهة اليسرى للقلب
    path.cubicTo(
      0.2 * width,
      0.0,
      -0.25 * width,
      height * 0.35,
      0.5 * width,
      height,
    );

    // رسم الجهة اليمنى للقلب
    path.cubicTo(
      1.25 * width,
      height * 0.35,
      0.8 * width,
      0.0,
      0.5 * width,
      height * 0.35,
    );

    return path;
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      // لون خلفية الصفحة
      backgroundColor:
          AppColors.white,

      body: GreenFramePage(

        // إطار التصميم الأخضر
        child: Stack(

          children: [

            // منطقة آمنة بعيداً عن النوتش والحواف
            SafeArea(

              child: SingleChildScrollView(

                child: Align(

                  // محاذاة المحتوى للأعلى في المنتصف
                  alignment:
                      Alignment.topCenter,

                  child: ConstrainedBox(

                    // تحديد عرض أقصى للمحتوى
                    constraints:
                        const BoxConstraints(

                      maxWidth: 320,
                    ),

                    child: Padding(

                      // هوامش داخلية
                      padding:
                          const EdgeInsets
                              .symmetric(

                        horizontal: 20,
                        vertical: 20,
                      ),

                      child: Column(

                        children: [

                          // مسافة علوية
                          const SizedBox(
                            height: 20,
                          ),

                          // عنوان نجاح العملية
                          const Text(

                            'تم إرسال البلاغ',

                            style: TextStyle(

                              fontSize: 22,

                              fontWeight:
                                  FontWeight.bold,

                              color: AppColors
                                  .primaryGreen,

                              fontFamily:
                                  'Cairo',
                            ),
                          ),

                          // مسافة
                          const SizedBox(
                            height: 30,
                          ),

                          // أيقونة نجاح إرسال البلاغ
                          const Icon(

                            Icons
                                .mark_email_read_outlined,

                            size: 95,

                            color: AppColors
                                .primaryGreen,
                          ),
                                                    // مسافة بين الأيقونة ورسالة النجاح
                          const SizedBox(
                            height: 25,
                          ),

                          // بطاقة رسالة نجاح إرسال البلاغ
                          Container(

                            width: double.infinity,

                            // هوامش داخلية للبطاقة
                            padding:
                                const EdgeInsets.symmetric(

                              horizontal: 18,
                              vertical: 24,
                            ),

                            decoration: BoxDecoration(

                              color: AppColors
                                  .lightCardGreen,

                              borderRadius:
                                  BorderRadius.circular(
                                15,
                              ),
                            ),

                            child: const Column(

                              children: [

                                // عنوان النجاح
                                Text(

                                  'تم إرسال البلاغ بنجاح',

                                  textAlign:
                                      TextAlign.center,

                                  style: TextStyle(

                                    fontSize: 17,

                                    fontWeight:
                                        FontWeight.bold,

                                    fontFamily:
                                        'Cairo',
                                  ),
                                ),

                                // مسافة بين النصين
                                SizedBox(
                                  height: 20,
                                ),

                                // رسالة توضيحية للمستخدم
                                Text(

                                  'سيتم مراجعة البلاغ من قبل الجهة المختصة قريباً',

                                  textAlign:
                                      TextAlign.center,

                                  style: TextStyle(

                                    fontSize: 15,

                                    fontFamily:
                                        'Cairo',
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // مسافة قبل الزر
                          const SizedBox(
                            height: 70,
                          ),

                          // زر الانتقال إلى صفحة بلاغاتي
                          SizedBox(

                            width: 200,

                            height: 54,

                            child: ElevatedButton(

                              // تنسيق الزر
                              style:
                                  ElevatedButton
                                      .styleFrom(

                                backgroundColor:
                                    AppColors
                                        .primaryGreen,

                                shape:
                                    RoundedRectangleBorder(

                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                    15,
                                  ),
                                ),
                              ),

                              // الانتقال إلى صفحة البلاغات
                              onPressed: () {

                                Navigator.pushAndRemoveUntil(

                                  context,

                                  MaterialPageRoute(

                                    builder:
                                        (context) =>
                                            const MyReportsPage(),
                                  ),

                                  // حذف جميع الصفحات السابقة من المكدس
                                  (route) => false,
                                );
                              },

                              // نص الزر
                              child: const Text(

                                'عرض بلاغاتي',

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

            // مؤثر الاحتفال من الجهة اليسرى
            Align(

              alignment:
                  Alignment.centerLeft,

              child: ConfettiWidget(

                // المتحكم بالمؤثر
                confettiController:
                    _leftController,

                // اتجاه الانفجار نحو اليمين
                blastDirection: 0,

                // معدل إطلاق الجزيئات
                emissionFrequency: 0.12,

                // عدد الجزيئات في كل دفعة
                numberOfParticles: 35,

                // أقصى قوة للانفجار
                maxBlastForce: 30,

                // أقل قوة للانفجار
                minBlastForce: 10,

                // تأثير الجاذبية
                gravity: 0.05,

                // استخدام شكل القلب
                createParticlePath:
                    drawHeart,

                // ألوان القلوب
                colors: const [

                  AppColors.primaryGreen,

                  Color.fromARGB(
                    255,
                    22,
                    213,
                    76,
                  ),

                  Color.fromARGB(
                    255,
                    244,
                    242,
                    96,
                  ),

                  Color.fromARGB(
                    255,
                    227,
                    155,
                    22,
                  ),

                  Colors.white,
                ],
              ),
            ),

            // مؤثر الاحتفال من الجهة اليمنى
            Align(

              alignment:
                  Alignment.centerRight,

              child: ConfettiWidget(

                // المتحكم بالمؤثر
                confettiController:
                    _rightController,

                // اتجاه الانفجار نحو اليسار
                blastDirection: 3.14,

                // معدل إطلاق الجزيئات
                emissionFrequency: 0.12,

                // عدد الجزيئات في كل دفعة
                numberOfParticles: 35,

                // أقصى قوة للانفجار
                maxBlastForce: 30,

                // أقل قوة للانفجار
                minBlastForce: 10,

                // تأثير الجاذبية
                gravity: 0.05,

                // استخدام شكل القلب
                createParticlePath:
                    drawHeart,

                // ألوان القلوب
                colors: const [

                  AppColors.primaryGreen,

                  Color.fromARGB(
                    255,
                    22,
                    213,
                    76,
                  ),

                  Color.fromARGB(
                    255,
                    244,
                    242,
                    96,
                  ),

                  Color.fromARGB(
                    255,
                    227,
                    155,
                    22,
                  ),

                  Colors.white,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}