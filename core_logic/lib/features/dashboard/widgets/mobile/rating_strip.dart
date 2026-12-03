import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../../utils/score_format.dart';
import '../star_rating.dart';

/// Phone version of the average rating: the rating and its stars side by
/// side, centred in a white card inside a yellow frame. A null [rating] shows
/// "—" and empty stars.
class RatingStrip extends StatelessWidget {
  final double? rating;

  const RatingStrip({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_12),
      decoration: BoxDecoration(
        color: HBColors.yellowSecondary,
        border:
            Border.all(color: HBColors.yellowPrimary.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_12,
        ),
        decoration: BoxDecoration(
          color: HBColors.whitePrimary,
          borderRadius: BorderRadius.circular(Dimens.dimen_16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HBTextView(
              data: ScoreFormat.scoreOrDash(rating),
              style: TextStyles.getHeadingH1Style(),
              textColor: HBColors.blackHigh,
            ),
            SizedBox(width: Dimens.dimen_16),
            StarRating(
              rating: rating ?? 0,
              size: Dimens.dimen_16,
              spacing: Dimens.dimen_2,
            ),
          ],
        ),
      ),
    );
  }
}
