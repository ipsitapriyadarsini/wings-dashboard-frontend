import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/loader/hb_loader.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../../utils/app_utils.dart';
import 'paginated_table_shimmer.dart';
import 'table_pagination_bar.dart';
import '../model/mobile_card_config.dart';
import '../model/page_context.dart';
import '../model/table_column_config.dart';
import '../model/table_entity.dart';
import 'selectable_on_web.dart';

class PaginatedTableWidget<T extends TableEntry> extends StatefulWidget {
  final List<T> currentPageEntries;
  final List<T> allPageEntries;
  final Widget Function()? emptyStateBuilder;
  final Function(int pageNo) onPageNumberChange;
  final Function(int pageSize) onPageSizeChange;
  final bool isFilterApplied;
  final int currentPageNumber;
  final int currentPageSize;
  final PageContext pageContext;
  final List<TableColumnConfig<T>> columnConfigs;
  final List<MobileCardConfig<T>> mobileConfigs;
  final Function() addNewPage;
  final bool areMorePagesAvailable;
  final Function(T entry)? onRowTap;
  final Widget? mobileListHeader;
  final bool showShimmer;
  final bool showPaginationBar;
  final List<int> pageSizeOptions;
  final double tableBorderRadius;
  final double headerHeight;
  final Color? tableBackgroundColor;
  final EdgeInsetsGeometry? mobileCardMargin;
  final BoxDecoration Function(T entry, int rowIndex)?
      mobileCardDecorationBuilder;
  final bool shrinkWrapMobileList;

  const PaginatedTableWidget({
    super.key,
    required this.currentPageEntries,
    required this.allPageEntries,
    required this.onPageNumberChange,
    required this.onPageSizeChange,
    this.emptyStateBuilder,
    this.isFilterApplied = false,
    this.currentPageNumber = 1,
    this.currentPageSize = 10,
    required this.pageContext,
    required this.columnConfigs,
    required this.mobileConfigs,
    required this.areMorePagesAvailable,
    required this.addNewPage,
    this.onRowTap,
    this.mobileListHeader,
    this.showShimmer = false,
    this.showPaginationBar = true,
    this.pageSizeOptions = const [10, 20, 50, 100],
    this.tableBorderRadius = 8,
    this.headerHeight = 40,
    this.tableBackgroundColor,
    this.mobileCardMargin,
    this.mobileCardDecorationBuilder,
    this.shrinkWrapMobileList = false,
  });

  @override
  State<PaginatedTableWidget<T>> createState() =>
      _PaginatedTableWidgetState<T>();
}

class _PaginatedTableWidgetState<T extends TableEntry>
    extends State<PaginatedTableWidget<T>> {
  int hoverIndex = -1;
  bool _isRequestingNextPage = false;

  @override
  void didUpdateWidget(covariant PaginatedTableWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.allPageEntries.length != oldWidget.allPageEntries.length ||
        !widget.areMorePagesAvailable) {
      _isRequestingNextPage = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.showShimmer) {
      return _buildShimmerPlaceholder(context);
    }
    if (widget.currentPageEntries.isEmpty && !widget.isFilterApplied) {
      return widget.emptyStateBuilder?.call() ?? const SizedBox.shrink();
    }
    return AppUtils.isWebView(context) ? _webUi() : _mobileUi();
  }

  Widget _buildShimmerPlaceholder(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);
    final shimmer = PaginatedTableShimmer(
      isWeb: isWeb,
      embeddedInContentSlot: true,
    );

    if (!isWeb) {
      return ListView(
        shrinkWrap: widget.shrinkWrapMobileList,
        physics: widget.shrinkWrapMobileList
            ? const NeverScrollableScrollPhysics()
            : null,
        padding: EdgeInsets.only(bottom: Dimens.dimen_16),
        children: [
          if (widget.mobileListHeader != null) widget.mobileListHeader!,
          Padding(
            padding: EdgeInsets.fromLTRB(
              Dimens.dimen_16,
              Dimens.dimen_8,
              Dimens.dimen_16,
              0,
            ),
            child: shimmer,
          ),
        ],
      );
    }

    return shimmer;
  }

  Widget _webUi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _webTableUi(),
        if (widget.showPaginationBar) ...[
          SizedBox(height: Dimens.dimen_28),
          _paginationRowAtBottom(),
          if (widget.currentPageEntries.isNotEmpty)
            SizedBox(
              height: Dimens.dimen_100,
            ),
        ],
        if (widget.isFilterApplied && widget.currentPageEntries.isEmpty)
          Padding(
            padding: EdgeInsets.only(top: Dimens.dimen_16),
            child: HBTextView(
              data: inject<StringManager>().getText(key: 'no_results'),
              style: TextStyles.getHeadingH1Style(),
              textColor: HBColors.blackHigh,
            ),
          ),
      ],
    );
  }

  Widget _mobileUi() {
    if (widget.isFilterApplied && widget.currentPageEntries.isEmpty) {
      return ListView(
        shrinkWrap: widget.shrinkWrapMobileList,
        physics: widget.shrinkWrapMobileList
            ? const NeverScrollableScrollPhysics()
            : null,
        padding: EdgeInsets.only(bottom: Dimens.dimen_16),
        children: [
          if (widget.mobileListHeader != null) widget.mobileListHeader!,
          Padding(
            padding: EdgeInsets.fromLTRB(
              Dimens.dimen_16,
              Dimens.dimen_24,
              Dimens.dimen_16,
              Dimens.dimen_16,
            ),
            child: Center(
              child: HBTextView(
                data: inject<StringManager>().getText(key: 'no_results'),
                style: TextStyles.getSubHeadingS2Style(),
                textColor: HBColors.blackMedium,
              ),
            ),
          ),
        ],
      );
    }

    final hasHeader = widget.mobileListHeader != null;
    final headerCount = hasHeader ? 1 : 0;
    final dataCount = widget.allPageEntries.length;
    final hasLoader = widget.showPaginationBar &&
        widget.areMorePagesAvailable &&
        !widget.shrinkWrapMobileList;
    final totalCount = headerCount + dataCount + (hasLoader ? 1 : 0);

    return ListView.builder(
      shrinkWrap: widget.shrinkWrapMobileList,
      physics: widget.shrinkWrapMobileList
          ? const NeverScrollableScrollPhysics()
          : null,
      padding: EdgeInsets.only(bottom: Dimens.dimen_16),
      itemCount: totalCount,
      itemBuilder: (context, index) {
        if (hasHeader && index == 0) {
          return widget.mobileListHeader!;
        }
        final dataIndex = index - headerCount;
        if (hasLoader && dataIndex == dataCount) {
          if (!_isRequestingNextPage) {
            _isRequestingNextPage = true;
            widget.addNewPage();
          }
          return Center(
            child: HBLoader(
              padding: EdgeInsets.all(Dimens.dimen_12),
            ),
          );
        }
        final detail = widget.allPageEntries[dataIndex];
        return _buildMobileCard(detail, dataIndex);
      },
    );
  }

  Widget _buildMobileCard(T entry, int rowIndex) {
    return Container(
      margin: widget.mobileCardMargin ??
          EdgeInsets.only(
            left: Dimens.dimen_8,
            right: Dimens.dimen_8,
            top: Dimens.dimen_8,
          ),
      padding: EdgeInsets.symmetric(
        vertical: Dimens.dimen_12,
        horizontal: Dimens.dimen_12,
      ),
      decoration: widget.mobileCardDecorationBuilder?.call(entry, rowIndex) ??
          BoxDecoration(
            color: HBColors.whitePrimary,
            border: Border.all(color: HBColors.grayHigh, width: Dimens.dimen_1),
            borderRadius: BorderRadius.all(Radius.circular(Dimens.dimen_8)),
          ),
      child: HbGestureDetector(
        onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(entry),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: widget.mobileConfigs.map((config) {
            return _buildMobileCardField(entry, config, rowIndex);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMobileCardField(
      T entry, MobileCardConfig<T> config, int rowIndex) {
    final rawValue = entry.getValueMap()[config.keyName];
    final value = _textOrDash(rawValue?.toString());
    final label = config.labelKey?.isNotEmpty == true
        ? inject<StringManager>().getText(key: config.labelKey!)
        : '';

    if (config.fieldType == CardFieldType.custom &&
        (config.indexedCustomBuilder != null || config.customBuilder != null)) {
      return config.indexedCustomBuilder != null
          ? config.indexedCustomBuilder!(context, entry, rowIndex)
          : config.customBuilder!(context, entry);
    }

    if (config.fieldType == CardFieldType.title) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HBTextView(
            data: value,
            style: config.titleStyle ?? TextStyles.getHeadingH4Style(),
            textColor: config.valueColor ?? HBColors.blackHigh,
            textOverflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
          if (config.showDividerAfter) _buildDivider(),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '$label: ',
                style: TextStyles.getHeadingH2Style().copyWith(
                  color: HBColors.blackHigh,
                ),
              ),
              TextSpan(
                text: value,
                style: (config.valueStyle ?? TextStyles.getHeadingH2Style())
                    .copyWith(color: config.valueColor ?? HBColors.blackHigh),
              ),
            ],
          ),
        ),
        if (config.showDividerAfter) _buildDivider(),
      ],
    );
  }

  Widget _buildDivider() {
    return Column(
      children: [
        SizedBox(height: Dimens.dimen_8),
        Divider(height: Dimens.dimen_1, color: HBColors.grayHigh),
        SizedBox(height: Dimens.dimen_8),
      ],
    );
  }

  Widget _webTableUi() {
    return Container(
      padding: EdgeInsets.only(bottom: Dimens.dimen_2),
      decoration: BoxDecoration(
        color: widget.tableBackgroundColor,
        border: Border.all(color: HBColors.grayHigh, width: Dimens.dimen_1),
        borderRadius: BorderRadius.circular(widget.tableBorderRadius),
      ),
      child: Column(
        children: [
          _buildTableHeader(),
          // Header stays outside so its sort controls keep the pointer cursor;
          // data rows become copyable (rows here aren't row-tap clickable).
          SelectableOnWeb(child: _buildTableBody()),
        ],
      ),
    );
  }

  Widget _paginationRowAtBottom() {
    if (widget.isFilterApplied && widget.currentPageEntries.isEmpty) {
      return Container();
    }
    return TablePaginationBar(
      currentPageNumber: widget.currentPageNumber,
      currentPageSize: widget.currentPageSize,
      totalPages: widget.pageContext.totalPages,
      pageSizeOptions: widget.pageSizeOptions,
      onPageNumberChange: widget.onPageNumberChange,
      onPageSizeChange: widget.onPageSizeChange,
    );
  }

  Widget _buildTableHeader() {
    return SizedBox(
      height: widget.headerHeight,
      child: Row(
        children: widget.columnConfigs.map((config) {
          final textWidget = config.headerBuilder != null
              ? config.headerBuilder!(context)
              : HBTextView(
                  data: config.headerText,
                  style: config.headerTextStyle ??
                      TextStyles.getSubHeadingS2Style(),
                  textColor: HBColors.blackHigh,
                );
          return Expanded(
            flex: config.headerFlex,
            child: Padding(
              padding: config.headerPadding ?? EdgeInsets.zero,
              child: Align(
                alignment: config.headerAlignment,
                child: config.onHeaderClick == null
                    ? textWidget
                    : HbGestureDetector(
                        onTap: config.onHeaderClick,
                        child: textWidget,
                      ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTableBody() {
    return Column(
      children: widget.currentPageEntries.asMap().entries.map((entry) {
        final index = entry.key;
        final row = entry.value;
        return Container(
          color: index == hoverIndex
              ? HBColors.greyLight
              : index.isEven
                  ? HBColors.secondaryBackground
                  : HBColors.primaryBackground,
          child: InkWell(
            hoverColor: HBColors.greyLight,
            onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(row),
            onHover: (value) => setState(() => hoverIndex = value ? index : -1),
            child: Row(
              children: widget.columnConfigs.map((config) {
                return Expanded(
                  flex: config.valueFlex,
                  child: _buildTableCell(row, config, index),
                );
              }).toList(),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTableCell(T entry, TableColumnConfig<T> config, int rowIndex) {
    if (config.columnType == ColumnType.custom &&
        (config.indexedCellBuilder != null ||
            config.customCellBuilder != null)) {
      return Padding(
        padding: config.valuePadding ??
            EdgeInsets.only(
              right: Dimens.dimen_8,
              top: Dimens.dimen_11,
              bottom: Dimens.dimen_11,
            ),
        child: config.indexedCellBuilder != null
            ? config.indexedCellBuilder!(context, entry, rowIndex)
            : config.customCellBuilder!(context, entry),
      );
    }
    if (config.columnType == ColumnType.image && config.cellImagePath != null) {
      return Padding(
        padding: config.valuePadding ??
            EdgeInsets.only(
              right: Dimens.dimen_8,
              top: Dimens.dimen_11,
              bottom: Dimens.dimen_11,
            ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: HbGestureDetector(
            onTap: config.onCellClick == null
                ? null
                : () => config.onCellClick!(entry),
            child: HBImages.getLocalSVGImage(
              config.cellImagePath!,
              context,
              width: Dimens.dimen_24,
              height: Dimens.dimen_24,
            ),
          ),
        ),
      );
    }

    String text = _textOrDash(entry.getValueMap()[config.keyName]?.toString());
    if (config.textTransformer != null) {
      text = config.textTransformer!(text);
    }

    return Padding(
      padding: config.valuePadding ??
          EdgeInsets.only(
            right: Dimens.dimen_8,
            top: Dimens.dimen_11,
            bottom: Dimens.dimen_11,
          ),
      child: HBTextView(
        data: text,
        style: config.cellTextStyle ?? TextStyles.getSubHeadingS3Style(),
        textColor: config.cellTextColor ?? HBColors.blackMedium,
        textOverflow: TextOverflow.ellipsis,
        maxLines: 2,
      ),
    );
  }

  String _textOrDash(String? text) {
    final value = text?.trim() ?? '';
    return value.isEmpty ? '--' : value;
  }
}
