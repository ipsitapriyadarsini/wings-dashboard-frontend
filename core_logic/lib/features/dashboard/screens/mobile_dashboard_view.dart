import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../utility/hb_router.dart';
import '../../utils/feature_images.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/widgets/filter_header.dart';
import '../model/insight_item.dart';
import '../model/operations_summary.dart';
import '../model/scorecard_summary.dart';
import '../widgets/data_note.dart';
import '../widgets/mobile/compact_metric_panel.dart';
import '../widgets/mobile/mobile_insights_list.dart';
import '../widgets/mobile/ranked_cafeterias_tabs_card.dart';
import '../widgets/mobile/rating_strip.dart';
import '../widgets/score_trend_card.dart';

/// The dashboard on a phone: one scrolling column of cards. The insights list
/// at the bottom loads a page at a time as the user scrolls towards its end.
class MobileDashboardView extends StatefulWidget {
  final ScorecardSummary scorecardSummary;
  final OperationsSummary operationsSummary;

  /// Every insight there is; the view pages through it as the user scrolls.
  final List<InsightItem> allInsights;

  /// The label of the applied date range, shown on the date chip.
  final String dateLabel;

  /// Opens the filter screen; see [FilterHeader].
  final void Function(ListType? initialType) onOpenFilter;

  const MobileDashboardView({
    super.key,
    required this.scorecardSummary,
    required this.operationsSummary,
    required this.allInsights,
    required this.dateLabel,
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

    setState(() {
      _insights.addAll(page);
      _nextPage++;
      _hasMore = page.length == _pageSize;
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

  /// Placeholder for the insights API: filters and slices the in-memory list
  /// after a short delay, as a server would.
  Future<List<InsightItem>> _fetchInsights(InsightType? type, int page) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final matching = type == null
        ? widget.allInsights
        : widget.allInsights.where((item) => item.type == type).toList();
    return matching.skip(page * _pageSize).take(_pageSize).toList();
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
          RatingStrip(rating: operations.averageRating),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CompactMetricPanel(
                  iconPath: FeatureImages.attendanceActive,
                  title: strings.getText(key: 'cafe_attendance'),
                  metrics: operations.attendance,
                ),
              ),
              SizedBox(width: Dimens.dimen_12),
              Expanded(
                child: CompactMetricPanel(
                  iconPath: FeatureImages.checklistActive,
                  title: strings.getText(key: 'checklist_title'),
                  metrics: operations.checklist,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimens.dimen_12),
          const DataNote(),
          gap,
          MobileInsightsList(
            items: _insights,
            countsByType: {
              for (final type in InsightType.values)
                type: widget.allInsights
                    .where((item) => item.type == type)
                    .length,
            },
            totalCount: widget.allInsights.length,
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
          onOpenFilter: widget.onOpenFilter,
        ),
        const Separator(separatorType: SeparatorType.single),
        Expanded(child: content),
      ],
    );
  }
}
