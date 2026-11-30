import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class SelectableOnWeb extends StatelessWidget {
  final Widget child;

  const SelectableOnWeb({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return kIsWeb ? SelectionArea(child: child) : child;
  }
}
