import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../utils/score_format.dart';
import 'panel_frame.dart';
import 'star_rating.dart';

/// Yellow panel with the average rating and a five-star row. A null [rating]
/// shows "—" and empty stars.
class RatingPanel extends StatelessWidget {
  final double? rating;

  const RatingPanel({super.key, required this.rating});

  static const double innerHeight = 112;

  @override
  Widget build(BuildContext context) {
    return PanelFrame(
      backgroundColor: HBColors.yellowSecondary,
      borderColor: HBColors.yellowSecondary,
      innerBorderColor: HBColors.yellowPrimary,
      innerHeight: innerHeight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          HBTextView(
            data: ScoreFormat.scoreOrDash(rating),
            style: TextStyles.getDisplayD1BoldStyle(),
            textColor: HBColors.blackHigh,
          ),
          SizedBox(height: Dimens.dimen_4),
          StarRating(
            rating: rating ?? 0,
            size: Dimens.dimen_28,
            spacing: Dimens.dimen_4,
          ),
        ],
      ),
    );
  }
}
