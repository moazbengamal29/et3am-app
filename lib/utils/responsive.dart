import 'package:flutter/material.dart';

class Responsive {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;

  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
  }

  // 📏 عرض نسبي
  static double w(double width) {
    return screenWidth * (width / 375); // 375 = عرض الموبايل الأساسي
  }

  // 📏 ارتفاع نسبي
  static double h(double height) {
    return screenHeight * (height / 812);
  }

  // 🔠 حجم خط نسبي
  static double sp(double size) {
    return size * (screenWidth / 375);
  }
}