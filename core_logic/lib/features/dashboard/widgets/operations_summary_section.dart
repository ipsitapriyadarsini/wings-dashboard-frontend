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
                    ? _buildWideLayout(context)
                    : _buildNarrowLayout(context),
          ),
        SizedBox(height: compact ? Dimens.dimen_12 : Dimens.dimen_16),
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
        RatingStrip(rating: summary.averageRating),
        SizedBox(height: Dimens.dimen_24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CompactMetricPanel(
                iconPath: FeatureImages.attendanceActive,
                title: strings.getText(key: 'cafe_attendance'),
                metrics: summary.attendance,
              ),
            ),
            SizedBox(width: Dimens.dimen_12),
            Expanded(
              child: CompactMetricPanel(
                iconPath: FeatureImages.checklistActive,
                title: strings.getText(key: 'checklist_title'),
                metrics: summary.checklist,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    final gap = SizedBox(width: Dimens.dimen_24);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildRatingPanel(context)),
        gap,
        Expanded(child: _buildAttendancePanel(context)),
        gap,
        Expanded(child: _buildChecklistPanel(context)),
      ],
    );
  }

  Widget _buildNarrowLayout(BuildContext context) {
    final gap = SizedBox(height: Dimens.dimen_24);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRatingPanel(context),
        gap,
        _buildAttendancePanel(context),
        gap,
        _buildChecklistPanel(context),
      ],
    );
  }

  Widget _buildRatingPanel(BuildContext context) {
    return TitledPanel(
      icon: _icon(context, FeatureImages.ratingActive),
      title: inject<StringManager>().getText(key: 'average_cafe_rating'),
      child: RatingPanel(rating: summary.averageRating),
    );
  }

  Widget _buildAttendancePanel(BuildContext context) {
    return TitledPanel(
      icon: _icon(context, FeatureImages.attendanceActive),
      title: inject<StringManager>().getText(key: 'cafe_attendance'),
      child: MetricPanel(metrics: summary.attendance),
    );
  }

  Widget _buildChecklistPanel(BuildContext context) {
    return TitledPanel(
      icon: _icon(context, FeatureImages.checklistActive),
      title: inject<StringManager>().getText(key: 'checklist_title'),
      child: MetricPanel(metrics: summary.checklist),
    );
  }

  Widget _icon(BuildContext context, String path) {
    return HBImages.getLocalSVGImage(
      path,
      context,
      width: Dimens.dimen_28,
      height: Dimens.dimen_28,
    );
  }

  /// The info icon and the note that dashboard data is up to the previous day.
  Widget _buildNote(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HBImages.getLocalSVGImage(
          FeatureImages.info,
          context,
          width: Dimens.dimen_16,
          height: Dimens.dimen_16,
        ),
        SizedBox(width: Dimens.dimen_8),
        Expanded(
          child: HBTextView(
            data: inject<StringManager>().getText(key: 'ops_data_note'),
            style: TextStyles.getBodyB3Style(),
            textColor: HBColors.blackLow,
          ),
        ),
      ],
    );
  }
}
