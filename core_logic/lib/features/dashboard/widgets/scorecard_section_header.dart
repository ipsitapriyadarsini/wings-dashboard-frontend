import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../utils/feature_images.dart';
import '../utils/score_date_format.dart';

/// Title row of the scorecards section: icon, title and, when known, the
/// "last updated on" date after a dot. [compact] is the phone size.
class ScorecardSectionHeader extends StatelessWidget {
  final DateTime? lastUpdatedOn;
  final bool compact;

  const ScorecardSectionHeader({
    super.key,
    required this.lastUpdatedOn,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final iconSize = compact ? Dimens.dimen_24 : Dimens.dimen_28;
    final dotGap = SizedBox(width: compact ? Dimens.dimen_6 : Dimens.dimen_8);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? Dimens.dimen_4 : Dimens.dimen_8,
      ),
      child: Row(
        children: [
          HBImages.getLocalSVGImage(
            FeatureImages.bar,
            context,
            width: iconSize,
            height: iconSize,
          ),
          SizedBox(width: compact ? Dimens.dimen_4 : Dimens.dimen_8),
          Flexible(
            child: HBTextView(
              data: strings.getText(key: 'scorecard_section_title'),
              style: compact
                  ? TextStyles.getSubHeadingS2Style()
                  : TextStyles.getHeadingH2Style(),
              textColor: HBColors.blackHigh,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
            ),
          ),
          if (lastUpdatedOn != null) ...[
            dotGap,
            Container(
              width: Dimens.dimen_4,
              height: Dimens.dimen_4,
              decoration: const BoxDecoration(
                color: HBColors.blackLow,
                shape: BoxShape.circle,
              ),
            ),
            dotGap,
            Flexible(
              child: HBTextView(
                data: '${strings.getText(key: 'last_updated_on')} '
                    '${ScoreDateFormat.dayMonthYear(lastUpdatedOn!)}',
                style: compact
                    ? TextStyles.getBodyB6Style()
                    : TextStyles.getSubHeadingS3Style(),
                textColor: HBColors.blackMedium,
                maxLines: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
