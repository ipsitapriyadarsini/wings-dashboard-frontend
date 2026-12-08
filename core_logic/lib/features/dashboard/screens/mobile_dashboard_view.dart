import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';

import '../../filters/model/date_filter_params.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/widgets/filter_header.dart';
import '../../utils/paginated_loader.dart';
import '../api/insights_api.dart';
import '../model/dashboard_scope.dart';
import '../model/insight_item.dart';
import '../widgets/mobile/mobile_insights_list.dart';

class MobileDashboardView extends StatefulWidget {
  /// The scorecards section, and the rating, attendance and checklist panels,
  /// each already built for the state of its own request.
  final Widget scorecards;
  final Widget operations;

  /// The top-bar date range; empty until the user picks one.
  final DateFilterParams date;

  /// The cities, companies and cafeterias picked in the filter.
  final DashboardScope scope;

  final String dateLabel;
  final SelectedFilter selectedFilter;

  /// Called with the date chip's context, to open the date ranges under it.
  final void Function(BuildContext chipContext) onPickDate;
  final void Function(ListType? initialType) onOpenFilter;

  const MobileDashboardView({
    super.key,
    required this.scorecards,
    required this.operations,
    required this.date,
    required this.scope,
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
      scope: widget.scope,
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
          widget.scorecards,
          gap,
          widget.operations,
          gap,
          MobileInsightsList(
            items: _insights.items,
            countsByType: _countsByType,
            totalCount: _totalCount,
            loadFailed: _insights.failed,
            onRetry: _insights.retry,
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
          selectedFilter: widget.selectedFilter,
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
