import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../model/checklist_breakdown.dart';
import '../utils/percent_format.dart';
import 'chart_card.dart';

/// Bar chart of how partially filled checklists spread across fill ranges,
/// each bar labelled with its share, on a dashed 0–100 grid.
class FillDistributionCard extends StatelessWidget {
  final List<FillRangeShare> ranges;
  final bool compact;

  const FillDistributionCard({
    super.key,
    required this.ranges,
    this.compact = false,
  });

  /// Bar colors from darkest to lightest purple, one per range.
  static const List<Color> _barColors = [
    HBColors.purplePrimary,
    Color(0xFF5F45A3),
    Color(0xFF8774BC),
    Color(0xFFAFA0D1),
  ];

  @override
  Widget build(BuildContext context) {
    final axisStyle =
        TextStyles.getBodyB6Style().copyWith(color: HBColors.blackMedium);
    final grid = FlLine(
      color: HBColors.grayHigh,
      strokeWidth: 1,
      dashArray: [4, 4],
    );

    return ChartCard(
      title: inject<StringManager>().getText(key: 'partially_filled_distribution'),
      compact: compact,
      child: SizedBox(
        height: Dimens.getAdjustedDimen(compact ? 240 : 360),
        child: BarChart(
          BarChartData(
            // Headroom above 100 so a full bar's label isn't clipped.
            maxY: 110,
            minY: 0,
            alignment: BarChartAlignment.spaceAround,
            barTouchData: BarTouchData(
              enabled: false,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => Colors.transparent,
                tooltipPadding: EdgeInsets.zero,
                tooltipMargin: Dimens.dimen_4,
                getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                  PercentFormat.format(rod.toY),
                  TextStyles.getBodyB3Style()
                      .copyWith(color: HBColors.blackHigh),
                ),
              ),
            ),
            gridData: FlGridData(
              horizontalInterval: 20,
              getDrawingHorizontalLine: (_) => grid,
              getDrawingVerticalLine: (_) => grid,
            ),
            borderData: FlBorderData(
              show: true,
              border: Border(bottom: BorderSide(color: HBColors.grayHigh)),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 20,
                  reservedSize: Dimens.dimen_28,
                  getTitlesWidget: (value, _) => value > 100
                      ? const SizedBox.shrink()
                      : Text('${value.toInt()}', style: axisStyle),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: Dimens.dimen_24,
                  getTitlesWidget: (value, _) {
                    final i = value.toInt();
                    if (i < 0 || i >= ranges.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: EdgeInsets.only(top: Dimens.dimen_6),
                      child: Text(ranges[i].label, style: axisStyle),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < ranges.length; i++)
                BarChartGroupData(
                  x: i,
                  showingTooltipIndicators: const [0],
                  barRods: [
                    BarChartRodData(
                      toY: ranges[i].percent.clamp(0, 100).toDouble(),
                      color: _barColors[i % _barColors.length],
                      width: Dimens.getAdjustedDimen(compact ? 48 : 110),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(Dimens.dimen_8),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
