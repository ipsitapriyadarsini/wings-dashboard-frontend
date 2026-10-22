import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../utils/feature_images.dart';
import '../model/insight_item.dart';
import 'insight_filter_chip.dart';
import 'insight_tag.dart';
import 'panel_frame.dart';
import 'table_pagination.dart';

/// "Insights & Actionable": filter chips per gap type above a list of the
/// cafeterias that need attention. Picking a chip filters the list, which is
/// shown a page at a time.
class InsightsSection extends StatefulWidget {
  final List<InsightItem> items;

  const InsightsSection({super.key, required this.items});

  @override
  State<InsightsSection> createState() => _InsightsSectionState();
}

class _InsightsSectionState extends State<InsightsSection> {
  /// Below this width the header and rows stack instead of sitting in a row.
  static const double _wideLayoutMinWidth = 700;

  static const List<int> _pageSizeOptions = [10, 20, 50];

  /// The selected gap type; null shows every insight.
  InsightType? _selectedType;

  /// 1-based number of the page being shown.
  int _page = 1;
  int _pageSize = _pageSizeOptions.first;

  /// Insights matching the selected gap type, across all pages.
  List<InsightItem> get _filteredItems => _selectedType == null
      ? widget.items
      : widget.items.where((item) => item.type == _selectedType).toList();

  int _totalPages(int itemCount) =>
      itemCount == 0 ? 1 : (itemCount / _pageSize).ceil();

  void _selectType(InsightType? type) {
    setState(() {
      _selectedType = type;
      _page = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideLayoutMinWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context, isWide),
            SizedBox(height: Dimens.dimen_16),
            _buildList(isWide),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, bool isWide) {
    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HBImages.getLocalSVGImage(
          FeatureImages.disclaimer,
          context,
          width: Dimens.dimen_28,
          height: Dimens.dimen_28,
        ),
        SizedBox(width: Dimens.dimen_12),
        Flexible(
          child: HBTextView(
            data: inject<StringManager>().getText(key: 'insights_actionable'),
            style: TextStyles.getDisplayD4Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
      ],
    );

    if (!isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          SizedBox(height: Dimens.dimen_12),
          _buildChips(WrapAlignment.start),
        ],
      );
    }
    return Row(
      children: [
        title,
        SizedBox(width: Dimens.dimen_24),
        Expanded(child: _buildChips(WrapAlignment.end)),
      ],
    );
  }

  Widget _buildChips(WrapAlignment alignment) {
    final strings = inject<StringManager>();

    return Wrap(
      alignment: alignment,
      spacing: Dimens.dimen_8,
      runSpacing: Dimens.dimen_8,
      children: [
        InsightFilterChip(
          label: '${strings.getText(key: 'filter_all')} '
              '(${widget.items.length})',
          selected: _selectedType == null,
          onTap: () => _selectType(null),
        ),
        for (final type in InsightType.values)
          InsightFilterChip(
            label: '${strings.getText(key: type.labelKey)} '
                '(${widget.items.where((item) => item.type == type).length})',
            selected: _selectedType == type,
            onTap: () => _selectType(type),
          ),
      ],
    );
  }

  Widget _buildList(bool isWide) {
    final filtered = _filteredItems;
    final totalPages = _totalPages(filtered.length);
    final page = _page.clamp(1, totalPages);
    final pageItems =
        filtered.skip((page - 1) * _pageSize).take(_pageSize).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        PanelFrame(
          child: pageItems.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(Dimens.dimen_24),
                  child: Center(
                    child: HBTextView(
                      data: inject<StringManager>().getText(key: 'no_results'),
                      style: TextStyles.getBodyB3Style(),
                      textColor: HBColors.blackLow,
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < pageItems.length; i++)
                      _InsightRow(
                        item: pageItems[i],
                        isWide: isWide,
                        striped: i.isOdd,
                      ),
                  ],
                ),
        ),
        SizedBox(height: Dimens.dimen_16),
        TablePagination(
          currentPage: page,
          totalPages: totalPages,
          pageSize: _pageSize,
          pageSizeOptions: _pageSizeOptions,
          onPageChanged: (value) => setState(() => _page = value),
          onPageSizeChanged: (value) => setState(() {
            _pageSize = value;
            _page = 1;
          }),
        ),
      ],
    );
  }
}

class _InsightRow extends StatelessWidget {
  final InsightItem item;
  final bool isWide;

  /// Whether the row gets the grey background of every other table row.
  final bool striped;

  const _InsightRow({
    required this.item,
    required this.isWide,
    required this.striped,
  });

  static const double _wideRowHeight = 50;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Wide rows share one height; narrow rows stack three lines and grow.
      height: isWide ? Dimens.getAdjustedDimen(_wideRowHeight) : null,
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_16,
        vertical: isWide ? 0 : Dimens.dimen_12,
      ),
      color: striped ? HBColors.secondaryBackground : HBColors.whitePrimary,
      child: isWide ? _buildWide() : _buildNarrow(),
    );
  }

  Widget _buildWide() {
    return Row(
      children: [
        Expanded(flex: 3, child: _name()),
        Expanded(flex: 3, child: _secondary(item.city)),
        Expanded(flex: 4, child: _secondary(item.description)),
        Expanded(
          flex: 3,
          child: Align(alignment: Alignment.centerLeft, child: _tag()),
        ),
        _chevron(),
      ],
    );
  }

  Widget _buildNarrow() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _name(),
              SizedBox(height: Dimens.dimen_2),
              _secondary('${item.city} • ${item.description}'),
              SizedBox(height: Dimens.dimen_8),
              _tag(),
            ],
          ),
        ),
        _chevron(),
      ],
    );
  }

  Widget _name() {
    return HBTextView(
      data: item.cafeteriaName,
      style: TextStyles.getBodyB2Style(),
      textColor: HBColors.blackHigh,
      maxLines: 1,
      textOverflow: TextOverflow.ellipsis,
    );
  }

  Widget _secondary(String text) {
    return HBTextView(
      data: text,
      style: TextStyles.getBodyB3Style(),
      textColor: HBColors.blackLow,
      maxLines: 1,
      textOverflow: TextOverflow.ellipsis,
    );
  }

  Widget _tag() => InsightTag(type: item.type);

  Widget _chevron() {
    return Icon(
      Icons.chevron_right,
      size: Dimens.dimen_24,
      color: HBColors.blackLow,
    );
  }
}
