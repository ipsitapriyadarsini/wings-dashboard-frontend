import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../../../model/cafeteria_filters_response.dart';
import '../../filter_home_screen/model/enums.dart';
import '../../filter_home_screen/model/models.dart';
import 'selected_options_list.dart';

class SelectedOptionUI extends StatefulWidget {
  final SelectedFilter selectedFilter;
  final List<FilterData> filterData;
  const SelectedOptionUI({
    super.key,
    required this.selectedFilter,
    required this.filterData,
  });

  @override
  State<SelectedOptionUI> createState() => _SelectedOptionUIState();
}

class _SelectedOptionUIState extends State<SelectedOptionUI> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.only(top: Dimens.dimen_24),
      children: getChildren(),
    );
  }

  List<Widget> getChildren() {
    List<Widget> widgets = [];
    for (var filterData in widget.filterData) {
      switch (filterData.filterType) {
        case FilterType.checkboxList:
          final items =
              widget.selectedFilter.optionsSelected[filterData.listType];
          if (items != null && items.isNotEmpty) {
            widgets.add(Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HBTextView(
                    data:
                        "${filterData.filterLabel} (${filterData.selectedCount})",
                    style: TextStyles.getHeadingH4Style(),
                    textColor: HBColors.blackHigh,
                  ),
                  SizedBox(height: Dimens.dimen_14),
                  SelectedOptionsList(
                    listType: filterData.listType,
                    items: items,
                  ),
                  SizedBox(height: Dimens.dimen_14),
                ],
              ),
            ));
          }
        case FilterType.dateRangePicker:
          final response = widget.selectedFilter.responseObject;
          final option = response is CafeteriaFiltersResponse
              ? response.dateFilters
                  .optionForKey(widget.selectedFilter.selectedDateFilterKey)
              : null;
          if (option != null) {
            widgets.add(Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HBTextView(
                    data: filterData.filterLabel,
                    style: TextStyles.getHeadingH4Style(),
                    textColor: HBColors.blackHigh,
                  ),
                  SizedBox(height: Dimens.dimen_14),
                  HBTextView(
                    data: '${option.label} (${option.rangeDisplay})',
                    style: TextStyles.getBodyB3Style(),
                    textColor: HBColors.blackMedium,
                  ),
                  SizedBox(height: Dimens.dimen_14),
                ],
              ),
            ));
          }
        case FilterType.datePicker:
        case FilterType.selectedFilters:
          break;
      }
    }
    return widgets;
  }
}
