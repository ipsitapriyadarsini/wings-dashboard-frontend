import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dashboard/widgets/metrics_tiles_display.dart';
import '../../dashboard/widgets/titled_panel.dart';
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../utils/feature_images.dart';
import '../bloc/attendance_bloc.dart';
import '../bloc/attendance_event.dart';
import '../bloc/attendance_state.dart';
import '../model/attendance_breakdown_model.dart';
import '../model/attendance_breakdown_request_params.dart';
import '../model/attendance_summary_request_params.dart';
import 'attendance_card_shimmer.dart';
import 'attendance_card_widget.dart';
import 'attendance_table_shimmer.dart';
import 'attendance_table_widget.dart';

/// The attendance tables, one under another: cafeterias, site managers and
/// area managers. [compact] is the phone layout.
class AttendanceDisplayWidget extends StatelessWidget {
  final AttendanceState state;
  final SelectedFilter selectedFilter;
  final bool compact;

  const AttendanceDisplayWidget({
    super.key,
    required this.state,
    required this.selectedFilter,
    this.compact = false,
  });

  /// Loads the top ten of every table for [filters].
  static void fetchRankings(
    AttendanceBloc bloc,
    AttendanceSummaryRequestParams filters,
  ) {
    for (final groupBy in AttendanceBreakdownRequestParams.groupByOptions) {
      bloc.add(
        FetchAttendanceBreakdown(
          params: AttendanceBreakdownRequestParams(
            filters: filters,
            groupBy: groupBy,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final allRankingsFailed =
        AttendanceBreakdownRequestParams.groupByOptions.every(
      state.rankingFailures.containsKey,
    );
    if (allRankingsFailed) return _buildMetricsTiles(context);

    final groups = <Widget>[];
    for (final groupBy in AttendanceBreakdownRequestParams.groupByOptions) {
      if (state.rankingLoadingGroups.contains(groupBy)) {
        groups.add(_buildLoadingGroup(groupBy));
      } else {
        final ranking = state.rankings[groupBy];
        if (ranking != null) groups.add(_buildGroup(context, ranking));
      }
    }
    if (groups.isEmpty) return const SizedBox.shrink();

    final gap = SizedBox(height: compact ? Dimens.dimen_36 : Dimens.dimen_56);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in groups) ...[
          gap,
          group,
        ],
      ],
    );
  }

  Widget _buildLoadingGroup(String groupBy) {
    final showNote = groupBy == 'area_manager';
    final split = state.rankings[groupBy]?.split ?? true;

    return compact
        ? AttendanceCardShimmer(split: split, showNote: showNote)
        : AttendanceTableShimmer(split: split, showNote: showNote);
  }

  Widget _buildMetricsTiles(BuildContext context) {
    final strings = inject<StringManager>();
    final gap = SizedBox(height: compact ? Dimens.dimen_36 : Dimens.dimen_56);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final groupBy
            in AttendanceBreakdownRequestParams.groupByOptions) ...[
          gap,
          _buildMetricsGroup(context, groupBy, strings),
        ],
      ],
    );
  }

  Widget _buildMetricsGroup(
    BuildContext context,
    String groupBy,
    StringManager strings,
  ) {
    final (titleKey, iconPath, _) = _groupDetails(groupBy);
    return TitledPanel(
      iconPath: iconPath,
      title: strings.getText(key: titleKey),
      compact: compact,
      child: _buildMetricsSection(context),
    );
  }

  Widget _buildMetricsSection(BuildContext context) {
    return MetricsTilesDisplay(
      compact: compact,
      onRetry: () => fetchRankings(
        context.read<AttendanceBloc>(),
        AttendanceSummaryRequestParams.fromFilter(selectedFilter),
      ),
    );
  }

  (String, String, String) _groupDetails(String groupBy) => switch (groupBy) {
        'site_manager' => (
            'site_managers',
            FeatureImages.siteManager,
            'name',
          ),
        'area_manager' => (
            'area_managers',
            FeatureImages.areaManager,
            'name',
          ),
        _ => ('cafeterias', FeatureImages.cafeteria, 'cafeteria_name'),
      };

  Widget _buildGroup(BuildContext context, AttendanceBreakdownModel ranking) {
    void fetch({String? bucket, String? sortBy, String? sortDir}) {
      context.read<AttendanceBloc>().add(
            FetchAttendanceBreakdown(
              params: AttendanceBreakdownRequestParams(
                filters:
                    AttendanceSummaryRequestParams.fromFilter(selectedFilter),
                groupBy: ranking.groupBy,
                bucket: bucket ?? ranking.bucket,
                sortBy: sortBy ?? ranking.sortBy,
                sortDir: sortDir ?? ranking.sortDir,
              ),
            ),
          );
    }

    void onBucketChanged(String bucket) => fetch(bucket: bucket);

    // Best first; tapping the column already sorted on flips its order.
    void onSortChanged(String sortBy) {
      final flip = ranking.sortBy == sortBy && ranking.sortDir == 'desc';
      fetch(sortBy: sortBy, sortDir: flip ? 'asc' : 'desc');
    }

    final strings = inject<StringManager>();
    final (titleKey, iconPath, nameKey) = _groupDetails(ranking.groupBy);
    final title = strings.getText(key: titleKey);
    final nameHeader = strings.getText(key: nameKey);
    final note = ranking.groupBy == 'area_manager'
        ? strings.getText(key: 'am_message')
        : null;

    if (compact) {
      return AttendanceCardMobile(
        ranking: ranking,
        title: title,
        iconPath: iconPath,
        nameHeader: nameHeader,
        note: note,
        onBucketChanged: onBucketChanged,
        onSortChanged: onSortChanged,
      );
    }
    return AttendanceTableWidget(
      ranking: ranking,
      title: title,
      iconPath: iconPath,
      nameHeader: nameHeader,
      note: note,
      onBucketChanged: onBucketChanged,
      onSortChanged: onSortChanged,
    );
  }
}
