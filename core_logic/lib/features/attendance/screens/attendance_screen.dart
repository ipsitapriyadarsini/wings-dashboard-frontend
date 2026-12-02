import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_logic/features/attendance/bloc/attendance_event.dart';
import 'package:core_logic/features/attendance/bloc/attendance_state.dart';
import 'package:core_logic/features/attendance/model/attendance_summary_model.dart';
import 'package:core_logic/features/attendance/model/attendance_summary_request_params.dart';
import 'package:core_logic/features/attendance/repository/attendance_repository.dart';
import 'package:core_logic/features/attendance/shared/widgets/summary_cards.dart';
import 'package:core_logic/features/attendance/widgets/attendance_display_widget.dart';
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
      create: (context) {
        final bloc = AttendanceBloc(
          repository: AttendanceSummaryRepository(),
        )..add(FetchAttendanceSummary());
        AttendanceDisplayWidget.fetchInitialRankings(bloc);
        return bloc;
      },
      child: const _AttendanceScreenContent(),
    );
  }
}

class _AttendanceScreenContent extends StatefulWidget {
  const _AttendanceScreenContent();

  @override
  State<_AttendanceScreenContent> createState() =>
      _AttendanceScreenContentState();
}

class _AttendanceScreenContentState extends State<_AttendanceScreenContent> {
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
    final StringManager _strings = inject<StringManager>();

    return BlocBuilder<AttendanceBloc, AttendanceState>(
      builder: (context, state) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: HBColors.whitePrimary,
              padding: EdgeInsets.fromLTRB(
                isWeb ? Dimens.dimen_64 : Dimens.dimen_8,
                isWeb ? Dimens.dimen_28 : Dimens.dimen_8,
                isWeb ? Dimens.dimen_64 : Dimens.dimen_8,
                isWeb ? Dimens.dimen_28 : Dimens.dimen_12,
              ),
              child: FilterHeader(
                dateLabel: _filterDateLabel,
                // selectedFilter: _selectedFilter,
                onOpenFilter: _openAttendanceFilter,
                scrollable: true,
              ),
            ),
            if (isWeb)
              Padding(
                padding: EdgeInsets.only(
                  left: isWeb ? Dimens.dimen_64 : Dimens.dimen_8,
                  right: isWeb ? Dimens.dimen_64 : Dimens.dimen_8,
                ),
                child: Divider(
                  color: HBColors.grayHigh,
                  thickness: Dimens.dimen_1,
                  height: Dimens.dimen_1,
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  color: isWeb
                      ? HBColors.primaryBackground
                      : HBColors.secondaryBackground,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWeb ? Dimens.dimen_64 : Dimens.dimen_8,
                      vertical: isWeb ? Dimens.dimen_28 : Dimens.dimen_24,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (state.summaryLoading && state.summary == null)
                          Padding(
                            padding: EdgeInsets.all(Dimens.dimen_24),
                            child: ProgressLoader.getFullScreenLoader(),
                          )
                        else if (state.summaryFailure != null &&
                            state.summary == null)
                          Padding(
                            padding: EdgeInsets.all(Dimens.dimen_24),
                            child: HBTextView(
                              data: _strings.getText(
                                  key: 'Failed to load attendance summary'),
                              style: TextStyles.getSubHeadingS1Style(),
                              textColor: HBColors.blackMedium,
                            ),
                          )
                        else ...[
                          if (state.summary != null)
                            SummaryCardsWidget(
                              items: _summaryItems(state.summary!),
                            ),
                          AttendanceDisplayWidget(
                            state: state,
                            selectedFilter: _selectedFilter,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String get _filterDateLabel {
    return FilterLauncher.dateRangeLabel(_selectedFilter);
  }

  List<SummaryCardItem> _summaryItems(AttendanceSummaryModel summary) {
    return [
      SummaryCardItem(
        title: summary.labels['total_rosters']?.toString() ?? 'No. of Rosters',
        value: summary.totalRosters.toString(),
      ),
      SummaryCardItem(
        title:
            summary.labels['sm_attendance_pct']?.toString() ?? 'SM Attendance',
        value: '${summary.smAttendancePct.toStringAsFixed(2)}%',
      ),
      SummaryCardItem(
        title: summary.labels['punctuality_pct']?.toString() ?? 'Punctuality',
        value: '${summary.punctualityPct.toStringAsFixed(2)}%',
      ),
      SummaryCardItem(
        title: summary.labels['no_show_pct']?.toString() ?? 'No Show',
        value: '${summary.noShowPct.toStringAsFixed(2)}%',
      ),
    ];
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

    AttendanceDisplayWidget.fetchRankings(context, updated);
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
