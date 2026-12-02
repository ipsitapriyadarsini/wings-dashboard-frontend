import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../model/rating_insights.dart';
import '../utils/rating_format.dart';

/// Complaint tags picked on negative ratings, with share and count.
class NegativeRatingBreakdown extends StatelessWidget {
  final List<RatingIssue> issues;
  final bool compact;

  const NegativeRatingBreakdown({
    super.key,
    required this.issues,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    return Container(
      padding: EdgeInsets.all(compact ? Dimens.dimen_12 : Dimens.dimen_20),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          HBTextView(
            data: strings.getText(key: 'negative_rating_breakdown'),
            style: compact
                ? TextStyles.getSubHeadingS2Style()
                : TextStyles.getHeadingH4Style(),
            textColor: HBColors.blackHigh,
          ),
          SizedBox(height: Dimens.dimen_16),
          if (issues.isEmpty)
            HBTextView(
              data: strings.getText(key: 'no_negative_ratings'),
              style: TextStyles.getBodyB3Style(),
              textColor: HBColors.blackMedium,
            )
          else
            for (final issue in issues) _IssueRow(issue: issue),
        ],
      ),
    );
  }
}

class _IssueRow extends StatelessWidget {
  final RatingIssue issue;
  const _IssueRow({required this.issue});

  @override
  Widget build(BuildContext context) {
    final fraction = (issue.pct / 100).clamp(0, 1).toDouble();
    return Padding(
      padding: EdgeInsets.only(bottom: Dimens.dimen_16),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: HBTextView(
              data: issue.name,
              style: TextStyles.getBodyB3Style(),
              textColor: HBColors.blackHigh,
            ),
          ),
          Expanded(
            flex: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Dimens.dimen_4),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 4,
                backgroundColor: HBColors.grayHigh,
                valueColor: AlwaysStoppedAnimation(HBColors.redPrimary),
              ),
            ),
          ),
          SizedBox(width: Dimens.dimen_12),
          HBTextView(
            data: '${RatingFormat.percent(issue.pct)} (${issue.count})',
            style: TextStyles.getBodyB6Style(),
            textColor: HBColors.blackMedium,
          ),
        ],
      ),
    );
  }
}
