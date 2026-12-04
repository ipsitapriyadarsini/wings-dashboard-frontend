import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_flutter/core/network/failure/network_failure.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dashboard/widgets/dashboard_error_tile.dart';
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
/// area managers. Each has its own request, so each shows its own placeholder
/// while it loads and its own error with a retry when it fails. [compact] is
/// the phone layout.
class AttendanceDisplayWidget extends StatelessWidget {
  /// The status the API answers with for a table it does not offer the user,
  /// e.g. the area manager table for an area manager.
  static const int _refusedStatus = 400;

  final AttendanceState state;
  final SelectedFilter selectedFilter;
  final bool compact;

  const AttendanceDisplayWidget({
    super.key,
    required this.state,
    required this.selectedFilter,
    this.compact = false,
  });

  /// Loads the top ten of every table for [filters]. [reset] drops the rows
  /// on screen first, for when the filters have changed.
  static void fetchRankings(
    AttendanceBloc bloc,
    AttendanceSummaryRequestParams filters, {
    bool reset = false,
  }) {
    for (final groupBy in AttendanceBreakdownRequestParams.groupByOptions) {
      bloc.add(
        FetchAttendanceBreakdown(
          params: AttendanceBreakdownRequestParams(
            filters: filters,
            groupBy: groupBy,
          ),
          reset: reset,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = <Widget>[];
    for (final groupBy in AttendanceBreakdownRequestParams.groupByOptions) {
      final group = _buildSection(context, groupBy);
      if (group != null) groups.add(group);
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

  /// The table of [groupBy] for the state of its request, or null when the
  /// table is left out.
  Widget? _buildSection(BuildContext context, String groupBy) {
    final failure = state.rankingFailures[groupBy];
    if (failure != null) {
      return _isRefusal(failure) ? null : _buildFailedGroup(context, groupBy);
    }

    // No rows yet: the first load, or new filters. A re-sort keeps its rows
    // on screen until the new order arrives.
    final ranking = state.rankings[groupBy];
    if (ranking == null) return _buildLoadingGroup(groupBy);

    return _buildGroup(context, ranking);
  }

  /// Whether [failure] is the API declining the table, not a failed request.
  bool _isRefusal(Failure failure) =>
      failure is NetworkFailure && failure.status == _refusedStatus;

  Widget _buildLoadingGroup(String groupBy) {
    final showNote = groupBy == 'area_manager';

    return compact
        ? AttendanceCardShimmer(showNote: showNote)
        : AttendanceTableShimmer(showNote: showNote);
  }

  /// The table's title above the error, with a retry that sends only this
  /// table's request again.
  Widget _buildFailedGroup(BuildContext context, String groupBy) {
    final (titleKey, iconPath, _) = _groupDetails(groupBy);

    return TitledPanel(
      iconPath: iconPath,
      title: inject<StringManager>().getText(key: titleKey),
      compact: compact,
      child: DashboardErrorTile(
        onRetry: () => _retry(context, groupBy),
        minHeight: compact ? Dimens.dimen_200 : Dimens.dimen_220,
      ),
    );
  }

  /// Asks again for the table of [groupBy], in the bucket and order it last
  /// had when it has been shown before.
  void _retry(BuildContext context, String groupBy) {
    final filters = AttendanceSummaryRequestParams.fromFilter(selectedFilter);
    final last = state.rankings[groupBy];

    context.read<AttendanceBloc>().add(
          FetchAttendanceBreakdown(
            params: last == null
                ? AttendanceBreakdownRequestParams(
                    filters: filters,
                    groupBy: groupBy,
                  )
                : AttendanceBreakdownRequestParams(
                    filters: filters,
                    groupBy: groupBy,
                    bucket: last.bucket,
                    sortBy: last.sortBy,
                    sortDir: last.sortDir,
                  ),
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
    final isAreaManagers = ranking.groupBy == 'area_manager';
    // On a phone the cluster sits under the name, in the same column.
    final nameHeader = strings.getText(
      key: isAreaManagers && compact ? 'name_and_cluster' : nameKey,
    );
    final note = isAreaManagers ? strings.getText(key: 'am_message') : null;

    if (compact) {
      return AttendanceCardMobile(
        ranking: ranking,
        title: title,
        iconPath: iconPath,
        nameHeader: nameHeader,
        showCluster: isAreaManagers,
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
      showCluster: isAreaManagers,
      note: note,
      onBucketChanged: onBucketChanged,
      onSortChanged: onSortChanged,
    );
  }
}
