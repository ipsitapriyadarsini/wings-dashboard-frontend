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

import '../../../dashboard/widgets/table_pagination.dart';
import '../../../utils/app_utils.dart';
import 'paginated_table_shimmer.dart';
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
  /// The web header's height; null lets [rowPadding] size it.
  final double? headerHeight;

  /// Space between two columns of the web table.
  final double columnGap;

  /// Padding inside the header and every row of the web table. When set, the
  /// cells drop their own default padding.
  final EdgeInsetsGeometry? rowPadding;

  /// Below this width the web table scrolls sideways instead of squeezing
  /// its columns.
  final double? minTableWidth;

  /// Padding inside a phone card.
  final EdgeInsetsGeometry? mobileCardPadding;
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
    this.columnGap = 0,
    this.rowPadding,
    this.minTableWidth,
    this.mobileCardPadding,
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _webTableUi(),
        if (widget.showPaginationBar) ...[
          SizedBox(height: Dimens.dimen_16),
          _paginationRowAtBottom(),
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
      // An embedded list ends flush with the card around it.
      padding: widget.shrinkWrapMobileList
          ? EdgeInsets.zero
          : EdgeInsets.only(bottom: Dimens.dimen_16),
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
      padding: widget.mobileCardPadding ??
          EdgeInsets.symmetric(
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
    final table = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: widget.tableBackgroundColor,
        border: Border.all(color: HBColors.grayHigh, width: Dimens.dimen_1),
        borderRadius: BorderRadius.circular(widget.tableBorderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTableHeader(),
          // Header stays outside so its sort controls keep the pointer cursor;
          // data rows become copyable (rows here aren't row-tap clickable).
          SelectableOnWeb(child: _buildTableBody()),
        ],
      ),
    );

    final minWidth = widget.minTableWidth;
    if (minWidth == null) return table;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= minWidth) return table;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: minWidth, child: table),
        );
      },
    );
  }

  Widget _paginationRowAtBottom() {
    if (widget.isFilterApplied && widget.currentPageEntries.isEmpty) {
      return Container();
    }
    final totalPages = widget.pageContext.totalPages;
    return TablePagination(
      currentPage: widget.currentPageNumber,
      // The API sends 0 pages for an empty list.
      totalPages: totalPages < 1 ? 1 : totalPages,
      pageSize: widget.currentPageSize,
      pageSizeOptions: widget.pageSizeOptions,
      onPageChanged: widget.onPageNumberChange,
      onPageSizeChanged: widget.onPageSizeChange,
    );
  }

  /// One line of the web table: [cells] in their columns, in the order of
  /// [PaginatedTableWidget.columnConfigs].
  Widget _buildColumns(List<Widget> cells, {required bool isHeader}) {
    final children = <Widget>[];
    for (var i = 0; i < cells.length; i++) {
      final config = widget.columnConfigs[i];
      if (i > 0 && widget.columnGap > 0) {
        children.add(SizedBox(width: widget.columnGap));
      }
      children.add(
        config.width != null
            ? SizedBox(width: config.width, child: cells[i])
            : Expanded(
                flex: isHeader ? config.headerFlex : config.valueFlex,
                child: cells[i],
              ),
      );
    }

    final row = Row(children: children);
    final padding = widget.rowPadding;
    return padding == null ? row : Padding(padding: padding, child: row);
  }

  Widget _buildTableHeader() {
    final header = _buildColumns(
      [
        for (final config in widget.columnConfigs) _buildHeaderCell(config),
      ],
      isHeader: true,
    );
    final height = widget.headerHeight;
    return height == null ? header : SizedBox(height: height, child: header);
  }

  Widget _buildHeaderCell(TableColumnConfig<T> config) {
    // A heading a little wider than its column is scaled down, not cut.
    final textWidget = config.headerBuilder != null
        ? config.headerBuilder!(context)
        : FittedBox(
            fit: BoxFit.scaleDown,
            alignment: config.headerAlignment,
            child: HBTextView(
              data: config.headerText,
              style:
                  config.headerTextStyle ?? TextStyles.getSubHeadingS2Style(),
              textColor: HBColors.blackHigh,
            ),
          );
    return Padding(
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
    );
  }

  Widget _buildTableBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
            child: _buildColumns(
              [
                for (final config in widget.columnConfigs)
                  _buildTableCell(row, config, index),
              ],
              isHeader: false,
            ),
          ),
        );
      }).toList(),
    );
  }

  /// A cell's own padding, unless its column sets one. None when the row
  /// already has [PaginatedTableWidget.rowPadding].
  EdgeInsetsGeometry get _defaultCellPadding => widget.rowPadding != null
      ? EdgeInsets.zero
      : EdgeInsets.only(
          right: Dimens.dimen_8,
          top: Dimens.dimen_11,
          bottom: Dimens.dimen_11,
        );

  Widget _buildTableCell(T entry, TableColumnConfig<T> config, int rowIndex) {
    final padding = config.valuePadding ?? _defaultCellPadding;

    if (config.columnType == ColumnType.custom &&
        (config.indexedCellBuilder != null ||
            config.customCellBuilder != null)) {
      return Padding(
        padding: padding,
        child: config.indexedCellBuilder != null
            ? config.indexedCellBuilder!(context, entry, rowIndex)
            : config.customCellBuilder!(context, entry),
      );
    }

    if (config.columnType == ColumnType.image && config.cellImagePath != null) {
      return Padding(
        padding: padding,
        child: Align(
          alignment: config.valueAlignment,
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
    final textWidget = HBTextView(
      data: text,
      style: config.cellTextStyle ?? TextStyles.getSubHeadingS3Style(),
      textColor: config.cellTextColor ?? HBColors.blackMedium,
      textOverflow: config.maxLines == 1 ? null : TextOverflow.ellipsis,
      maxLines: config.maxLines,
    );
    return Padding(
      padding: padding,
      child: Align(
        alignment: config.valueAlignment,
        child: config.maxLines == 1
            ? FittedBox(
                fit: BoxFit.scaleDown,
                alignment: config.valueAlignment,
                child: textWidget,
              )
            : textWidget,
      ),
    );
  }

  String _textOrDash(String? text) {
    final value = text?.trim() ?? '';
    return value.isEmpty ? '--' : value;
  }
}
