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
import 'package:core_logic/features/documents/shared/widget/paginated_table_widget.dart';
import 'package:core_logic/features/documents/widget/document_error_tile.dart';
import 'package:core_logic/features/documents/widget/document_filters.dart';
import 'package:core_logic/features/documents/widget/document_mobile_card_config.dart';
import 'package:core_logic/features/documents/widget/document_table_columns.dart';
import 'package:core_logic/features/utils/app_utils.dart';
import 'package:core_logic/features/utils/feature_images.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  late final DocumentsBloc _bloc;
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
            DocumentFilters(
              isWeb: true,
              onApply: _bloc.add,
            ),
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
          DocumentFilters(
            isWeb: false,
            onApply: _bloc.add,
          ),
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
                        border: Border.all(
                            color: HBColors.grayHigh, width: Dimens.dimen_1),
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
                              columnConfigs: DocumentTableColumns.build(
                                selectedCategory: state.category,
                                onDownload: (entry) =>
                                    _onDownloadTap(entry.downloadUrl),
                              ),
                              mobileConfigs: DocumentMobileCardConfig.build(
                                selectedCategory: state.category,
                                onDownload: (entry) =>
                                    _onDownloadTap(entry.downloadUrl),
                              ),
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

  void _onSearchChanged(String text) {
    _bloc.onSearchChanged(text);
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
