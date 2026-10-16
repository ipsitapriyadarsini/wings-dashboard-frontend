import '../../multi_selection_filter/model/list_data_types.dart';
import '../../multi_selection_filter/model/mutli_selection_list_type.dart';
import 'enums.dart';

class FilterData {
  OptionWidgetState optionWidgetState;
  final String filterLabel;
  final FilterType filterType;
  ListType listType;
  OptionType optionType;
  final bool selectAllOption;
  int selectedCount;
  bool isEnabled;

  FilterData({
    required this.optionWidgetState,
    required this.filterLabel,
    required this.filterType,
    this.listType = ListType.defaultList,
    this.optionType = OptionType.checkbox,
    this.selectAllOption = false,
    this.selectedCount = 0,
    this.isEnabled = true,
  });
}

class SelectedFilter {
  List<DateTime?> dateRangeSelected;
  bool filterUpdatedByUser;
  Map<ListType, Map<Object, bool>> optionsSelected;
  Object? responseObject;
  bool resetFilterClicked;
  DateTime? selectedDate;
  Set<ListType>? selectedAllLists;

  /// Key of the API date-range option picked in the Date Range tab.
  String? selectedDateFilterKey;

  SelectedFilter({
    required this.dateRangeSelected,
    required this.optionsSelected,
    required this.filterUpdatedByUser,
    required this.responseObject,
    this.resetFilterClicked = false,
    this.selectedDate,
    this.selectedAllLists,
    this.selectedDateFilterKey,
  });

  SelectedFilter copyWith() {
    SelectedFilter newSelectedFilter = SelectedFilter(
        dateRangeSelected: [],
        optionsSelected: {},
        filterUpdatedByUser: false,
        responseObject: null);
    optionsSelected.forEach((key, value) {
      Map<Object, bool> objects = {};
      value.forEach((key, value) {
        Object newKey = getCopy(key);
        objects[newKey] = true;
      });
      newSelectedFilter.optionsSelected[key] = objects;
    });
    newSelectedFilter.dateRangeSelected = List.from(dateRangeSelected);
    newSelectedFilter.filterUpdatedByUser = filterUpdatedByUser;
    newSelectedFilter.selectedDate = selectedDate;
    newSelectedFilter.selectedDateFilterKey = selectedDateFilterKey;
    if (selectedAllLists != null) {
      newSelectedFilter.selectedAllLists = Set.from(selectedAllLists!);
    }
    return newSelectedFilter;
  }

  int selectedOptionsCount(ListType listType, String selectAllLabel) {
    final selectedOptions = optionsSelected[listType];
    if (selectedOptions == null || selectedOptions.isEmpty) return 0;
    return selectedOptions.containsKey(selectAllLabel)
        ? selectedOptions.length - 1
        : selectedOptions.length;
  }

  bool isAllSelected(ListType listType) {
    return selectedAllLists?.contains(listType) == true;
  }

  Object getCopy(dynamic key) {
    switch (key.runtimeType) {
      case CityForFilter:
        return (key as CityForFilter).copyWith();
      case CompanyForFilter:
        return (key as CompanyForFilter).copyWith();
      case LocationForFilter:
        return (key as LocationForFilter).copyWith();
      case String:
        return key as String;
      case StatusForFilter:
        return (key as StatusForFilter).copyWith();
      case DefaultListFilter:
        return (key as DefaultListFilter).copyWith();
      case VendorForFilter:
        return (key as VendorForFilter).copyWith();
      case SourceStateForFilter:
        return (key as SourceStateForFilter).copyWith();
      case OccasionForFilter:
        return (key as OccasionForFilter).copyWith();
      case EmployeeTypeForFilter:
        return (key as EmployeeTypeForFilter).copyWith();
    }
    return key as Object;
  }

  void resetFilter() {
    dateRangeSelected.clear();
    filterUpdatedByUser = false;
    optionsSelected.clear();
    selectedDate = null;
    selectedDateFilterKey = null;
  }

  void resetFilterOptions() {
    filterUpdatedByUser = false;
    optionsSelected.clear();
  }
}
