import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

class TablePaginationBar extends StatelessWidget {
  final int currentPageNumber;
  final int currentPageSize;
  final int totalPages;
  final List<int> pageSizeOptions;
  final ValueChanged<int> onPageNumberChange;
  final ValueChanged<int> onPageSizeChange;

  const TablePaginationBar({
    super.key,
    required this.currentPageNumber,
    required this.currentPageSize,
    required this.totalPages,
    required this.pageSizeOptions,
    required this.onPageNumberChange,
    required this.onPageSizeChange,
  });

  @override
  Widget build(BuildContext context) {
    final rowWidgets = <Widget>[];
    if (currentPageNumber != 1) {
      rowWidgets.add(
        HbGestureDetector(
          onTap: () => onPageNumberChange(currentPageNumber - 1),
          child: SizedBox(
            width: Dimens.dimen_64,
            child:HBTextView(
              data: inject<StringManager>().getText(key: 'prev'),
              style: TextStyles.getHeadingH2RegStyle(),
              textColor: HBColors.blackHigh,
            ),
          ),
        ),
      );
    }

    rowWidgets.addAll(_buildPageNumbers());

    if (currentPageNumber < totalPages) {
      rowWidgets.add(
        HbGestureDetector(
          onTap: () => onPageNumberChange(currentPageNumber + 1),
          child: SizedBox(
            width: Dimens.dimen_64,
            child:HBTextView(
              data: inject<StringManager>().getText(key: 'next'),
              style: TextStyles.getHeadingH2RegStyle(),
              textColor: HBColors.blackHigh,
            ),
          ),
        ),
      );
    }

    rowWidgets.add(SizedBox(width: Dimens.dimen_36));
    rowWidgets.add(HBTextView(
      data: inject<StringManager>().getText(key: 'showing'),
      style: TextStyles.getHeadingH2RegStyle(),
      textColor: HBColors.blackHigh,
    ));
    rowWidgets.add(
      Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_12,
          vertical: Dimens.dimen_4,
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: currentPageSize,
            items: pageSizeOptions.map((size) {
              return DropdownMenuItem<int>(
                value: size,
                child: HBTextView(
                  data: '$size',
                  style: TextStyles.getHeadingH2RegStyle(),
                  textColor: HBColors.blackHigh,
                ),
              );
            }).toList(),
            onChanged: (newSize) {
              if (newSize != null) {
                onPageSizeChange(newSize);
                if (currentPageNumber != 1) onPageNumberChange(1);
              }
            },
            icon: const Icon(Icons.arrow_drop_down, color: HBColors.blackHigh),
            dropdownColor: HBColors.primaryBackground,
            style: TextStyles.getHeadingH2RegStyle(),
          ),
        ),
      ),
    );
    rowWidgets.add(HBTextView(
      data: inject<StringManager>().getText(key: 'entries_per_page'),
      style: TextStyles.getHeadingH2RegStyle(),
      textColor: HBColors.blackHigh,
    ));

    return SizedBox(
      height: Dimens.dimen_40,
      child: Align(
        alignment: Alignment.centerRight,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: rowWidgets),
        ),
      ),
    );
  }

  List<Widget> _buildPageNumbers() {
    return _getPagesToShow().map((pageNum) {
      return HbGestureDetector(
        onTap: () => onPageNumberChange(pageNum),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: pageNum == currentPageNumber
                ? HBColors.purpleSecondary
                : HBColors.primaryBackground,
          ),
          width: Dimens.dimen_40,
          child: Center(
            child: HBTextView(
              data: '$pageNum',
              style: TextStyles.getHeadingH2RegStyle(),
              textColor: HBColors.blackHigh,
            ),
          ),
        ),
      );
    }).toList();
  }

  List<int> _getPagesToShow({int itemsPerPage = 5}) {
    int groupStart =
        ((currentPageNumber - 1) ~/ itemsPerPage) * itemsPerPage + 1;
    int groupEnd = groupStart + itemsPerPage - 1;
    if (groupEnd > totalPages) groupEnd = totalPages;
    return List.generate(groupEnd - groupStart + 1, (i) => groupStart + i);
  }
}
