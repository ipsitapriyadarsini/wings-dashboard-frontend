import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_logic/features/leaderboard/model/leaderboard_model.dart';
import 'package:flutter/material.dart';

class LeaderboardMobileDisplayCardWidget extends StatelessWidget {
  final Rows leaderboardData;
  final Labels? labels;

  const LeaderboardMobileDisplayCardWidget({
    super.key,
    required this.leaderboardData,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_12, vertical: Dimens.dimen_8),
      decoration: BoxDecoration(
        color: HBColors.purpleSecondary,
        borderRadius: BorderRadius.circular(Dimens.dimen_12),
        border: Border.all(
            color: HBColors.purpleSecondary, width: Dimens.dimen_0_5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HBTextView(
                data: leaderboardData.name ?? 'Site Manager',
                style: TextStyles.getSubHeadingS2Style(),
                textColor: HBColors.purplePrimary,
              ),
              SizedBox(height: Dimens.dimen_2),
              Row(
                children: [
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
            ],
          ),
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: Dimens.dimen_12, vertical: Dimens.dimen_4),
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
