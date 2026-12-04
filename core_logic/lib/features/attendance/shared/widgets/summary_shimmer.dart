
import 'dart:math' as math;

import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer for SummaryCardsWidget.
/// Supports both web and compact layouts.
class SummaryCardsShimmer extends StatelessWidget {
  final int itemCount;
  final bool compact;
  final int? maxPerRow;
  final bool spanLastTile;

  const SummaryCardsShimmer({
    super.key,
    required this.itemCount,
    this.compact = false,
    this.maxPerRow,
    this.spanLastTile = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) return _buildCompact();

    return _buildWide();
  }

  Widget _buildWide() {
    final perRow = math.max(maxPerRow ?? itemCount, 1);

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_12),
      decoration: BoxDecoration(
        color: HBColors.secondaryBackground,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: _buildShimmer(
        Column(
          children: [
            for (var start = 0; start < itemCount; start += perRow) ...[
              if (start > 0) SizedBox(height: Dimens.dimen_12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = start; i < start + perRow; i++) ...[
                      if (i > start) SizedBox(width: Dimens.dimen_12),
                      Expanded(
                        child: i < itemCount
                            ? _buildWideTile()
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWideTile() {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_20),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SkeletonLine(width: 100, height: 14),
          SizedBox(height: Dimens.dimen_8),
          _SkeletonLine(width: 125, height: 30),
        ],
      ),
    );
  }

  Widget _buildCompact() {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_8),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_12),
      ),
      child: _buildShimmer(
        Column(
          children: [
            for (var i = 0; i < itemCount; i += 2) ...[
              if (i > 0) SizedBox(height: Dimens.dimen_8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _buildCompactTile()),
                    if (i + 1 < itemCount) ...[
                      SizedBox(width: Dimens.dimen_8),
                      Expanded(child: _buildCompactTile()),
                    ] else if (!spanLastTile) ...[
                      SizedBox(width: Dimens.dimen_8),
                      const Expanded(child: SizedBox.shrink()),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompactTile() {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_10),
      decoration: BoxDecoration(
        color: HBColors.greyLow,
        border: Border.all(
          color: HBColors.grayHigh,
          width: Dimens.dimen_0_5,
        ),
        borderRadius: BorderRadius.circular(Dimens.dimen_8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SkeletonLine(width: 65, height: 12),
          SizedBox(height: Dimens.dimen_4),
          _SkeletonLine(width: 75, height: 20),
        ],
      ),
    );
  }

  Widget _buildShimmer(Widget child) {
    return Shimmer.fromColors(
      baseColor: HBColors.grayHigh,
      highlightColor: HBColors.whitePrimary,
      child: child,
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  final double width;
  final double height;

  const _SkeletonLine({
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: Dimens.getAdjustedDimen(height),
      decoration: BoxDecoration(
        color: HBColors.grayHigh,
        borderRadius: BorderRadius.circular(Dimens.dimen_4),
      ),
    );
  }
}
