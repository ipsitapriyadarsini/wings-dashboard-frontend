import 'package:core_flutter/core/ds_widgets/checkbox/checkboxState/checkbox_state.dart';
import 'package:core_flutter/core/ds_widgets/checkbox/widget/checkbox_widget.dart';
import 'package:core_flutter/core/ds_widgets/radiobutton/widget/hb_radio_button.dart';
import 'package:core_flutter/core/ds_widgets/search_bar/hb_search_bar.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../filter_home_screen/model/enums.dart';
import 'model/list_data_types.dart';
import 'model/mutli_selection_list_type.dart';

class SearchBarWithList extends StatefulWidget {
  final Map<Object, int> originalList;
  final ListType listType;
  final OptionType optionType;
  final String searchBarLabel;
  final bool selectAllOption;
  final TextEditingController? searchBarController;
  final bool sortingRequired;
  final List<Object> initialDisplayList;

  final Map<Object, bool> selectedOptions;
  final Function(Map<Object, bool>, bool) onItemSelected;

  const SearchBarWithList({
    super.key,
    required this.originalList,
    required this.listType,
    required this.optionType,
    required this.searchBarLabel,
    required this.selectAllOption,
    this.searchBarController,
    required this.selectedOptions,
    required this.onItemSelected,
    this.sortingRequired = false,
    required this.initialDisplayList,
  });

  @override
  State<SearchBarWithList> createState() => _SearchBarWithListState();
}

class _SearchBarWithListState extends State<SearchBarWithList> {
  List<Object> listToBeDisplayed = [];
  List<Object> originalSortedList = [];
  String selectAllString = inject<StringManager>().getText(key: 'select_all');

  @override
  Widget build(BuildContext context) {
    String searchText = widget.searchBarController?.text.trim() ?? "";

    if (searchText.length > 2) {
      getListToBePopulated(searchText);
    } else {
      getListToBePopulated("");
    }

    return Column(
      children: [
        if (isSearchFieldAvailable()) ...[
          SizedBox(height: Dimens.dimen_20),
          HBSearchBar(
            widget.searchBarLabel,
            widget.searchBarController ?? TextEditingController(),
            onChanged: (String text) {
              setState(() {
                if (text.length > 2) {
                  widget.selectedOptions.remove(selectAllString);
                }
              });
            },
          ),
        ],
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.only(top: Dimens.dimen_24),
            itemCount: listToBeDisplayed.length,
            itemBuilder: (BuildContext context, int index) {
              if (widget.optionType == OptionType.checkbox) {
                String label = "";
                bool isChecked = false;
                int active = 1;
                if (widget.selectAllOption &&
                    listToBeDisplayed[index] is String &&
                    listToBeDisplayed[index] == selectAllString) {
                  label = listToBeDisplayed[index] as String;
                  isChecked =
                      widget.selectedOptions.containsKey(selectAllString);
                } else if (listToBeDisplayed[index] is String &&
                    listToBeDisplayed[index] == selectAllString) {
                  return const SizedBox.shrink();
                } else {
                  switch (widget.listType) {
                    case ListType.city:
                      label =
                          (listToBeDisplayed[index] as CityForFilter).cityName;
                    case ListType.company:
                      label = (listToBeDisplayed[index] as CompanyForFilter)
                          .companyName;
                    case ListType.defaultList:
                      label =
                          (listToBeDisplayed[index] as DefaultListFilter).value;
                    case ListType.cafe:
                      final loc = listToBeDisplayed[index] as LocationForFilter;
                      label = loc.locationName;
                      active = loc.active;
                    case ListType.status:
                      label = (listToBeDisplayed[index] as StatusForFilter)
                          .statusDisplayName;
                    case ListType.vendor:
                      final v = listToBeDisplayed[index] as VendorForFilter;
                      label = v.vendorName;
                      active = v.active;
                    case ListType.sourceState:
                      label = (listToBeDisplayed[index] as SourceStateForFilter)
                          .value;
                    case ListType.occasion:
                      // Occasion list only renders when exactly one company is in scope (multi-company mode toast-bounces this tab),
                      // so the company-name suffix would always be redundant.
                      label =
                          (listToBeDisplayed[index] as OccasionForFilter).name;
                    case ListType.employeeType:
                      label =
                          (listToBeDisplayed[index] as EmployeeTypeForFilter)
                              .name;
                  }
                  isChecked = widget.selectedOptions
                      .containsKey(listToBeDisplayed[index]);
                }
                return GestureDetector(
                  onTap: () {
                    onCheckChanged(!isChecked, label, index);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: HBTextView(
                              data: label,
                              style: TextStyles.getSubHeadingS1Style(),
                              textColor: HBColors.blackMedium,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(right: Dimens.dimen_12),
                            child: HBCheckbox(
                              checkBoxState: CheckBoxState.enabled,
                              onCheckChanged: (bool value) {
                                onCheckChanged(value, label, index);
                              },
                              isChecked: isChecked,
                            ),
                          ),
                        ],
                      ),
                      Visibility(
                        visible: active != 1,
                        child: HBTextView(
                          data: "Inactive",
                          style: TextStyles.getBodyB5Style(),
                          textColor: HBColors.redPrimary,
                        ),
                      ),
                      SizedBox(height: Dimens.dimen_12),
                    ],
                  ),
                );
              } else if (widget.optionType == OptionType.radioBtn) {
                final option = listToBeDisplayed[index];
                if (option is String && option == selectAllString) {
                  return const SizedBox.shrink();
                }
                String label = "";
                int active = 1;
                switch (widget.listType) {
                  case ListType.company:
                    {
                      CompanyForFilter companyForFilter =
                          option as CompanyForFilter;
                      label = companyForFilter.companyName;
                    }
                  case ListType.cafe:
                    {
                      LocationForFilter locationForFilter =
                          option as LocationForFilter;
                      label = locationForFilter.locationName;
                      active = locationForFilter.active;
                    }
                  case ListType.city:
                    {
                      CityForFilter cityForFilter = option as CityForFilter;
                      label = cityForFilter.cityName;
                    }
                  case ListType.defaultList:
                    {
                      String name = option as String;
                      label = name;
                    }
                  case ListType.vendor:
                    {
                      VendorForFilter vendorForFilter =
                          option as VendorForFilter;
                      label = vendorForFilter.vendorName;
                      active = vendorForFilter.active;
                    }
                  default:
                    return SizedBox.shrink();
                }
                return GestureDetector(
                  onTap: () {
                    onRadioButtonChanged(index);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: HBTextView(
                              data: label,
                              style: TextStyles.getSubHeadingS1Style(),
                              textColor: HBColors.blackMedium,
                            ),
                          ),
                          HBRadioButton(
                            value: option,
                            groupValue: getSelectedOption(),
                            onChanged: (value) {
                              onRadioButtonChanged(index);
                            },
                          ),
                        ],
                      ),
                      Visibility(
                        visible: active != 1,
                        child: HBTextView(
                          data: "Inactive",
                          style: TextStyles.getBodyB5Style(),
                          textColor: HBColors.redPrimary,
                        ),
                      ),
                      SizedBox(
                        height: Dimens.dimen_12,
                      )
                    ],
                  ),
                );
              } else {
                return Container();
              }
            },
          ),
        ),
      ],
    );
  }

  void onCheckChanged(bool value, String label, int index) {
    bool isSelectAll = false;
    if (value) {
      if (label == selectAllString) {
        isSelectAll = true;
        for (var element in listToBeDisplayed) {
          widget.selectedOptions[element] = true;
        }
      } else {
        widget.selectedOptions[listToBeDisplayed[index]] = true;
      }
    } else {
      if (label == selectAllString) {
        widget.selectedOptions.clear();
      } else if (widget.selectAllOption &&
          widget.selectedOptions.containsKey(selectAllString)) {
        widget.selectedOptions.remove(listToBeDisplayed[index]);
        widget.selectedOptions.remove(selectAllString);
      } else {
        widget.selectedOptions.remove(listToBeDisplayed[index]);
      }
    }
    widget.onItemSelected(widget.selectedOptions, isSelectAll);
  }

  String getLabelFromFilterObject(Object filterObject) {
    switch (widget.listType) {
      case ListType.city:
        return (filterObject as CityForFilter).cityName.toLowerCase();
      case ListType.company:
        return (filterObject as CompanyForFilter).companyName.toLowerCase();
      case ListType.cafe:
        return (filterObject as LocationForFilter).locationName.toLowerCase();
      case ListType.defaultList:
        return (filterObject as DefaultListFilter).value.toLowerCase();
      case ListType.status:
        return (filterObject as StatusForFilter)
            .statusDisplayName
            .toLowerCase();
      case ListType.vendor:
        return (filterObject as VendorForFilter).vendorName.toLowerCase();
      case ListType.sourceState:
        return (filterObject as SourceStateForFilter).value.toLowerCase();
      case ListType.occasion:
        return (filterObject as OccasionForFilter).name.toLowerCase();
      case ListType.employeeType:
        return (filterObject as EmployeeTypeForFilter).name.toLowerCase();
    }
  }

  void getListToBePopulated(String searchString) {
    List<Object> list = [];

    if (widget.sortingRequired) {
      Map<Object, int> map = {};

      widget.originalList.forEach((key, value) {
        if (widget.selectAllOption && key is String && key == selectAllString) {
        } else {
          final label = getLabelFromFilterObject(key);
          if (label.contains(searchString.toLowerCase())) {
            map[key] = 1;
          }
        }
      });
      list = prepareList(widget.listType, map, searchString);

      if (searchString.isEmpty) {
        widget.initialDisplayList.clear();
        widget.initialDisplayList.addAll(list);
        originalSortedList = list;
      } else if (originalSortedList.isEmpty) {
        originalSortedList.addAll(widget.initialDisplayList);
      }

      listToBeDisplayed.clear();
      listToBeDisplayed.addAll(
          list.length == 1 && list[0] is String && list[0] == selectAllString
              ? []
              : list);
    } else {
      bool allOptionSelected = true;

      for (var element in originalSortedList) {
        if (!widget.selectedOptions.containsKey(element)) {
          if (!(element is String &&
              element == inject<StringManager>().getText(key: "select_all"))) {
            allOptionSelected = false;
          }
        }
        if (element is String && element == selectAllString) {
        } else {
          final label = getLabelFromFilterObject(element);
          if (label.contains(searchString.toLowerCase())) {
            list.add(element);
          }
        }
      }
      if (widget.selectAllOption &&
          (!isSearchFieldAvailable() || searchString.isEmpty)) {
        list.insert(0, inject<StringManager>().getText(key: "select_all"));
      }
      widget.selectedOptions
          .remove(inject<StringManager>().getText(key: "select_all"));
      if (widget.selectAllOption == true) {
        if (allOptionSelected) {
          widget.selectedOptions[
              inject<StringManager>().getText(key: "select_all")] = true;
        }
      }

      listToBeDisplayed.clear();
      listToBeDisplayed.addAll(
          list.length == 1 && list[0] is String && list[0] == selectAllString
              ? []
              : list);
    }
  }

  bool isSearchFieldAvailable() {
    return widget.originalList.length > 9;
  }

  List<Object> prepareList(
      ListType listType, Map<Object, int> originalMap, String searchString) {
    List<Object> selectedActiveEntities = [];
    List<Object> selectedInactiveEntities = [];
    List<Object> unSelectedActiveEntities = [];
    List<Object> unSelectedInactiveEntities = [];
    List<Object> finalList = [];

    bool allOptionSelected = true;
    originalMap.forEach((key, value) {
      final int? active;
      if (listType == ListType.cafe && key is LocationForFilter) {
        active = key.active;
      } else if (listType == ListType.vendor && key is VendorForFilter) {
        active = key.active;
      } else {
        active = null;
      }

      if (active != null) {
        final isChecked = widget.selectedOptions.containsKey(key);
        if (isChecked) {
          if (active == 1) {
            selectedActiveEntities.add(key);
          } else {
            selectedInactiveEntities.add(key);
          }
        } else {
          allOptionSelected = false;
          if (active == 1) {
            unSelectedActiveEntities.add(key);
          } else {
            unSelectedInactiveEntities.add(key);
          }
        }
      } else {
        final isChecked = widget.selectedOptions.containsKey(key);
        if (isChecked) {
          selectedActiveEntities.add(key);
        } else {
          allOptionSelected = false;
          unSelectedActiveEntities.add(key);
        }
      }
    });

    if (listType != ListType.defaultList) {
      selectedActiveEntities.sort((a, b) => alphabeticalSorting(a, b));
      selectedInactiveEntities.sort((a, b) => alphabeticalSorting(a, b));
      unSelectedActiveEntities.sort((a, b) => alphabeticalSorting(a, b));
      unSelectedInactiveEntities.sort((a, b) => alphabeticalSorting(a, b));
    }

    widget.selectedOptions
        .remove(inject<StringManager>().getText(key: "select_all"));
    if (widget.selectAllOption == true && searchString.isEmpty) {
      finalList.add(inject<StringManager>().getText(key: "select_all"));
      if (allOptionSelected) {
        widget.selectedOptions[
            inject<StringManager>().getText(key: "select_all")] = true;
      }
    }

    finalList.addAll(selectedActiveEntities);
    finalList.addAll(selectedInactiveEntities);
    finalList.addAll(unSelectedActiveEntities);
    finalList.addAll(unSelectedInactiveEntities);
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

  Object? getSelectedOption() {
    for (final option in widget.selectedOptions.keys) {
      if (option is String && option == selectAllString) continue;
      return option;
    }
    return null;
  }

  void onRadioButtonChanged(int index) {
    final selectedOption = listToBeDisplayed[index];
    if (selectedOption is String && selectedOption == selectAllString) return;
    widget.selectedOptions
      ..clear()
      ..[selectedOption] = true;
    widget.onItemSelected(widget.selectedOptions, false);
  }
}
