import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../model/cafeteria_rank.dart';
import 'cafeteria_rank_row.dart';

/// White card listing cafeterias with their city and score, each marked with
/// a [dotColor] dot (green for top performers, red for bottom).
class RankedCafeteriasCard extends StatelessWidget {
  final String title;
  final List<CafeteriaRank> cafeterias;
  final Color dotColor;

  const RankedCafeteriasCard({
    super.key,
    required this.title,
    required this.cafeterias,
    required this.dotColor,
  });

  static const double _width = 332;
  static const double _height = 182;

  @override
  Widget build(BuildContext context) {
    // Align gives the card loose constraints, so the fixed size holds even
    // inside an Expanded or a stretched Column.
    return Align(
      alignment: Alignment.topLeft,
      child: Container(
        width: Dimens.getAdjustedDimen(_width),
        height: Dimens.getAdjustedDimen(_height),
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_12,
        ),
        decoration: BoxDecoration(
          color: HBColors.whitePrimary,
          border: Border.all(color: HBColors.grayHigh),
          borderRadius: BorderRadius.circular(Dimens.dimen_12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HBTextView(
              data: title,
              style: TextStyles.getBodyB2Style(),
              textColor: HBColors.blackHigh,
            ),
            SizedBox(height: Dimens.dimen_8),
            const Separator(separatorType: SeparatorType.single),
            for (final cafeteria in cafeterias) ...[
              SizedBox(height: Dimens.dimen_8),
              CafeteriaRankRow(rank: cafeteria, dotColor: dotColor),
            ],
          ],
        ),
      ),
    );
  }
}
