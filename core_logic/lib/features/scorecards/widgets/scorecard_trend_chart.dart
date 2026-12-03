import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../dashboard/utils/score_format.dart';
import '../model/scorecard.dart';

/// The score trend: a line over a 0 to 100 scale with the value on every
/// point, dashed guides at 50 and 100, and the period labels below.
class ScorecardTrendChart extends StatelessWidget {
  final List<ScorecardTrendPoint> trend;

  /// Height of the plot, without the labels under it.
  final double plotHeight;

  /// Phone size: smaller value labels.
  final bool compact;

  const ScorecardTrendChart({
    super.key,
    required this.trend,
    required this.plotHeight,
    this.compact = false,
  });

  /// The design's near-black guide colour has no token; blackHigh is the
  /// closest one.
  static final Color _guideColor = HBColors.blackHigh.withValues(alpha: 0.15);
  static final Color _baselineColor = HBColors.blackHigh.withValues(alpha: 0.3);

  @override
  Widget build(BuildContext context) {
    if (trend.length < 2) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: plotHeight, child: _chart()),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final p in trend)
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: HBTextView(
                    data: p.label,
                    style: TextStyles.getBodyB6Style(),
                    textColor: HBColors.blackMedium,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  HorizontalLine _guide(double y) => HorizontalLine(
        y: y,
        color: _guideColor,
        strokeWidth: 1,
        dashArray: [2, 2],
      );

  Widget _chart() {
    final line = LineChartBarData(
      spots: [
        for (var i = 0; i < trend.length; i++)
          trend[i].score == null
              ? FlSpot.nullSpot
              : FlSpot(i.toDouble(), trend[i].score!),
      ],
      color: HBColors.orangePrimary,
      barWidth: 2,
      dotData: FlDotData(
        getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
          radius: 3.5,
          color: HBColors.whitePrimary,
          strokeWidth: 1,
          strokeColor: HBColors.orangePrimary,
        ),
      ),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HBColors.orangePrimary.withValues(alpha: 0.3),
            HBColors.orangePrimary.withValues(alpha: 0),
          ],
        ),
      ),
    );

    final valueStyle =
        compact ? TextStyles.getBodyB5Style() : TextStyles.getBodyB2Style();

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (trend.length - 1).toDouble(),
        minY: 0,
        maxY: Scorecard.maxScore,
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
              for (final s in spots)
                LineTooltipItem(
                  ScoreFormat.score(s.y),
                  valueStyle.copyWith(color: HBColors.blackHigh),
                ),
            ],
          ),
        ),
        gridData: const FlGridData(show: false),
        extraLinesData: ExtraLinesData(
          extraLinesOnTop: false,
          horizontalLines: [
            _guide(Scorecard.maxScore),
            _guide(Scorecard.maxScore / 2),
          ],
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(bottom: BorderSide(color: _baselineColor)),
        ),
        titlesData: const FlTitlesData(show: false),
      ),
    );
  }
}
