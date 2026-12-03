import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../../dashboard/widgets/panel_frame.dart';
import '../model/bucket_compliance.dart';
import '../utils/percent_format.dart';

/// Quality per question category, one bar each. On web the bars sit in a
/// framed card; [compact] is the phone card, with the value beside the bar.
class ComplianceByBucketCard extends StatelessWidget {
  final List<BucketCompliance> buckets;
  final bool compact;

  const ComplianceByBucketCard({
    super.key,
    required this.buckets,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: HBColors.whitePrimary,
          border: Border.all(color: HBColors.grayHigh),
          borderRadius: BorderRadius.circular(Dimens.dimen_16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final bucket in buckets) _buildCompactRow(bucket),
          ],
        ),
      );
    }

    return PanelFrame(
      innerRadius: Dimens.dimen_16,
      child: Padding(
        padding: EdgeInsets.all(Dimens.dimen_20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < buckets.length; i++) ...[
              if (i > 0) SizedBox(height: Dimens.dimen_10),
              _buildWideRow(buckets[i]),
            ],
          ],
        ),
      ),
    );
  }

  /// Label above, then the bar with its value at the right.
  Widget _buildWideRow(BucketCompliance bucket) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HBTextView(
          data: bucket.label,
          style: TextStyles.getSubHeadingS2Style(),
          textColor: HBColors.blackHigh,
          maxLines: 1,
          textOverflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: Dimens.dimen_4),
        Row(
          children: [
            Expanded(child: _bar(bucket, Dimens.dimen_6)),
            SizedBox(width: Dimens.dimen_16),
            HBTextView(
              data: PercentFormat.format(bucket.percent),
              style: TextStyles.getButtonTextMediumStyle()
                  .copyWith(height: 18 / 14),
              textColor: HBColors.purplePrimary,
            ),
          ],
        ),
      ],
    );
  }

  /// Label over the bar, with the value at the right of both.
  Widget _buildCompactRow(BucketCompliance bucket) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Dimens.dimen_12,
        Dimens.dimen_12,
        Dimens.dimen_8,
        Dimens.dimen_8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: Dimens.dimen_4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  HBTextView(
                    data: bucket.label,
                    style: TextStyles.getBodyB2Style(),
                    textColor: HBColors.blackHigh,
                    maxLines: 1,
                    textOverflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: Dimens.dimen_6),
                  _bar(bucket, Dimens.dimen_4),
                ],
              ),
            ),
          ),
          SizedBox(width: Dimens.dimen_8),
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: Dimens.dimen_28),
            child: HBTextView(
              data: PercentFormat.format(bucket.percent),
              style: TextStyles.getBodyB1Style(),
              textColor: HBColors.purplePrimary,
              textAlignment: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(BucketCompliance bucket, double height) {
    return LinearProgressIndicator(
      value: (bucket.percent ?? 0).clamp(0, 100) / 100,
      minHeight: height,
      color: HBColors.purplePrimary,
      backgroundColor: HBColors.grayHigh,
      borderRadius: BorderRadius.circular(Dimens.dimen_12),
    );
  }
}
