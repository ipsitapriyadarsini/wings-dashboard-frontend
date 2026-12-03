import 'package:core_flutter/core/ds_widgets/button/buttonTypeEnum/hb_button_type.dart';
import 'package:core_flutter/core/ds_widgets/button/widget/hb_button.dart';
import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../filters/model/filter_date_range.dart';
import '../../filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/utils/date_range_menu.dart';
import '../../filters/utils/filter_launcher.dart';
import '../../filters/utils/filter_presets.dart';
import '../../filters/widgets/filter_header.dart';
import '../../utils/app_utils.dart';
import '../api/rating_api.dart';
import '../bloc/rating_bloc.dart';
import '../bloc/rating_event.dart';
import '../bloc/rating_rankings_bloc.dart';
import '../bloc/rating_rankings_event.dart';
import '../bloc/rating_rankings_state.dart';
import '../bloc/rating_state.dart';
import '../widgets/avg_rating_trend_card.dart';
import '../widgets/cafe_vendor_breakdown_card.dart';
import '../widgets/feedback_breakdown_card.dart';
import '../widgets/negative_rating_breakdown.dart';
import '../widgets/rating_summary_section.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  /// The two charts sit side by side from this content width; below it they
  /// stack, as on a phone.
  static const double _sideBySideMinWidth = 760;

  /// Width of the feedback breakdown card when it sits beside the trend.
  static const double _breakdownCardWidth = 344;

  // No date range until the user picks one. The APIs then use yesterday,
  // which is also what the date chip shows.
  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  final RatingBloc _ratingBloc = RatingBloc();
  final RatingRankingsBloc _rankingsBloc = RatingRankingsBloc();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ratingBloc.close();
    _rankingsBloc.close();
    super.dispose();
  }

  void _load() {
    final filters = RatingFilters.fromFilter(_selectedFilter);
    _ratingBloc.add(RefreshRating(filters));
    _rankingsBloc.add(LoadRankings(filters: filters));
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilterHeader(
          scrollable: !isWeb,
          dateLabel: DateRangeMenu.label(_selectedFilter),
          selectedFilter: _selectedFilter,
          onPickDate: _pickDate,
          onOpenFilter: _openFilter,
          padding: isWeb
              ? EdgeInsets.only(
                  top: Dimens.dimen_24,
                  bottom: Dimens.dimen_28,
                )
              : EdgeInsets.fromLTRB(
                  Dimens.dimen_16,
                  Dimens.dimen_8,
                  Dimens.dimen_16,
                  Dimens.dimen_12,
                ),
        ),
        Separator(
          separatorType: SeparatorType.single,
          separatorColor:
              isWeb ? HBColors.grayHigh : HBColors.purpleAccentPrimary,
        ),
        Expanded(child: _buildBody(isWeb)),
      ],
    );
  }

  Widget _buildBody(bool isWeb) {
    return BlocBuilder<RatingBloc, RatingState>(
      bloc: _ratingBloc,
      builder: (context, state) {
        switch (state) {
          case RatingInitial():
          case RatingLoading():
            return Center(child: ProgressLoader.getFullScreenLoader());
          case RatingError():
            return _buildError();
          case RatingLoaded():
            return _buildLoaded(state, isWeb);
        }
      },
    );
  }

  Widget _buildLoaded(RatingLoaded data, bool isWeb) {
    final sectionGap =
        SizedBox(height: isWeb ? Dimens.dimen_56 : Dimens.dimen_36);

    final scroll = SingleChildScrollView(
      padding: isWeb
          ? EdgeInsets.only(
              top: Dimens.dimen_28,
              bottom: Dimens.dimen_200,
            )
          : EdgeInsets.fromLTRB(
              Dimens.dimen_8,
              Dimens.dimen_24,
              Dimens.dimen_8,
              Dimens.dimen_24,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RatingSummarySection(summary: data.summary, compact: !isWeb),
          sectionGap,
          _buildCharts(data, isWeb),
          sectionGap,
          NegativeRatingBreakdown(issues: data.issues, compact: !isWeb),
        ],
      ),
    );
    return isWeb
        ? scroll
        : ColoredBox(color: HBColors.secondaryBackground, child: scroll);
  }

  /// The feedback breakdown, the rating trend and the cafeteria and vendor
  /// ranking. On web they share one grey frame, the first two side by side;
  /// on a phone they are three cards one under the other.
  Widget _buildCharts(RatingLoaded data, bool isWeb) {
    Widget breakdown({required bool compact}) =>
        FeedbackBreakdownCard(data: data.distribution, compact: compact);
    Widget trend({required bool compact}) =>
        AvgRatingTrendCard(distribution: data.distribution, compact: compact);

    if (!isWeb) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          breakdown(compact: true),
          SizedBox(height: Dimens.dimen_8),
          trend(compact: true),
          SizedBox(height: Dimens.dimen_8),
          _buildRankings(compact: true),
        ],
      );
    }

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_12),
      decoration: BoxDecoration(
        color: HBColors.secondaryBackground,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              // A narrow web window stacks the two charts too.
              if (constraints.maxWidth < _sideBySideMinWidth) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    breakdown(compact: false),
                    SizedBox(height: Dimens.dimen_12),
                    trend(compact: false),
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: Dimens.getAdjustedDimen(_breakdownCardWidth),
                      child: breakdown(compact: false),
                    ),
                    SizedBox(width: Dimens.dimen_12),
                    Expanded(child: trend(compact: false)),
                  ],
                ),
              );
            },
          ),
          SizedBox(height: Dimens.dimen_12),
          _buildRankings(compact: false),
        ],
      ),
    );
  }

  /// The cafeteria and vendor ranking, which reloads on its own when one of
  /// its switches changes.
  Widget _buildRankings({required bool compact}) {
    return BlocBuilder<RatingRankingsBloc, RatingRankingsState>(
      bloc: _rankingsBloc,
      builder: (context, state) => CafeVendorBreakdownCard(
        rows: state is RankingsLoaded ? state.rows : const [],
        loading: state is RankingsLoading,
        byCafeteria: state.byCafeteria,
        showTop: state.showTop,
        showTopBottom: state.hasBottom,
        compact: compact,
        onGroupChanged: (byCafeteria) =>
            _rankingsBloc.add(LoadRankings(byCafeteria: byCafeteria)),
        onTopChanged: (showTop) =>
            _rankingsBloc.add(LoadRankings(showTop: showTop)),
      ),
    );
  }

  Future<void> _openFilter([ListType? initialType]) async {
    final updated = await FilterLauncher.open(
      context,
      filters: FilterPresets.location(),
      selectedFilter: _selectedFilter,
      screen: filter_enums.Screen.rating,
      dateRange: _dateRange,
      initialType: initialType,
    );
    if (updated != null && mounted) {
      setState(() => _selectedFilter = updated);
      _load();
    }
  }

  /// Opens the menu of date ranges under the date chip.
  Future<void> _pickDate(BuildContext chipContext) async {
    final updated = await DateRangeMenu.pick(chipContext, _selectedFilter);
    if (updated != null && mounted) {
      setState(() => _selectedFilter = updated);
      _load();
    }
  }

  Widget _buildError() {
    final strings = inject<StringManager>();
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Dimens.dimen_24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HBTextView(
              data: strings.getText(key: 'something_went_wrong'),
              style: TextStyles.getHeadingH4Style(),
              textColor: HBColors.blackHigh,
              textAlignment: TextAlign.center,
            ),
            SizedBox(height: Dimens.dimen_16),
            HBButton(
              buttonType: ButtonType.primary,
              buttonState: ButtonState.defaultState,
              buttonSize: ButtonSize.half,
              onPressed: _load,
              label: strings.getText(key: 'retry'),
            ),
          ],
        ),
      ),
    );
  }
}
