import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

/// Table footer: "< Prev 1 2 3 4 5 Next >" and a "Showing N entries/page"
/// picker. Pages are 1-based. At most [_maxVisiblePages] page numbers show,
/// centred on the current page where possible.
class TablePagination extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int pageSize;
  final List<int> pageSizeOptions;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPageSizeChanged;

  const TablePagination({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.pageSize,
    required this.pageSizeOptions,
    required this.onPageChanged,
    required this.onPageSizeChanged,
  });

  static const int _maxVisiblePages = 5;

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final hasPrev = currentPage > 1;
    final hasNext = currentPage < totalPages;

    final firstPage =
        (currentPage - _maxVisiblePages ~/ 2).clamp(1, _firstPageUpperBound());
    final lastPage = (firstPage + _maxVisiblePages - 1).clamp(1, totalPages);

    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Dimens.dimen_4,
      runSpacing: Dimens.dimen_8,
      children: [
        _textButton(
          label: strings.getText(key: 'prev'),
          enabled: hasPrev,
          onTap: () => onPageChanged(currentPage - 1),
        ),
        for (var page = firstPage; page <= lastPage; page++) _pageNumber(page),
        _textButton(
          label: strings.getText(key: 'next'),
          enabled: hasNext,
          onTap: () => onPageChanged(currentPage + 1),
        ),
        SizedBox(width: Dimens.dimen_36),
        _buildPageSizePicker(context, strings),
      ],
    );
  }

  /// The highest first page that still leaves a full window of page numbers.
  int _firstPageUpperBound() =>
      (totalPages - _maxVisiblePages + 1).clamp(1, totalPages);

  Widget _textButton({
    required String label,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return HbGestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: Dimens.dimen_64,
        height: Dimens.dimen_40,
        alignment: Alignment.center,
        child: HBTextView(
          data: label,
          style: TextStyles.getHeadingH2RegStyle(),
          textColor: enabled ? HBColors.blackHigh : HBColors.blackLow,
        ),
      ),
    );
  }

  Widget _pageNumber(int page) {
    final selected = page == currentPage;

    return HbGestureDetector(
      onTap: () => onPageChanged(page),
      child: Container(
        width: Dimens.dimen_40,
        height: Dimens.dimen_40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? HBColors.purpleSecondary : null,
          shape: BoxShape.circle,
        ),
        child: HBTextView(
          data: '$page',
          style: TextStyles.getHeadingH2RegStyle(),
          textColor: HBColors.blackHigh,
        ),
      ),
    );
  }

  Widget _buildPageSizePicker(BuildContext context, StringManager strings) {
    final textStyle = TextStyles.getHeadingH2RegStyle();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HBTextView(
          data: strings.getText(key: 'showing'),
          style: textStyle,
          textColor: HBColors.blackHigh,
        ),
        PopupMenuButton<int>(
          initialValue: pageSize,
          onSelected: onPageSizeChanged,
          tooltip: '',
          color: HBColors.whitePrimary,
          itemBuilder: (context) => [
            for (final option in pageSizeOptions)
              PopupMenuItem<int>(
                value: option,
                child: HBTextView(
                  data: '$option',
                  style: textStyle,
                  textColor: HBColors.blackHigh,
                ),
              ),
          ],
          child: Padding(
            padding: EdgeInsets.only(left: Dimens.dimen_8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HBTextView(
                  data: '$pageSize',
                  style: TextStyles.getHeadingH2Style(),
                  textColor: HBColors.blackHigh,
                ),
                HBImages.getLocalSVGImage(
                  HBImages.hbSpinnerClose,
                  context,
                  width: Dimens.dimen_20,
                  height: Dimens.dimen_20,
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: Dimens.dimen_8),
        HBTextView(
          data: strings.getText(key: 'entries_per_page'),
          style: textStyle,
          textColor: HBColors.blackHigh,
        ),
      ],
    );
  }
}
