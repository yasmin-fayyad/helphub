import 'package:flutter/material.dart';

// مزود إدارة اللغة داخل التطبيق
// يستخدم ChangeNotifier لإعلام الواجهات عند تغيير اللغة
class LanguageProvider extends ChangeNotifier {

  // متغير يخزن اللغة الحالية
  // true = English
  // false = Arabic
  bool _isEnglish = true;

  // Getter لإتاحة قراءة اللغة الحالية من خارج الكلاس
  bool get isEnglish => _isEnglish;

  // دالة تبديل اللغة بين العربية والإنجليزية
  void toggleLanguage() {

    // عكس القيمة الحالية
    _isEnglish = !_isEnglish;

    // إشعار جميع الواجهات المستمعة بوجود تغيير
    // لإعادة بناء الواجهة وتحديث النصوص
    notifyListeners();
  }
}