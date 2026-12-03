import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../utils/feature_images.dart';
import '../model/operations_summary.dart';
import 'metric_panel.dart';
import 'mobile/compact_metric_panel.dart';
import 'mobile/rating_strip.dart';
import 'rating_panel.dart';
import 'titled_panel.dart';

/// The average rating, attendance and checklist panels, with a note under
/// them. [compact] is the phone layout.
class OperationsSummarySection extends StatelessWidget {
  final OperationsSummary summary;
  final bool compact;

  const OperationsSummarySection({
    super.key,
    required this.summary,
    this.compact = false,
  });

  /// Below this width the panels stack vertically.
  static const double _wideLayoutMinWidth = 900;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (compact)
          _buildCompactLayout()
        else
          LayoutBuilder(
            builder: (context, constraints) =>
                constraints.maxWidth >= _wideLayoutMinWidth
                    ? _buildWideLayout()
                    : _buildNarrowLayout(),
          ),
        SizedBox(height: Dimens.dimen_12),
        _buildNote(context),
      ],
    );
  }

  Widget _buildCompactLayout() {
    final strings = inject<StringManager>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TitledPanel(
          iconPath: FeatureImages.ratingActive,
          title: strings.getText(key: 'average_cafe_rating'),
          compact: true,
          child: RatingStrip(rating: summary.averageRating),
        ),
        SizedBox(height: Dimens.dimen_36),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TitledPanel(
                iconPath: FeatureImages.attendanceActive,
                title: strings.getText(key: 'cafe_attendance'),
                compact: true,
                child: CompactMetricPanel(metrics: _attendanceMetrics()),
              ),
            ),
            SizedBox(width: Dimens.dimen_8),
            Expanded(
              child: TitledPanel(
                iconPath: FeatureImages.checklistActive,
                title: strings.getText(key: 'checklist_title'),
                compact: true,
                child: CompactMetricPanel(metrics: _checklistMetrics()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The rating panel takes a third of the width; attendance and checklist
  /// share the rest.
  Widget _buildWideLayout() {
    final gap = SizedBox(width: Dimens.dimen_20);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildRatingPanel()),
        gap,
        Expanded(
          flex: 2,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildAttendancePanel()),
              gap,
              Expanded(child: _buildChecklistPanel()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout() {
    final gap = SizedBox(height: Dimens.dimen_20);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRatingPanel(),
        gap,
        _buildAttendancePanel(),
        gap,
        _buildChecklistPanel(),
      ],
    );
  }

  Widget _buildRatingPanel() {
    return TitledPanel(
      iconPath: FeatureImages.ratingActive,
      title: inject<StringManager>().getText(key: 'average_cafe_rating'),
      child: RatingPanel(rating: summary.averageRating),
    );
  }

  Widget _buildAttendancePanel() {
    return TitledPanel(
      iconPath: FeatureImages.attendanceActive,
      title: inject<StringManager>().getText(key: 'cafe_attendance'),
      child: MetricPanel(metrics: _attendanceMetrics()),
    );
  }

  Widget _buildChecklistPanel() {
    return TitledPanel(
      iconPath: FeatureImages.checklistActive,
      title: inject<StringManager>().getText(key: 'checklist_title'),
      child: MetricPanel(metrics: _checklistMetrics()),
    );
  }

  List<MetricValue> _attendanceMetrics() {
    final strings = inject<StringManager>();
    return [
      MetricValue(
        label: strings.getText(key: 'sm_attendance'),
        percent: summary.smAttendancePct,
      ),
      MetricValue(
        label: strings.getText(key: 'punctuality'),
        percent: summary.punctualityPct,
      ),
    ];
  }

  List<MetricValue> _checklistMetrics() {
    final strings = inject<StringManager>();
    return [
      MetricValue(
        label: strings.getText(key: 'checklists_fill_rate'),
        percent: summary.checklistFillRatePct,
      ),
      MetricValue(
        label: strings.getText(key: 'quality_score'),
        percent: summary.checklistQualityPct,
      ),
    ];
  }

  /// The info icon and the note that dashboard data is up to the previous day.
  Widget _buildNote(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? Dimens.dimen_2 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HBImages.getLocalSVGImage(
            FeatureImages.info,
            context,
            width: Dimens.dimen_16,
            height: Dimens.dimen_16,
          ),
          SizedBox(width: compact ? Dimens.dimen_6 : Dimens.dimen_4),
          Expanded(
            child: HBTextView(
              data: inject<StringManager>().getText(key: 'ops_data_note'),
              style: compact
                  ? TextStyles.getBodyB6Style()
                  : TextStyles.getBodyB3Style(),
              textColor: HBColors.blackLow,
            ),
          ),
        ],
      ),
    );
  }
}
