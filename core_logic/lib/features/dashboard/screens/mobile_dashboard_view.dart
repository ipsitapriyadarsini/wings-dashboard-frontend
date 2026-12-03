import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../utility/hb_router.dart';
import '../../filters/model/date_filter_params.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/widgets/filter_header.dart';
import '../../utils/paginated_loader.dart';
import '../api/insights_api.dart';
import '../model/insight_item.dart';
import '../model/operations_summary.dart';
import '../model/scorecard_summary.dart';
import '../widgets/mobile/mobile_insights_list.dart';
import '../widgets/mobile/ranked_cafeterias_tabs_card.dart';
import '../widgets/operations_summary_section.dart';
import '../widgets/score_trend_card.dart';
import '../widgets/scorecard_section_header.dart';

class MobileDashboardView extends StatefulWidget {
  final ScorecardSummary scorecardSummary;
  final OperationsSummary operationsSummary;

  /// The top-bar date range; empty until the user picks one.
  final DateFilterParams date;

  final String dateLabel;
  final SelectedFilter selectedFilter;

  /// Called with the date chip's context, to open the date ranges under it.
  final void Function(BuildContext chipContext) onPickDate;
  final void Function(ListType? initialType) onOpenFilter;

  const MobileDashboardView({
    super.key,
    required this.scorecardSummary,
    required this.operationsSummary,
    required this.date,
    required this.dateLabel,
    required this.selectedFilter,
    required this.onPickDate,
    required this.onOpenFilter,
  });

  @override
  State<MobileDashboardView> createState() => _MobileDashboardViewState();
}

class _MobileDashboardViewState extends State<MobileDashboardView> {
  static const int _pageSize = 10;

  final ScrollController _scrollController = ScrollController();
  late final PaginatedLoader<InsightItem> _insights;

  /// The selected gap type; null means all.
  InsightType? _selectedType;

  /// Insights per gap type and in total, from the latest response.
  Map<InsightType, int> _countsByType = const {};
  int _totalCount = 0;

  @override
  void initState() {
    super.initState();
    _insights = PaginatedLoader<InsightItem>(fetch: _fetchInsights)
      ..attach(_scrollController)
      ..addListener(_onInsightsChanged)
      ..loadNext();
  }

  @override
  void dispose() {
    _insights.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onInsightsChanged() {
    if (mounted) setState(() {});
  }

  /// [page] is 0-based; the API's pages start at 1.
  Future<PageResult<InsightItem>?> _fetchInsights(int page) async {
    final result = await InsightsApi.fetch(
      date: widget.date,
      gap: _selectedType,
      page: page + 1,
      limit: _pageSize,
    );
    if (result == null) return null;

    _countsByType = result.countsByType;
    _totalCount = result.allCount;
    return PageResult(items: result.items, total: result.total);
  }

  void _selectType(InsightType? type) {
    if (type == _selectedType) return;
    _selectedType = type;
    _insights.reset();
  }

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final summary = widget.scorecardSummary;
    final operations = widget.operationsSummary;
    final gap = SizedBox(height: Dimens.dimen_36);

    final content = SingleChildScrollView(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(
        Dimens.dimen_8,
        Dimens.dimen_28,
        Dimens.dimen_8,
        Dimens.dimen_24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScorecardSectionHeader(
            lastUpdatedOn: summary.lastUpdatedOn,
            compact: true,
          ),
          SizedBox(height: Dimens.dimen_8),
          ScoreTrendCard(
            title: strings.getText(key: 'cafeteria_score'),
            trend: summary.trend,
            compact: true,
          ),
          SizedBox(height: Dimens.dimen_8),
          RankedCafeteriasTabsCard(
            topCafeterias: summary.topCafeterias,
            bottomCafeterias: summary.bottomCafeterias,
            onViewAll: () => context.go(AppRoutes.scorecards.fullPath),
          ),
          gap,
          OperationsSummarySection(summary: operations, compact: true),
          gap,
          MobileInsightsList(
            items: _insights.items,
            countsByType: _countsByType,
            totalCount: _totalCount,
            loadFailed: _insights.failed,
            selectedType: _selectedType,
            onSelectType: _selectType,
            isLoadingMore: _insights.isLoading,
          ),
        ],
      ),
    );

    return Column(
      children: [
        FilterHeader(
          scrollable: true,
          dateLabel: widget.dateLabel,
          onPickDate: widget.onPickDate,
          onOpenFilter: widget.onOpenFilter,
          padding: EdgeInsets.fromLTRB(
            Dimens.dimen_16,
            Dimens.dimen_8,
            Dimens.dimen_16,
            Dimens.dimen_12,
          ),
        ),
        const Separator(separatorType: SeparatorType.single),
        Expanded(
          child: ColoredBox(
            color: HBColors.secondaryBackground,
            child: content,
          ),
        ),
      ],
    );
  }
}
