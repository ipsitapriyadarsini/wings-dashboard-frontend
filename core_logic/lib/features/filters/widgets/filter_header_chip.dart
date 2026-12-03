import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

/// A filter dropdown chip: icon, label and a down arrow. [compact] is the
/// smaller phone size.
class FilterHeaderChip extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback? onTap;
  final Color labelColor;
  final bool compact;

  const FilterHeaderChip({
    super.key,
    required this.iconPath,
    required this.label,
    this.onTap,
    this.labelColor = HBColors.purplePrimary,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(width: compact ? Dimens.dimen_2 : Dimens.dimen_4);

    return HbGestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: HBColors.purpleSecondary,
          borderRadius: BorderRadius.circular(Dimens.dimen_24),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? Dimens.dimen_10 : Dimens.dimen_12,
          vertical: compact ? Dimens.dimen_6 : Dimens.dimen_8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HBImages.getLocalSVGImage(
              iconPath,
              context,
              width: Dimens.dimen_16,
              height: Dimens.dimen_16,
            ),
            gap,
            HBTextView(
              data: label,
              style: compact
                  ? TextStyles.getBodyB2Style()
                  : TextStyles.getSubHeadingS2Style(),
              textColor: labelColor,
            ),
            gap,
            HBImages.getLocalSVGImage(
              HBImages.hbSpinnerClose,
              context,
              width: Dimens.dimen_16,
              height: Dimens.dimen_16,
            ),
          ],
        ),
      ),
    );
  }
}
