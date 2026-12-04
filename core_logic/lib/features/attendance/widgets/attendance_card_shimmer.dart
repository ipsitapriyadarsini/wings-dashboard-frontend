
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer for AttendanceCardMobile.
class AttendanceCardShimmer extends StatelessWidget {
  final bool split;
  final bool showNote;
  final int rowCount;

  const AttendanceCardShimmer({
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
        // Section title and icon.
        Align(
          alignment: Alignment.centerLeft,
          child: _buildShimmer(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SkeletonBlock(width: 20, height: 20, radius: 4),
                SizedBox(width: Dimens.dimen_8),
                _SkeletonBlock(width: 115, height: 16),
              ],
            ),
          ),
        ),
        SizedBox(height: Dimens.dimen_8),

        // Main mobile card.
        Container(
          padding: EdgeInsets.all(Dimens.dimen_12),
          decoration: BoxDecoration(
            color: HBColors.whitePrimary,
            border: Border.all(color: HBColors.grayHigh),
            borderRadius: BorderRadius.circular(Dimens.dimen_24),
          ),
          child: _buildShimmer(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (split) ...[
                  _buildTabs(),
                  SizedBox(height: Dimens.dimen_8),
                ],

                Padding(
                  padding: EdgeInsets.all(Dimens.dimen_3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeader(),
                      for (var i = 0; i < rowCount; i++) ...[
                        SizedBox(height: Dimens.dimen_2),
                        _buildRow(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        if (showNote) ...[
          SizedBox(height: Dimens.dimen_8),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimens.dimen_8,
            ),
            child: _buildShimmer(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonBlock(width: 16, height: 16),
                  SizedBox(width: Dimens.dimen_6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SkeletonBlock(width: double.infinity, height: 10),
                        SizedBox(height: Dimens.dimen_4),
                        _SkeletonBlock(width: 150, height: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTabs() {
    return Row(
      children: [
        Expanded(
          child: _SkeletonBlock(
            width: double.infinity,
            height: 32,
            radius: 8,
          ),
        ),
        SizedBox(width: Dimens.dimen_8),
        Expanded(
          child: _SkeletonBlock(
            width: double.infinity,
            height: 32,
            radius: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.all(Dimens.dimen_4),
      child: Row(
        children: [
          SizedBox(
            width: Dimens.dimen_18,
            child: _SkeletonBlock(width: 12, height: 10),
          ),
          Expanded(
            child: _SkeletonBlock(width: 65, height: 10),
          ),
          SizedBox(width: Dimens.dimen_8),
          SizedBox(
            width: Dimens.dimen_52,
            child: _SkeletonBlock(width: 42, height: 10),
          ),
          SizedBox(width: Dimens.dimen_8),
          SizedBox(
            width: Dimens.dimen_52,
            child: _SkeletonBlock(width: 42, height: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildRow() {
    return Padding(
      padding: EdgeInsets.all(Dimens.dimen_4),
      child: Row(
        children: [
          SizedBox(
            width: Dimens.dimen_18,
            child: _SkeletonBlock(width: 12, height: 12),
          ),
          Expanded(
            child: _SkeletonBlock(width: 90, height: 12),
          ),
          SizedBox(width: Dimens.dimen_8),
          SizedBox(
            width: Dimens.dimen_52,
            child: _SkeletonBlock(width: 34, height: 12),
          ),
          SizedBox(width: Dimens.dimen_8),
          SizedBox(
            width: Dimens.dimen_52,
            child: _SkeletonBlock(width: 34, height: 12),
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
