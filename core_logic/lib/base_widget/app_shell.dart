import 'package:flutter/material.dart';

import '../features/utils/app_utils.dart';
import 'base_layout_mobile.dart';
import 'base_layout_web.dart';

/// Picks the web or the phone layout from the screen width, and switches live
/// when the window is resized across the breakpoint.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context) {
    return AppUtils.isWebView(context)
        ? BaseLayoutWeb(location: location, child: child)
        : BaseLayoutMobile(location: location, child: child);
  }
}
