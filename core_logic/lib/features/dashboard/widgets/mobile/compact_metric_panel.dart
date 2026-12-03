import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../../model/operations_summary.dart';
import '../../utils/score_format.dart';

/// Phone version of the attendance and checklist panels: a white card that
/// stacks each metric's label over its percentage, beside a purple marker.
/// Sized to share a row with a second panel.
class CompactMetricPanel extends StatelessWidget {
  final List<MetricValue> metrics;

  const CompactMetricPanel({super.key, required this.metrics});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_12),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < metrics.length; i++) ...[
            if (i > 0) SizedBox(height: Dimens.dimen_16),
            _buildMetric(metrics[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildMetric(MetricValue metric) {
    return Row(
      children: [
        Container(
          width: Dimens.dimen_1_5,
          height: Dimens.dimen_36,
          decoration: BoxDecoration(
            color: HBColors.purplePrimary,
            borderRadius: BorderRadius.circular(Dimens.dimen_2),
          ),
        ),
        SizedBox(width: Dimens.dimen_8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HBTextView(
                data: metric.label,
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackMedium,
                maxLines: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: Dimens.dimen_4),
              HBTextView(
                data: ScoreFormat.percent(metric.percent),
                style: TextStyles.getHeadingH3Style(),
                textColor: HBColors.blackHigh,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
