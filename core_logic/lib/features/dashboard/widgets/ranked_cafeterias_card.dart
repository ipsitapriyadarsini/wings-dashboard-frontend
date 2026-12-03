import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../model/cafeteria_rank.dart';
import 'cafeteria_rank_row.dart';

/// A titled card listing ranked cafeterias, e.g. "Top 3 Cafeterias".
class RankedCafeteriasCard extends StatelessWidget {
  final String title;
  final List<CafeteriaRank> cafeterias;
  final Color dotColor;

  const RankedCafeteriasCard({
    super.key,
    required this.title,
    required this.cafeterias,
    required this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Dimens.dimen_8),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(Dimens.dimen_4),
            child: HBTextView(
              data: title,
              style: TextStyles.getBodyB2Style(),
              textColor: HBColors.blackHigh,
            ),
          ),
          SizedBox(height: Dimens.dimen_8),
          const Separator(separatorType: SeparatorType.single),
          SizedBox(height: Dimens.dimen_8),
          if (cafeterias.isEmpty)
            Padding(
              padding: EdgeInsets.all(Dimens.dimen_16),
              child: HBTextView(
                data: inject<StringManager>().getText(key: 'no_data'),
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackLow,
                textAlignment: TextAlign.center,
              ),
            ),
          for (var i = 0; i < cafeterias.length; i++) ...[
            if (i > 0) SizedBox(height: Dimens.dimen_2),
            Padding(
              padding: EdgeInsets.all(Dimens.dimen_4),
              child: CafeteriaRankRow(rank: cafeterias[i], dotColor: dotColor),
            ),
          ],
        ],
      ),
    );
  }
}
