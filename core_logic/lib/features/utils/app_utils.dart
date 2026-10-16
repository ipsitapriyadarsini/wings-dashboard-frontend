import 'package:flutter/material.dart';

class AppUtils {
  static bool isWebView(BuildContext context) {
    return MediaQuery.sizeOf(context).width > 768;
  }
}
