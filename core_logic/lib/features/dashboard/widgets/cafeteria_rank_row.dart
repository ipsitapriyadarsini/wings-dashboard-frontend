import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../model/cafeteria_rank.dart';
import '../utils/score_format.dart';

/// One cafeteria in a ranking: a [dotColor] dot, its name and city, and its
/// score in a purple badge.
class CafeteriaRankRow extends StatelessWidget {
  final CafeteriaRank rank;
  final Color dotColor;

  const CafeteriaRankRow(
      {super.key, required this.rank, required this.dotColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Centres the dot on the name's first line.
        Padding(
          padding: EdgeInsets.symmetric(vertical: Dimens.dimen_2),
          child: Container(
            width: Dimens.dimen_12,
            height: Dimens.dimen_12,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              border: Border.all(color: HBColors.whitePrimary),
            ),
          ),
        ),
        SizedBox(width: Dimens.dimen_4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HBTextView(
                data: rank.name,
                style: TextStyles.getBodyB2Style(),
                textColor: HBColors.blackHigh,
                maxLines: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
              HBTextView(
                data: rank.city,
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackLow,
                maxLines: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        SizedBox(width: Dimens.dimen_4),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: Dimens.dimen_12,
            vertical: Dimens.dimen_4,
          ),
          decoration: BoxDecoration(
            color: HBColors.purplePrimary,
            borderRadius: BorderRadius.circular(Dimens.dimen_4),
          ),
          child: HBTextView(
            data: ScoreFormat.score(rank.score),
            style: TextStyles.getBodyB1Style(),
            textColor: HBColors.whitePrimary,
          ),
        ),
      ],
    );
  }
}
