import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

/// The rank number in a rounded box on the rail. The top three ranks are a
/// deeper yellow than the rest. [compact] is the phone size.
class RankIndicatorWidget extends StatelessWidget {
  /// The last rank that gets the deeper colour.
  static const int topRanks = 3;

  /// The two rail colours of the design; the palette has neither.
  static const Color topColor = Color(0xFFFFC34D);
  static const Color otherColor = Color(0xFFFFF0BA);

  final int? rank;
  final bool compact;

  const RankIndicatorWidget({
    super.key,
    required this.rank,
    this.compact = false,
  });

  /// Whether [rank] is one of the top three.
  static bool isTop(int? rank) => rank != null && rank <= topRanks;

  static double width({required bool compact}) =>
      compact ? Dimens.dimen_36 : Dimens.dimen_48;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width(compact: compact),
      padding: EdgeInsets.symmetric(vertical: Dimens.dimen_8),
      decoration: BoxDecoration(
        color: isTop(rank) ? topColor : otherColor,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_8),
      ),
      child: HBTextView(
        data: rank?.toString() ?? '-',
        style: compact
            ? TextStyles.getBodyB1Style()
            : TextStyles.getHeadingH3Style(),
        textColor: HBColors.blackHigh,
        textAlignment: TextAlign.center,
        maxLines: 1,
      ),
    );
  }
}
