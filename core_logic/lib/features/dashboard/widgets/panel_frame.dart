import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';

/// A grey rounded frame around a white bordered card holding [child].
class PanelFrame extends StatelessWidget {
  final Color backgroundColor;
  final Color borderColor;

  final bool showBorder;
  final Color innerBorderColor;
  final double? innerHeight;
  final Widget child;

  const PanelFrame({
    super.key,
    required this.child,
    this.backgroundColor = HBColors.secondaryBackground,
    this.borderColor = HBColors.grayHigh,
    this.showBorder = true,
    this.innerBorderColor = HBColors.grayHigh,
    this.innerHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(showBorder ? Dimens.dimen_12 : 0),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: showBorder ? Border.all(color: borderColor) : null,
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: Container(
        height:
            innerHeight == null ? null : Dimens.getAdjustedDimen(innerHeight!),
        decoration: BoxDecoration(
          color: HBColors.whitePrimary,
          border: Border.all(color: innerBorderColor),
          borderRadius: BorderRadius.circular(Dimens.dimen_12),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}
