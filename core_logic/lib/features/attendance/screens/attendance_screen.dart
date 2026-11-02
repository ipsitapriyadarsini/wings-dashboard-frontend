
import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_logic/features/attendance/bloc/attendance_event.dart';
import 'package:core_logic/features/attendance/bloc/attendance_state.dart';
import 'package:core_logic/features/attendance/model/attendance_breakdown_request_params.dart';
import 'package:core_logic/features/attendance/model/attendance_summary_request_params.dart';
import 'package:core_logic/features/attendance/repository/attendance_repository.dart';
import 'package:core_logic/features/attendance/shared/widgets/summary_cards.dart';
import 'package:core_logic/features/attendance/widgets/attendance_table_widget.dart';
import 'package:core_logic/features/filters/model/filter_date_range.dart';
import 'package:core_logic/features/filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import 'package:core_logic/features/filters/screen/filter_home_screen/model/models.dart';
import 'package:core_logic/features/filters/screen/multi_selection_filter/model/list_data_types.dart';
import 'package:core_logic/features/filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import 'package:core_logic/features/filters/utils/filter_launcher.dart';
import 'package:core_logic/features/filters/utils/filter_presets.dart';
import 'package:core_logic/features/filters/widgets/filter_header.dart';
import 'package:core_logic/features/utils/app_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/attendance_bloc.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AttendanceBloc(
        repository: AttendanceSummaryRepository(),
      )
        ..add(FetchAttendanceSummary())
        ..add(FetchAttendanceBreakdown()),
      child: const _AttendanceScreenContent(),
    );
  }
}

class _AttendanceScreenContent extends StatefulWidget {
  const _AttendanceScreenContent({super.key});

  @override
  State<_AttendanceScreenContent> createState() =>
      _AttendanceScreenContentState();
}

class _AttendanceScreenContentState
    extends State<_AttendanceScreenContent> {
  static const String _defaultDateFilter = 'last_month';

  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
    selectedDateFilterKey: _defaultDateFilter,
  );

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);

    return BlocBuilder<AttendanceBloc, AttendanceState>(
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWeb ? Dimens.dimen_64 : Dimens.dimen_8,
            vertical: Dimens.dimen_24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilterHeader(
                dateLabel: _filterDateLabel,
                selectedFilter: _selectedFilter,
                onOpenFilter: _openAttendanceFilter,
                scrollable: true,
              ),

              if (isWeb) ...[
                SizedBox(height: Dimens.dimen_28),
                Divider(
                  color: HBColors.grayHigh,
                  thickness: Dimens.dimen_1,
                  height: Dimens.dimen_1,
                ),
              ],

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: Dimens.dimen_28),

                      if (state.summaryLoading && state.summary == null)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: ProgressLoader.getFullScreenLoader(),
                        )
                      else if (state.summaryFailure != null &&
                          state.summary == null)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text('Failed to load attendance summary'),
                        )
                      else ...[
                        const SummaryCardsWidget(),
                        SizedBox(height: Dimens.dimen_56),

                        if (state.ranking == null && state.rankingLoading)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(),
                          )
                        else if (state.rankingFailure != null &&
                            state.ranking == null)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Text('Failed to load attendance ranking'),
                          )
                        else if (state.ranking != null)
                          AttendanceTableWidget(
                            ranking: state.ranking!,
                            onBucketChanged: (bucket) {
                              context.read<AttendanceBloc>().add(
                                    FetchAttendanceBreakdown(
                                      params: _rankingRequestParams(
                                        _selectedFilter,
                                        bucket: bucket,
                                        sortBy: state.ranking!.sortBy,
                                        sortDir: state.ranking!.sortDir,
                                      ),
                                    ),
                                  );
                            },
                            onSortChanged: (sortBy) {
                              final current = state.ranking!;

                              final sortDir =
                                  current.sortBy == sortBy &&
                                          current.sortDir == 'asc'
                                      ? 'desc'
                                      : 'asc';

                              context.read<AttendanceBloc>().add(
                                    FetchAttendanceBreakdown(
                                      params: _rankingRequestParams(
                                        _selectedFilter,
                                        bucket: current.bucket,
                                        sortBy: sortBy,
                                        sortDir: sortDir,
                                      ),
                                    ),
                                  );
                            },
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String get _filterDateLabel {
    return FilterLauncher.dateRangeLabel(_selectedFilter);
  }

  Future<void> _openAttendanceFilter([
    ListType? initialType,
  ]) async {
    final updated = await FilterLauncher.open(
      context,
      filters: FilterPresets.dateAndLocation(),
      selectedFilter: _selectedFilter,
      screen: filter_enums.Screen.dashboard,
      dateRange: _dateRange,
      initialType: initialType,
    );

    if (updated == null || !mounted) return;

    setState(() => _selectedFilter = updated);

    context.read<AttendanceBloc>().add(
          FetchAttendanceSummary(
            params: _requestParams(updated),
          ),
        );

    context.read<AttendanceBloc>().add(
          FetchAttendanceBreakdown(
            params: _rankingRequestParams(updated),
          ),
        );
  }

  AttendanceSummaryRequestParams _requestParams(
    SelectedFilter filter,
  ) {
    final selected = filter.optionsSelected;

    return AttendanceSummaryRequestParams(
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
    );
  }

  AttendanceBreakdownRequestParams _rankingRequestParams(
  SelectedFilter filter, {
  String? bucket,
  String? sortBy,
  String? sortDir,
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
    bucket: bucket ?? 'top',
    sortBy: sortBy ?? 'attendance',
    sortDir: sortDir ?? 'asc',
  );
}

  List<String> _selectedIds<T>(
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
}
