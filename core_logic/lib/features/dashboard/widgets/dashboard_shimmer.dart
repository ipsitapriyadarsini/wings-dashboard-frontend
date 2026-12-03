import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Shown while the scorecards section loads: blocks the size of the score
/// card and the two rankings. [compact] is the phone layout.
class ScorecardSummaryShimmer extends StatelessWidget {
  final bool compact;

  const ScorecardSummaryShimmer({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _Shimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const _Block(height: 212),
            SizedBox(height: Dimens.dimen_8),
            const _Block(height: 150),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_12),
      decoration: BoxDecoration(
        color: HBColors.secondaryBackground,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: _Shimmer(
        child: Row(
          children: [
            const Expanded(child: _Block(height: 238)),
            SizedBox(width: Dimens.dimen_12),
            const Expanded(flex: 2, child: _Block(height: 238)),
          ],
        ),
      ),
    );
  }
}

/// Shown while the rating, attendance and checklist panels load: a block per
/// panel. [compact] is the phone layout.
class OperationsSummaryShimmer extends StatelessWidget {
  final bool compact;

  const OperationsSummaryShimmer({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _Shimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const _Block(height: 110),
            SizedBox(height: Dimens.dimen_36),
            Row(
              children: [
                const Expanded(child: _Block(height: 170)),
                SizedBox(width: Dimens.dimen_8),
                const Expanded(child: _Block(height: 170)),
              ],
            ),
          ],
        ),
      );
    }

    final gap = SizedBox(width: Dimens.dimen_20);
    return _Shimmer(
      child: Row(
        children: [
          const Expanded(child: _Block(height: 172)),
          gap,
          const Expanded(child: _Block(height: 172)),
          gap,
          const Expanded(child: _Block(height: 172)),
        ],
      ),
    );
  }
}

class _Shimmer extends StatelessWidget {
  final Widget child;

  const _Shimmer({required this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: HBColors.grayHigh,
      highlightColor: HBColors.whitePrimary,
      child: child,
    );
  }
}

class _Block extends StatelessWidget {
  final double height;

  const _Block({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Dimens.getAdjustedDimen(height),
      decoration: BoxDecoration(
        color: HBColors.grayHigh,
        borderRadius: BorderRadius.circular(Dimens.dimen_16),
      ),
    );
  }
}
