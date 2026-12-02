import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../model/feedback_distribution.dart';
import 'feedback_breakdown_donut.dart';
import 'rating_chart_card.dart';

/// How the ratings split across the five stars, as a donut around the
/// average. On web the star legend is under the donut; [compact] is the
/// phone size, with the legend beside it.
class FeedbackBreakdownCard extends StatelessWidget {
  final FeedbackDistribution data;
  final bool compact;

  const FeedbackBreakdownCard({
    super.key,
    required this.data,
    this.compact = false,
  });

  /// The donut and its labels on web: 280 wide in a 344 card.
  static const double _webChartWidth = 280;
  static const double _webChartHeight = 218;
  static const double _phoneChartHeight = 187;

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();

    return RatingChartCard(
      title: strings.getText(key: 'feedback_breakdown'),
      subtitle: strings.getText(key: 'feedback_breakdown_subtitle'),
      compact: compact,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_16),
        child: compact ? _buildPhone() : _buildWeb(),
      ),
    );
  }

  Widget _buildWeb() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Dimens.getAdjustedDimen(_webChartWidth),
          ),
          child: FeedbackBreakdownDonut(
            data: data,
            height: Dimens.getAdjustedDimen(_webChartHeight),
          ),
        ),
        SizedBox(height: Dimens.dimen_8),
        const FeedbackBreakdownLegend(),
      ],
    );
  }

  Widget _buildPhone() {
    return Row(
      children: [
        Expanded(
          child: FeedbackBreakdownDonut(
            data: data,
            height: Dimens.getAdjustedDimen(_phoneChartHeight),
            compact: true,
          ),
        ),
        SizedBox(width: Dimens.dimen_8),
        const FeedbackBreakdownLegend(vertical: true),
      ],
    );
  }
}
