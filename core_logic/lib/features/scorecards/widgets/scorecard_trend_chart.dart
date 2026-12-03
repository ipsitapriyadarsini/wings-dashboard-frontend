import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../dashboard/utils/score_format.dart';
import '../model/scorecard.dart';

/// The score trend line with a value on every point and period labels below.
class ScorecardTrendChart extends StatelessWidget {
  final List<ScorecardTrendPoint> trend;

  /// Height of the plot, defaulting to 120.
  final double? height;

  const ScorecardTrendChart({super.key, required this.trend, this.height});

  @override
  Widget build(BuildContext context) {
    if (trend.length < 2) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: height ?? Dimens.dimen_120, child: _chart()),
        SizedBox(height: Dimens.dimen_4),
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

  Widget _chart() {
    final scores = trend.map((p) => p.score).whereType<double>();
    final maxY = scores.isEmpty
        ? 100.0
        : (scores.reduce((a, b) => a > b ? a : b) * 1.25).ceilToDouble();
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
          radius: 3,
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
            HBColors.orangePrimary.withValues(alpha: 0.3),
            HBColors.orangePrimary.withValues(alpha: 0),
          ],
        ),
      ),
    );

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (trend.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        lineBarsData: [line],
        // Value labels are tooltips pinned open on every point.
        showingTooltipIndicators: [
          for (final spot in line.spots)
            if (!spot.isNull())
              ShowingTooltipIndicators([LineBarSpot(line, 0, spot)]),
        ],
        lineTouchData: LineTouchData(
          enabled: false,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => Colors.transparent,
            tooltipPadding: EdgeInsets.zero,
            tooltipMargin: Dimens.dimen_4,
            fitInsideHorizontally: true,
            getTooltipItems: (spots) => [
              for (final s in spots)
                LineTooltipItem(
                  ScoreFormat.score(s.y),
                  TextStyles.getBodyB6Style()
                      .copyWith(color: HBColors.blackHigh),
                ),
            ],
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(
          show: true,
          border: Border(bottom: BorderSide(color: HBColors.grayHigh)),
        ),
        titlesData: const FlTitlesData(show: false),
      ),
    );
  }
}
