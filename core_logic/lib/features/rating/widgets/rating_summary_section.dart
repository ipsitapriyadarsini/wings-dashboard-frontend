import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../model/rating_insights.dart';
import '../utils/rating_format.dart';

class RatingSummarySection extends StatelessWidget {
  final RatingSummary summary;
  final bool compact;

  const RatingSummarySection({
    super.key,
    required this.summary,
    this.compact = false,
  });

  String _label(String key, String fallback) => summary.labels[key] ?? fallback;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _Tile(_label('average', 'Average Rating'), '${summary.average}'),
      _Tile(_label('median', 'Median Rating'), '${summary.median}'),
      _Tile(_label('total_ratings', 'No. of Ratings'),
          RatingFormat.compactNumber(summary.totalRatings)),
      _Tile(_label('orders_served', 'Orders Served'),
          RatingFormat.compactNumber(summary.ordersServed)),
      _Tile(_label('capture_rate_pct', 'Capture Rate'),
          RatingFormat.percent(summary.capturePct)),
      _Tile(_label('negative_ratings', 'Negative Ratings'),
          RatingFormat.compactNumber(summary.negativeRatings)),
      _Tile(_label('negative_pct', 'Negative Share'),
          RatingFormat.percent(summary.negativePct)),
    ];
    final perRow = compact ? 2 : 4;
    final gap = compact ? Dimens.dimen_8 : Dimens.dimen_16;
    return Container(
      padding: EdgeInsets.all(compact ? Dimens.dimen_8 : Dimens.dimen_12),
      decoration: BoxDecoration(
        color: HBColors.secondaryBackground,
        border: compact ? null : Border.all(color: HBColors.greyLight),
        borderRadius: BorderRadius.circular(Dimens.dimen_20),
      ),
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i += perRow) ...[
            if (i > 0) SizedBox(height: gap),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < perRow; j++) ...[
                    if (j > 0) SizedBox(width: gap),
                    Expanded(
                      child: i + j < tiles.length
                          ? _TileCard(tile: tiles[i + j], compact: compact)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tile {
  final String label;
  final String value;
  const _Tile(this.label, this.value);
}

class _TileCard extends StatelessWidget {
  final _Tile tile;
  final bool compact;
  const _TileCard({required this.tile, required this.compact});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? Dimens.dimen_12 : Dimens.dimen_16),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HBTextView(
            data: tile.label,
            style: compact
                ? TextStyles.getBodyB6Style()
                : TextStyles.getBodyB3Style(),
            textColor: HBColors.blackMedium,
          ),
          SizedBox(height: Dimens.dimen_4),
          HBTextView(
            data: tile.value,
            style: compact
                ? TextStyles.getSubHeadingS2Style()
                : TextStyles.getHeadingH2Style(),
            textColor: HBColors.blackHigh,
          ),
        ],
      ),
    );
  }
}
