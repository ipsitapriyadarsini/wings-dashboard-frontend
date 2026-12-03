import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

/// White rounded card with a title above [child]. [compact] is the phone
/// size.
class ChartCard extends StatelessWidget {
  final String title;
  final bool compact;
  final Widget child;

  const ChartCard({
    super.key,
    required this.title,
    required this.child,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: compact
          ? EdgeInsets.fromLTRB(
              Dimens.dimen_12,
              Dimens.dimen_16,
              Dimens.dimen_12,
              Dimens.dimen_8,
            )
          : EdgeInsets.fromLTRB(
              Dimens.dimen_16,
              Dimens.dimen_24,
              Dimens.dimen_16,
              Dimens.dimen_16,
            ),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius:
            BorderRadius.circular(compact ? Dimens.dimen_12 : Dimens.dimen_16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 0 : Dimens.dimen_12,
            ),
            child: HBTextView(
              data: title,
              style: compact
                  ? TextStyles.getSubHeadingS2Style()
                  : TextStyles.getHeadingH2Style(),
              textColor: HBColors.blackHigh,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(height: compact ? Dimens.dimen_20 : Dimens.dimen_28),
          child,
        ],
      ),
    );
  }
}
