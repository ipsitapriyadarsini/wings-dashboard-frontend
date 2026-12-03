import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_logic/features/leaderboard/model/leaderboard_model.dart';
import 'package:flutter/material.dart';

import 'leaderboard_web_display_card_widget.dart';

/// A site manager on the phone board: the name above the rostered days, with
/// the grade at the right.
class LeaderboardMobileDisplayCardWidget extends StatelessWidget {
  final Rows leaderboardData;

  const LeaderboardMobileDisplayCardWidget({
    super.key,
    required this.leaderboardData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_12,
        vertical: Dimens.dimen_8,
      ),
      decoration: BoxDecoration(
        color: HBColors.purpleSecondary,
        borderRadius: BorderRadius.circular(Dimens.dimen_12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                LeaderboardName(name: leaderboardData.name),
                SizedBox(height: Dimens.dimen_2),
                LeaderboardRosteredDays(days: leaderboardData.totalRosters),
              ],
            ),
          ),
          SizedBox(width: Dimens.dimen_12),
          LeaderboardGrade(
            grade: leaderboardData.grade,
            width: Dimens.dimen_36,
          ),
        ],
      ),
    );
  }
}
