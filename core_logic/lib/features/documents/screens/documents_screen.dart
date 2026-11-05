import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/search_bar/hb_search_bar.dart';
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

import 'package:core_logic/features/documents/bloc/document_bloc.dart';
import 'package:core_logic/features/documents/bloc/document_event.dart';
import 'package:core_logic/features/documents/bloc/document_state.dart';
import 'package:core_logic/features/documents/model/document_category.dart';
import 'package:core_logic/features/documents/model/document_entry.dart';
import 'package:core_logic/features/documents/repository/document_repository.dart';
import 'package:core_logic/features/documents/shared/model/mobile_card_config.dart';
import 'package:core_logic/features/documents/shared/model/table_column_config.dart';
import 'package:core_logic/features/documents/shared/widget/paginated_table_widget.dart';
import 'package:core_logic/features/documents/widget/document_ category_chip.dart';
import 'package:core_logic/features/documents/widget/document_error_tile.dart';
import 'package:core_logic/features/filters/model/cafeteria_filters_response.dart';
import 'package:core_logic/features/filters/model/filter_date_range.dart';
import 'package:core_logic/features/filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import 'package:core_logic/features/filters/screen/filter_home_screen/model/models.dart';
import 'package:core_logic/features/filters/screen/multi_selection_filter/model/list_data_types.dart';
import 'package:core_logic/features/filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import 'package:core_logic/features/filters/utils/filter_launcher.dart';
import 'package:core_logic/features/filters/utils/filter_presets.dart';
import 'package:core_logic/features/filters/widgets/filter_header_chip.dart';
import 'package:core_logic/features/utils/app_utils.dart';
import 'package:core_logic/features/utils/feature_images.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  late final DocumentsBloc _bloc;
  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );
  late final FilterDateRange _filterDateRange = _lastThreeMonths();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _tabsScrollController = ScrollController();
  final ScrollController _mobileScrollController = ScrollController();
  double _savedTabScrollOffset = 0;
  bool _isTabScrollRestoreScheduled = false;
  bool _isMobileNextPageRequestPending = false;
  bool _isMobileNextPageCheckScheduled = false;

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
      ..add(LoadDocuments(fullScreen: true));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabsScrollController.dispose();
    _mobileScrollController.dispose();
    _bloc.close();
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
          if (state.status == DocumentsStatus.error &&
              state.currentPageEntries.isEmpty) {
            return isWeb ? _buildWebBody(state) : _buildMobileBody(state);
          }
          _restoreTabScrollPosition();
          return isWeb ? _buildWebBody(state) : _buildMobileBody(state);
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
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_40,
          vertical: Dimens.dimen_20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _documentsFilterRow(isWeb: true),
            SizedBox(height: Dimens.dimen_20),
            Divider(height: 1, color: HBColors.grayHigh),
            SizedBox(height: Dimens.dimen_20),
            // _summaryCards(),
            SizedBox(height: Dimens.dimen_36),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cardHeader(isWeb: true),
                SizedBox(height: Dimens.dimen_12),
                _tabsAndSearch(state, isWeb: true),
                SizedBox(height: Dimens.dimen_12),
                if (state.status == DocumentsStatus.error)
                  DocumentsErrorTile(
                    message: inject<StringManager>()
                        .getText(key: 'unable_to_fetch_data'),
                    onRetry: () => _bloc.add(RetryDocuments()),
                    isWeb: true,
                  )
                else
                  PaginatedTableWidget<DocumentEntry>(
                    showShimmer: _showContentShimmer(state),
                    currentPageEntries: state.currentPageEntries,
                    allPageEntries: state.allPageEntries,
                    currentPageNumber: state.params.page,
                    currentPageSize: state.params.limit,
                    pageContext: state.pageContext,
                    isFilterApplied: state.isFilterApplied,
                    onPageNumberChange: (page) =>
                        _bloc.add(ChangeDocumentsPage(page)),
                    onPageSizeChange: (size) =>
                        _bloc.add(ChangeDocumentsPageSize(size)),
                    columnConfigs: _tableColumns(),
                    mobileConfigs: _mobileConfigs(),
                    areMorePagesAvailable: state.pageContext.hasMorePage,
                    addNewPage: () => _bloc.add(LoadNextDocumentsPageMobile()),
                    onRowTap: null,
                  ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMobileBody(DocumentsState state) {
    return Container(
      color: HBColors.secondaryBackground,
      child: Column(
        children: [
          _documentsFilterRow(isWeb: false),
          Expanded(
            child: SingleChildScrollView(
              controller: _mobileScrollController,
              padding: EdgeInsets.only(bottom: Dimens.dimen_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      Dimens.dimen_28,
                      Dimens.dimen_28,
                      Dimens.dimen_28,
                      Dimens.dimen_16,
                    ),
                    child: _cardHeader(isWeb: false),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_8),
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: HBColors.whitePrimary,
                        border: Border.all(color: HBColors.grayHigh, width: Dimens.dimen_1),
                        borderRadius: BorderRadius.circular(Dimens.dimen_24),
                      ),
                      child: state.status == DocumentsStatus.error
                          ? Column(
                              children: [
                                _mobileTableHeader(state),
                                Padding(
                                  padding: EdgeInsets.all(Dimens.dimen_16),
                                  child: DocumentsErrorTile(
                                    message: inject<StringManager>()
                                        .getText(key: 'unable_to_fetch_data'),
                                    onRetry: () => _bloc.add(RetryDocuments()),
                                    isWeb: false,
                                  ),
                                ),
                              ],
                            )
                          : PaginatedTableWidget<DocumentEntry>(
                              showShimmer: _showContentShimmer(state),
                              allPageEntries: state.allPageEntries,
                              currentPageEntries: state.currentPageEntries,
                              currentPageNumber: state.params.page,
                              currentPageSize: state.params.limit,
                              pageContext: state.pageContext,
                              isFilterApplied: state.isFilterApplied,
                              onPageNumberChange: (page) =>
                                  _bloc.add(ChangeDocumentsPage(page)),
                              onPageSizeChange: (size) =>
                                  _bloc.add(ChangeDocumentsPageSize(size)),
                              columnConfigs: _tableColumns(),
                              mobileConfigs: _mobileConfigs(),
                              areMorePagesAvailable:
                                  state.pageContext.hasMorePage,
                              addNewPage: () =>
                                  _bloc.add(LoadNextDocumentsPageMobile()),
                              onRowTap: null,
                              mobileListHeader: _mobileTableHeader(state),
                              mobileCardMargin: EdgeInsets.zero,
                              shrinkWrapMobileList: true,
                              mobileCardDecorationBuilder: (entry, rowIndex) =>
                                  BoxDecoration(
                                color: rowIndex.isEven
                                    ? HBColors.whitePrimary
                                    : HBColors.secondaryBackground,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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

  Widget _mobileTableHeader(DocumentsState state) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Dimens.dimen_16,
        Dimens.dimen_16,
        Dimens.dimen_16,
        Dimens.dimen_24,
      ),
      child: _tabsAndSearch(state, isWeb: false),
    );
  }

  Widget _cardHeader({required bool isWeb}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HBImages.getLocalSVGImage(
          FeatureImages.documentsActive,
          context,
          width: Dimens.dimen_24,
          height: Dimens.dimen_24,
        ),
        SizedBox(width: Dimens.dimen_8),
        Flexible(
          child: isWeb
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: HBTextView(
                        data: inject<StringManager>()
                            .getText(key: 'documents_repository_title'),
                        style: TextStyles.getHeadingH2Style(),
                        textColor: HBColors.blackHigh,
                        maxLines: 1,
                        textOverflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HBTextView(
                      data: inject<StringManager>()
                          .getText(key: 'documents_repository_title'),
                      style: TextStyles.getHeadingH4Style(),
                      textColor: HBColors.blackHigh,
                      maxLines: 1,
                      textOverflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
        ),
      ],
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

  FilterDateRange _lastThreeMonths() {
    final now = DateTime.now();
    return FilterDateRange.custom(
      DateTime(now.year, now.month - 3, 1),
      DateTime(now.year, now.month, now.day),
    );
  }

  Widget _documentsFilterRow({required bool isWeb}) {
    final strings = inject<StringManager>();
    final selectAllLabel = strings.getText(key: 'select_all');
    final chips = [
      FilterHeaderChip(
        iconPath: FeatureImages.attendanceActive,
        label: _dateFilterLabel(strings),
        onTap: () => _openDocumentsFilter(),
        labelColor: HBColors.purplePrimary,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.location,
        label:
            '${strings.getText(key: 'city')} (${_selectedFilter.selectedOptionsCount(ListType.city, selectAllLabel)})',
        onTap: () => _openDocumentsFilter(ListType.city),
        labelColor: HBColors.purplePrimary,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.company,
        label:
            '${strings.getText(key: 'company')} (${_selectedFilter.selectedOptionsCount(ListType.company, selectAllLabel)})',
        onTap: () => _openDocumentsFilter(ListType.company),
        labelColor: HBColors.purplePrimary,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.cafeteria,
        label:
            '${strings.getText(key: 'cafeteria')} (${_selectedFilter.selectedOptionsCount(ListType.cafe, selectAllLabel)})',
        onTap: () => _openDocumentsFilter(ListType.cafe),
        labelColor: HBColors.purplePrimary,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.chipVendor,
        label:
            '${strings.getText(key: 'vendor')} (${_selectedFilter.selectedOptionsCount(ListType.vendor, selectAllLabel)})',
        onTap: () => _openDocumentsFilter(ListType.vendor),
        labelColor: HBColors.purplePrimary,
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(
        horizontal: isWeb ? 0 : Dimens.dimen_16,
        vertical: Dimens.dimen_12,
      ),
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) SizedBox(width: Dimens.dimen_8),
            chips[i],
          ],
        ],
      ),
    );
  }

  String _dateFilterLabel(StringManager strings) {
    final response = _selectedFilter.responseObject;
    if (response is CafeteriaFiltersResponse) {
      final option = response.dateFilters
          .optionForKey(_selectedFilter.selectedDateFilterKey);
      if (option != null) return option.label;
    }
    return strings.getText(key: 'last_3_months');
  }

  Future<void> _openDocumentsFilter([ListType? initialType]) async {
    final updated = await FilterLauncher.open(
      context,
      filters: [
        FilterPresets.selectedFilters(),
        FilterPresets.dateRange(),
        FilterPresets.cities(),
        FilterPresets.companies(),
        FilterPresets.cafeterias(),
        FilterPresets.vendors(),
      ],
      selectedFilter: _selectedFilter,
      screen: filter_enums.Screen.documents,
      dateRange: _filterDateRange,
      initialType: initialType,
    );
    if (updated == null || !mounted) return;

    setState(() => _selectedFilter = updated);
    final response = updated.responseObject;
    final dateOption = response is CafeteriaFiltersResponse
        ? response.dateFilters.optionForKey(updated.selectedDateFilterKey)
        : null;
    _bloc.add(ApplyDocumentsFilter(
      cityIds: _selectedIds(updated, ListType.city),
      companyIds: _selectedIds(updated, ListType.company),
      cafeteriaIds: _selectedIds(updated, ListType.cafe),
      vendorIds: _selectedIds(updated, ListType.vendor),
      startDate: dateOption?.startDate ?? '',
      endDate: dateOption?.endDate ?? '',
    ));
  }

  List<int> _selectedIds(SelectedFilter filter, ListType type) {
    final ids = <int>{};
    for (final option
        in filter.optionsSelected[type]?.keys ?? const <Object>[]) {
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

  Widget _tabsAndSearch(DocumentsState state, {required bool isWeb}) {
    final tabs = _buildCategoryTabs(state);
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
          )),
          SizedBox(width: Dimens.dimen_12),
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

  Widget _buildCategoryTabs(DocumentsState state) {
    final categories = DocumentCategory.values;
    return Row(
      children: [
        for (int i = 0; i < categories.length; i++) ...[
          _categoryTab(categories[i], state),
          if (i != categories.length - 1) SizedBox(width: Dimens.dimen_8),
        ],
      ],
    );
  }

  Widget _categoryTab(DocumentCategory category, DocumentsState state) {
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
          horizontal: Dimens.dimen_12,
          vertical: Dimens.dimen_8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? HBColors.purpleSecondary : HBColors.greyLow,
          borderRadius: BorderRadius.circular(Dimens.dimen_24),
        ),
        child: HBTextView(
          data: '$label ($count)',
          style: TextStyles.getSubHeadingS2Style(),
          textColor: isSelected ? HBColors.purplePrimary : HBColors.blackLow,
        ),
      ),
    );
  }

  DocumentCategory _resolvedCategory(
      DocumentEntry entry, DocumentsState state) {
    if (entry.category != DocumentCategory.all) return entry.category;
    if (state.category != DocumentCategory.all) return state.category;
    return DocumentCategory.all;
  }

  List<TableColumnConfig<DocumentEntry>> _tableColumns() {
    return [
      TableColumnConfig<DocumentEntry>(
        keyName: 'category',
        headerText:
            inject<StringManager>().getText(key: 'documents_column_category'),
        headerFlex: 2,
        valueFlex: 2,
        columnType: ColumnType.custom,
        headerPadding: EdgeInsets.only(left: Dimens.dimen_12),
        valuePadding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_8,
          vertical: Dimens.dimen_8,
        ),
        customCellBuilder: (context, entry) => Align(
          alignment: Alignment.centerLeft,
          child: CategoryChip(category: _resolvedCategory(entry, _bloc.state)),
        ),
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'name',
        headerText:
            inject<StringManager>().getText(key: 'documents_column_name'),
        headerFlex: 8,
        valueFlex: 8,
        columnType: ColumnType.text,
        headerPadding: EdgeInsets.only(left: Dimens.dimen_12),
        valuePadding: EdgeInsets.only(
          left: Dimens.dimen_12,
          right: Dimens.dimen_6,
          top: Dimens.dimen_8,
          bottom: Dimens.dimen_8,
        ),
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'uploadedBy',
        headerText: inject<StringManager>()
            .getText(key: 'documents_column_uploaded_by'),
        headerFlex: 2,
        valueFlex: 2,
        columnType: ColumnType.custom,
        customCellBuilder: (context, entry) => HBTextView(
          data: entry.uploadedBy?.trim().isNotEmpty == true
              ? entry.uploadedBy!
              : '--',
          style: TextStyles.getSubHeadingS3Style(),
          textColor: HBColors.blackMedium,
          maxLines: 1,
          textOverflow: TextOverflow.ellipsis,
        ),
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'startDate',
        headerText: inject<StringManager>()
            .getText(key: 'documents_column_upload_date'),
        headerFlex: 2,
        valueFlex: 2,
        columnType: ColumnType.text,
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'endDate',
        headerText: inject<StringManager>()
            .getText(key: 'documents_column_expiry_date'),
        headerFlex: 2,
        valueFlex: 2,
        columnType: ColumnType.text,
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'status',
        headerText:
            inject<StringManager>().getText(key: 'documents_column_status'),
        headerFlex: 2,
        valueFlex: 2,
        columnType: ColumnType.custom,
        customCellBuilder: (context, entry) =>
            _documentStatusCell(entry, isWeb: true),
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'downloadUrl',
        headerText:
            inject<StringManager>().getText(key: 'documents_column_action'),
        headerFlex: 1,
        valueFlex: 1,
        columnType: ColumnType.image,
        headerPadding: EdgeInsets.only(left: Dimens.dimen_12),
        valuePadding: EdgeInsets.only(
          left: Dimens.dimen_12,
          right: Dimens.dimen_6,
          top: Dimens.dimen_11,
          bottom: Dimens.dimen_11,
        ),
        cellImagePath: FeatureImages.downloadIcon,
        onCellClick: (entry) => _onDownloadTap(entry.downloadUrl),
      ),
    ];
  }

  Widget _documentStatusCell(DocumentEntry entry, {required bool isWeb}) {
    final daysUntilExpiry = entry.daysUntilExpiry;
    final String status;
    final String detail;
    final Color color;
    if (daysUntilExpiry == null) {
      status = '--';
      detail = '';
      color = HBColors.blackMedium;
    } else if (daysUntilExpiry < 0) {
      final daysOverdue = -daysUntilExpiry;
      status = 'Expired';
      detail = '$daysOverdue ${daysOverdue == 1 ? 'day' : 'days'} overdue';
      color = HBColors.redPrimary;
    } else if (daysUntilExpiry <= 30) {
      status = 'Expiring';
      detail = 'in $daysUntilExpiry ${daysUntilExpiry == 1 ? 'day' : 'days'}';
      color = HBColors.yellowPrimary;
    } else {
      status = 'Valid';
      detail = '';
      color = HBColors.purplePrimary;
    }

    final statusWidgets = [
      HBTextView(
        data: status,
        style: isWeb
            ? TextStyles.getButtonTextSmallStyle()
            : TextStyles.getBodyB5Style(),
        textColor: color,
      ),
      if (detail.isNotEmpty)
        HBTextView(
          data: detail,
          style:
              isWeb ? TextStyles.getBodyB5Style() : TextStyles.getBodyB6Style(),
          textColor: color,
          maxLines: 1,
          textOverflow: TextOverflow.ellipsis,
        ),
    ];

    if (!isWeb) {
      return Row(
        children: [
          for (var index = 0; index < statusWidgets.length; index++) ...[
            if (index > 0) SizedBox(width: Dimens.dimen_4),
            statusWidgets[index],
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: statusWidgets,
    );
  }

  List<MobileCardConfig<DocumentEntry>> _mobileConfigs() {
    return [
      MobileCardConfig<DocumentEntry>(
        keyName: 'custom',
        fieldType: CardFieldType.custom,
        customBuilder: (context, entry) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HBTextView(
                      data: entry.name,
                      style: TextStyles.getBodyB2Style(),
                      textColor: HBColors.blackHigh,
                      maxLines: 2,
                      textOverflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: Dimens.dimen_8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: Dimens.dimen_1,
                          height: Dimens.dimen_52,
                          color: HBColors.purplePrimary,
                        ),
                        SizedBox(width: Dimens.dimen_6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _mobileKeyValue(
                                inject<StringManager>().getText(
                                  key: 'documents_column_uploaded_by',
                                ),
                                entry.uploadedBy?.trim().isNotEmpty == true
                                    ? entry.uploadedBy!
                                    : '--',
                              ),
                              _mobileKeyValue(
                                inject<StringManager>().getText(
                                  key: 'documents_column_upload_date',
                                ),
                                entry.startDate,
                              ),
                              SizedBox(height: Dimens.dimen_2),
                              _mobileKeyValue(
                                inject<StringManager>().getText(
                                  key: 'documents_column_expiry_date',
                                ),
                                entry.endDate,
                              ),
                              _mobileKeyValue(
                                inject<StringManager>().getText(
                                  key: 'documents_column_status',
                                ),
                                '',
                                valueWidget: _documentStatusCell(
                                  entry,
                                  isWeb: false,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CategoryChip(
                    category: _resolvedCategory(entry, _bloc.state),
                  ),
                  SizedBox(width: Dimens.dimen_10),
                  HbGestureDetector(
                    onTap: () => _onDownloadTap(entry.downloadUrl),
                    child: HBImages.getLocalSVGImage(
                      FeatureImages.downloadIcon,
                      context,
                      width: Dimens.dimen_24,
                      height: Dimens.dimen_24,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    ];
  }

  Widget _mobileKeyValue(
    String key,
    String value, {
    Widget? valueWidget,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: HBTextView(
            textAlignment: TextAlign.start,
            data: key,
            style: TextStyles.getBodyB6Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
        HBTextView(
          data: ':',
          style: TextStyles.getBodyB6Style(),
          textColor: HBColors.blackHigh,
        ),
        Expanded(
          flex: 2,
          child: valueWidget ??
              HBTextView(
                textAlignment: TextAlign.start,
                data: value,
                style: TextStyles.getBodyB6Style(),
                textColor: HBColors.blackMedium,
              ),
        ),
      ],
    );
  }

  void _onSearchChanged(String text) {
    _bloc.onSearchChanged(text);
  }

  void _onDownloadTap(String? url) {
    if ((url ?? '').isEmpty) {
      HbUtils.showToast(inject<StringManager>().getText(
        key: 'documents_download_not_ready',
      ));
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
