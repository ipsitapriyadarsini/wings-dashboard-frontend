import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

/// White rounded card with a title and a line of explanation above [child],
/// the chart. [compact] is the phone size, where [child] runs edge to edge
/// and sets its own side padding.
class RatingChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool compact;
  final Widget child;

  const RatingChartCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: compact
          ? EdgeInsets.only(top: Dimens.dimen_16, bottom: Dimens.dimen_8)
          : EdgeInsets.fromLTRB(
              Dimens.dimen_16,
              Dimens.dimen_28,
              Dimens.dimen_16,
              Dimens.dimen_16,
            ),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius:
            BorderRadius.circular(compact ? Dimens.dimen_12 : Dimens.dimen_16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                HBTextView(
                  data: title,
                  style: compact
                      ? TextStyles.getSubHeadingS2Style()
                      : TextStyles.getHeadingH2Style(),
                  textColor: HBColors.blackHigh,
                ),
                SizedBox(height: Dimens.dimen_2),
                HBTextView(
                  data: subtitle,
                  style: compact
                      ? TextStyles.getBodyB6Style()
                      : TextStyles.getBodyB3Style(),
                  textColor: HBColors.blackMedium,
                ),
              ],
            ),
          ),
          SizedBox(height: compact ? Dimens.dimen_20 : Dimens.dimen_28),
          child,
        ],
      ),
    );
  }
}
