import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_logic/base_widget/selectable_on_web.dart';
import 'package:core_logic/features/attendance/model/attendance_breakdown_model.dart';
import 'package:core_logic/features/utils/feature_images.dart';
import 'package:flutter/material.dart';

class AttendanceTableWidget extends StatelessWidget {
  final AttendanceBreakdownModel ranking;
  final String title;
  final ValueChanged<String> onBucketChanged;
  final ValueChanged<String> onSortChanged;

  const AttendanceTableWidget({
    super.key,
    required this.ranking,
    required this.title,
    required this.onBucketChanged,
    required this.onSortChanged,
  });

  bool get _hasTopAndBottomGroups => ranking.split && ranking.total > 10;

  bool get _showTop10 => ranking.bucket == 'top';

  String _label(String key, String fallback) =>
      ranking.labels[key]?.toString() ?? fallback;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: Dimens.dimen_56),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  HBImages.getLocalSVGImage(
                    _groupIcon,
                    context,
                    width: Dimens.dimen_28,
                    height: Dimens.dimen_28,
                  ),
                  SizedBox(width: Dimens.dimen_8),
                  HBTextView(
                    data: title,
                    style: TextStyles.getHeadingH2Style(),
                    textColor: HBColors.blackHigh,
                  ),
                ],
              ),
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
        if (ranking.groupBy == 'area_manager') ...[
          SizedBox(height: Dimens.dimen_12),
          _buildMessage(context),
        ],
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
          child: ranking.rows.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(Dimens.dimen_16),
                  child: HBTextView(
                    data: inject<StringManager>().getText(key: 'no_results'),
                    style: TextStyles.getSubHeadingS2Style(),
                    textColor: HBColors.blackHigh,
                  ),
                )
              : Container(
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
                      _buildHeader(),
                      SelectableOnWeb(child: _buildRows()),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  String get _groupIcon {
    switch (ranking.groupBy) {
      case 'cafeteria':
        return FeatureImages.cafeteria;
      case 'site_manager':
        return FeatureImages.siteManager;
      case 'area_manager':
        return FeatureImages.areaManager;
      default:
        return FeatureImages.attendance;
    }
  }

  Widget _buildHeader() {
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
          _buildStaticHeader('#', flex: 1, alignment: Alignment.centerLeft),
          _buildStaticHeader(_label('name', 'Name'),
              flex: 8, alignment: Alignment.centerLeft),
          _buildSortableHeader(
            _label('attendance_pct', 'Attendance'),
            'attendance',
          ),
          _buildSortableHeader(
            _label('punctuality_pct', 'Punctuality'),
            'punctuality',
          ),
        ],
      ),
    );
  }

  Widget _buildStaticHeader(
    String label, {
    required int flex,
    required Alignment alignment,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_12,
        ),
        child: Align(
          alignment: alignment,
          child: HBTextView(
            data: label,
            style: TextStyles.getSubHeadingS2Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
      ),
    );
  }

  Widget _buildSortableHeader(String label, String metric) {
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
            child: HBTextView(
              data: label,
              style: TextStyles.getSubHeadingS2Style(),
              textColor: HBColors.blackHigh,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRows() {
    return Column(
      children: ranking.rows.asMap().entries.map((entry) {
        final index = entry.key;
        final row = entry.value;
        return Container(
          color: index.isEven
              ? HBColors.secondaryBackground
              : HBColors.primaryBackground,
          child: Row(
            children: [
              _buildCell('${index + 1}', flex: 1, alignment: TextAlign.left),
              _buildCell(
                row.name == null || row.name!.trim().isEmpty ? '--' : row.name!,
                flex: 8,
                alignment: TextAlign.left,
              ),
              _buildCell(
                '${_formatPercent(row.attendancePct)}%',
                flex: 2,
                alignment: TextAlign.right,
              ),
              _buildCellPunctuality(
                row.punctualityPct == null
                    ? '--'
                    : '${_formatPercent(row.punctualityPct!)}%',
                flex: 2,
                alignment: TextAlign.right,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCell(
    String value, {
    required int flex,
    required TextAlign alignment,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_12,
        ),
        child: HBTextView(
          textAlignment: alignment,
          data: value,
          style: TextStyles.getSubHeadingS3Style(),
          textColor: HBColors.blackMedium,
          textOverflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ),
    );
  }

  Widget _buildCellPunctuality(
    String value, {
    required int flex,
    required TextAlign alignment,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_12,
        ),
        child: HBTextView(
          textAlignment: alignment,
          data: value,
          style: TextStyles.getSubHeadingS2Style(),
          textColor: HBColors.blackHigh,
          textOverflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ),
    );
  }

  String _formatPercent(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';

  Widget _buildToggle(String label, bool isTop10) {
    final selected = _showTop10 == isTop10;

    return HbGestureDetector(
      onTap: () {
        if (!selected) onBucketChanged(isTop10 ? 'top' : 'bottom');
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
          textColor: selected ? HBColors.purplePrimary : HBColors.blackLow,
        ),
      ),
    );
  }

  Widget _buildMessage(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
                  color: HBColors.purpleSecondary,
                  borderRadius: BorderRadius.circular(8),
                ),
        padding: EdgeInsets.all(Dimens.dimen_8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HBImages.getLocalSVGImage(
              FeatureImages.info,
              context,
              width: Dimens.dimen_16,
              height: Dimens.dimen_16,
            ),
            SizedBox(width: Dimens.dimen_4),
            Expanded(
              child: HBTextView(
                data: inject<StringManager>().getText(key: 'am_message'),
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackHigh,
              ),
            ),
          ],
        ),
     
    );
  }
}
