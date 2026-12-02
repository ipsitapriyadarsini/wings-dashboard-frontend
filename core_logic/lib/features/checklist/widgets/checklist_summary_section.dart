import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../attendance/shared/widgets/summary_cards.dart';
import '../model/checklist_summary.dart';

/// The four headline tiles of the checklist page. [compact] is the phone size.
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

    return SummaryCardsWidget(
      compact: compact,
      items: [
        SummaryCardItem(
          title: summary.totalChecklistsLabel ??
              strings.getText(key: 'total_checklists'),
          value: '${summary.totalChecklists}',
        ),
        SummaryCardItem.percent(
          title: summary.completionLabel ??
              strings.getText(key: 'checklist_completion'),
          value: summary.completionPct,
        ),
        SummaryCardItem.percent(
          title: summary.fillRateLabel ??
              strings.getText(key: 'checklist_fill_rate'),
          value: summary.fillRatePct,
        ),
        SummaryCardItem.percent(
          title:
              summary.qualityLabel ?? strings.getText(key: 'quality_score'),
          value: summary.qualityPct,
        ),
      ],
    );
  }
}
