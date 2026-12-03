import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../model/feedback_distribution.dart';

/// Daily average rating as an area line chart (0-5).
class AvgRatingTrendCard extends StatelessWidget {
  final List<RatingTrendPoint> trend;
  final bool compact;

  const AvgRatingTrendCard({
    super.key,
    required this.trend,
    this.compact = false,
  });

  static const Color _line = Color(0xFFF5B83D);

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final points = trend.where((p) => p.date != null).toList();
    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? Dimens.dimen_12 : Dimens.dimen_16,
        compact ? Dimens.dimen_16 : Dimens.dimen_28,
        compact ? Dimens.dimen_12 : Dimens.dimen_16,
        compact ? Dimens.dimen_12 : Dimens.dimen_16,
      ),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius:
            BorderRadius.circular(compact ? Dimens.dimen_12 : Dimens.dimen_16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          HBTextView(
            data: strings.getText(key: 'avg_rating_trend'),
            style: compact
                ? TextStyles.getSubHeadingS2Style()
                : TextStyles.getHeadingH2Style(),
            textColor: HBColors.blackHigh,
          ),
          SizedBox(height: Dimens.dimen_2),
          HBTextView(
            data: strings.getText(key: 'avg_rating_trend_subtitle'),
            style: compact
                ? TextStyles.getBodyB6Style()
                : TextStyles.getBodyB3Style(),
            textColor: HBColors.blackMedium,
          ),
          SizedBox(height: compact ? Dimens.dimen_16 : Dimens.dimen_20),
          SizedBox(
            height: compact ? 200 : 280,
            child: points.isEmpty
                ? Center(
                    child: HBTextView(
                      data: strings.getText(key: 'no_data'),
                      style: TextStyles.getBodyB3Style(),
                      textColor: HBColors.blackMedium,
                    ),
                  )
                : _chart(points),
          ),
        ],
      ),
    );
  }

  Widget _chart(List<RatingTrendPoint> points) {
    final labelStyle =
        TextStyles.getBodyB6Style().copyWith(color: HBColors.blackMedium);
    final interval = (points.length / 7).ceil().clamp(1, 1000);
    final today = DateTime.now();
    String label(DateTime d) =>
        d.year == today.year && d.month == today.month && d.day == today.day
            ? 'Today'
            : DateFormat('d MMM').format(d);

    return LineChart(
      LineChartData(
        minX: points.length == 1 ? -0.5 : 0,
        maxX: points.length == 1 ? 0.5 : (points.length - 1).toDouble(),
        minY: 0,
        maxY: 5,
        gridData: FlGridData(
          drawVerticalLine: true,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: HBColors.grayHigh, strokeWidth: 1),
          getDrawingVerticalLine: (_) =>
              FlLine(color: HBColors.grayHigh, strokeWidth: 1),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: HBColors.grayHigh),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (v, meta) => SideTitleWidget(
                axisSide: meta.axisSide,
                child: Text(v.toStringAsFixed(0), style: labelStyle),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (v, meta) {
                final i = v.round();
                if (v != i.toDouble() ||
                    i < 0 ||
                    i >= points.length ||
                    i % interval != 0) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Text(label(points[i].date!), style: labelStyle),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < points.length; i++)
                FlSpot(
                  points.length == 1 ? 0 : i.toDouble(),
                  points[i].average.toDouble(),
                ),
            ],
            isCurved: points.length > 2,
            color: _line,
            barWidth: 1.5,
            dotData: FlDotData(
              getDotPainter: (spot, p, bar, i) => FlDotCirclePainter(
                radius: 3,
                color: _line,
                strokeWidth: 3,
                strokeColor: _line.withValues(alpha: 0.3),
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _line.withValues(alpha: 0.3),
                  _line.withValues(alpha: 0.02)
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
