
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer for AttendanceTableWidget on web.
class AttendanceTableShimmer extends StatelessWidget {
  final bool split;
  final bool showNote;
  final int rowCount;

  const AttendanceTableShimmer({
    super.key,
    this.split = true,
    this.showNote = false,
    this.rowCount = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section title and Top / Bottom tabs.
        _buildShimmer(
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _SkeletonBlock(width: 24, height: 24),
                      SizedBox(width: Dimens.dimen_8),
                      _SkeletonBlock(width: 140, height: 18),
                    ],
                  ),
                ),
              ),
              if (split) ...[
                SizedBox(width: Dimens.dimen_12),
                _buildTabs(),
              ],
            ],
          ),
        ),

        // Optional information note.
        if (showNote) ...[
          SizedBox(height: Dimens.dimen_12),
          _buildNote(),
        ],

        SizedBox(height: Dimens.dimen_12),

        // Table frame.
        Container(
          decoration: BoxDecoration(
            color: HBColors.whitePrimary,
            border: Border.all(color: HBColors.grayHigh),
            borderRadius: BorderRadius.circular(Dimens.dimen_12),
          ),
          child: _buildShimmer(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                for (var i = 0; i < rowCount; i++)
                  _buildRow(i),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SkeletonBlock(width: 76, height: 36, radius: 8),
        SizedBox(width: Dimens.dimen_8),
        _SkeletonBlock(width: 76, height: 36, radius: 8),
      ],
    );
  }

  Widget _buildNote() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_12,
        vertical: Dimens.dimen_8,
      ),
      decoration: BoxDecoration(
        color: HBColors.purpleSecondary,
        borderRadius: BorderRadius.circular(Dimens.dimen_8),
      ),
      child: _buildShimmer(
        Row(
          children: [
            _SkeletonBlock(width: 16, height: 16),
            SizedBox(width: Dimens.dimen_4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonBlock(width: double.infinity, height: 10),
                  SizedBox(height: Dimens.dimen_4),
                  _SkeletonBlock(width: 180, height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_16,
        vertical: Dimens.dimen_12,
      ),
      child: Row(
        children: [
          SizedBox(
            width: Dimens.dimen_24,
            child: _SkeletonBlock(width: 14, height: 12),
          ),
          SizedBox(width: Dimens.dimen_36),
          Expanded(
            child: _SkeletonBlock(width: 100, height: 12),
          ),
          SizedBox(width: Dimens.dimen_36),
          SizedBox(
            width: Dimens.dimen_100,
            child: _SkeletonBlock(width: 75, height: 12),
          ),
          SizedBox(width: Dimens.dimen_36),
          SizedBox(
            width: Dimens.dimen_100,
            child: _SkeletonBlock(width: 75, height: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(int index) {
    return Container(
      color: index.isEven ? HBColors.secondaryBackground : null,
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_16,
        vertical: Dimens.dimen_12,
      ),
      child: Row(
        children: [
          SizedBox(
            width: Dimens.dimen_24,
            child: _SkeletonBlock(width: 14, height: 14),
          ),
          SizedBox(width: Dimens.dimen_36),
          Expanded(
            child: _SkeletonBlock(width: 125, height: 14),
          ),
          SizedBox(width: Dimens.dimen_36),
          SizedBox(
            width: Dimens.dimen_100,
            child: _SkeletonBlock(width: 55, height: 14),
          ),
          SizedBox(width: Dimens.dimen_36),
          SizedBox(
            width: Dimens.dimen_100,
            child: _SkeletonBlock(width: 55, height: 14),
          ),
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

class _SkeletonBlock extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _SkeletonBlock({
    required this.width,
    required this.height,
    this.radius = 4,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: Dimens.getAdjustedDimen(height),
      decoration: BoxDecoration(
        color: HBColors.grayHigh,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
