import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../attendance/shared/widgets/summary_shimmer.dart';
import '../../checklist/widgets/section_heading.dart';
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
import '../../utils/section_bloc.dart';
import '../../utils/section_view.dart';
import '../../utils/shimmer_block.dart';
import '../api/rating_api.dart';
import '../bloc/rating_rankings_bloc.dart';
import '../bloc/rating_rankings_event.dart';
import '../bloc/rating_rankings_state.dart';
import '../model/feedback_distribution.dart';
import '../model/rating_insights.dart';
import '../widgets/avg_rating_trend_card.dart';
import '../widgets/cafe_vendor_breakdown_card.dart';
import '../widgets/feedback_breakdown_card.dart';
import '../widgets/negative_rating_breakdown.dart';
import '../widgets/rating_summary_section.dart';

/// The rating page: the summary tiles, the feedback breakdown with the rating
/// trend, the cafeteria and vendor ranking, and the negative rating
/// breakdown. Each has its own request; the four are sent together, and a
/// section whose request fails shows a retry in its own place while the
/// others carry on.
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

  /// Web tiles per row; the seven tiles take two rows.
  static const int _tilesPerRow = 4;

  /// Heights of the grey blocks shown while a section loads, close to the
  /// loaded section's own so the page does not jump.
  static const double _chartsPlaceholderHeight = 380;
  static const double _issuesPlaceholderHeight = 280;

  // No date range until the user picks one. The APIs then use yesterday,
  // which is also what the date chip shows.
  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  // One bloc per API, so each section loads and fails on its own. The
  // ranking has its own bloc, as it also reloads when its switches change.
  final SectionBloc<RatingSummary> _summary = SectionBloc();
  final SectionBloc<FeedbackDistribution> _distribution = SectionBloc();
  final SectionBloc<List<RatingIssue>> _issues = SectionBloc();
  final RatingRankingsBloc _rankingsBloc = RatingRankingsBloc();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _summary.close();
    _distribution.close();
    _issues.close();
    _rankingsBloc.close();
    super.dispose();
  }

  RatingFilters get _filters => RatingFilters.fromFilter(_selectedFilter);

  /// Sends all four requests together, for the filters on screen.
  void _load() {
    _loadSummary();
    _loadDistribution();
    _loadIssues();
    _rankingsBloc.add(LoadRankings(filters: _filters));
  }

  void _loadSummary() {
    final filters = _filters;
    _summary.load(() => RatingApi.fetchSummary(filters));
  }

  void _loadDistribution() {
    final filters = _filters;
    _distribution.load(() => RatingApi.fetchDistribution(filters));
  }

  void _loadIssues() {
    final filters = _filters;
    _issues.load(() => RatingApi.fetchIssues(filters));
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
          SectionView<RatingSummary>(
            bloc: _summary,
            onRetry: _loadSummary,
            errorMinHeight: isWeb ? Dimens.dimen_120 : Dimens.dimen_200,
            placeholder: SummaryCardsShimmer(
              itemCount: 7,
              compact: !isWeb,
              maxPerRow: _tilesPerRow,
              spanLastTile: true,
            ),
            builder: (summary) =>
                RatingSummarySection(summary: summary, compact: !isWeb),
          ),
          sectionGap,
          _buildCharts(isWeb),
          sectionGap,
          _buildIssues(isWeb),
        ],
      ),
    );
    return isWeb
        ? scroll
        : ColoredBox(color: HBColors.secondaryBackground, child: scroll);
  }

  /// The feedback breakdown, the rating trend and the cafeteria and vendor
  /// ranking. On web they share one grey frame, the first two side by side;
  /// on a phone they are three cards one under the other. The first two come
  /// from one request and the ranking from another.
  Widget _buildCharts(bool isWeb) {
    final distribution = SectionView<FeedbackDistribution>(
      bloc: _distribution,
      onRetry: _loadDistribution,
      placeholder: const ShimmerBlock(height: _chartsPlaceholderHeight),
      builder: (data) => _buildDistribution(data, isWeb),
    );

    if (!isWeb) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          distribution,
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
          distribution,
          SizedBox(height: Dimens.dimen_12),
          _buildRankings(compact: false),
        ],
      ),
    );
  }

  /// The feedback breakdown beside the rating trend, or above it on a phone
  /// and in a narrow web window.
  Widget _buildDistribution(FeedbackDistribution data, bool isWeb) {
    Widget breakdown({required bool compact}) =>
        FeedbackBreakdownCard(data: data, compact: compact);
    Widget trend({required bool compact}) =>
        AvgRatingTrendCard(distribution: data, compact: compact);

    if (!isWeb) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          breakdown(compact: true),
          SizedBox(height: Dimens.dimen_8),
          trend(compact: true),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _sideBySideMinWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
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
    );
  }

  /// The negative rating breakdown under its title, which stays while the
  /// section loads and when it fails.
  Widget _buildIssues(bool isWeb) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeading(
          title:
              inject<StringManager>().getText(key: 'negative_rating_breakdown'),
          compact: !isWeb,
        ),
        SizedBox(height: isWeb ? Dimens.dimen_12 : Dimens.dimen_8),
        SectionView<List<RatingIssue>>(
          bloc: _issues,
          onRetry: _loadIssues,
          placeholder: const ShimmerBlock(height: _issuesPlaceholderHeight),
          builder: (issues) =>
              NegativeRatingBreakdown(issues: issues, compact: !isWeb),
        ),
      ],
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
        failed: state is RankingsFailed,
        // Sends the ranking's request again, with its switches as they are.
        onRetry: () => _rankingsBloc.add(const LoadRankings()),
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
}
