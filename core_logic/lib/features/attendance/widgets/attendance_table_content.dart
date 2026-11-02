
import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_logic/base_widget/selectable_on_web.dart';
import 'package:core_logic/features/attendance/model/attendance_breakdown_model.dart';
import 'package:flutter/material.dart';

class AttendanceTableContents extends StatelessWidget {
  final List<AttendanceBreakdownRow> rows;
final Map<String, dynamic> labels;
final ValueChanged<String> onSortChanged;

const AttendanceTableContents({
  super.key,
  required this.rows,
  required this.labels,
  required this.onSortChanged,
});

  String _label(String key, String fallback) {
    return labels[key]?.toString() ?? fallback;
  }

  @override
  Widget build(BuildContext context) {
    return _buildTable(context);
  }

  Widget _buildTable(BuildContext context) {
    if (rows.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(Dimens.dimen_16),
        child: HBTextView(
          data: inject<StringManager>().getText(key: 'no_results'),
          style: TextStyles.getSubHeadingS2Style(),
          textColor: HBColors.blackHigh,
        ),
      );
    }

    return Container(
      padding: EdgeInsets.only(bottom: Dimens.dimen_2),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(
          color: HBColors.grayHigh,
          width: Dimens.dimen_1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildTableHeader(),
          SelectableOnWeb(
            child: _buildTableBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: HBColors.primaryBackground,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(7),
        ),
      ),
      child: Row(
        children: [
          _buildIndexHeader(),
          _buildNameHeader(),
          _buildSortableHeader(
            label: _label('attendance_pct', 'Attendance'),
            metric: 'attendance',
          ),
          _buildSortableHeader(
            label: _label('punctuality_pct', 'Punctuality'),
            metric: 'punctuality',
          ),
        ],
      ),
    );
  }

  Widget _buildIndexHeader() {
    return Expanded(
      flex: 1,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_12,
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: HBTextView(
            data: '#',
            style: TextStyles.getSubHeadingS2Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
      ),
    );
  }

  Widget _buildNameHeader() {
    return Expanded(
      flex: 8,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_12,
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: HBTextView(
            data: _label('name', 'Name'),
            style: TextStyles.getSubHeadingS2Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
      ),
    );
  }

  Widget _buildSortableHeader({
    required String label,
    required String metric,
  }) {
    return Expanded(
      flex: 2,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_12,
        ),
        child: Align(
          alignment: Alignment.centerRight,
          child: HbGestureDetector(
            onTap: () => onSortChanged(metric),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: HBTextView(
                    data: label,
                    style: TextStyles.getSubHeadingS2Style(),
                    textColor: HBColors.blackHigh,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTableBody() {
    return Column(
      children: rows.asMap().entries.map((entry) {
        final index = entry.key;
        final row = entry.value;

        return Container(
          color: index.isEven
              ? HBColors.secondaryBackground
              : HBColors.primaryBackground,
          child: Row(
            children: [
              _buildIndexCell(index),
              _buildNameCell(row.name),
              _buildValueCell(
                '${row.attendancePct}%',
              ),
              _buildValueCell(
                row.punctualityPct == null
                    ? '--'
                    : '${row.punctualityPct}%',
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildIndexCell(int index) {
    return Expanded(
      flex: 1,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_12,
        ),
        child: HBTextView(
          data: '$index',
          style: TextStyles.getSubHeadingS3Style(),
          textColor: HBColors.blackMedium,
        ),
      ),
    );
  }

  Widget _buildNameCell(String? name) {
    return Expanded(
      flex: 8,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_12,
        ),
        child: HBTextView(
          data: name == null || name.trim().isEmpty ? '--' : name,
          style: TextStyles.getSubHeadingS3Style(),
          textColor: HBColors.blackMedium,
          textOverflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ),
    );
  }

  Widget _buildValueCell(String value) {
    return Expanded(
      flex: 2,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_12,
        ),
        child: HBTextView(
          textAlignment: TextAlign.right,
          data: value,
          style: TextStyles.getSubHeadingS3Style(),
          textColor: HBColors.blackMedium,
          textOverflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ),
    );
  }
}
