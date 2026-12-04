import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/search_bar/hb_search_bar.dart';
import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_flutter/core/utility/hb_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:core_logic/features/attendance/shared/widgets/summary_cards.dart';
import 'package:core_logic/features/attendance/shared/widgets/summary_shimmer.dart';
import 'package:core_logic/features/dashboard/utils/score_format.dart';
import 'package:core_logic/features/dashboard/bloc/metrics_tiles_bloc.dart';
import 'package:core_logic/features/dashboard/bloc/metrics_tiles_event.dart';
import 'package:core_logic/features/dashboard/widgets/metrics_tiles_display.dart';
import 'package:core_logic/features/dashboard/widgets/titled_panel.dart';
import 'package:core_logic/features/documents/bloc/document_bloc.dart';
import 'package:core_logic/features/documents/bloc/document_event.dart';
import 'package:core_logic/features/documents/bloc/document_state.dart';
import 'package:core_logic/features/documents/model/document_category.dart';
import 'package:core_logic/features/documents/model/document_entry.dart';
import 'package:core_logic/features/documents/model/documents_summary.dart';
import 'package:core_logic/features/documents/repository/document_repository.dart';
import 'package:core_logic/features/documents/shared/widget/paginated_table_widget.dart';
import 'package:core_logic/features/documents/widget/document_mobile_card_config.dart';
import 'package:core_logic/features/documents/widget/document_table_columns.dart';
import 'package:core_logic/features/filters/model/date_filter_params.dart';
import 'package:core_logic/features/filters/model/filter_date_range.dart';
import 'package:core_logic/features/filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import 'package:core_logic/features/filters/screen/filter_home_screen/model/models.dart';
import 'package:core_logic/features/filters/screen/multi_selection_filter/model/list_data_types.dart';
import 'package:core_logic/features/filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import 'package:core_logic/features/filters/utils/date_range_menu.dart';
import 'package:core_logic/features/filters/utils/filter_launcher.dart';
import 'package:core_logic/features/filters/utils/filter_presets.dart';
import 'package:core_logic/features/filters/widgets/filter_header.dart';
import 'package:core_logic/features/utils/app_utils.dart';
import 'package:core_logic/features/utils/feature_images.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  /// The web table scrolls sideways below this width, so its fixed columns
  /// never squeeze the document name away.
  static const double _minTableWidth = 900;

  late final DocumentsBloc _bloc;
  late final MetricsTilesBloc _metricsTilesBloc;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _tabsScrollController = ScrollController();
  final ScrollController _mobileScrollController = ScrollController();
  double _savedTabScrollOffset = 0;
  bool _isTabScrollRestoreScheduled = false;
  bool _isMobileNextPageRequestPending = false;
  bool _isMobileNextPageCheckScheduled = false;

  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );

  final FilterDateRange _filterDateRange = FilterDateRange.yesterday();

  @override
  void initState() {
    super.initState();
    _tabsScrollController.addListener(() {
      if (_tabsScrollController.hasClients) {
        _savedTabScrollOffset = _tabsScrollController.offset;
      }
    });
    _mobileScrollController.addListener(_loadNextMobilePageIfNeeded);
    _bloc = DocumentsBloc(repository: DocumentsRepository())
      ..add(LoadDocuments(fullScreen: true))
      ..add(LoadDocumentsSummary());
    _metricsTilesBloc = MetricsTilesBloc()
      ..add(
        GetMetricsTiles(date: DateFilterParams.fromFilter(_selectedFilter)),
      );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabsScrollController.dispose();
    _mobileScrollController.dispose();
    _bloc.close();
    _metricsTilesBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocBuilder<DocumentsBloc, DocumentsState>(
        builder: (context, state) {
          final isWeb = AppUtils.isWebView(context);
          if (!isWeb) {
            if (state.status != DocumentsStatus.tableLoading) {
              _isMobileNextPageRequestPending = false;
            }
            _scheduleMobileNextPageCheck(state);
          }
          _restoreTabScrollPosition();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilterHeader(
                dateLabel: DateRangeMenu.label(_selectedFilter),
                selectedFilter: _selectedFilter,
                onPickDate: _pickDate,
                onOpenFilter: _openFilter,
                scrollable: !isWeb,
                showVendor: true,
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
              Expanded(
                child: isWeb ? _buildWebBody(state) : _buildMobileBody(state),
              ),
            ],
          );
        },
      ),
    );
  }

  bool _showContentShimmer(DocumentsState state) {
    return state.status == DocumentsStatus.initial ||
        state.status == DocumentsStatus.loading ||
        (state.status == DocumentsStatus.tableLoading &&
            state.currentPageEntries.isEmpty);
  }

  Widget _buildWebBody(DocumentsState state) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        top: Dimens.dimen_28,
        bottom: Dimens.dimen_200,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSummary(state, compact: false),
          SizedBox(height: Dimens.dimen_56),
          _sectionTitle(compact: false),
          SizedBox(height: Dimens.dimen_16),
          _tabsAndSearch(state, isWeb: true),
          SizedBox(height: Dimens.dimen_16),
          if (state.status == DocumentsStatus.error)
            _buildMetricsFallback(
              compact: false,
              onRetry: () => _bloc.add(RetryDocuments()),
            )
          else
            _buildTable(state, isWeb: true),
        ],
      ),
    );
  }

  Widget _buildMobileBody(DocumentsState state) {
    return ColoredBox(
      color: HBColors.secondaryBackground,
      child: SingleChildScrollView(
        controller: _mobileScrollController,
        padding: EdgeInsets.fromLTRB(
          Dimens.dimen_8,
          Dimens.dimen_24,
          Dimens.dimen_8,
          Dimens.dimen_24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSummary(state, compact: true),
            SizedBox(height: Dimens.dimen_36),
            _sectionTitle(compact: true),
            SizedBox(height: Dimens.dimen_8),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: HBColors.whitePrimary,
                border: Border.all(color: HBColors.grayHigh),
                borderRadius: BorderRadius.circular(Dimens.dimen_24),
              ),
              child: state.status == DocumentsStatus.error
                  ? Column(
                      children: [
                        _mobileTableHeader(state),
                        Padding(
                          padding: EdgeInsets.all(Dimens.dimen_16),
                          child: _buildMetricsFallback(
                            compact: true,
                            onRetry: () => _bloc.add(RetryDocuments()),
                          ),
                        ),
                      ],
                    )
                  : _buildTable(state, isWeb: false),
            ),
          ],
        ),
      ),
    );
  }

  /// The documents as a table on web and as a list of cards on a phone.
  Widget _buildTable(DocumentsState state, {required bool isWeb}) {
    return PaginatedTableWidget<DocumentEntry>(
      showShimmer: _showContentShimmer(state),
      currentPageEntries: state.currentPageEntries,
      allPageEntries: state.allPageEntries,
      currentPageNumber: state.params.page,
      currentPageSize: state.params.limit,
      pageContext: state.pageContext,
      isFilterApplied: state.isFilterApplied,
      onPageNumberChange: (page) => _bloc.add(ChangeDocumentsPage(page)),
      onPageSizeChange: (size) => _bloc.add(ChangeDocumentsPageSize(size)),
      columnConfigs: DocumentTableColumns.build(
        selectedCategory: state.category,
        onDownload: (entry) => _onDownloadTap(entry.downloadUrl),
      ),
      mobileConfigs: DocumentMobileCardConfig.build(
        selectedCategory: state.category,
        onDownload: (entry) => _onDownloadTap(entry.downloadUrl),
      ),
      areMorePagesAvailable: state.pageContext.hasMorePage,
      addNewPage: () => _bloc.add(LoadNextDocumentsPageMobile()),
      onRowTap: null,
      emptyStateBuilder: () => _buildEmpty(state, isWeb: isWeb),
      // Web table.
      tableBorderRadius: Dimens.dimen_12,
      tableBackgroundColor: HBColors.whitePrimary,
      headerHeight: null,
      columnGap: Dimens.dimen_28,
      rowPadding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_16,
        vertical: Dimens.dimen_12,
      ),
      minTableWidth: _minTableWidth,
      // Phone cards: rows of one list inside the card, alternately shaded.
      mobileListHeader: isWeb ? null : _mobileTableHeader(state),
      mobileCardMargin: EdgeInsets.zero,
      mobileCardPadding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_10,
        vertical: Dimens.dimen_16,
      ),
      shrinkWrapMobileList: true,
      mobileCardDecorationBuilder: (entry, rowIndex) => BoxDecoration(
        color: rowIndex.isEven
            ? HBColors.whitePrimary
            : HBColors.secondaryBackground,
      ),
    );
  }

  /// Shown instead of the table when there is no document at all.
  Widget _buildEmpty(DocumentsState state, {required bool isWeb}) {
    final message = Padding(
      padding: EdgeInsets.all(Dimens.dimen_24),
      child: HBTextView(
        data: inject<StringManager>().getText(key: 'no_data'),
        style: TextStyles.getBodyB3Style(),
        textColor: HBColors.blackLow,
        textAlignment: TextAlign.center,
      ),
    );
    if (isWeb) return message;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [_mobileTableHeader(state), message],
    );
  }

  List<SummaryCardItem> _summaryItems(DocumentsSummary summary) {
    SummaryCardItem item(String key, String fallback, int? count) =>
        SummaryCardItem(
          title: summary.label(key, fallback),
          value: ScoreFormat.scoreOrDash(count),
        );

    return [
      item('total_documents', 'Documents Uploaded', summary.total),
      item('compliant', 'Compliant Documents', summary.compliant),
      item('expired', 'Expired Documents', summary.expired),
      item('expiring_soon', 'Expiring in <30 days', summary.expiringSoon),
    ];
  }

  Widget _buildSummary(DocumentsState state, {required bool compact}) {
    if (state.summaryLoading) {
      return SummaryCardsShimmer(itemCount: 4, compact: compact);
    }

    if (state.summaryFailure != null) {
      final retry = () => _bloc.add(
            LoadDocumentsSummary(
              params:
                  DocumentsSummaryRequestParams.fromFilter(_selectedFilter),
            ),
          );
      return _buildMetricsFallback(
        compact: compact,
        onRetry: retry,
        onTileTap: retry,
      );
    }

    return SummaryCardsWidget(
      items: _summaryItems(state.summary),
      compact: compact,
    );
  }

  Widget _buildMetricsFallback({
    required bool compact,
    required VoidCallback onRetry,
    VoidCallback? onTileTap,
  }) {
    return MetricsTilesDisplay(
      bloc: _metricsTilesBloc,
      compact: compact,
      onRetry: onRetry,
      onTileTap: onTileTap ?? onRetry,
    );
  }

  void _scheduleMobileNextPageCheck(DocumentsState state) {
    if (_isMobileNextPageCheckScheduled ||
        state.status != DocumentsStatus.success ||
        !state.pageContext.hasMorePage) {
      return;
    }
    _isMobileNextPageCheckScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isMobileNextPageCheckScheduled = false;
      _loadNextMobilePageIfNeeded();
    });
  }

  void _loadNextMobilePageIfNeeded() {
    if (!_mobileScrollController.hasClients ||
        _isMobileNextPageRequestPending ||
        _bloc.state.status != DocumentsStatus.success ||
        !_bloc.state.pageContext.hasMorePage ||
        _mobileScrollController.position.extentAfter > Dimens.dimen_200) {
      return;
    }
    _isMobileNextPageRequestPending = true;
    _bloc.add(LoadNextDocumentsPageMobile());
  }

  /// The search bar and category chips at the top of the phone card.
  Widget _mobileTableHeader(DocumentsState state) {
    return Padding(
      padding: EdgeInsets.all(Dimens.dimen_12),
      child: _tabsAndSearch(state, isWeb: false),
    );
  }

  Widget _sectionTitle({required bool compact}) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SectionTitle(
        iconPath: FeatureImages.documentsActive,
        title: inject<StringManager>()
            .getText(key: 'documents_repository_title'),
        compact: compact,
      ),
    );
  }

  void _restoreTabScrollPosition() {
    if (_isTabScrollRestoreScheduled) return;
    _isTabScrollRestoreScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isTabScrollRestoreScheduled = false;
      if (!mounted || !_tabsScrollController.hasClients) return;
      final maxExtent = _tabsScrollController.position.maxScrollExtent;
      final target = _savedTabScrollOffset.clamp(0.0, maxExtent);
      if ((_tabsScrollController.offset - target).abs() > 0.5) {
        _tabsScrollController.jumpTo(target);
      }
    });
  }

  void _saveCurrentTabScrollOffset() {
    if (_tabsScrollController.hasClients) {
      _savedTabScrollOffset = _tabsScrollController.offset;
    }
  }

  Widget _tabsAndSearch(DocumentsState state, {required bool isWeb}) {
    final tabs = _buildCategoryTabs(state, compact: !isWeb);
    final search = SizedBox(
      width: isWeb ? Dimens.dimen_328 : double.infinity,
      child: HBSearchBar(
        inject<StringManager>().getText(key: 'search_any_document'),
        _searchController,
        onChanged: _onSearchChanged,
      ),
    );

    if (isWeb) {
      return Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              key: const PageStorageKey<String>('documents_tabs_scroll_web'),
              controller: _tabsScrollController,
              scrollDirection: Axis.horizontal,
              child: tabs,
            ),
          ),
          SizedBox(width: Dimens.dimen_8),
          search,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        search,
        SizedBox(height: Dimens.dimen_12),
        SingleChildScrollView(
          key: const PageStorageKey<String>('documents_tabs_scroll_mobile'),
          controller: _tabsScrollController,
          scrollDirection: Axis.horizontal,
          child: tabs,
        ),
      ],
    );
  }

  /// Every category, with Incident only while the list has incidents.
  List<DocumentCategory> _visibleCategories(DocumentsState state) {
    return [
      for (final category in DocumentCategory.values)
        if (category != DocumentCategory.incident ||
            state.typeCounts.hasIncident ||
            state.category == DocumentCategory.incident)
          category,
    ];
  }

  Widget _buildCategoryTabs(DocumentsState state, {required bool compact}) {
    final categories = _visibleCategories(state);
    final gap = SizedBox(width: compact ? Dimens.dimen_6 : Dimens.dimen_8);

    return Row(
      children: [
        for (int i = 0; i < categories.length; i++) ...[
          if (i > 0) gap,
          _categoryTab(categories[i], state, compact: compact),
        ],
      ],
    );
  }

  /// One category chip, e.g. "Food Safety (3)". [compact] is the phone chip:
  /// smaller and outlined.
  Widget _categoryTab(
    DocumentCategory category,
    DocumentsState state, {
    required bool compact,
  }) {
    final isSelected = state.category == category;
    final label = inject<StringManager>().getText(key: category.labelKey);
    final count = state.typeCounts.countFor(category);

    return HbGestureDetector(
      onTap: () {
        _saveCurrentTabScrollOffset();
        _bloc.add(ChangeDocumentsCategory(category));
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? Dimens.dimen_10 : Dimens.dimen_12,
          vertical: compact ? Dimens.dimen_6 : Dimens.dimen_8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? HBColors.purpleSecondary
              : HBColors.secondaryBackground,
          border: !compact
              ? null
              : isSelected
                  ? Border.all(
                      color: HBColors.purplePrimary.withValues(alpha: 0.5),
                      width: Dimens.dimen_0_5,
                    )
                  : Border.all(color: HBColors.grayHigh),
          borderRadius: BorderRadius.circular(Dimens.dimen_24),
        ),
        child: HBTextView(
          data: '$label ($count)',
          style: compact
              ? TextStyles.getBodyB2Style()
              : TextStyles.getSubHeadingS2Style(),
          textColor: isSelected ? HBColors.purplePrimary : HBColors.blackLow,
        ),
      ),
    );
  }

  void _onSearchChanged(String text) {
    _bloc.onSearchChanged(text);
  }

  Future<void> _openFilter([ListType? initialType]) async {
    final updated = await FilterLauncher.open(
      context,
      filters: [
        ...FilterPresets.locationAndVendor(),
      ],
      selectedFilter: _selectedFilter,
      screen: filter_enums.Screen.documents,
      dateRange: _filterDateRange,
      initialType: initialType,
    );
    if (updated != null && mounted) _applyFilter(updated);
  }

  /// Opens the menu of date ranges under the date chip.
  Future<void> _pickDate(BuildContext chipContext) async {
    final updated = await DateRangeMenu.pick(chipContext, _selectedFilter);
    if (updated != null && mounted) _applyFilter(updated);
  }

  /// Shows [filter] in the chips and reloads the list and the tiles for it.
  void _applyFilter(SelectedFilter filter) {
    setState(() => _selectedFilter = filter);

    // The dates of the picked range; none while no range is picked.
    final dates = DateFilterParams.customRangeOf(filter) ??
        FilterDateRange.forPreset(filter.selectedDateFilterKey);

    _bloc
      ..add(ApplyDocumentsFilter(
        cityIds: _selectedIds(filter, ListType.city),
        companyIds: _selectedIds(filter, ListType.company),
        cafeteriaIds: _selectedIds(filter, ListType.cafe),
        vendorIds: _selectedIds(filter, ListType.vendor),
        startDate: dates?.startDateApi ?? '',
        endDate: dates?.endDateApi ?? '',
      ))
      ..add(LoadDocumentsSummary(
        params: DocumentsSummaryRequestParams.fromFilter(filter),
      ));
  }

  /// Ids of every option picked in the list of [type], for the document list
  /// API. Unlike the summary API it has no "all": it lists only what it is
  /// given ids for, so a fully picked list is sent in full.
  List<int> _selectedIds(SelectedFilter filter, ListType type) {
    final ids = <int>{};
    final options = filter.optionsSelected[type] ?? const <Object, bool>{};
    for (final entry in options.entries) {
      if (!entry.value) continue;
      final option = entry.key;
      String? id;
      if (option is CityForFilter) {
        id = option.id;
      } else if (option is CompanyForFilter) {
        id = option.id;
      } else if (option is LocationForFilter) {
        id = option.id;
      } else if (option is VendorForFilter) {
        id = option.vendorId;
      }
      final parsedId = id == null ? null : int.tryParse(id);
      if (parsedId != null) ids.add(parsedId);
    }
    return ids.toList();
  }

  void _onDownloadTap(String? url) {
    if ((url ?? '').isEmpty) {
      HbUtils.showToast(
          inject<StringManager>().getText(key: 'documents_download_not_ready'));
      return;
    }
    _download(url);
  }

  Future<void> _download(String? url) async {
    final value = (url ?? '').trim();
    if (value.isEmpty) {
      HbUtils.showToast(
          inject<StringManager>().getText(key: 'something_went_wrong'));
      return;
    }
    final uri = Uri.tryParse(value);
    if (uri == null) {
      HbUtils.showToast(
          inject<StringManager>().getText(key: 'something_went_wrong'));
      return;
    }
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (launched) {
      HbUtils.showToast(inject<StringManager>().getText(key: 'success'));
      return;
    }
    if (mounted) {
      HbUtils.showToast(
          inject<StringManager>().getText(key: 'something_went_wrong'));
    }
  }
}
