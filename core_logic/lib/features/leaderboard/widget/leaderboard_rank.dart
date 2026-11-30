import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_logic/features/leaderboard/widget/Leaderboard_rank_indicator_widget.dart';
import 'package:core_logic/features/utils/app_utils.dart';
import 'package:flutter/material.dart';
import '../model/leaderboard_model.dart';

class LeaderboardRank extends StatelessWidget {
  final List<Widget> cards;
  final Map<int, Color>? levelColors;
  final List<Rows> leaderboardData;

  const LeaderboardRank({
    super.key, 
    required this.cards, 
    this.levelColors, 
    required this.leaderboardData,
  });

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) _RailJoin(isWeb: isWeb),
          _LevelRow(
            level: i + 1,
            isLast: i == cards.length - 1,
            isWeb: isWeb,
            card: cards[i],
            backgroundColor: levelColors?[i + 1],
            leaderboardData: leaderboardData[i],
          ),
        ],
      ],
    );
  }
}

class _LevelRow extends StatelessWidget {
  final int level;
  final bool isLast;
  final bool isWeb;
  final Widget card;
  final Color? backgroundColor;
  final Rows leaderboardData;

  const _LevelRow({
    required this.level,
    required this.isLast,
    required this.isWeb,
    required this.card,
    this.backgroundColor,
    required this.leaderboardData,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: isWeb ? Dimens.dimen_48 : Dimens.dimen_32,
            child: Column(
              children: [
                RankIndicatorWidget(
                    level: level, 
                    backgroundColor: backgroundColor,
                    leaderboardData: leaderboardData,
                  ),
                if (!isLast) ...[
                  SizedBox(height: Dimens.dimen_4),
                  Expanded(
                    child: Center(
                      child: _RailLine(isWeb: isWeb, level: level)
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: isWeb ? Dimens.dimen_12 : Dimens.dimen_8),
          Expanded(child: card),
        ],
      ),
    );
  }
}

class _RailJoin extends StatelessWidget {
  final bool isWeb;

  const _RailJoin({required this.isWeb});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: isWeb ? Dimens.dimen_48 : Dimens.dimen_32,
          height: isWeb ? Dimens.dimen_28 : Dimens.dimen_16,
          child: Center(child: _RailLine(isWeb: isWeb)),
        ),
      ],
    );
  }
}

class _RailLine extends StatelessWidget {
  final bool isWeb;
  final int? level;

  const _RailLine({
    required this.isWeb,
    this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isWeb? Dimens.dimen_2 : Dimens.dimen_1,
      color: level == 2
          ? HBColors.yellowPrimary.withValues(alpha: 0.6)
          : HBColors.yellowPrimary,
    );
  }
}
