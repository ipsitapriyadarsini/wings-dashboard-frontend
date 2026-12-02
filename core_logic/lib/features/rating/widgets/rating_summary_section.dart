import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../attendance/shared/widgets/summary_cards.dart';
import '../model/rating_insights.dart';
import '../utils/rating_format.dart';

/// The headline tiles of the rating page. [compact] is the phone size.
class RatingSummarySection extends StatelessWidget {
  final RatingSummary summary;
  final bool compact;

  const RatingSummarySection({
    super.key,
    required this.summary,
    this.compact = false,
  });

  /// Web tiles per row; the seven tiles take two rows.
  static const int _tilesPerRow = 4;

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    // The API's own name for a tile, else ours.
    String title(String apiKey, String stringKey) =>
        summary.labels[apiKey] ?? strings.getText(key: stringKey);

    return SummaryCardsWidget(
      compact: compact,
      maxPerRow: _tilesPerRow,
      spanLastTile: true,
      items: [
        SummaryCardItem(
          title: title('average', 'average_rating'),
          value: RatingFormat.rating(summary.average),
        ),
        SummaryCardItem(
          title: title('median', 'median_rating'),
          value: RatingFormat.rating(summary.median),
        ),
        SummaryCardItem(
          title: title('total_ratings', 'no_of_ratings'),
          value: RatingFormat.count(summary.totalRatings),
        ),
        SummaryCardItem(
          title: title('orders_served', 'orders_served'),
          value: RatingFormat.count(summary.ordersServed),
        ),
        SummaryCardItem.percent(
          title: title('capture_rate_pct', 'capture_rate'),
          value: summary.capturePct,
        ),
        SummaryCardItem(
          title: title('negative_ratings', 'negative_ratings'),
          value: RatingFormat.count(summary.negativeRatings),
        ),
        SummaryCardItem.percent(
          title: title('negative_pct', 'negative_share'),
          value: summary.negativePct,
        ),
      ],
    );
  }
}
