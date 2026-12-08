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
/// of its trend. Every point is labelled with its value.
///
/// A period without a score shows a dash for the score and [noScoreMessage]
/// where the chart would be; it is never shown as a score of zero.
class ScoreTrendCard extends StatelessWidget {
  final String title;
  final ScoreTrend trend;

  /// Why there is no score, in the backend's words.
  final String? noScoreMessage;

  /// Phone size: smaller text and a shorter card.
  final bool compact;

  const ScoreTrendCard({
    super.key,
    required this.title,
    required this.trend,
    this.noScoreMessage,
    this.compact = false,
  });

  bool get _hasScore => trend.currentScore != null;

  static final Color _dividerColor = HBColors.grayHigh.withValues(alpha: 0.24);

  static const double _height = 238;
  static const double _compactHeight = 212;

  @override
  Widget build(BuildContext context) {
    final sidePadding = compact ? Dimens.dimen_16 : Dimens.dimen_20;
    final gap = SizedBox(height: compact ? Dimens.dimen_8 : Dimens.dimen_12);

    // A fixed height, as the chart takes whatever the header leaves.
    return Container(
      height: Dimens.getAdjustedDimen(compact ? _compactHeight : _height),
      padding: EdgeInsets.fromLTRB(
        sidePadding,
        Dimens.dimen_12,
        sidePadding,
        compact ? Dimens.dimen_16 : Dimens.dimen_20,
      ),
      decoration: BoxDecoration(
        color: HBColors.purplePrimary,
        border: Border.all(
          color: HBColors.purplePrimary.withValues(alpha: 0.3),
        ),
        borderRadius: BorderRadius.circular(Dimens.dimen_16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          gap,
          Separator(
            separatorType: SeparatorType.single,
            separatorColor: _dividerColor,
          ),
          gap,
          Expanded(child: _hasScore ? _buildChart() : _buildNoScore()),
          if (_hasScore) _buildMonthLabels(),
        ],
      ),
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
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HBTextView(
                data: title,
                style: compact
                    ? TextStyles.getHeadingH4Style()
                    : TextStyles.getHeadingH2Style(),
                textColor: HBColors.whitePrimary,
                maxLines: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
              HBTextView(
                data: _nextUpdateText(strings),
                style: compact
                    ? TextStyles.getBodyB6Style()
                    : TextStyles.getBodyB3Style(),
                textColor: HBColors.whitePrimary,
              ),
            ],
          ),
        ),
        SizedBox(width: Dimens.dimen_8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            HBTextView(
              data: ScoreFormat.scoreOrDash(trend.currentScore),
              // The web score sits 6 closer to the line under it.
              style: compact
                  ? TextStyles.getDisplayD2BoldStyle()
                  : TextStyles.getDisplayD1BoldStyle()
                      .copyWith(height: 42 / 36),
              textColor: HBColors.yellowPrimary,
            ),
            if (_hasScore)
              HBTextView(
                data: '${strings.getText(key: 'out_of')} ${trend.maxScore}',
                style: compact
                    ? TextStyles.getBodyB5Style()
                    : TextStyles.getBodyB2Style(),
                textColor: HBColors.whitePrimary,
              ),
          ],
        ),
      ],
    );
  }

  /// The reason there is no score, in the chart's place.
  Widget _buildNoScore() {
    final message = noScoreMessage?.trim() ?? '';

    return Center(
      child: HBTextView(
        data: message.isNotEmpty
            ? message
            : inject<StringManager>().getText(key: 'no_data'),
        style:
            compact ? TextStyles.getBodyB5Style() : TextStyles.getBodyB2Style(),
        textColor: HBColors.whitePrimary,
        textAlignment: TextAlign.center,
      ),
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
