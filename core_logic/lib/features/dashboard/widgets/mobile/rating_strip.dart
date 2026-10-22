import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../../utils/feature_images.dart';
import '../star_rating.dart';

/// Phone version of the average rating: a single row inside a yellow frame
/// with the label, the stars and the rating.
class RatingStrip extends StatelessWidget {
  final double rating;

  const RatingStrip({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_8),
      decoration: BoxDecoration(
        color: HBColors.yellowSecondary,
        border:
            Border.all(color: HBColors.yellowPrimary.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(Dimens.dimen_16),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_12,
          vertical: Dimens.dimen_12,
        ),
        decoration: BoxDecoration(
          color: HBColors.whitePrimary,
          borderRadius: BorderRadius.circular(Dimens.dimen_12),
        ),
        child: Row(
          children: [
            HBImages.getLocalSVGImage(
              FeatureImages.ratingActive,
              context,
              width: Dimens.dimen_20,
              height: Dimens.dimen_20,
            ),
            SizedBox(width: Dimens.dimen_8),
            Expanded(
              child: HBTextView(
                data: inject<StringManager>().getText(key: 'avg_cafe_rating'),
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackMedium,
                maxLines: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
            ),
            StarRating(rating: rating, size: Dimens.dimen_16),
            SizedBox(width: Dimens.dimen_8),
            HBTextView(
              data: rating.toStringAsFixed(1),
              style: TextStyles.getHeadingH1Style(),
              textColor: HBColors.blackHigh,
            ),
          ],
        ),
      ),
    );
  }
}
