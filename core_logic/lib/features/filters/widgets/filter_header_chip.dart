import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

class FilterHeaderChip extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback? onTap;
  final Color labelColor;

  const FilterHeaderChip({
    super.key,
    required this.iconPath,
    required this.label,
    this.onTap,
    this.labelColor = HBColors.blackHigh,
  });

  @override
  Widget build(BuildContext context) {
    return HbGestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: HBColors.purpleSecondary,
          borderRadius: BorderRadius.circular(Dimens.dimen_24),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_12,
          vertical: Dimens.dimen_8,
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
            SizedBox(width: Dimens.dimen_4),
            HBTextView(
              data: label,
              style: TextStyles.getSubHeadingS2Style(),
              textColor: labelColor,
            ),
            SizedBox(width: Dimens.dimen_4),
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
