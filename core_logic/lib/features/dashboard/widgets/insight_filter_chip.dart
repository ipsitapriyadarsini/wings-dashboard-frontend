import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

/// A pill-shaped filter option; the selected one is tinted purple. [compact]
/// is the smaller, outlined phone size.
class InsightFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  const InsightFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  BoxBorder? _border() {
    if (!compact) return null;
    return selected
        ? Border.all(
            color: HBColors.purplePrimary.withValues(alpha: 0.5),
            width: Dimens.dimen_0_5,
          )
        : Border.all(color: HBColors.grayHigh);
  }

  @override
  Widget build(BuildContext context) {
    return HbGestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? Dimens.dimen_10 : Dimens.dimen_12,
          vertical: compact ? Dimens.dimen_6 : Dimens.dimen_8,
        ),
        decoration: BoxDecoration(
          color: selected
              ? HBColors.purpleSecondary
              : HBColors.secondaryBackground,
          border: _border(),
          borderRadius: BorderRadius.circular(Dimens.dimen_20),
        ),
        child: HBTextView(
          data: label,
          style: compact
              ? TextStyles.getBodyB2Style()
              : TextStyles.getSubHeadingS2Style(),
          textColor: selected ? HBColors.purplePrimary : HBColors.blackLow,
        ),
      ),
    );
  }
}
