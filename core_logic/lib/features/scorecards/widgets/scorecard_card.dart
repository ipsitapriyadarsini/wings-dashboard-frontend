import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../../dashboard/utils/score_format.dart';
import '../model/scorecard.dart';
import 'scorecard_trend_chart.dart';

/// One cafeteria's scorecard: general info, score breakdown and trend. [compact] stacks the panels for a phone. Panel titles and row
/// labels come from the API's own `labels`.
class ScorecardCard extends StatelessWidget {
  final Scorecard card;
  final ScorecardPage page;
  final bool compact;

  const ScorecardCard({
    super.key,
    required this.card,
    required this.page,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final gap = Dimens.dimen_12;
    final panels = [
      _infoPanel(),
      card.noScoreMessage.isEmpty ? _scorePanel() : _noScorePanel(),
      if (card.trend.length > 1) ScorecardTrendChart(trend: card.trend),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: HBTextView(
                data: card.name.isEmpty ? '-' : card.name,
                style: TextStyles.getHeadingH4Style(),
                textColor: HBColors.blackHigh,
              ),
            ),
          ],
        ),
        SizedBox(height: gap),
        Container(
          padding: EdgeInsets.all(gap),
          decoration: BoxDecoration(
            color: HBColors.secondaryBackground,
            border: Border.all(color: HBColors.greyLight),
            borderRadius: BorderRadius.circular(Dimens.dimen_16),
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < panels.length; i++) ...[
                      if (i > 0) SizedBox(height: gap),
                      panels[i],
                    ],
                  ],
                )
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < panels.length; i++) ...[
                        if (i > 0) SizedBox(width: gap),
                        Expanded(flex: i + 3, child: panels[i]),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _infoPanel() {
    final strings = inject<StringManager>();
    final rows = {
      page.label('company', strings.getText(key: 'company')): card.company,
      page.label('city', strings.getText(key: 'city')): card.city,
      page.label('area_manager', strings.getText(key: 'area_manager')):
          card.areaManager,
    };
    return _Panel(
      child: Column(
        children: [
          for (final e in rows.entries)
            Padding(
              padding: EdgeInsets.only(bottom: Dimens.dimen_8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: HBTextView(
                      data: e.key,
                      style: TextStyles.getBodyB3Style(),
                      textColor: HBColors.blackMedium,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: HBTextView(
                      data: e.value.isEmpty ? '-' : e.value,
                      style: TextStyles.getSubHeadingS1Style(),
                      textColor: HBColors.blackHigh,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _noScorePanel() => _Panel(
        child: Center(
          child: HBTextView(
            data: card.noScoreMessage,
            style: TextStyles.getSubHeadingS3Style(),
            textColor: HBColors.blackMedium,
            textAlignment: TextAlign.center,
          ),
        ),
      );

  Widget _scorePanel() {
    return _Panel(
      child: Column(
        children: [
          _BarRow(
            label: page.label('score', 'Score'),
            value: card.earned,
            max: card.max,
            trailing: '${ScoreFormat.score(card.percent)}%',
            color: HBColors.purplePrimary,
            bold: true,
          ),
          SizedBox(height: Dimens.dimen_12),
          _BarRow(
            label: page.label('present_rosters', 'Rosters Present'),
            value: card.presentRosters.toDouble(),
            max: card.totalRosters.toDouble(),
          ),
          SizedBox(height: Dimens.dimen_8),
          _BarRow(
            label: page.label('checklists_filled', 'Checklists Filled'),
            value: card.checklistsFilled.toDouble(),
            max: card.checklistsMapped.toDouble(),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final Widget child;

  const _Panel({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.all(Dimens.dimen_16),
        decoration: BoxDecoration(
          color: HBColors.whitePrimary,
          border: Border.all(color: HBColors.greyLight),
          borderRadius: BorderRadius.circular(Dimens.dimen_12),
        ),
        child: child,
      );
}

class _BarRow extends StatelessWidget {
  final String label;
  final double value;
  final double max;

  /// Replaces the "value/max" text on the right.
  final String? trailing;
  final Color color;
  final bool bold;

  const _BarRow({
    required this.label,
    required this.value,
    required this.max,
    this.trailing,
    this.color = HBColors.yellowPrimary,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: HBTextView(
            data: label,
            style: bold
                ? TextStyles.getSubHeadingS1Style()
                : TextStyles.getBodyB3Style(),
            textColor: bold ? HBColors.blackHigh : HBColors.blackMedium,
          ),
        ),
        Expanded(
          flex: 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Dimens.dimen_4),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: Dimens.dimen_4,
              color: color,
              backgroundColor: HBColors.grayHigh,
            ),
          ),
        ),
        SizedBox(width: Dimens.dimen_8),
        SizedBox(
          width: Dimens.dimen_64,
          child: Text.rich(
            TextSpan(children: [
              TextSpan(
                text: trailing ?? ScoreFormat.score(value),
                style: TextStyles.getSubHeadingS1Style()
                    .copyWith(color: HBColors.blackHigh),
              ),
              if (trailing == null)
                TextSpan(
                  text: '/${ScoreFormat.score(max)}',
                  style: TextStyles.getBodyB6Style()
                      .copyWith(color: HBColors.blackMedium),
                ),
            ]),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
