import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../utils/feature_images.dart';
import '../model/operations_summary.dart';
import 'data_note.dart';
import 'metric_panel.dart';
import 'rating_panel.dart';
import 'titled_panel.dart';

/// Dashboard section with the average rating, attendance and checklist panels
/// side by side (stacked on narrow screens), and a note on data freshness.
class OperationsSummarySection extends StatelessWidget {
  final OperationsSummary summary;

  const OperationsSummarySection({super.key, required this.summary});

  /// Below this width the panels stack vertically.
  static const double _wideLayoutMinWidth = 900;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth >= _wideLayoutMinWidth
                  ? _buildWideLayout(context)
                  : _buildNarrowLayout(context),
        ),
        SizedBox(height: Dimens.dimen_16),
        const DataNote(),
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
}
