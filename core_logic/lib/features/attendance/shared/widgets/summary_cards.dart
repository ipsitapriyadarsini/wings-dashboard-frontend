import 'dart:math' as math;

import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../../../dashboard/utils/score_format.dart';

/// One headline figure: a label over a value. [unit] trails the value, e.g.
/// "%".
class SummaryCardItem {
  final String title;
  final String value;
  final String unit;

  const SummaryCardItem({
    required this.title,
    required this.value,
    this.unit = '',
  });

  /// A percentage, shown as a dash when there is no value.
  factory SummaryCardItem.percent({
    required String title,
    required num? value,
  }) {
    return SummaryCardItem(
      title: title,
      value: ScoreFormat.scoreOrDash(value),
      unit: value == null ? '' : '%',
    );
  }
}

/// The headline figures at the top of a page. On web they sit side by side
/// in a grey frame; [compact] is the phone size, two to a row in a white card.
class SummaryCardsWidget extends StatelessWidget {
  final List<SummaryCardItem> items;
  final bool compact;

  /// The most tiles in one web row; further tiles go on rows below, in the
  /// same columns. Null keeps them all in one row.
  final int? maxPerRow;

  /// On a phone, whether a tile left alone on the last row takes the full
  /// width instead of half.
  final bool spanLastTile;

  const SummaryCardsWidget({
    super.key,
    required this.items,
    this.compact = false,
    this.maxPerRow,
    this.spanLastTile = false,
  });

  @override
  Widget build(BuildContext context) {
    return compact ? _buildCompact() : _buildWide();
  }

  Widget _buildWide() {
    // At least one, so an empty list cannot stall the loop below.
    final perRow = math.max(maxPerRow ?? items.length, 1);

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_12),
      decoration: BoxDecoration(
        color: HBColors.secondaryBackground,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: Column(
        children: [
          for (var start = 0; start < items.length; start += perRow) ...[
            if (start > 0) SizedBox(height: Dimens.dimen_12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = start; i < start + perRow; i++) ...[
                    if (i > start) SizedBox(width: Dimens.dimen_12),
                    Expanded(
                      child: i < items.length
                          ? _buildWideTile(items[i])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWideTile(SummaryCardItem item) {
    final valueStyle = TextStyles.getDisplayD2BoldStyle()
        .copyWith(color: HBColors.blackHigh);
    // The unit is smaller but keeps the value's line height.
    final unitStyle = TextStyles.getHeadingH1Style()
        .copyWith(color: HBColors.blackHigh, height: 32 / 18);

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_20),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HBTextView(
            data: item.title,
            style: TextStyles.getHeadingH4Style(),
            textColor: HBColors.blackLow,
            maxLines: 2,
            textOverflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: Dimens.dimen_8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: item.value, style: valueStyle),
                if (item.unit.isNotEmpty) ...[
                  TextSpan(text: ' ', style: valueStyle),
                  TextSpan(text: item.unit, style: unitStyle),
                ],
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCompact() {
    final gap = SizedBox(width: Dimens.dimen_8);

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_8),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_12),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i += 2) ...[
            if (i > 0) SizedBox(height: Dimens.dimen_8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _buildCompactTile(items[i])),
                  if (i + 1 < items.length) ...[
                    gap,
                    Expanded(child: _buildCompactTile(items[i + 1])),
                  ] else if (!spanLastTile) ...[
                    gap,
                    const Expanded(child: SizedBox.shrink()),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompactTile(SummaryCardItem item) {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_10),
      decoration: BoxDecoration(
        color: HBColors.greyLow,
        border: Border.all(
          color: HBColors.grayHigh,
          width: Dimens.dimen_0_5,
        ),
        borderRadius: BorderRadius.circular(Dimens.dimen_8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HBTextView(
            data: item.title,
            style: TextStyles.getBodyB2Style(),
            textColor: HBColors.blackLow,
            maxLines: 2,
            textOverflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: Dimens.dimen_4),
          HBTextView(
            data: '${item.value}${item.unit}',
            style: TextStyles.getHeadingH1Style(),
            textColor: HBColors.blackHigh,
            maxLines: 1,
            textOverflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
