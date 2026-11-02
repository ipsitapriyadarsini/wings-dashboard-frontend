import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../utility/hb_router.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/widgets/filter_header.dart';
import '../api/insights_api.dart';
import '../model/insight_item.dart';
import '../model/insights_page.dart';
import '../model/operations_summary.dart';
import '../model/scorecard_summary.dart';
import '../widgets/mobile/mobile_insights_list.dart';
import '../widgets/mobile/ranked_cafeterias_tabs_card.dart';
import '../widgets/operations_summary_section.dart';
import '../widgets/score_trend_card.dart';

/// The dashboard on a phone: one scrolling column of cards. The insights list
/// at the bottom loads a page at a time as the user scrolls towards its end.
class MobileDashboardView extends StatefulWidget {
  final ScorecardSummary scorecardSummary;
  final OperationsSummary operationsSummary;

  /// API key of the applied date range; the insights are loaded for it.
  final String dateFilter;

  /// The label of the applied date range, shown on the date chip.
  final String dateLabel;
  final SelectedFilter selectedFilter;

  /// Opens the filter screen; see [FilterHeader].
  final void Function(ListType? initialType) onOpenFilter;

  const MobileDashboardView({
    super.key,
    required this.scorecardSummary,
    required this.operationsSummary,
    required this.dateFilter,
    required this.dateLabel,
    required this.selectedFilter,
    required this.onOpenFilter,
  });

  @override
  State<MobileDashboardView> createState() => _MobileDashboardViewState();
}

class _MobileDashboardViewState extends State<MobileDashboardView> {
  static const int _pageSize = 10;

  /// Start loading the next page when this close to the end of the scroll.
  static const double _loadMoreThreshold = 300;

  // Placeholders until the API provides the score's grade and next update.
  static const String _grade = 'A+';
  static const String _nextUpdateTime = '02:00 PM';

  final ScrollController _scrollController = ScrollController();
  final List<InsightItem> _insights = [];

  /// The selected gap type; null means all.
  InsightType? _selectedType;
  int _nextPage = 0;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  bool _loadFailed = false;

  /// Insights per gap type and in total, from the latest response.
  Map<InsightType, int> _countsByType = const {};
  int _totalCount = 0;

  /// Bumped whenever the filter changes, so a response for the old filter that
  /// arrives late is dropped instead of mixed into the new list.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadNextPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < _loadMoreThreshold) {
      _loadNextPage();
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoadingMore || !_hasMore) return;

    final generation = _generation;
    setState(() => _isLoadingMore = true);
    final page = await _fetchInsights(_selectedType, _nextPage);
    if (!mounted || generation != _generation) return;

    if (page == null) {
      setState(() {
        _loadFailed = true;
        _hasMore = false;
        _isLoadingMore = false;
      });
      return;
    }

    setState(() {
      _insights.addAll(page.items);
      _countsByType = page.countsByType;
      _totalCount = page.allCount;
      _nextPage++;
      _hasMore = _insights.length < page.total && page.items.isNotEmpty;
      _isLoadingMore = false;
    });

    // A short list may not fill the screen, so no scroll would ever ask for
    // more; check again once the new items are laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _scrollController.hasClients &&
          _scrollController.position.extentAfter < _loadMoreThreshold) {
        _loadNextPage();
      }
    });
  }

  /// [page] is 0-based; the API's pages start at 1.
  Future<InsightsPage?> _fetchInsights(InsightType? type, int page) {
    return InsightsApi.fetch(
      dateFilter: widget.dateFilter,
      gap: type,
      page: page + 1,
      limit: _pageSize,
    );
  }

  void _selectType(InsightType? type) {
    if (type == _selectedType) return;

    setState(() {
      _generation++;
      _selectedType = type;
      _insights.clear();
      _nextPage = 0;
      _hasMore = true;
      _isLoadingMore = false;
      _loadFailed = false;
    });
    _loadNextPage();
  }

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final summary = widget.scorecardSummary;
    final operations = widget.operationsSummary;
    final gap = SizedBox(height: Dimens.dimen_24);

    final content = SingleChildScrollView(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(
        Dimens.dimen_16,
        Dimens.dimen_4,
        Dimens.dimen_16,
        Dimens.dimen_24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScoreTrendCard(
            title: strings.getText(key: 'sm_score'),
            grade: _grade,
            subtitle: strings.getText(
              key: 'score_next_update_at',
              params: [_nextUpdateTime],
            ),
            trend: summary.trend,
            fillWidth: true,
          ),
          SizedBox(height: Dimens.dimen_12),
          RankedCafeteriasTabsCard(
            topCafeterias: summary.topCafeterias,
            bottomCafeterias: summary.bottomCafeterias,
            onViewAll: () => context.go(AppRoutes.scorecards.fullPath),
          ),
          gap,
          OperationsSummarySection(summary: operations, compact: true),
          gap,
          MobileInsightsList(
            items: _insights,
            countsByType: _countsByType,
            totalCount: _totalCount,
            loadFailed: _loadFailed,
            selectedType: _selectedType,
            onSelectType: _selectType,
            isLoadingMore: _isLoadingMore,
          ),
        ],
      ),
    );

    return Column(
      children: [
        FilterHeader(
          scrollable: true,
          dateLabel: widget.dateLabel,
          selectedFilter: widget.selectedFilter,
          onOpenFilter: widget.onOpenFilter,
        ),
        const Separator(separatorType: SeparatorType.single),
        Expanded(child: content),
      ],
    );
  }
}
