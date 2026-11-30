import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_logic/features/leaderboard/model/leaderboard_model.dart';
import 'package:flutter/material.dart';

class LeaderboardWebDisplayCardWidget extends StatelessWidget {
  final Rows leaderboardData;
  final Labels? labels;
  const LeaderboardWebDisplayCardWidget({super.key, required this.leaderboardData, required this.labels});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_18, vertical: Dimens.dimen_14),
      decoration: BoxDecoration(
        color: HBColors.purpleSecondary,
        borderRadius: BorderRadius.circular(Dimens.dimen_100),
        border: Border.all(color: HBColors.purpleSecondary, width: Dimens.dimen_0_5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          HBTextView(
            data: leaderboardData.name ?? 'Site Manager',
            style: TextStyles.getSubHeadingS2Style(),
            textColor: HBColors.purplePrimary,
          ),
          Row(
            children: [
              Container(
                width: Dimens.dimen_0_5,
                height: Dimens.dimen_16,
                color: HBColors.blackMedium,
              ),
              SizedBox(width: Dimens.dimen_8),
              HBTextView(
                data: labels?.totalRosters ?? '',
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackMedium,
              ),
              SizedBox(width: Dimens.dimen_6),
              HBTextView(
                data: ':',
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackMedium,
              ),
              SizedBox(width: Dimens.dimen_6),
              HBTextView(
                data: leaderboardData.totalRosters?.toString() ?? '0',
                style: TextStyles.getBodyB2Style(),
                textColor: HBColors.blackHigh,
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_12, vertical: Dimens.dimen_4),
            width: Dimens.dimen_40,
            decoration: BoxDecoration(
              color: HBColors.purplePrimary,
              borderRadius: BorderRadius.circular(Dimens.dimen_4),
            ),
            child: HBTextView(
              data: leaderboardData.grade ?? '-',
              style: TextStyles.getBodyB1Style(),
              textColor: HBColors.whitePrimary,
              textAlignment: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}