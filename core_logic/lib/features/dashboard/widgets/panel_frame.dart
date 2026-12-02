import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';

/// A tinted rounded container holding one white inner card, the frame shared
/// by the rating, attendance, checklist and insights panels. [innerHeight]
/// fixes the inner card's height; leave it null to fit the content.
class PanelFrame extends StatelessWidget {
  final Color backgroundColor;
  final Color borderColor;
  final Color innerBorderColor;
  final double? innerHeight;
  final Widget child;

  const PanelFrame({
    super.key,
    required this.child,
    this.backgroundColor = HBColors.secondaryBackground,
    this.borderColor = HBColors.greyLight,
    this.innerBorderColor = HBColors.grayHigh,
    this.innerHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_12),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(Dimens.dimen_20),
      ),
      child: Container(
        height:
            innerHeight == null ? null : Dimens.getAdjustedDimen(innerHeight!),
        decoration: BoxDecoration(
          color: HBColors.whitePrimary,
          border: Border.all(color: innerBorderColor),
          borderRadius: BorderRadius.circular(Dimens.dimen_16),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}
