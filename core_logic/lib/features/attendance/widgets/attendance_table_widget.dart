import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../../base_widget/selectable_on_web.dart';
import '../../dashboard/utils/score_format.dart';
import '../../dashboard/widgets/panel_frame.dart';
import '../../dashboard/widgets/titled_panel.dart';
import '../../utils/feature_images.dart';
import '../model/attendance_breakdown_model.dart';
import 'attendance_parts.dart';

/// One attendance table on web: the title and the Top / Bottom switch above
/// a framed table of up to ten rows.
class AttendanceTableWidget extends StatelessWidget {
  /// Widths of the name and cluster columns in the design, as their shares
  /// of the room the two have together.
  static const int _nameFlex = 200;
  static const int _clusterFlex = 428;

  final AttendanceBreakdownModel ranking;
  final String title;
  final String iconPath;

  /// Heading of the name column.
  final String nameHeader;

  /// Whether a Cluster column follows the name: where each area manager
  /// works.
  final bool showCluster;

  /// Shown between the title and the table, e.g. how to read the figures.
  final String? note;
  final ValueChanged<String> onBucketChanged;

  /// Called with `attendance` or `punctuality` when that heading is tapped.
  final ValueChanged<String> onSortChanged;

  const AttendanceTableWidget({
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
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: SectionTitle(iconPath: iconPath, title: title),
              ),
            ),
            if (ranking.split) ...[
              SizedBox(width: Dimens.dimen_12),
              AttendanceBucketTabs(
                bucket: ranking.bucket,
                onChanged: onBucketChanged,
              ),
            ],
          ],
        ),
        if (note != null) ...[
          SizedBox(height: Dimens.dimen_12),
          _buildNote(context, note!),
        ],
        SizedBox(height: Dimens.dimen_12),
        PanelFrame(
          child: ranking.rows.isEmpty
              ? _buildEmpty()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(),
                    SelectableOnWeb(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < ranking.rows.length; i++)
                            _buildRow(i, ranking.rows[i]),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    final strings = inject<StringManager>();
    final style = TextStyles.getSubHeadingS2Style();

    Widget sortable(String key, String sortBy) => HbGestureDetector(
          onTap: () => onSortChanged(sortBy),
          child: _text(strings.getText(key: key), style, HBColors.blackHigh,
              align: TextAlign.right),
        );

    return _buildCells(
      index: _text('#', style, HBColors.blackHigh),
      name: _text(nameHeader, style, HBColors.blackHigh),
      cluster: showCluster
          ? _text(strings.getText(key: 'cluster'), style, HBColors.blackHigh)
          : null,
      attendance: sortable('attendance', 'attendance'),
      punctuality: sortable('punctuality', 'punctuality'),
    );
  }

  Widget _buildRow(int index, AttendanceBreakdownRow row) {
    final style = TextStyles.getSubHeadingS3Style();

    return _buildCells(
      // Grey and white rows alternate, starting with grey.
      color: index.isEven ? HBColors.secondaryBackground : null,
      index: _text('${index + 1}.', style, HBColors.blackMedium),
      name: _text(attendanceRowName(row), style, HBColors.blackMedium,
          maxLines: 2),
      cluster: showCluster
          ? _text(
              attendanceRowCluster(row) ?? '—',
              style,
              HBColors.blackMedium,
              maxLines: 2,
            )
          : null,
      attendance: _text(
        ScoreFormat.percent(row.attendancePct),
        style,
        HBColors.blackMedium,
        align: TextAlign.right,
      ),
      punctuality: _text(
        ScoreFormat.percent(row.punctualityPct),
        TextStyles.getSubHeadingS2Style(),
        HBColors.blackHigh,
        align: TextAlign.right,
      ),
    );
  }

  /// One table line with its cells in their columns. With a [cluster] cell
  /// the name and the cluster share the room in the design's proportions, so
  /// neither is squeezed out on a narrow window.
  Widget _buildCells({
    required Widget index,
    required Widget name,
    Widget? cluster,
    required Widget attendance,
    required Widget punctuality,
    Color? color,
  }) {
    final gap = SizedBox(width: Dimens.dimen_36);

    return Container(
      color: color,
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_16,
        vertical: Dimens.dimen_12,
      ),
      child: Row(
        children: [
          SizedBox(width: Dimens.dimen_24, child: index),
          gap,
          if (cluster == null)
            Expanded(child: name)
          else ...[
            Expanded(flex: _nameFlex, child: name),
            gap,
            Expanded(flex: _clusterFlex, child: cluster),
          ],
          gap,
          SizedBox(width: Dimens.dimen_100, child: attendance),
          gap,
          SizedBox(width: Dimens.dimen_100, child: punctuality),
        ],
      ),
    );
  }

  Widget _text(
    String data,
    TextStyle style,
    Color color, {
    TextAlign align = TextAlign.left,
    int maxLines = 1,
  }) {
    return HBTextView(
      data: data,
      style: style,
      textColor: color,
      textAlignment: align,
      maxLines: maxLines,
      textOverflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: EdgeInsets.all(Dimens.dimen_16),
      child: HBTextView(
        data: inject<StringManager>().getText(key: 'no_results'),
        style: TextStyles.getSubHeadingS3Style(),
        textColor: HBColors.blackMedium,
      ),
    );
  }

  Widget _buildNote(BuildContext context, String text) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_12,
        vertical: Dimens.dimen_8,
      ),
      decoration: BoxDecoration(
        color: HBColors.purpleSecondary,
        borderRadius: BorderRadius.circular(Dimens.dimen_8),
      ),
      child: Row(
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
              data: text,
              style: TextStyles.getBodyB3Style(),
              textColor: HBColors.blackHigh,
            ),
          ),
        ],
      ),
    );
  }
}
