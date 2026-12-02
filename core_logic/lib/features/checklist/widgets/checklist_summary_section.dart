import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../model/checklist_summary.dart';
import '../utils/percent_format.dart';

class ChecklistMetric {
  final String label;
  final String value;

  const ChecklistMetric({required this.label, required this.value});
}

class ChecklistSummarySection extends StatelessWidget {
  final ChecklistSummary summary;
  final bool compact;

  const ChecklistSummarySection({
    super.key,
    required this.summary,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final metrics = [
      ChecklistMetric(
        label: summary.totalChecklistsLabel ??
            strings.getText(key: 'total_checklists'),
        value: '${summary.totalChecklists}',
      ),
      ChecklistMetric(
        label: summary.completionLabel ??
            strings.getText(key: 'checklist_completion'),
        value: PercentFormat.format(summary.completionPct),
      ),
      ChecklistMetric(
        label: summary.fillRateLabel ??
            strings.getText(key: 'checklist_fill_rate'),
        value: PercentFormat.format(summary.fillRatePct),
      ),
      ChecklistMetric(
        label: summary.qualityLabel ??
            strings.getText(key: 'quality_score'),
        value: PercentFormat.format(summary.qualityPct),
      ),
    ];
    final gap = compact ? Dimens.dimen_8 : Dimens.dimen_16;

    Widget tile(ChecklistMetric m) =>
        Expanded(child: _MetricTile(metric: m, compact: compact));

    return Container(
      padding: EdgeInsets.all(compact ? Dimens.dimen_8 : Dimens.dimen_12),
      decoration: BoxDecoration(
        color: compact
            ? HBColors.whitePrimary
            : HBColors.secondaryBackground,
        border: Border.all(color: HBColors.greyLight),
        borderRadius: BorderRadius.circular(Dimens.dimen_20),
      ),
      child: compact
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  tile(metrics[0]),
                  SizedBox(width: gap),
                  tile(metrics[1]),
                ]),
                SizedBox(height: gap),
                Row(children: [
                  tile(metrics[2]),
                  SizedBox(width: gap),
                  tile(metrics[3]),
                ]),
              ],
            )
          : Row(
              children: [
                for (var i = 0; i < metrics.length; i++) ...[
                  if (i > 0) SizedBox(width: gap),
                  tile(metrics[i]),
                ],
              ],
            ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final ChecklistMetric metric;
  final bool compact;

  const _MetricTile({required this.metric, required this.compact});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? Dimens.dimen_12 : Dimens.dimen_20),
      decoration: BoxDecoration(
        color: compact ? HBColors.greyLow : HBColors.whitePrimary,
        border: Border.all(
          color: compact ? HBColors.greyLight : HBColors.grayHigh,
        ),
        borderRadius: BorderRadius.circular(Dimens.dimen_12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HBTextView(
            data: metric.label,
            style: compact
                ? TextStyles.getBodyB6Style()
                : TextStyles.getBodyB2Style(),
            textColor: HBColors.blackLow,
            maxLines: 1,
            textOverflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: Dimens.dimen_8),
          HBTextView(
            data: metric.value,
            style: compact
                ? TextStyles.getHeadingH2Style()
                : TextStyles.getDisplayD4Style(),
            textColor: HBColors.blackHigh,
          ),
        ],
      ),
    );
  }
}
