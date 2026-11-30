import 'package:flutter/widgets.dart';

import 'table_entity.dart';

enum CardFieldType { title, keyValue, custom }

class MobileCardConfig<T extends TableEntry> {
  final String keyName;
  final CardFieldType fieldType;
  final String? labelKey;
  final TextStyle? titleStyle;
  final TextStyle? valueStyle;
  final Color? valueColor;
  final bool showDividerAfter;
  final EdgeInsetsGeometry? padding;
  final Widget Function(BuildContext context, T entry)? customBuilder;
  final Widget Function(BuildContext context, T entry, int rowIndex)?
      indexedCustomBuilder;

  MobileCardConfig({
    required this.keyName,
    required this.fieldType,
    this.labelKey,
    this.titleStyle,
    this.valueStyle,
    this.valueColor,
    this.showDividerAfter = false,
    this.padding,
    this.customBuilder,
    this.indexedCustomBuilder,
  });
}
