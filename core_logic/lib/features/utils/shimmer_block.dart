import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// A grey block that shimmers, standing in for a card or chart whose data is
/// loading. It fills the width it is given.
class ShimmerBlock extends StatelessWidget {
  final double height;

  const ShimmerBlock({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: HBColors.grayHigh,
      highlightColor: HBColors.whitePrimary,
      child: Container(
        height: Dimens.getAdjustedDimen(height),
        decoration: BoxDecoration(
          color: HBColors.grayHigh,
          borderRadius: BorderRadius.circular(Dimens.dimen_16),
        ),
      ),
    );
  }
}
