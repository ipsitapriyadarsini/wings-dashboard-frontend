import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../../dashboard/widgets/panel_frame.dart';
import '../model/bucket_compliance.dart';
import '../utils/percent_format.dart';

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
    return PanelFrame(
      showBorder: !compact,
      child: Padding(
        padding: EdgeInsets.all(Dimens.dimen_20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < buckets.length; i++) ...[
              if (i > 0) SizedBox(height: Dimens.dimen_12),
              _BucketRow(bucket: buckets[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _BucketRow extends StatelessWidget {
  final BucketCompliance bucket;

  const _BucketRow({required this.bucket});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HBTextView(
          data: bucket.label,
          style: TextStyles.getSubHeadingS2Style(),
          textColor: HBColors.blackHigh,
        ),
        SizedBox(height: Dimens.dimen_4),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Dimens.dimen_8),
                child: LinearProgressIndicator(
                  value: (bucket.percent ?? 0).clamp(0, 100) / 100,
                  minHeight: Dimens.dimen_6,
                  backgroundColor: HBColors.grayHigh,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    HBColors.purplePrimary,
                  ),
                ),
              ),
            ),
            SizedBox(width: Dimens.dimen_16),
            HBTextView(
              data: PercentFormat.format(bucket.percent),
              style: TextStyles.getButtonTextMediumStyle(),
              textColor: HBColors.purplePrimary,
            ),
          ],
        ),
      ],
    );
  }
}
