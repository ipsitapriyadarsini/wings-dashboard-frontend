import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_logic/features/utils/app_utils.dart';
import 'package:flutter/material.dart';

import '../model/leaderboard_model.dart';

class RankIndicatorWidget extends StatelessWidget {
  final int level;
  final Color? backgroundColor;
  final Rows leaderboardData;

  const RankIndicatorWidget({super.key, required this.level, this.backgroundColor, required this.leaderboardData});

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);
    return Container(
      width: isWeb ? Dimens.dimen_48 : Dimens.dimen_32,
      padding: EdgeInsets.symmetric(
        horizontal: isWeb ? Dimens.dimen_12 : Dimens.dimen_8,
        vertical: isWeb ? Dimens.dimen_8 : Dimens.dimen_6,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor ?? HBColors.yellowPrimary.withValues(alpha: 0.6),
        border: Border.all(color: HBColors.grayHigh),
        borderRadius:BorderRadius.circular(isWeb ? Dimens.dimen_8 : Dimens.dimen_4),
      ),
      child: HBTextView(
        data: leaderboardData.rank?.toString(),
        style: isWeb ? TextStyles.getHeadingH3Style() : TextStyles.getBodyB1Style(),
        textColor: HBColors.blackHigh,
        textAlignment: TextAlign.center,
      ),
    );
  }
}
