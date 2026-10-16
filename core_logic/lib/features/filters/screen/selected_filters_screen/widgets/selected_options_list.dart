import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../multi_selection_filter/model/list_data_types.dart';
import '../../multi_selection_filter/model/mutli_selection_list_type.dart';

class SelectedOptionsList extends StatefulWidget {
  final ListType listType;
  final Map<dynamic, bool> items;

  const SelectedOptionsList({
    super.key,
    required this.listType,
    required this.items,
  });

  @override
  State<SelectedOptionsList> createState() => _SelectedOptionsListState();
}

class _SelectedOptionsListState extends State<SelectedOptionsList> {
  List<Object> sortedItems = [];

  @override
  Widget build(BuildContext context) {
    sortedItems = prepareList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: getChildren(),
    );
  }

  List<Object> prepareList() {
    List<Object> selectedActiveEntities = [];
    List<Object> selectedInactiveEntities = [];
    List<Object> finalList = [];

    widget.items.forEach((key, value) {
      if (widget.listType == ListType.cafe && key is LocationForFilter) {
        if (key.active == 1) {
          selectedActiveEntities.add(key);
        } else {
          selectedInactiveEntities.add(key);
        }
      } else {
        if (key is String &&
            key != inject<StringManager>().getText(key: "select_all")) {
          selectedActiveEntities.add(key);
        } else if (key is! String) {
          selectedActiveEntities.add(key);
        }
      }
    });

    selectedActiveEntities.sort((a, b) => alphabeticalSorting(a, b));
    selectedInactiveEntities.sort((a, b) => alphabeticalSorting(a, b));

    finalList.addAll(selectedActiveEntities);
    finalList.addAll(selectedInactiveEntities);
    return finalList;
  }

  int alphabeticalSorting(Object a, Object b) {
    String label1 = "", label2 = "";
    if (a is CityForFilter && b is CityForFilter) {
      label1 = a.cityName.toLowerCase();
      label2 = b.cityName.toLowerCase();
    } else if (a is CompanyForFilter && b is CompanyForFilter) {
      label1 = a.companyName.toLowerCase();
      label2 = b.companyName.toLowerCase();
    } else if (a is LocationForFilter && b is LocationForFilter) {
      label1 = a.locationName.toLowerCase();
      label2 = b.locationName.toLowerCase();
    } else if (a is VendorForFilter && b is VendorForFilter) {
      label1 = a.vendorName.toLowerCase();
      label2 = b.vendorName.toLowerCase();
    } else if (a is OccasionForFilter && b is OccasionForFilter) {
      label1 = a.name.toLowerCase();
      label2 = b.name.toLowerCase();
    } else if (a is EmployeeTypeForFilter && b is EmployeeTypeForFilter) {
      label1 = a.name.toLowerCase();
      label2 = b.name.toLowerCase();
    } else if (a is String && b is String) {
      label1 = a.toLowerCase();
      label2 = b.toLowerCase();
    }
    return label1.compareTo(label2);
  }

  List<Widget> getChildren() {
    List<Widget> widgets = [];
    for (var key in sortedItems) {
      String label = "";
      int active = 1;
      switch (widget.listType) {
        case ListType.city:
          if (key is CityForFilter) label = key.cityName;
        case ListType.company:
          if (key is CompanyForFilter) label = key.companyName;
        case ListType.cafe:
          if (key is LocationForFilter) {
            label = key.locationName;
            active = key.active;
          }
        case ListType.status:
          if (key is StatusForFilter) label = key.statusDisplayName;
        case ListType.defaultList:
          if (key is DefaultListFilter) label = key.value;
        case ListType.vendor:
          if (key is VendorForFilter) {
            label = key.vendorName;
            active = key.active;
          }
        case ListType.sourceState:
          if (key is SourceStateForFilter) label = key.value;
        case ListType.occasion:
          if (key is OccasionForFilter) {
            label = "${key.name} (${key.companyName})";
          }
        case ListType.employeeType:
          if (key is EmployeeTypeForFilter) {
            label = "${key.name} (${key.companyName})";
          }
      }
      widgets.add(Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HBTextView(
            data: label,
            style: TextStyles.getSubHeadingS1Style(),
            textColor: HBColors.blackMedium,
          ),
          if (active != 1)
            HBTextView(
              data: inject<StringManager>().getText(key: "inactive"),
              style: TextStyles.getBodyB5Style(),
              textColor: HBColors.redPrimary,
            ),
          SizedBox(height: Dimens.dimen_16),
        ],
      ));
    }
    return widgets;
  }
}
