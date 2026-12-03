import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_logic/features/leaderboard/model/leaderboard_model.dart';
import 'package:flutter/material.dart';

/// A site manager on the web board: a pill with the name, the rostered days
/// after a thin rule, and the grade. The columns have fixed widths, so the
/// pills line up down the list.
class LeaderboardWebDisplayCardWidget extends StatelessWidget {
  final Rows leaderboardData;

  const LeaderboardWebDisplayCardWidget({
    super.key,
    required this.leaderboardData,
  });

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(width: Dimens.dimen_12);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_18,
        vertical: Dimens.dimen_14,
      ),
      decoration: BoxDecoration(
        color: HBColors.purpleSecondary,
        borderRadius: BorderRadius.circular(Dimens.dimen_100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: Dimens.dimen_200,
            child: LeaderboardName(name: leaderboardData.name),
          ),
          gap,
          SizedBox(
            width: Dimens.dimen_200,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_6),
              child: Row(
                children: [
                  Container(
                    width: Dimens.dimen_0_5,
                    height: Dimens.dimen_16,
                    color: HBColors.blackMedium,
                  ),
                  SizedBox(width: Dimens.dimen_8),
                  Expanded(
                    child: LeaderboardRosteredDays(
                      days: leaderboardData.totalRosters,
                    ),
                  ),
                ],
              ),
            ),
          ),
          gap,
          LeaderboardGrade(
            grade: leaderboardData.grade,
            width: Dimens.dimen_40,
          ),
        ],
      ),
    );
  }
}

/// The site manager's name, on one line.
class LeaderboardName extends StatelessWidget {
  final String? name;

  const LeaderboardName({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final name = this.name?.trim() ?? '';

    return HBTextView(
      data: name.isEmpty ? '-' : name,
      style: TextStyles.getSubHeadingS2Style(),
      textColor: HBColors.purplePrimary,
      maxLines: 1,
      textOverflow: TextOverflow.ellipsis,
    );
  }
}

/// "Total Rostered Days : 24".
class LeaderboardRosteredDays extends StatelessWidget {
  final int? days;

  const LeaderboardRosteredDays({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(width: Dimens.dimen_6);

    return Row(
      children: [
        Flexible(
          child: HBTextView(
            data: inject<StringManager>().getText(key: 'total_rostered_days'),
            style: TextStyles.getBodyB3Style(),
            textColor: HBColors.blackMedium,
            maxLines: 1,
            textOverflow: TextOverflow.ellipsis,
          ),
        ),
        gap,
        HBTextView(
          data: ':',
          style: TextStyles.getBodyB3Style(),
          textColor: HBColors.blackHigh,
        ),
        gap,
        HBTextView(
          data: days?.toString() ?? '-',
          style: TextStyles.getBodyB2Style(),
          textColor: HBColors.blackHigh,
        ),
      ],
    );
  }
}

/// The grade in a purple box of the given [width].
class LeaderboardGrade extends StatelessWidget {
  final String? grade;
  final double width;

  const LeaderboardGrade({super.key, required this.grade, required this.width});

  @override
  Widget build(BuildContext context) {
    final grade = this.grade?.trim() ?? '';

    return Container(
      width: width,
      padding: EdgeInsets.symmetric(vertical: Dimens.dimen_4),
      decoration: BoxDecoration(
        color: HBColors.purplePrimary,
        borderRadius: BorderRadius.circular(Dimens.dimen_4),
      ),
      child: HBTextView(
        data: grade.isEmpty ? '-' : grade,
        style: TextStyles.getBodyB1Style(),
        textColor: HBColors.whitePrimary,
        textAlignment: TextAlign.center,
        maxLines: 1,
      ),
    );
  }
}
