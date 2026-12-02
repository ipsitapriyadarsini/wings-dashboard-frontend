import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../dashboard/utils/score_date_format.dart';
import '../model/feedback_distribution.dart';
import '../utils/rating_format.dart';
import 'rating_chart_card.dart';

/// The average rating of each day in the selected range, as a line over a
/// shaded area, on a 0 to 5 scale. Every day of the range has its place along
/// the bottom; a day without ratings has no point, and the line runs past it.
/// [compact] is the phone size.
class AvgRatingTrendCard extends StatelessWidget {
  final FeedbackDistribution distribution;
  final bool compact;

  const AvgRatingTrendCard({
    super.key,
    required this.distribution,
    this.compact = false,
  });

  static const double _maxRating = 5;
  static const double _webChartHeight = 262;
  static const double _phoneChartHeight = 204;

  /// The most dates named under the chart; longer ranges name every few days.
  static const int _maxDateLabels = 7;

  /// The same on a phone, for a range too long to name every day.
  static const int _maxPhoneDateLabels = 5;

  /// In a range of up to this many days each point gets a large dot with a
  /// halo; in a longer one the dots are small, so they do not run into each
  /// other.
  static const int _maxLargeDots = 14;

  /// Least space between two dates under the chart.
  static const double _dateLabelGap = 4;

  static const Color _line = HBColors.orangePrimary;
  static const List<int> _dash = [3, 3];

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    // The days that have ratings, oldest first.
    final points = distribution.trend
        .where((p) => p.date != null && p.average != null)
        .toList()
      ..sort((a, b) => a.date!.compareTo(b.date!));

    return RatingChartCard(
      title: strings.getText(key: 'avg_rating_trend'),
      subtitle: strings.getText(key: 'avg_rating_trend_subtitle'),
      compact: compact,
      child: Container(
        height: Dimens.getAdjustedDimen(
          compact ? _phoneChartHeight : _webChartHeight,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? Dimens.dimen_8 : 0,
        ),
        child: points.isEmpty
            ? Center(
                child: HBTextView(
                  data: strings.getText(key: 'no_data'),
                  style: TextStyles.getBodyB3Style(),
                  textColor: HBColors.blackMedium,
                ),
              )
            : _buildChart(points, strings.getText(key: 'today')),
      ),
    );
  }

  /// [date] without its time, in UTC so that days are always 24 hours apart.
  static DateTime _dayOf(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  Widget _buildChart(List<RatingTrendPoint> points, String todayLabel) {
    final labelStyle = (compact
            ? TextStyles.getBodyB6Style()
            : TextStyles.getBodyB3Style())
        .copyWith(color: HBColors.blackMedium);
    final dashed = FlLine(
      color: HBColors.grayHigh,
      strokeWidth: 1,
      dashArray: _dash,
    );

    // The range the API reports, widened if a point falls outside it.
    var firstDay = _dayOf(distribution.periodStart ?? points.first.date!);
    var lastDay = _dayOf(distribution.periodEnd ?? points.last.date!);
    final firstPoint = _dayOf(points.first.date!);
    final lastPoint = _dayOf(points.last.date!);
    if (firstPoint.isBefore(firstDay)) firstDay = firstPoint;
    if (lastPoint.isAfter(lastDay)) lastDay = lastPoint;
    final days = lastDay.difference(firstDay).inDays + 1;

    final today = _dayOf(DateTime.now());
    final maxLabels = compact && days > _maxDateLabels
        ? _maxPhoneDateLabels
        : _maxDateLabels;
    final labelEvery = (days / maxLabels).ceil();
    final largeDots = days <= _maxLargeDots;

    // Each day has a column one unit wide, with its point in the middle.
    double xOf(DateTime date) => _dayOf(date).difference(firstDay).inDays + 0.5;
    String dateLabel(DateTime day) =>
        day == today ? todayLabel : ScoreDateFormat.dayMonth(day);
    // The days fall into groups of [labelEvery], counted back from the last
    // day, and the middle day of each group is named. No date then sits at
    // the very edge, where it would be pushed into its neighbour.
    bool isLabelled(int column) =>
        (days - 1 - column) % labelEvery == labelEvery ~/ 2;
    bool endsGroup(int column) => (days - 1 - column) % labelEvery == 0;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: days.toDouble(),
        minY: 0,
        maxY: _maxRating,
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (final point in points)
                FlSpot(xOf(point.date!), point.average!.toDouble()),
            ],
            isCurved: true,
            preventCurveOverShooting: true,
            color: _line,
            barWidth: 1.5,
            dotData: FlDotData(
              getDotPainter: (spot, percent, bar, index) => largeDots
                  ? FlDotCirclePainter(
                      radius: 4,
                      color: _line,
                      strokeWidth: 4,
                      strokeColor: _line.withValues(alpha: 0.2),
                    )
                  : FlDotCirclePainter(
                      radius: 2.5,
                      color: _line,
                      strokeWidth: 0,
                    ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _line.withValues(alpha: 0.3),
                  _line.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => HBColors.blackHigh,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (spots) => [
              for (final spot in spots)
                LineTooltipItem(
                  '${dateLabel(_dayOf(points[spot.spotIndex].date!))}: '
                  '${RatingFormat.rating(spot.y)}',
                  TextStyles.getBodyB2Style()
                      .copyWith(color: HBColors.whitePrimary),
                ),
            ],
          ),
        ),
        gridData: FlGridData(
          horizontalInterval: 1,
          verticalInterval: 1,
          // A line between two groups of days.
          checkToShowVerticalLine: (x) => endsGroup(x.round() - 1),
          getDrawingHorizontalLine: (_) => dashed,
          getDrawingVerticalLine: (_) => dashed,
        ),
        // The grid leaves out the outermost lines; these close the box.
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: _maxRating,
              color: dashed.color,
              strokeWidth: 1,
              dashArray: _dash,
            ),
          ],
          verticalLines: [
            for (final x in [0.0, days.toDouble()])
              VerticalLine(
                x: x,
                color: dashed.color,
                strokeWidth: 1,
                dashArray: _dash,
              ),
          ],
        ),
        borderData: FlBorderData(
          show: true,
          border: const Border(bottom: BorderSide(color: HBColors.blackLow)),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: Dimens.getAdjustedDimen(compact ? 22 : 26),
              interval: 1,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                axisSide: meta.axisSide,
                space: Dimens.dimen_4,
                child: Text(
                  value == 0 ? '0' : value.toStringAsFixed(1),
                  style: labelStyle,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: Dimens.getAdjustedDimen(compact ? 20 : 24),
              // Half steps, to reach the middle of each day's column.
              interval: 0.5,
              getTitlesWidget: (value, meta) {
                final column = (value - 0.5).round();
                if (column + 0.5 != value ||
                    column < 0 ||
                    column >= days ||
                    !isLabelled(column)) {
                  return const SizedBox.shrink();
                }
                // The room one date has: the width of its group of days.
                final room = meta.parentAxisSize / days * labelEvery;
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: compact ? Dimens.dimen_4 : Dimens.dimen_8,
                  // Keeps the first and last dates inside the chart's width.
                  fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(maxWidth: room - _dateLabelGap),
                    // Shrinks rather than run into the next date.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        dateLabel(firstDay.add(Duration(days: column))),
                        style: labelStyle,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
