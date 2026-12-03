import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../dashboard/utils/score_format.dart';
import '../model/sm_details.dart';

/// The row above a scorecard: an icon and the cafeteria's or site manager's
/// name. [compact] is the phone size, which can carry a [subtitle] under the
/// name; the web size can carry a [trailing] text at the right.
class ScorecardTitle extends StatelessWidget {
  final String iconPath;
  final String title;
  final String? subtitle;
  final String? trailing;
  final bool compact;

  const ScorecardTitle({
    super.key,
    required this.iconPath,
    required this.title,
    this.subtitle,
    this.trailing,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = compact ? Dimens.dimen_24 : Dimens.dimen_28;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? Dimens.dimen_4 : Dimens.dimen_8,
      ),
      child: Row(
        children: [
          HBImages.getLocalSVGImage(
            iconPath,
            context,
            width: iconSize,
            height: iconSize,
          ),
          SizedBox(width: compact ? Dimens.dimen_4 : Dimens.dimen_8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                HBTextView(
                  data: title.isEmpty ? '-' : title,
                  style: compact
                      ? TextStyles.getSubHeadingS2Style()
                      : TextStyles.getHeadingH2Style(),
                  textColor: HBColors.blackHigh,
                  maxLines: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  SizedBox(height: Dimens.dimen_2),
                  HBTextView(
                    data: subtitle,
                    style: TextStyles.getBodyB6Style(),
                    textColor: HBColors.blackMedium,
                    maxLines: 1,
                    textOverflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            SizedBox(width: Dimens.dimen_8),
            HBTextView(
              data: trailing,
              style: TextStyles.getSubHeadingS1Style(),
              textColor: HBColors.blackMedium,
            ),
          ],
        ],
      ),
    );
  }
}

/// A thin rounded progress bar, filled to [fraction] (0 to 1).
class ScoreBar extends StatelessWidget {
  final double fraction;
  final Color color;
  final double height;

  const ScoreBar({
    super.key,
    required this.fraction,
    required this.color,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: fraction,
      minHeight: height,
      color: color,
      backgroundColor: HBColors.grayHigh,
      borderRadius: BorderRadius.circular(Dimens.dimen_12),
    );
  }
}

/// A score as "20/25", or "N/A" when the parameter did not apply.
class ScoreFraction extends StatelessWidget {
  final ScorePart part;
  final TextStyle valueStyle;
  final Color valueColor;
  final TextStyle maxStyle;
  final Color maxColor;

  const ScoreFraction({
    super.key,
    required this.part,
    required this.valueStyle,
    required this.valueColor,
    required this.maxStyle,
    this.maxColor = HBColors.blackLow,
  });

  @override
  Widget build(BuildContext context) {
    if (!part.hasValue) {
      return HBTextView(
        data: inject<StringManager>().getText(key: 'not_applicable'),
        style: maxStyle,
        textColor: maxColor,
      );
    }
    return Text.rich(
      TextSpan(children: [
        TextSpan(
          text: ScoreFormat.score(part.value!),
          style: valueStyle.copyWith(color: valueColor),
        ),
        TextSpan(
          text: '/${ScoreFormat.score(part.max!)}',
          style: maxStyle.copyWith(color: maxColor),
        ),
      ]),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Phone only: "Area Manager : name" in a light purple pill across the card.
class AreaManagerPill extends StatelessWidget {
  final String name;

  const AreaManagerPill({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.getBodyB5Style();
    final gap = SizedBox(width: Dimens.dimen_6);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_12,
        vertical: Dimens.dimen_8,
      ),
      decoration: BoxDecoration(
        color: HBColors.purpleSecondary,
        borderRadius: BorderRadius.circular(Dimens.dimen_8),
      ),
      child: Row(
        children: [
          HBTextView(
            data: inject<StringManager>().getText(key: 'area_manager_title'),
            style: style,
            textColor: HBColors.purplePrimary,
          ),
          gap,
          HBTextView(
              data: ':', style: style, textColor: HBColors.purplePrimary),
          gap,
          Expanded(
            child: HBTextView(
              data: name.isEmpty ? '-' : name,
              style: style,
              textColor: HBColors.purplePrimary,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
