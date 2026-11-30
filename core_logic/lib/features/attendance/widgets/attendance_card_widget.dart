import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_logic/features/attendance/model/attendance_breakdown_model.dart';
import 'package:core_logic/features/utils/feature_images.dart';
import 'package:flutter/material.dart';

class AttendanceCardMobile extends StatelessWidget {
  final AttendanceBreakdownModel ranking;
  final ValueChanged<String> onBucketChanged;
  final ValueChanged<String> onSortChanged;

  const AttendanceCardMobile({
    super.key,
    required this.ranking,
    required this.onBucketChanged,
    required this.onSortChanged,
  });

  bool get _hasTopAndBottomGroups => ranking.split && ranking.total > 10;

  bool get _showTop10 => ranking.bucket == 'top';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: Dimens.dimen_36),
        _buildTitle(context),
        SizedBox(height: Dimens.dimen_8),
        Container(
          padding: EdgeInsets.all(Dimens.dimen_12),
          decoration: BoxDecoration(
            color: HBColors.whitePrimary,
            border: Border.all(
              color: HBColors.grayHigh,
              width: Dimens.dimen_1,
            ),
            borderRadius: BorderRadius.circular(Dimens.dimen_24),
          ),
          child: Column(
            children: [
              if (_hasTopAndBottomGroups) _buildBucketSelector(),
              if (ranking.rows.isEmpty)
                Padding(
                  padding: EdgeInsets.all(Dimens.dimen_16),
                  child: HBTextView(
                    data: inject<StringManager>().getText(key: 'no_results'),
                    style: TextStyles.getSubHeadingS2Style(),
                    textColor: HBColors.blackHigh,
                  ),
                )
              else ...[
                _buildTableHeader(),
                for (var index = 0; index < ranking.rows.length; index++)
                  _buildTableRow(index, ranking.rows[index]),
              ],
            ],
          ),
        ),
        if (ranking.groupBy == 'area_manager') ...[
          SizedBox(height: Dimens.dimen_8),
          _buildMessage(context),
        ],
      ],
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Row(
      children: [
        HBImages.getLocalSVGImage(
          _groupIcon,
          context,
          width: Dimens.dimen_24,
          height: Dimens.dimen_24,
        ),
        SizedBox(width: Dimens.dimen_8),
        HBTextView(
          data: _groupTitle,
          style: TextStyles.getHeadingH2Style(),
          textColor: HBColors.blackHigh,
        ),
        // SizedBox(width: Dimens.dimen_8),
        // Container(
        //   width: Dimens.dimen_4,
        //   height: Dimens.dimen_4,
        //   decoration: const BoxDecoration(
        //     color: HBColors.blackLow,
        //     shape: BoxShape.circle,
        //   ),
        // ),
        // SizedBox(width: Dimens.dimen_8),
        // Expanded(
        //   child: HBTextView(
        //     data: 'lorem ipsum',
        //     style: TextStyles.getBodyB3Style(),
        //     textColor: HBColors.blackLow,
        //     maxLines: 1,
        //     textOverflow: TextOverflow.ellipsis,
        //   ),
        // ),
      ],
    );
  }

  String get _groupTitle {
    switch (ranking.groupBy) {
      case 'cafeteria':
        return 'Cafeterias';
      case 'site_manager':
        return 'Site Managers';
      case 'area_manager':
        return 'Area Managers';
      default:
        return ranking.groupBy
            .split('_')
            .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
            .join(' ');
    }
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

  Widget _buildTableHeader() {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          Dimens.dimen_12,
          Dimens.dimen_12,
          Dimens.dimen_12,
          Dimens.dimen_8,
        ),
        child: Row(
          children: [
            SizedBox(
              width: Dimens.dimen_24,
              child: HBTextView(
                data: '#',
                style: TextStyles.getBodyB5Style(),
                textColor: HBColors.blackHigh,
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: Dimens.dimen_8),
                child: HBTextView(
                  data: _label('name', 'Name'),
                  style: TextStyles.getBodyB5Style(),
                  textColor: HBColors.blackHigh,
                ),
              ),
            ),
            _sortableHeader(_label('attendance_pct', 'Attendance'), 'attendance'),
            SizedBox(width: Dimens.dimen_8),
            _sortableHeader(_label('punctuality_pct', 'Punctuality'),'punctuality'),
          ],
        ),
      );
  }

  Widget _sortableHeader(String label, String metric) {
      return SizedBox(
        width: Dimens.dimen_60,
        child: HbGestureDetector(
          onTap: () => onSortChanged(metric),
          child: HBTextView(
            data: label,
            textAlignment: TextAlign.right,
            style: TextStyles.getBodyB5Style(),
            textColor: HBColors.blackHigh,
            maxLines: 1,
            textOverflow: TextOverflow.ellipsis,
          ),
        ),
      );
  }

  Widget _buildTableRow(int index, AttendanceBreakdownRow row) {
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_12,
          vertical: Dimens.dimen_10,
        ),
        child: Row(
          children: [
            SizedBox(
              width: Dimens.dimen_24,
              child: HBTextView(
                data: '${index + 1}.',
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackHigh,
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: Dimens.dimen_8),
                child: HBTextView(
                  data: row.name == null || row.name!.trim().isEmpty
                      ? '--'
                      : row.name!,
                  style: TextStyles.getBodyB3Style(),
                  textColor: HBColors.blackHigh,
                  textOverflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
            SizedBox(
              width: Dimens.dimen_60,
              child: HBTextView(
                data: '${_formatPercent(row.attendancePct)}%',
                textAlignment: TextAlign.right,
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackLow,
                maxLines: 1,
              ),
            ),
            SizedBox(width: Dimens.dimen_16),
            SizedBox(
              width: Dimens.dimen_60,
              child: HBTextView(
                data: row.punctualityPct == null
                    ? '--'
                    : '${_formatPercent(row.punctualityPct!)}%',
                textAlignment: TextAlign.right,
                style: TextStyles.getBodyB2Style(),
                textColor: HBColors.blackHigh,
                maxLines: 1,
              ),
            ),
          ],
        ),
      );
  }

  String _label(String key, String fallback) =>
      ranking.labels[key]?.toString() ?? fallback;

  String _formatPercent(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';

  Widget _buildBucketSelector() {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_4),
      decoration: BoxDecoration(
        color: HBColors.primaryBackground,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(child: _buildBucketOption('Top 10', true)),
          Expanded(child: _buildBucketOption('Bottom 10', false)),
        ],
      ),
    );
  }

  Widget _buildBucketOption(String label, bool isTop10) {
    final selected = _showTop10 == isTop10;
    return HbGestureDetector(
      onTap: () {
        if (!selected) onBucketChanged(isTop10 ? 'top' : 'bottom');
      },
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: Dimens.dimen_8),
        decoration: BoxDecoration(
          color:
              selected ? HBColors.purpleSecondary : HBColors.primaryBackground,
          border: Border.all(
            color:
                selected ? HBColors.purplePrimary : HBColors.primaryBackground,
          ),
          borderRadius: BorderRadius.circular(Dimens.dimen_24),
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
                  color: HBColors.secondaryBackground,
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
                style: TextStyles.getBodyB6Style(),
                textColor: HBColors.blackLow,
              ),
            ),
          ],
        ),
     
    );
  }
}
