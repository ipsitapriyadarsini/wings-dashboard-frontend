import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

/// A pill-shaped filter option; the selected one is tinted purple.
class InsightFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const InsightFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HbGestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_8,
        ),
        decoration: BoxDecoration(
          color: selected ? HBColors.purpleSecondary : HBColors.greyLow,
          borderRadius: BorderRadius.circular(Dimens.dimen_20),
        ),
        child: HBTextView(
          data: label,
          style: TextStyles.getBodyB2Style(),
          textColor: selected ? HBColors.purplePrimary : HBColors.blackLow,
        ),
      ),
    );
  }
}
