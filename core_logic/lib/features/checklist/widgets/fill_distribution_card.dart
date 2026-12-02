import 'dart:math' as math;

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
/// each bar labelled with its share, on a dashed 0–100 grid. [compact] is the
/// phone size.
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
    Color(0xFF6144A9),
    Color(0xFF8973BE),
    Color(0xFFB0A1D4),
  ];

  /// Share of its slot a bar may fill, so neighbours never touch.
  static const double _barSlotShare = 0.7;

  @override
  Widget build(BuildContext context) {
    final axisStyle =
        (compact ? TextStyles.getBodyB6Style() : TextStyles.getBodyB3Style())
            .copyWith(color: HBColors.blackMedium);
    final valueStyle =
        (compact ? TextStyles.getBodyB2Style() : TextStyles.getSubHeadingS2Style())
            .copyWith(color: HBColors.blackHigh);
    final leftAxisWidth = Dimens.dimen_28;
    final maxBarWidth = Dimens.getAdjustedDimen(compact ? 56 : 104);
    final grid = FlLine(
      color: HBColors.grayHigh,
      strokeWidth: 1,
      dashArray: [4, 4],
    );

    return ChartCard(
      title:
          inject<StringManager>().getText(key: 'partially_filled_distribution'),
      compact: compact,
      child: SizedBox(
        height: Dimens.getAdjustedDimen(compact ? 240 : 374),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Bars narrow with the card instead of running into each other.
            final slot = ranges.isEmpty
                ? maxBarWidth
                : (constraints.maxWidth - leftAxisWidth) / ranges.length;
            final barWidth = math.min(maxBarWidth, slot * _barSlotShare);

            return BarChart(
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
                      valueStyle,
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
                  border: Border(
                    bottom: BorderSide(
                      color: HBColors.blackHigh.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 20,
                      reservedSize: leftAxisWidth,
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
                          width: barWidth,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(
                              compact ? Dimens.dimen_8 : Dimens.dimen_12,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
