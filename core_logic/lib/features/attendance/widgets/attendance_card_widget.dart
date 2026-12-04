import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../dashboard/utils/score_format.dart';
import '../../dashboard/widgets/titled_panel.dart';
import '../../utils/feature_images.dart';
import '../model/attendance_breakdown_model.dart';
import 'attendance_parts.dart';

/// One attendance table on a phone: the title above a white card holding the
/// Top / Bottom switch and up to ten rows.
class AttendanceCardMobile extends StatelessWidget {
  final AttendanceBreakdownModel ranking;
  final String title;
  final String iconPath;

  /// Heading of the name column.
  final String nameHeader;

  /// Whether each row shows, under the name, where that area manager works.
  final bool showCluster;

  /// Shown under the card, e.g. how to read the figures.
  final String? note;
  final ValueChanged<String> onBucketChanged;

  /// Called with `attendance` or `punctuality` when that heading is tapped.
  final ValueChanged<String> onSortChanged;

  const AttendanceCardMobile({
    super.key,
    required this.ranking,
    required this.title,
    required this.iconPath,
    required this.nameHeader,
    this.showCluster = false,
    this.note,
    required this.onBucketChanged,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: SectionTitle(iconPath: iconPath, title: title, compact: true),
        ),
        SizedBox(height: Dimens.dimen_8),
        Container(
          padding: EdgeInsets.all(Dimens.dimen_12),
          decoration: BoxDecoration(
            color: HBColors.whitePrimary,
            border: Border.all(color: HBColors.grayHigh),
            borderRadius: BorderRadius.circular(Dimens.dimen_24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (ranking.split) ...[
                AttendanceBucketTabs(
                  bucket: ranking.bucket,
                  onChanged: onBucketChanged,
                  expand: true,
                ),
                SizedBox(height: Dimens.dimen_8),
              ],
              if (ranking.rows.isEmpty)
                _buildEmpty()
              else
                Padding(
                  padding: EdgeInsets.all(Dimens.dimen_3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeader(),
                      for (var i = 0; i < ranking.rows.length; i++) ...[
                        SizedBox(height: Dimens.dimen_2),
                        _buildRow(i, ranking.rows[i]),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (note != null) ...[
          SizedBox(height: Dimens.dimen_8),
          _buildNote(context, note!),
        ],
      ],
    );
  }

  Widget _buildHeader() {
    final strings = inject<StringManager>();
    final style = TextStyles.getBodyB5Style();

    // Scaled down rather than cut when a heading is wider than its column.
    Widget sortable(String key, String sortBy) => HbGestureDetector(
          onTap: () => onSortChanged(sortBy),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: _text(strings.getText(key: key), style, HBColors.blackHigh),
          ),
        );

    return _buildCells(
      index: _text('#', style, HBColors.blackHigh),
      name: _text(nameHeader, style, HBColors.blackHigh),
      attendance: sortable('attendance', 'attendance'),
      punctuality: sortable('punctuality', 'punctuality'),
    );
  }

  Widget _buildRow(int index, AttendanceBreakdownRow row) {
    final style = TextStyles.getBodyB3Style();
    final name = _text(attendanceRowName(row), style, HBColors.blackHigh);
    final cluster = showCluster ? attendanceRowCluster(row) : null;

    return _buildCells(
      // The figures stay level with the name when the cluster adds a line.
      alignTop: true,
      index: _text('${index + 1}.', style, HBColors.blackHigh),
      name: cluster == null
          ? name
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                name,
                _text(cluster, TextStyles.getBodyB6Style(), HBColors.blackLow),
              ],
            ),
      attendance: _text(
        ScoreFormat.percent(row.attendancePct),
        style,
        HBColors.blackLow,
        align: TextAlign.right,
      ),
      punctuality: _text(
        ScoreFormat.percent(row.punctualityPct),
        TextStyles.getBodyB2Style(),
        HBColors.blackHigh,
        align: TextAlign.right,
      ),
    );
  }

  /// One line with the four cells in their columns.
  Widget _buildCells({
    required Widget index,
    required Widget name,
    required Widget attendance,
    required Widget punctuality,
    bool alignTop = false,
  }) {
    final gap = SizedBox(width: Dimens.dimen_8);

    return Padding(
      padding: EdgeInsets.all(Dimens.dimen_4),
      child: Row(
        crossAxisAlignment:
            alignTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          SizedBox(width: Dimens.dimen_18, child: index),
          Expanded(child: name),
          gap,
          SizedBox(width: Dimens.dimen_52, child: attendance),
          gap,
          SizedBox(width: Dimens.dimen_52, child: punctuality),
        ],
      ),
    );
  }

  Widget _text(
    String data,
    TextStyle style,
    Color color, {
    TextAlign align = TextAlign.left,
  }) {
    return HBTextView(
      data: data,
      style: style,
      textColor: color,
      textAlignment: align,
      maxLines: 1,
      textOverflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: EdgeInsets.all(Dimens.dimen_8),
      child: HBTextView(
        data: inject<StringManager>().getText(key: 'no_results'),
        style: TextStyles.getBodyB3Style(),
        textColor: HBColors.blackLow,
        textAlignment: TextAlign.center,
      ),
    );
  }

  Widget _buildNote(BuildContext context, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HBImages.getLocalSVGImage(
            FeatureImages.info,
            context,
            width: Dimens.dimen_16,
            height: Dimens.dimen_16,
          ),
          SizedBox(width: Dimens.dimen_6),
          Expanded(
            child: HBTextView(
              data: text,
              style: TextStyles.getBodyB6Style(),
              textColor: HBColors.blackLow,
            ),
          ),
        ],
      ),
    );
  }
}
