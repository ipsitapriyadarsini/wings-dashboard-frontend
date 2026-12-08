import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../utils/feature_images.dart';

/// Stands in for the score card and the rankings when no cafeteria in the
/// selection has a score: an illustration and "Cafeteria Score not
/// available". On web the words sit beside the picture, as in the design;
/// [compact] puts them under it for a phone, which has no design of its own.
class ScoreNotAvailable extends StatelessWidget {
  final bool compact;

  const ScoreNotAvailable({super.key, this.compact = false});

  static const double _imageSize = 100;

  /// The design's height of the empty state inside its card.
  static const double _height = 238;

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final image = HBImages.getLocalSVGImage(
      FeatureImages.scoreNotAvailable,
      context,
      width: Dimens.getAdjustedDimen(_imageSize),
      height: Dimens.getAdjustedDimen(_imageSize),
    );
    final align = compact ? TextAlign.center : TextAlign.start;
    final words = Column(
      crossAxisAlignment:
          compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        HBTextView(
          data: strings.getText(key: 'cafeteria_score_not_available'),
          style: compact
              ? TextStyles.getHeadingH4Style()
              : TextStyles.getHeadingH1Style(),
          textColor: HBColors.blackHigh,
          textAlignment: align,
        ),
        SizedBox(height: Dimens.dimen_2),
        HBTextView(
          data: strings.getText(key: 'cafeteria_score_not_available_hint'),
          style: compact
              ? TextStyles.getSubHeadingS3Style()
              : TextStyles.getSubHeadingS1Style(),
          textColor: HBColors.blackMedium,
          textAlignment: align,
        ),
      ],
    );

    if (compact) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Dimens.dimen_24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [image, SizedBox(height: Dimens.dimen_12), words],
        ),
      );
    }

    return SizedBox(
      height: Dimens.getAdjustedDimen(_height),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          image,
          SizedBox(width: Dimens.dimen_16),
          Flexible(child: words),
        ],
      ),
    );
  }
}
