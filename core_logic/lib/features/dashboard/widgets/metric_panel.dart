import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../model/operations_summary.dart';
import '../utils/score_format.dart';
import 'panel_frame.dart';
import 'rating_panel.dart';

/// Grey panel listing labelled percentages, one per row, with a purple marker
/// before each label.
class MetricPanel extends StatelessWidget {
  final List<MetricValue> metrics;

  const MetricPanel({super.key, required this.metrics});

  @override
  Widget build(BuildContext context) {
    return PanelFrame(
      innerHeight: RatingPanel.innerHeight,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_16),
        child: Column(
          children: [
            for (var i = 0; i < metrics.length; i++) ...[
              if (i > 0) const Separator(separatorType: SeparatorType.single),
              Expanded(child: _buildRow(metrics[i])),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRow(MetricValue metric) {
    return Row(
      children: [
        Container(
          width: Dimens.dimen_2,
          height: Dimens.dimen_24,
          decoration: BoxDecoration(
            color: HBColors.purplePrimary,
            borderRadius: BorderRadius.circular(Dimens.dimen_2),
          ),
        ),
        SizedBox(width: Dimens.dimen_12),
        Expanded(
          child: HBTextView(
            data: metric.label,
            style: TextStyles.getSubHeadingS3Style(),
            textColor: HBColors.blackHigh,
            maxLines: 1,
            textOverflow: TextOverflow.ellipsis,
          ),
        ),
        HBTextView(
          data: ScoreFormat.percent(metric.percent),
          style: TextStyles.getHeadingH1Style(),
          textColor: HBColors.blackHigh,
        ),
      ],
    );
  }
}
