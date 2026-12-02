import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../checklist/widgets/section_heading.dart';
import '../../dashboard/widgets/panel_frame.dart';
import '../model/rating_insights.dart';
import '../utils/rating_format.dart';

/// What the negative ratings were about: one striped row per complaint, with
/// its share as a bar, as a percentage and as a count. On web it is a framed
/// table; [compact] is the phone card.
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
    final rows = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (issues.isEmpty)
          Padding(
            padding: EdgeInsets.all(Dimens.dimen_16),
            child: HBTextView(
              data: strings.getText(key: 'no_negative_ratings'),
              style: TextStyles.getBodyB3Style(),
              textColor: HBColors.blackMedium,
            ),
          ),
        for (var i = 0; i < issues.length; i++)
          // The stripes start white on web and grey on a phone.
          ColoredBox(
            color: i.isEven == compact
                ? HBColors.secondaryBackground
                : HBColors.whitePrimary,
            child: compact
                ? _PhoneIssueRow(issue: issues[i])
                : _WebIssueRow(issue: issues[i]),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeading(
          title: strings.getText(key: 'negative_rating_breakdown'),
          compact: compact,
        ),
        SizedBox(height: compact ? Dimens.dimen_8 : Dimens.dimen_12),
        if (compact)
          Container(
            decoration: BoxDecoration(
              color: HBColors.whitePrimary,
              border: Border.all(color: HBColors.grayHigh),
              borderRadius: BorderRadius.circular(Dimens.dimen_16),
            ),
            clipBehavior: Clip.antiAlias,
            child: rows,
          )
        else
          PanelFrame(child: rows),
      ],
    );
  }
}

/// Name, bar, share and count in fixed columns.
class _WebIssueRow extends StatelessWidget {
  final RatingIssue issue;

  const _WebIssueRow({required this.issue});

  static const double _rowHeight = 56;
  static const double _nameWidth = 200;
  static const double _valueWidth = 100;

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(width: Dimens.dimen_36);

    return Container(
      constraints: BoxConstraints(
        minHeight: Dimens.getAdjustedDimen(_rowHeight),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_16,
        vertical: Dimens.dimen_12,
      ),
      child: Row(
        children: [
          SizedBox(
            width: Dimens.getAdjustedDimen(_nameWidth),
            child: HBTextView(
              data: issue.name,
              style: TextStyles.getSubHeadingS3Style(),
              textColor: HBColors.blackMedium,
              maxLines: 2,
              textOverflow: TextOverflow.ellipsis,
            ),
          ),
          gap,
          Expanded(
            child: _ShareBar(share: issue.pct, height: Dimens.dimen_8),
          ),
          gap,
          SizedBox(
            width: Dimens.getAdjustedDimen(_valueWidth),
            child: HBTextView(
              data: RatingFormat.percent(issue.pct),
              style: TextStyles.getSubHeadingS2Style(),
              textColor: HBColors.blackHigh,
              textAlignment: TextAlign.right,
              maxLines: 1,
            ),
          ),
          gap,
          SizedBox(
            width: Dimens.getAdjustedDimen(_valueWidth),
            child: HBTextView(
              data: RatingFormat.count(issue.count),
              style: TextStyles.getSubHeadingS3Style(),
              textColor: HBColors.blackMedium,
              textAlignment: TextAlign.right,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// The name over its bar, with the share and the count in brackets beside
/// them.
class _PhoneIssueRow extends StatelessWidget {
  final RatingIssue issue;

  const _PhoneIssueRow({required this.issue});

  static const double _shareWidth = 38;
  static const double _countWidth = 44;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Dimens.dimen_12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: Dimens.dimen_4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  HBTextView(
                    data: issue.name,
                    style: TextStyles.getBodyB2Style(),
                    textColor: HBColors.blackHigh,
                    maxLines: 2,
                    textOverflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: Dimens.dimen_6),
                  _ShareBar(share: issue.pct, height: Dimens.dimen_4),
                ],
              ),
            ),
          ),
          SizedBox(width: Dimens.dimen_12),
          _fixedWidth(
            _shareWidth,
            Alignment.centerRight,
            HBTextView(
              data: RatingFormat.percent(issue.pct),
              style: TextStyles.getBodyB2Style(),
              textColor: HBColors.blackHigh,
            ),
          ),
          SizedBox(width: Dimens.dimen_4),
          _fixedWidth(
            _countWidth,
            Alignment.centerLeft,
            HBTextView(
              data: '(${RatingFormat.count(issue.count)})',
              style: TextStyles.getBodyB3Style(),
              textColor: HBColors.blackLow,
            ),
          ),
        ],
      ),
    );
  }

  /// [text] in a column of [width], shrunk if it is wider. The fixed widths
  /// keep the bars of all rows the same length.
  Widget _fixedWidth(double width, Alignment alignment, Widget text) {
    return SizedBox(
      width: Dimens.getAdjustedDimen(width),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: text,
      ),
    );
  }
}

/// A rounded grey track filled in red up to [share] percent.
class _ShareBar extends StatelessWidget {
  final num share;
  final double height;

  const _ShareBar({required this.share, required this.height});

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: (share / 100).clamp(0, 1).toDouble(),
      minHeight: height,
      // Rounds the track and the end of the fill.
      borderRadius: BorderRadius.circular(Dimens.dimen_12),
      backgroundColor: HBColors.grayHigh,
      valueColor: const AlwaysStoppedAnimation(HBColors.redPrimary),
    );
  }
}
