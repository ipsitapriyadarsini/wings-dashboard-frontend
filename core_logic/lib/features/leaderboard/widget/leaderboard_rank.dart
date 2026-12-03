import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';

import '../model/leaderboard_model.dart';
import 'leaderboard_mobile_display_card_widget.dart';
import 'leaderboard_rank_indicator_widget.dart';
import 'leaderboard_web_display_card_widget.dart';

/// The board: one row per site manager, best rank first. Each row has its
/// rank on a rail at the left, joined to the next rank by a line, and the
/// site manager's card beside it. [compact] is the phone layout.
class LeaderboardRank extends StatelessWidget {
  /// The narrowest the list can be and still fit the web card.
  static const double wideMinWidth = 560;

  final List<Rows> leaderboardData;
  final bool compact;

  const LeaderboardRank({
    super.key,
    required this.leaderboardData,
    this.compact = false,
  });

  /// The line between two neighbouring ranks: deeper while both are in the
  /// top three.
  Color _lineColor(Rows above, Rows below) =>
      RankIndicatorWidget.isTop(above.rank) &&
              RankIndicatorWidget.isTop(below.rank)
          ? RankIndicatorWidget.topColor
          : RankIndicatorWidget.otherColor;

  @override
  Widget build(BuildContext context) {
    final rows = leaderboardData;
    final last = rows.length - 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0)
            SizedBox(
              width: RankIndicatorWidget.width(compact: compact),
              height: Dimens.dimen_16,
              child: Center(
                child: _RailLine(color: _lineColor(rows[i - 1], rows[i])),
              ),
            ),
          _RankRow(
            row: rows[i],
            compact: compact,
            lineAbove: i > 0 ? _lineColor(rows[i - 1], rows[i]) : null,
            lineBelow: i < last ? _lineColor(rows[i], rows[i + 1]) : null,
          ),
        ],
      ],
    );
  }
}

/// A rank on the rail and its card. The rail line carries on above and below
/// the rank, towards its neighbours.
class _RankRow extends StatelessWidget {
  final Rows row;
  final bool compact;

  /// Colour of the line towards the rank above, null for the first row.
  final Color? lineAbove;

  /// Colour of the line towards the rank below, null for the last row.
  final Color? lineBelow;

  const _RankRow({
    required this.row,
    required this.compact,
    required this.lineAbove,
    required this.lineBelow,
  });

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: Dimens.dimen_4);

    final rail = SizedBox(
      width: RankIndicatorWidget.width(compact: compact),
      child: Column(
        children: [
          Expanded(child: _stub(lineAbove)),
          gap,
          RankIndicatorWidget(rank: row.rank, compact: compact),
          gap,
          Expanded(child: _stub(lineBelow)),
        ],
      ),
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
        children: [
          rail,
          SizedBox(width: Dimens.dimen_12),
          if (compact)
            Expanded(
              child: LeaderboardMobileDisplayCardWidget(leaderboardData: row),
            )
          else
            LeaderboardWebDisplayCardWidget(leaderboardData: row),
        ],
      ),
    );
  }

  Widget _stub(Color? color) =>
      color == null ? const SizedBox.shrink() : _RailLine(color: color);
}

class _RailLine extends StatelessWidget {
  final Color color;

  const _RailLine({required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(child: Container(width: Dimens.dimen_2, color: color));
  }
}
