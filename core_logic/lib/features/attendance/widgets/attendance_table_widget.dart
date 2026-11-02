
import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_logic/features/attendance/model/attendance_breakdown_model.dart';
import 'package:core_logic/features/attendance/widgets/attendance_table_content.dart';
import 'package:flutter/material.dart';

class AttendanceTableWidget extends StatelessWidget {
  final AttendanceBreakdownModel ranking;
  final ValueChanged<String> onBucketChanged;
  final ValueChanged<String> onSortChanged;
  final Widget? title;

  const AttendanceTableWidget({
    super.key,
    required this.ranking,
    required this.onBucketChanged,
    required this.onSortChanged,
    this.title,
  });

  bool get _hasTopAndBottomGroups {
    return ranking.split && ranking.total > 10;
  }

  bool get _showTop10 => ranking.bucket == 'top';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: title ?? const SizedBox.shrink(),
            ),
            if (_hasTopAndBottomGroups)
              Container(
                padding: EdgeInsets.all(Dimens.dimen_4),
                decoration: BoxDecoration(
                  color: HBColors.secondaryBackground,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: HBColors.grayHigh,
                    width: Dimens.dimen_1,
                  ),
                ),
                child: Row(
                  children: [
                    _buildToggle('Top 10', true),
                    SizedBox(width: Dimens.dimen_8),
                    _buildToggle('Bottom 10', false),
                  ],
                ),
              ),
          ],
        ),
        SizedBox(height: Dimens.dimen_12),
        Container(
          padding: EdgeInsets.all(Dimens.dimen_12),
          decoration: BoxDecoration(
            color: HBColors.secondaryBackground,
            border: Border.all(
              color: HBColors.grayHigh,
              width: Dimens.dimen_1,
            ),
            borderRadius: BorderRadius.circular(Dimens.dimen_12),
          ),
          child: AttendanceTableContents(
            rows: ranking.rows,
            labels: ranking.labels,
            onSortChanged: onSortChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildToggle(String label, bool isTop10) {
    final selected = _showTop10 == isTop10;

    return HbGestureDetector(
      onTap: () {
        if (!selected) {
          onBucketChanged(isTop10 ? 'top' : 'bottom');
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_10,
          vertical: Dimens.dimen_6,
        ),
        decoration: BoxDecoration(
          color: selected
              ? HBColors.purpleSecondary
              : HBColors.secondaryBackground,
          border: Border.all(
            color: selected
                ? HBColors.purplePrimary
                : HBColors.secondaryBackground,
            width: Dimens.dimen_0_5,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: HBTextView(
          data: label,
          style: TextStyles.getBodyB1Style(),
          textColor: selected
              ? HBColors.purplePrimary
              : HBColors.blackLow,
        ),
      ),
    );
  }
}
