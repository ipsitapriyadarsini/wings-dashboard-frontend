import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class PaginatedTableShimmer extends StatelessWidget {
  final bool isWeb;
  final bool embeddedInContentSlot;

  const PaginatedTableShimmer({
    super.key,
    required this.isWeb,
    this.embeddedInContentSlot = false,
  });

  @override
  Widget build(BuildContext context) {
    final rowCount = isWeb ? 8 : 6;
    return Container(
      padding: embeddedInContentSlot
          ? EdgeInsets.zero
          : EdgeInsets.all(isWeb ? Dimens.dimen_24 : Dimens.dimen_16),
      decoration: BoxDecoration(
        color: isWeb ? HBColors.whitePrimary : HBColors.transparent,
        borderRadius: BorderRadius.circular(Dimens.dimen_8),
        border: Border.all(color: HBColors.grayHigh),
      ),
      child: Shimmer.fromColors(
        baseColor: HBColors.grayHigh,
        highlightColor: HBColors.whitePrimary,
        child: Padding(
          padding: embeddedInContentSlot
              ? EdgeInsets.all(Dimens.dimen_12)
              : EdgeInsets.zero,
          child: Column(
            children: [
              for (int i = 0; i < rowCount; i++) ...[
                Container(
                  height: isWeb ? Dimens.dimen_36 : Dimens.dimen_72,
                  decoration: BoxDecoration(
                    color: HBColors.grayHigh,
                    borderRadius: BorderRadius.circular(Dimens.dimen_8),
                  ),
                ),
                SizedBox(height: Dimens.dimen_12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
