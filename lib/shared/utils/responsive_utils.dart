import 'package:flutter/material.dart';

class ResponsiveUtils {
  ResponsiveUtils._();

  static const double _designWidth = 430;
  static const double _designHeight = 932;

  static late MediaQueryData _mediaQuery;
  static late double _screenWidth;
  static late double _screenHeight;
  static late double _scaleWidth;
  static late double _scaleHeight;
  static late double _scaleText;
  static bool _initialized = false;

  static void init(BuildContext context) {
    _mediaQuery = MediaQuery.of(context);
    _screenWidth = _mediaQuery.size.width;
    _screenHeight = _mediaQuery.size.height;
    _scaleWidth = _screenWidth / _designWidth;
    _scaleHeight = _screenHeight / _designHeight;
    _scaleText = (_scaleWidth + _scaleHeight) / 2;
    _initialized = true;
  }

  static double w(double value) {
    _assertInitialized();
    return value * _scaleWidth;
  }

  static double h(double value) {
    _assertInitialized();
    return value * _scaleHeight;
  }

  static double sp(double value) {
    _assertInitialized();
    return value * _scaleText;
  }

  static bool get isTablet {
    _assertInitialized();
    return _screenWidth >= 700;
  }

  static void _assertInitialized() {
    assert(
      _initialized,
      'ResponsiveUtils.init(context) must be called before usage.',
    );
  }
}
