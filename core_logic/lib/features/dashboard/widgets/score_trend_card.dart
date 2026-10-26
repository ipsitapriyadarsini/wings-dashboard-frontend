import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../model/score_trend.dart';
import '../utils/score_date_format.dart';
import '../utils/score_format.dart';

/// Purple card showing a score out of [ScoreTrend.maxScore] with a line chart
/// of its monthly trend. Every point is labelled with its value.
class ScoreTrendCard extends StatelessWidget {
  final String title;
  final ScoreTrend trend;

  /// A grade shown after the title in yellow, e.g. "A+".
  final String? grade;

  /// Replaces the default "Next update on: <date>" line.
  final String? subtitle;

  /// Stretches the card to its parent's width instead of the fixed web width.
  final bool fillWidth;

  const ScoreTrendCard({
    super.key,
    required this.title,
    required this.trend,
    this.grade,
    this.subtitle,
    this.fillWidth = false,
  });

  static final Color _dividerColor =
      HBColors.whitePrimary.withValues(alpha: 0.2);

  static const double _width = 338;
  static const double _height = 238;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: fillWidth ? null : Dimens.getAdjustedDimen(_width),
      height: Dimens.getAdjustedDimen(_height),
      padding: EdgeInsets.all(Dimens.dimen_16),
      decoration: BoxDecoration(
        color: HBColors.purplePrimary,
        borderRadius: BorderRadius.circular(Dimens.dimen_16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          SizedBox(height: Dimens.dimen_12),
          Separator(
            separatorType: SeparatorType.single,
            separatorColor: _dividerColor,
          ),
          SizedBox(height: Dimens.dimen_8),
          Expanded(child: _buildChart()),
          SizedBox(height: Dimens.dimen_4),
          _buildMonthLabels(),
        ],
      ),
    );
    if (fillWidth) return card;

    // Align gives the card loose constraints, so the fixed size holds even
    // inside an Expanded or a stretched Column.
    return Align(alignment: Alignment.topLeft, child: card);
  }

  Widget _buildTitle() {
    final titleText = HBTextView(
      data: title,
      style: TextStyles.getHeadingH3Style(),
      textColor: HBColors.whitePrimary,
    );
    if (grade == null) return titleText;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        titleText,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_6),
          child: HBTextView(
            data: '•',
            style: TextStyles.getHeadingH3Style(),
            textColor: HBColors.whitePrimary,
          ),
        ),
        HBTextView(
          data: grade,
          style: TextStyles.getHeadingH3Style(),
          textColor: HBColors.yellowPrimary,
        ),
      ],
    );
  }

  String _nextUpdateText(StringManager strings) {
    final next = trend.nextUpdateOn;
    if (next == null) return '';
    return '${strings.getText(key: 'next_update_on')} '
        '${ScoreDateFormat.dayMonthYear(next)}';
  }

  Widget _buildHeader() {
    final strings = inject<StringManager>();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTitle(),
              SizedBox(height: Dimens.dimen_2),
              HBTextView(
                data: subtitle ?? _nextUpdateText(strings),
                // Smaller on a phone, where the score takes up part of the row.
                style: fillWidth
                    ? TextStyles.getBodyB6Style()
                    : TextStyles.getBodyB3Style(),
                textColor: HBColors.whitePrimary,
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            HBTextView(
              data: ScoreFormat.score(trend.currentScore),
              style: TextStyles.getDisplayD2BoldStyle(),
              textColor: HBColors.yellowPrimary,
            ),
            HBTextView(
              data: '${strings.getText(key: 'out_of')} ${trend.maxScore}',
              style: TextStyles.getBodyB2Style(),
              textColor: HBColors.whitePrimary,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChart() {
    final line = LineChartBarData(
      spots: [
        for (var i = 0; i < trend.points.length; i++)
          trend.points[i].score == null
              ? FlSpot.nullSpot
              : FlSpot(i.toDouble(), trend.points[i].score!),
      ],
      color: HBColors.orangePrimary,
      barWidth: 2,
      dotData: FlDotData(
        getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
          radius: 4,
          color: HBColors.whitePrimary,
          strokeWidth: 2,
          strokeColor: HBColors.orangePrimary,
        ),
      ),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HBColors.orangePrimary.withValues(alpha: 0.35),
            HBColors.orangePrimary.withValues(alpha: 0),
          ],
        ),
      ),
    );

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (trend.points.length - 1).toDouble(),
        minY: 0,
        maxY: trend.maxScore.toDouble(),
        lineBarsData: [line],
        // Value labels are tooltips pinned open on every point.
        showingTooltipIndicators: [
          for (final spot in line.spots)
            if (!spot.isNull())
              ShowingTooltipIndicators([LineBarSpot(line, 0, spot)]),
        ],
        lineTouchData: LineTouchData(
          enabled: false,
          getTouchedSpotIndicator: (bar, indexes) => [
            for (final _ in indexes)
              const TouchedSpotIndicatorData(
                FlLine(color: Colors.transparent),
                FlDotData(show: false),
              ),
          ],
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => Colors.transparent,
            tooltipPadding: EdgeInsets.zero,
            tooltipMargin: Dimens.dimen_4,
            fitInsideHorizontally: true,
            getTooltipItems: (spots) => [
              for (final spot in spots)
                LineTooltipItem(
                  ScoreFormat.score(spot.y),
                  TextStyles.getBodyB2Style()
                      .copyWith(color: HBColors.whitePrimary),
                ),
            ],
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(
          show: true,
          border: Border(bottom: BorderSide(color: _dividerColor)),
        ),
        titlesData: const FlTitlesData(show: false),
      ),
    );
  }

  /// Month labels spread evenly across the card, first and last flush with
  /// its edges. Labels shrink rather than collide when the card is narrow.
  Widget _buildMonthLabels() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final point in trend.points)
          Flexible(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: HBTextView(
                  data: point.label,
                  style: TextStyles.getBodyB6Style(),
                  textColor: HBColors.whitePrimary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
