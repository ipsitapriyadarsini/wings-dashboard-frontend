import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_logic/features/attendance/bloc/attendance_bloc.dart';
import 'package:core_logic/features/attendance/bloc/attendance_event.dart';
import 'package:core_logic/features/attendance/bloc/attendance_state.dart';
import 'package:core_logic/features/attendance/model/attendance_breakdown_request_params.dart';
import 'package:core_logic/features/filters/screen/filter_home_screen/model/models.dart';
import 'package:core_logic/features/filters/screen/multi_selection_filter/model/list_data_types.dart';
import 'package:core_logic/features/filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import 'package:core_logic/features/utils/app_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'attendance_card_widget.dart';
import 'attendance_table_widget.dart';

class AttendanceDisplayWidget extends StatelessWidget {
  final AttendanceState state;
  final SelectedFilter selectedFilter;

  const AttendanceDisplayWidget({
    super.key,
    required this.state,
    required this.selectedFilter,
  });

  static const String _defaultDateFilter = 'last_month';

  static void fetchRankings(
    BuildContext context,
    SelectedFilter selectedFilter,
  ) {
    fetchRankingsForBloc(context.read<AttendanceBloc>(), selectedFilter);
  }

  static void fetchInitialRankings(AttendanceBloc bloc) {
    fetchRankingsForBloc(
      bloc,
      SelectedFilter(
        dateRangeSelected: [],
        optionsSelected: {},
        filterUpdatedByUser: false,
        responseObject: null,
        selectedDateFilterKey: _defaultDateFilter,
      ),
    );
  }

  static void fetchRankingsForBloc(
    AttendanceBloc bloc,
    SelectedFilter selectedFilter,
  ) {
    for (final groupBy in AttendanceBreakdownRequestParams.groupByOptions) {
      bloc.add(
        FetchAttendanceBreakdown(
          params: requestParams(selectedFilter, groupBy: groupBy),
        ),
      );
    }
  }

  static AttendanceBreakdownRequestParams requestParams(
    SelectedFilter filter, {
    required String groupBy,
    String bucket = 'top',
    String sortBy = 'attendance',
    String sortDir = 'asc',
  }) {
    final selected = filter.optionsSelected;
    return AttendanceBreakdownRequestParams(
      dateFilter: filter.selectedDateFilterKey ?? _defaultDateFilter,
      cityIds: _selectedIds<CityForFilter>(
        selected[ListType.city],
        (city) => city.id,
      ),
      companyIds: _selectedIds<CompanyForFilter>(
        selected[ListType.company],
        (company) => company.id,
      ),
      locationIds: _selectedIds<LocationForFilter>(
        selected[ListType.cafe],
        (location) => location.id,
      ),
      groupBy: groupBy,
      bucket: bucket,
      sortBy: sortBy,
      sortDir: sortDir,
    );
  }

  static List<String> _selectedIds<T>(
    Map<Object, bool>? options,
    String Function(T value) idOf,
  ) {
    return options?.entries
            .where((entry) => entry.value)
            .map((entry) => entry.key)
            .whereType<T>()
            .map(idOf)
            .toList() ??
        const [];
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);
    final groups = isWeb
        ? AttendanceBreakdownRequestParams.groupByOptions
        : const ['cafeteria', 'site_manager', 'area_manager'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final groupBy in groups) ...[
          _buildGroup(context, groupBy, isWeb),
        ],
      ],
    );
  }

  Widget _buildGroup(BuildContext context, String groupBy, bool isWeb) {
    final ranking = state.rankings[groupBy];
    if (ranking == null) {
      if (state.rankingLoadingGroups.contains(groupBy)) {
        return Padding(
          padding: EdgeInsets.all(Dimens.dimen_24),
          child: ProgressLoader.getFullScreenLoader(),
        );
      }
      return const SizedBox.shrink();
    }

    void fetch({
      String? bucket,
      String? sortBy,
      String? sortDir,
    }) {
      context.read<AttendanceBloc>().add(
            FetchAttendanceBreakdown(
              params: requestParams(
                selectedFilter,
                groupBy: ranking.groupBy,
                bucket: bucket ?? ranking.bucket,
                sortBy: sortBy ?? ranking.sortBy,
                sortDir: sortDir ?? ranking.sortDir,
              ),
            ),
          );
    }

    final onBucketChanged = (String bucket) => fetch(bucket: bucket);
    final onSortChanged = (String sortBy) {
      final sortDir =
          ranking.sortBy == sortBy && ranking.sortDir == 'asc' ? 'desc' : 'asc';
      fetch(sortBy: sortBy, sortDir: sortDir);
    };

    if (isWeb) {
      return AttendanceTableWidget(
        ranking: ranking,
        title: _webGroupTitle(ranking.groupBy),
        onBucketChanged: onBucketChanged,
        onSortChanged: onSortChanged,
      );
    }
    return AttendanceCardMobile(
      ranking: ranking,
      onBucketChanged: onBucketChanged,
      onSortChanged: onSortChanged,
    );
  }

  String _webGroupTitle(String groupBy) {
    final StringManager _strings = inject<StringManager>();
    switch (groupBy) {
      case 'cafeteria':
        return _strings.getText(key: 'cafeterias');
      case 'site_manager':
        return _strings.getText(key: 'site_managers');
      case 'area_manager':
        return _strings.getText(key: 'area_managers');
      default:
        return groupBy
            .split('_')
            .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
            .join(' ');
    }
  }
}
