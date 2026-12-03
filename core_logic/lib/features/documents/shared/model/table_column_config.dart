import 'package:flutter/widgets.dart';

import 'table_entity.dart';

enum ColumnType { text, custom, image }

class TableColumnConfig<T extends TableEntry> {
  final String keyName;
  final String headerText;
  final int headerFlex;
  final AlignmentGeometry headerAlignment;
  final EdgeInsetsGeometry? headerPadding;
  final EdgeInsetsGeometry? valuePadding;
  final int valueFlex;
  final ColumnType columnType;
  final Widget Function(BuildContext context, T entry)? customCellBuilder;
  final Widget Function(BuildContext context, T entry, int rowIndex)?
      indexedCellBuilder;
  final Function(T entry)? onCellClick;
  final String? cellImagePath;
  final TextStyle? cellTextStyle;
  final Color? cellTextColor;
  final String Function(String)? textTransformer;
  final Function()? onHeaderClick;
  final TextStyle? headerTextStyle;
  final Widget Function(BuildContext context)? headerBuilder;

  /// A fixed column width. Without it the column shares the width left over
  /// by [headerFlex] and [valueFlex].
  final double? width;

  /// Where a text or image cell sits in its column.
  final AlignmentGeometry valueAlignment;

  /// Lines a text cell may take. A one-line cell is scaled down to fit its
  /// column rather than cut.
  final int maxLines;

  TableColumnConfig({
    required this.keyName,
    required this.headerText,
    required this.headerFlex,
    required this.valueFlex,
    required this.columnType,
    this.headerAlignment = Alignment.centerLeft,
    this.customCellBuilder,
    this.indexedCellBuilder,
    this.onCellClick,
    this.cellImagePath,
    this.cellTextStyle,
    this.headerPadding,
    this.valuePadding,
    this.cellTextColor,
    this.textTransformer,
    this.onHeaderClick,
    this.headerTextStyle,
    this.headerBuilder,
    this.width,
    this.valueAlignment = Alignment.centerLeft,
    this.maxLines = 2,
  });
}
