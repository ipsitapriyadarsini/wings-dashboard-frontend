import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../model/feedback_distribution.dart';
import 'feedback_breakdown_donut.dart';

class FeedbackBreakdownCard extends StatelessWidget {
  final FeedbackDistribution data;
  final bool compact;

  const FeedbackBreakdownCard({
    super.key,
    required this.data,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final donutSize = compact ? 187.0 : 218.0;
    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? Dimens.dimen_12 : Dimens.dimen_16,
        compact ? Dimens.dimen_16 : Dimens.dimen_28,
        compact ? Dimens.dimen_12 : Dimens.dimen_16,
        compact ? Dimens.dimen_8 : Dimens.dimen_16,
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
          HBTextView(
            data: strings.getText(key: 'feedback_breakdown'),
            style: compact
                ? TextStyles.getSubHeadingS2Style()
                : TextStyles.getHeadingH2Style(),
            textColor: HBColors.blackHigh,
          ),
          SizedBox(height: Dimens.dimen_2),
          HBTextView(
            data: strings.getText(key: 'feedback_breakdown_subtitle'),
            style: compact
                ? TextStyles.getBodyB6Style()
                : TextStyles.getBodyB3Style(),
            textColor: HBColors.blackMedium,
          ),
          SizedBox(height: compact ? Dimens.dimen_20 : Dimens.dimen_28),
          FeedbackBreakdownDonut(data: data, size: donutSize),
          SizedBox(height: compact ? Dimens.dimen_12 : Dimens.dimen_8),
          FeedbackBreakdownLegend(buckets: data.buckets),
        ],
      ),
    );
  }
}
