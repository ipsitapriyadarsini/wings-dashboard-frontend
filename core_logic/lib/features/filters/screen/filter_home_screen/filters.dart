import 'package:core_flutter/core/ds_widgets/app_bar/hb_appbar.dart';
import 'package:core_flutter/core/ds_widgets/button/buttonTypeEnum/hb_button_type.dart';
import 'package:core_flutter/core/ds_widgets/button/widget/hb_button.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/network/failure/network_failure.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_flutter/core/utility/hb_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../base_widget/base_stateful_widget.dart';
import '../../../../utility/hb_router.dart';
import '../../model/cafeteria_filters_response.dart';
import '../../model/filter_date_range.dart';
import '../../../utils/app_utils.dart';
import '../../bloc/filter_bloc.dart';
import '../../bloc/filter_event.dart';
import '../../bloc/filter_state.dart';
import '../../utils/filter_list_type_availability.dart';
import '../date_range_filter/date_range_radio_list.dart';
import '../multi_selection_filter/model/list_data_types.dart';
import '../multi_selection_filter/model/mutli_selection_list_type.dart';
import '../multi_selection_filter/search_bar_with_list.dart';
import '../selected_filters_screen/widgets/selected_page_filter.dart';
import 'filter_options.dart';
import 'model/enums.dart';
import 'model/models.dart';

class Filter extends BaseStatefulWidget {
  final List<FilterData> filterData;
  final SelectedFilter originalSelectedFilter;
  final Function(SelectedFilter selectedFilter, Map<dynamic, dynamic> mapping)
      onFilterApplyClick;
  final Function() onFilterResetClick;
  final Screen screen;
  final Set<ListType>? mappingRequiredListType;
  final ListType? initialFilterType;
  final FilterDateRange dateRange;

  /// Occasion is mutually exclusive with Bulk Order — when true the Occasion tab
  /// is disabled and tapping it explains why.
  final bool bulkOrderSelected;

  Filter({
    super.key,
    required this.filterData,
    required this.originalSelectedFilter,
    required this.onFilterApplyClick,
    required this.onFilterResetClick,
    required this.screen,
    required this.dateRange,
    this.mappingRequiredListType,
    this.initialFilterType,
    this.bulkOrderSelected = false,
  }) : super(
            resizeToAvoidBottomInset: false, shouldAddResponsiveWrapper: false);

  @override
  BaseState<Filter> createState() => _FilterState();
}

class _FilterState extends BaseState<Filter> {
  final FilterBloc filterBloc = FilterBloc();
  Map<dynamic, dynamic> mapping = {};
  int selectedIndex = 0;
  Map<ListType, TextEditingController> textControllers = {};

  Map<ListType, Map<Object, int>> result = {};
  late SelectedFilter selectedFilter;

  Map<ListType, bool> sortingNotRequired = {};
  bool _initialFilterTypeApplied = false;

  Map<ListType, List<Object>> initialDisplayListMap = {
    for (var listType in ListType.values) listType: []
  };

  /// Occasion / employee-type aren't in the main `mapping` cascade — they hang off company directly, so we recompute their visible set after each toggle.
  final Map<String, List<OccasionForFilter>> _companyOccasions = {};
  final Map<String, List<EmployeeTypeForFilter>> _companyEmployeeTypes = {};

  /// True when this is a multi-company tenant and 0 or 2+ companies are picked.
  /// Tabs that require exactly one company in scope (Occasion / Employee Type) are toast-bounced.
  bool _isMultiCompanySelectedInFilter() {
    final hasCompanyTab =
        widget.filterData.any((f) => f.listType == ListType.company);
    if (!hasCompanyTab) return false;
    final companyOptions =
        selectedFilter.optionsSelected[ListType.company] ?? <Object, bool>{};
    final selectAllKey = inject<StringManager>().getText(key: 'select_all');
    final count = companyOptions.containsKey(selectAllKey)
        ? companyOptions.length - 1
        : companyOptions.length;
    return count != 1;
  }

  void _syncFilterDataEnabledFlags() {
    final response = selectedFilter.responseObject;
    for (final data in widget.filterData) {
      if (data.filterType == FilterType.dateRangePicker) {
        data.isEnabled = response is CafeteriaFiltersResponse &&
            response.dateFilters.presetOptions.isNotEmpty;
        continue;
      }
      if (data.filterType != FilterType.checkboxList) {
        data.isEnabled = true;
        continue;
      }
      data.isEnabled = response is CafeteriaFiltersResponse &&
          FilterListTypeAvailability.hasOptions(response, data.listType);
    }
    _ensureSelectedIndexOnEnabledTab();
  }

  void _ensureSelectedIndexOnEnabledTab() {
    if (selectedIndex < widget.filterData.length &&
        widget.filterData[selectedIndex].isEnabled) {
      return;
    }
    for (var i = 0; i < widget.filterData.length; i++) {
      if (widget.filterData[i].isEnabled) {
        selectedIndex = i;
        return;
      }
    }
  }

  int? _indexForListType(ListType listType) {
    final idx = widget.filterData.indexWhere(
      (f) => f.filterType == FilterType.checkboxList && f.listType == listType,
    );
    return idx >= 0 ? idx : null;
  }

  @override
  void initState() {
    super.initState();
    selectedFilter = widget.originalSelectedFilter.copyWith();
    apiCalls();
  }

  @override
  PreferredSizeWidget? getAppBarMobile() {
    return HBAppBar.getSimpleActivityBar(
      context,
      inject<StringManager>().getText(key: 'filters'),
      leftIcon: HBImages.toolbarBackPurple,
      onBackPressed: () {
        inject<HBRouter>().goBack(context);
      },
    );
  }

  void apiCalls() {
    filterBloc.add(GetCafeteriaFilters(
      startDate: widget.dateRange.startDateApi,
      endDate: widget.dateRange.endDateApi,
      scoreDates: widget.screen == Screen.scorecards,
    ));
  }

  Widget initListeners() {
    return BlocProvider(
      create: (_) => filterBloc,
      child: BlocListener<FilterBloc, FilterState>(
        bloc: filterBloc,
        listener: (context, state) async {
          if (state is ErrorState) {
            setState(() {
              sortingNotRequired.clear();
            });
          } else if (state is CafeteriaFiltersState) {
            setState(() {
              sortingNotRequired.clear();
              selectedFilter.responseObject = state.filterResponse;
              updateFiltersForCafeteria(state.filterResponse);
              if (widget.initialFilterType != null &&
                  !_initialFilterTypeApplied) {
                final idx = _indexForListType(widget.initialFilterType!);
                if (idx != null && widget.filterData[idx].isEnabled) {
                  selectedIndex = idx;
                }
                _initialFilterTypeApplied = true;
              }
            });
          }
        },
        child: BlocBuilder<FilterBloc, FilterState>(
          builder: (context, state) {
            switch (state) {
              case Loading():
                return Center(child: ProgressLoader.getFullScreenLoader());
              case ErrorState():
                return errorUI(state.networkFailure);
              case CafeteriaFiltersState():
                return getSuccessUI();
            }
          },
        ),
      ),
    );
  }

  Widget errorUI(NetworkFailure networkFailure) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Dimens.dimen_24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HBTextView(
              data: networkFailure.message.isNotEmpty
                  ? networkFailure.message
                  : inject<StringManager>()
                      .getText(key: 'something_went_wrong'),
              style: TextStyles.getHeadingH4Style(),
              textColor: HBColors.blackHigh,
              textAlignment: TextAlign.center,
            ),
            SizedBox(height: Dimens.dimen_16),
            HBButton(
              buttonType: ButtonType.primary,
              buttonState: ButtonState.defaultState,
              buttonSize: ButtonSize.half,
              onPressed: () => apiCalls(),
              label: inject<StringManager>().getText(key: 'retry'),
            ),
          ],
        ),
      ),
    );
  }

  void updateFiltersForCafeteria(CafeteriaFiltersResponse filterResponse) {
    Map<
        CityForFilter,
        Map<CompanyForFilter,
            Map<LocationForFilter, List<VendorForFilter>>>> filterMapping = {};

    _companyOccasions.clear();
    _companyEmployeeTypes.clear();

    final cities = filterResponse.data?.cities ?? const <CafeteriaFilterCity>[];
    for (final CafeteriaFilterCity city in cities) {
      final cityName = filterResponse.cityNames[city.cityId] ?? city.cityId;
      final cityFilter = CityForFilter(id: city.cityId, cityName: cityName);

      Map<CompanyForFilter, Map<LocationForFilter, List<VendorForFilter>>>
          companyMapping = {};

      for (final CafeteriaFilterCompanyDetails company in city.companyDetails) {
        final companyName =
            filterResponse.companyNames[company.companyId] ?? company.companyId;
        final companyFilter =
            CompanyForFilter(id: company.companyId, companyName: companyName);

        final Map<String, List<CafeteriaFilterCafeteria>> locationGroups = {};
        for (final cafeteria in company.cafeterias) {
          locationGroups
              .putIfAbsent(cafeteria.locationId, () => [])
              .add(cafeteria);
        }

        final Map<LocationForFilter, List<VendorForFilter>>
            locationVendorMapping = {};
        locationGroups.forEach((locationId, cafeterias) {
          final locationName =
              filterResponse.locationNames[locationId] ?? locationId;
          final locationFilter = LocationForFilter(
            id: locationId,
            locationName: locationName,
            active: 1,
            parentMappingId: company.companyId,
          );
          final vendors = <VendorForFilter>[];
          for (final cafeteria in cafeterias) {
            if (cafeteria.vendorId.isEmpty) continue;
            final vendorName = filterResponse.vendorNames[cafeteria.vendorId] ??
                cafeteria.vendorId;
            vendors.add(VendorForFilter(
              vendorId: cafeteria.vendorId,
              vendorName: vendorName,
              active: 1,
              companyName: companyName,
            ));
          }
          locationVendorMapping[locationFilter] = vendors;
        });

        companyMapping[companyFilter] = locationVendorMapping;

        _companyOccasions[company.companyId] = company.occasions
            .map((o) => OccasionForFilter(
                  id: o.id,
                  name: o.name,
                  parentCompanyId: company.companyId,
                  companyName: companyName,
                ))
            .toList();
        _companyEmployeeTypes[company.companyId] = company.employeeTypes
            .map((e) => EmployeeTypeForFilter(
                  id: e.id,
                  name: e.name,
                  parentCompanyId: company.companyId,
                  companyName: companyName,
                ))
            .toList();
      }

      filterMapping[cityFilter] = companyMapping;
    }

    mapping = filterMapping;
    result = getListsPopulated();

    final dateFilters = filterResponse.dateFilters;
    if (dateFilters.optionForKey(selectedFilter.selectedDateFilterKey) ==
        null) {
      selectedFilter.selectedDateFilterKey =
          dateFilters.optionForKey(dateFilters.defaultKey)?.key ??
              (dateFilters.presetOptions.isNotEmpty
                  ? dateFilters.presetOptions.first.key
                  : null);
    }

    _recomputeOccasionAndEmployeeTypeVisibility(
      seedAllSelected: !selectedFilter.filterUpdatedByUser,
    );

    updateSelectedOptionsCount();
    _syncFilterDataEnabledFlags();
  }

  /// `seedAllSelected=true` (initial load / Reset) marks every visible item selected. Empty company-selection ⇒ all occasions/employee types are visible.
  void _recomputeOccasionAndEmployeeTypeVisibility(
      {bool seedAllSelected = false}) {
    final Set<String> selectedCompanyIds =
        (selectedFilter.optionsSelected[ListType.company] ?? <Object, bool>{})
            .keys
            .whereType<CompanyForFilter>()
            .map((c) => c.id)
            .toSet();
    final bool showAll = selectedCompanyIds.isEmpty;

    final Map<Object, int> visibleOccasions = {};
    final Map<Object, int> visibleEmployeeTypes = {};

    _companyOccasions.forEach((companyId, list) {
      if (showAll || selectedCompanyIds.contains(companyId)) {
        for (final o in list) {
          visibleOccasions[o] = 1;
        }
      }
    });
    _companyEmployeeTypes.forEach((companyId, list) {
      if (showAll || selectedCompanyIds.contains(companyId)) {
        for (final e in list) {
          visibleEmployeeTypes[e] = 1;
        }
      }
    });

    if (visibleOccasions.isNotEmpty) {
      result[ListType.occasion] = visibleOccasions;
    } else {
      result.remove(ListType.occasion);
    }
    if (visibleEmployeeTypes.isNotEmpty) {
      result[ListType.employeeType] = visibleEmployeeTypes;
    } else {
      result.remove(ListType.employeeType);
    }

    if (seedAllSelected) {
      if (visibleOccasions.isNotEmpty) {
        selectedFilter.optionsSelected[ListType.occasion] = {
          for (final o in visibleOccasions.keys) o: true,
        };
        selectedFilter.selectedAllLists ??= {};
        selectedFilter.selectedAllLists!.add(ListType.occasion);
      } else {
        selectedFilter.optionsSelected.remove(ListType.occasion);
      }
      if (visibleEmployeeTypes.isNotEmpty) {
        selectedFilter.optionsSelected[ListType.employeeType] = {
          for (final e in visibleEmployeeTypes.keys) e: true,
        };
        selectedFilter.selectedAllLists ??= {};
        selectedFilter.selectedAllLists!.add(ListType.employeeType);
      } else {
        selectedFilter.optionsSelected.remove(ListType.employeeType);
      }
    } else {
      // Drop orphaned selections (parent company no longer visible).
      selectedFilter.optionsSelected[ListType.occasion]
          ?.removeWhere((k, _) => !visibleOccasions.containsKey(k));
      selectedFilter.optionsSelected[ListType.employeeType]
          ?.removeWhere((k, _) => !visibleEmployeeTypes.containsKey(k));
    }
    _syncFilterDataEnabledFlags();
  }

  @override
  Widget getBody(BuildContext context) {
    return initListeners();
  }

  Widget getSuccessUI() {
    final bool isWebView = AppUtils.isWebView(context);
    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: HBColors.greyMedium,
                width: Dimens.dimen_108,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: getChildren(),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_16),
                  color: HBColors.whitePrimary,
                  child: getOptionBody(selectedIndex),
                ),
              ),
            ],
          ),
        ),
        if (isWebView)
          Divider(height: Dimens.dimen_1, color: HBColors.grayHigh),
        Container(
          color: HBColors.whitePrimary,
          child: Column(
            children: [
              SizedBox(height: Dimens.dimen_16),
              Row(
                children: [
                  if (!isWebView) SizedBox(width: Dimens.dimen_16),
                  Expanded(
                    child: HBButton(
                      buttonType: ButtonType.secondary,
                      buttonState: ButtonState.defaultState,
                      buttonSize: ButtonSize.half,
                      onPressed: () {
                        sortingNotRequired.clear();
                        selectedFilter.resetFilter();
                        mapping.clear();
                        result.clear();
                        apiCalls();
                      },
                      label: inject<StringManager>().getText(key: 'reset'),
                    ),
                  ),
                  SizedBox(width: Dimens.dimen_16),
                  Expanded(
                    child: HBButton(
                      buttonType: ButtonType.primary,
                      buttonState: ButtonState.defaultState,
                      buttonSize: ButtonSize.half,
                      onPressed: onApplyClick,
                      label: inject<StringManager>().getText(key: 'apply'),
                    ),
                  ),
                  if (!isWebView) SizedBox(width: Dimens.dimen_16),
                ],
              ),
              SizedBox(height: Dimens.dimen_16),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> getChildren() {
    final widgets = <Widget>[];
    for (int i = 0; i < widget.filterData.length; i++) {
      if (selectedFilter.optionsSelected.isEmpty &&
          widget.filterData[i].filterType == FilterType.selectedFilters) {
        if (selectedIndex == 0) {
          selectedIndex = 1;
        }
        continue;
      } else {
        final filterItem = widget.filterData[i];
        final isDisabled = !filterItem.isEnabled;
        // Occasion is blocked while Bulk Order is on. Kept tappable (not the
        // `disabled` state, which swallows taps) so the explanatory toast fires —
        // same pattern as the multi-company / select-one cases.
        final bulkBlocksOccasion = filterItem.listType == ListType.occasion &&
            widget.bulkOrderSelected;
        widgets.add(SizedBox(
          width: double.infinity,
          child: OptionWidget(
            label: filterItem.selectedCount == 0
                ? filterItem.filterLabel
                : '${filterItem.filterLabel} (${filterItem.selectedCount})',
            state: isDisabled
                ? OptionWidgetState.disabled
                : selectedIndex == i
                    ? OptionWidgetState.selected
                    : OptionWidgetState.unselected,
            onClicked: () {
              if (bulkBlocksOccasion) {
                HbUtils.showToast(inject<StringManager>()
                    .getText(key: 'occasion_bulk_order_disabled'));
                return;
              }
              final tappedListType = filterItem.listType;
              if ((tappedListType == ListType.occasion ||
                      tappedListType == ListType.employeeType) &&
                  _isMultiCompanySelectedInFilter()) {
                HbUtils.showToast(inject<StringManager>()
                    .getText(key: 'filter_select_single_company'));
                return;
              }
              if (userAllowedToNavigate()) {
                setState(() {
                  sortingNotRequired.clear();
                  selectedIndex = i;
                });
              }
            },
          ),
        ));
      }
    }
    return widgets;
  }

  void onApplyClick() {
    bool selection = true;
    for (int i = 0; i < widget.filterData.length; i++) {
      if (!widget.filterData[i].isEnabled) continue;
      if (widget.filterData[i].filterType == FilterType.checkboxList) {
        final hasItems = selectedFilter.optionsSelected
                .containsKey(widget.filterData[i].listType) &&
            selectedFilter
                .optionsSelected[widget.filterData[i].listType]!.isNotEmpty;
        if (!hasItems) {
          HbUtils.showToast(
              inject<StringManager>().getText(key: 'select_atleast_one') +
                  widget.filterData[i].listType.value);
          selection = false;
          break;
        }
      }
    }
    if (selection) {
      widget.onFilterApplyClick(selectedFilter, mapping);
    }
  }

  Map<ListType, Map<Object, int>> getListsPopulated() {
    final tempResult = <ListType, Map<Object, int>>{};
    getDataFromMap(mapping, tempResult);
    if (selectedFilter.filterUpdatedByUser == false) {
      tempResult.forEach((listType, map) {
        selectedFilter.optionsSelected[listType]?.clear();
        (selectedFilter.selectedAllLists ??= {}).add(listType);
        selectedFilter.optionsSelected[listType] = {
          for (final element in map.keys) element: true,
        };
      });
      updateSelectedOptionsCount();
      return tempResult;
    } else {
      result.forEach((key, value) {
        result[key]?.clear();
      });
      final freshOptionSelected = <ListType, Map<Object, bool>>{};
      userSelectedSomeItems(null, mapping, freshOptionSelected, false);
      bool oldOptionsNotFound = false;
      freshOptionSelected.forEach((key, value) {
        if (value.isEmpty) {
          oldOptionsNotFound = true;
        }
        selectedFilter.optionsSelected[key]?.clear();
        selectedFilter.optionsSelected[key]?.addAll(value);
      });
      if (oldOptionsNotFound) {
        tempResult.forEach((listType, map) {
          selectedFilter.optionsSelected[listType]?.clear();
          final selectedItems = <Object, bool>{};
          map.forEach((element, _) {
            selectedItems[element] = true;
          });
          selectedFilter.optionsSelected[listType] = selectedItems;
        });
      } else {
        updateSelectedOptionsCount();
        return Map<ListType, Map<Object, int>>.from(result);
      }
      updateSelectedOptionsCount();
      return tempResult;
    }
  }

  void getDataFromMap(dynamic mapping, Map<ListType, Map<Object, int>> result) {
    final newResult = <Object, int>{};
    ListType? listType;
    if (mapping is Map) {
      mapping.forEach((key, value) {
        listType = getListType(key);
        newResult[key] = 1;
        getDataFromMap(value, result);
      });
    } else if (mapping is List) {
      for (var element in mapping) {
        listType = getListType(element);
        newResult[element] = 1;
      }
    }
    if (listType != null) {
      if (result.containsKey(listType)) {
        result[listType]!.addAll(newResult);
      } else {
        result[listType!] = newResult;
      }
    }
  }

  ListType? getListType(dynamic key) {
    switch (key.runtimeType) {
      case CityForFilter:
        return ListType.city;
      case CompanyForFilter:
        return ListType.company;
      case LocationForFilter:
        return ListType.cafe;
      case VendorForFilter:
        return ListType.vendor;
      case OccasionForFilter:
        return ListType.occasion;
      case EmployeeTypeForFilter:
        return ListType.employeeType;
    }
    return null;
  }

  Widget getOptionBody(int index) {
    final FilterData filterData = widget.filterData[index];
    if (!filterData.isEnabled) {
      return const SizedBox.shrink();
    }
    switch (filterData.filterType) {
      case FilterType.selectedFilters:
        if (selectedFilter.optionsSelected.isEmpty) {
          return Container();
        }
        return SelectedOptionUI(
          selectedFilter: selectedFilter,
          filterData: widget.filterData,
        );
      case FilterType.dateRangePicker:
        final response = selectedFilter.responseObject;
        if (response is! CafeteriaFiltersResponse) {
          return Container();
        }
        return DateRangeRadioList(
          options: response.dateFilters.presetOptions,
          selectedKey: selectedFilter.selectedDateFilterKey,
          onSelected: (option) {
            setState(() {
              selectedFilter.selectedDateFilterKey = option.key;
            });
          },
        );
      case FilterType.datePicker:
        return Container();
      case FilterType.checkboxList:
        textControllers.putIfAbsent(
            filterData.listType, () => TextEditingController());
        return SearchBarWithList(
          key: ValueKey(filterData.filterLabel),
          optionType: filterData.optionType,
          searchBarLabel:
              "Search for ${filterData.filterLabel.toLowerCase()}..",
          selectAllOption: filterData.selectAllOption,
          originalList: result[filterData.listType] ?? <Object, int>{},
          listType: filterData.listType,
          searchBarController: textControllers[filterData.listType],
          selectedOptions:
              selectedFilter.optionsSelected[filterData.listType] ??
                  <Object, bool>{},
          onItemSelected: (Map<Object, bool> map, bool isSelectAll) {
            setState(() {
              final hasSelectAllKey = map.containsKey(
                  inject<StringManager>().getText(key: 'select_all'));
              final seedAllSelected =
                  !(filterData.listType == ListType.occasion ||
                      filterData.listType == ListType.employeeType ||
                      filterData.listType == ListType.vendor ||
                      filterData.listType == ListType.cafe);
              selectedFilter.filterUpdatedByUser = true;
              result.forEach((key, value) {
                if (key != filterData.listType && canClearDataForKey(key)) {
                  result[key]?.clear();
                }
              });
              final freshOptionSelected = <ListType, Map<Object, bool>>{};
              if (map.isEmpty) {
                userUnselectedAllItems(
                    filterData.listType, mapping, freshOptionSelected, false);
              } else {
                userSelectedSomeItems(
                    filterData.listType, mapping, freshOptionSelected, false);
              }
              freshOptionSelected.forEach((key, value) {
                if (widget.mappingRequiredListType == null ||
                    widget.mappingRequiredListType!.contains(key)) {
                  selectedFilter.optionsSelected[key]?.clear();
                  selectedFilter.optionsSelected[key]?.addAll(value);
                }
              });
              // Occasion + employee-type aren't in `mapping`; cascade wipes their `result[]` entries — re-derive them from per-company indexes.
              _recomputeOccasionAndEmployeeTypeVisibility(
                seedAllSelected: seedAllSelected,
              );
              updateSelectedOptionsCount();
              sortingNotRequired[filterData.listType] = true;
              selectedFilter.selectedAllLists ??= {};
              if (hasSelectAllKey) {
                selectedFilter.selectedAllLists!.add(filterData.listType);
              } else {
                selectedFilter.selectedAllLists!.remove(filterData.listType);
              }
            });
          },
          sortingRequired:
              sortingNotRequired[filterData.listType] == true ? false : true,
          initialDisplayList: initialDisplayListMap[filterData.listType] ?? [],
        );
    }
  }

  void checkForAllSelectedLists(dynamic mapping) {
    selectedFilter.selectedAllLists ??= {};
    if (mapping is Map && mapping.isNotEmpty) {
      final lt = getListType(mapping.keys.elementAt(0));
      if (lt != null) selectedFilter.selectedAllLists?.add(lt);
      checkForAllSelectedLists(mapping[mapping.keys.elementAt(0)]);
    } else if (mapping is List && mapping.isNotEmpty) {
      final lt = getListType(mapping[0]);
      if (lt != null) selectedFilter.selectedAllLists?.add(lt);
    }
  }

  bool canClearDataForKey(ListType key) {
    if (widget.mappingRequiredListType != null &&
        !widget.mappingRequiredListType!.contains(key)) {
      return false;
    }
    return true;
  }

  void userUnselectedAllItems(
    ListType listTypeChanged,
    dynamic mapping,
    Map<ListType, Map<Object, bool>> optionsSelected,
    bool emptySelectedList,
  ) {
    Map<Object, bool> selectedMap = {};
    final newSelectedMap = <Object, bool>{};

    ListType listType = ListType.defaultList;
    final resultList = <Object, int>{};

    if (mapping is Map) {
      mapping.forEach((key, value) {
        listType = getListType(key) ?? ListType.defaultList;
        selectedMap =
            selectedFilter.optionsSelected[listType] ?? <Object, bool>{};
        resultList[key] = 1;

        if (selectedMap.isEmpty ||
            emptySelectedList ||
            listTypeChanged == listType) {
          userUnselectedAllItems(listTypeChanged, value, optionsSelected, true);
        } else if (selectedMap.containsKey(key)) {
          newSelectedMap[key] = true;
          userUnselectedAllItems(
              listTypeChanged, value, optionsSelected, false);
        }
      });
    } else if (mapping is List) {
      for (var element in mapping) {
        listType = getListType(element) ?? ListType.defaultList;
        selectedMap =
            selectedFilter.optionsSelected[listType] ?? <Object, bool>{};
        resultList[element] = 1;
        if (emptySelectedList ||
            listTypeChanged == listType ||
            selectedMap.isEmpty) {
        } else if (selectedMap.containsKey(element)) {
          newSelectedMap[element] = true;
        }
      }
    }

    if (listType != listTypeChanged) {
      if (result.containsKey(listType)) {
        result[listType]!.addAll(resultList);
      } else {
        result[listType] = resultList;
      }
    }

    if (emptySelectedList) {
      optionsSelected[listType] = <Object, bool>{};
    } else {
      if (optionsSelected.containsKey(listType)) {
        optionsSelected[listType]!.addAll(newSelectedMap);
      } else {
        optionsSelected[listType] = newSelectedMap;
      }
    }
  }

  void userSelectedSomeItems(
    ListType? listTypeChanged,
    dynamic mapping,
    Map<ListType, Map<Object, bool>> optionsSelected,
    bool takeAllAsSelected,
  ) {
    Map<Object, bool> selectedMap = {};
    final newSelectedMap = <Object, bool>{};

    ListType? listType;
    final resultList = <Object, int>{};

    if (mapping is Map) {
      mapping.forEach((key, value) {
        listType = getListType(key);
        selectedMap =
            selectedFilter.optionsSelected[listType] ?? <Object, bool>{};
        resultList[key] = 1;

        if (selectedMap.containsKey(key) || takeAllAsSelected) {
          newSelectedMap[key] = true;
          if (takeAllAsSelected) {
            userSelectedSomeItems(
                listTypeChanged, value, optionsSelected, true);
          } else {
            userSelectedSomeItems(
              listTypeChanged,
              value,
              optionsSelected,
              listTypeChanged == listType,
            );
            if (listTypeChanged == listType) {
              selectedFilter.selectedAllLists?.remove(listTypeChanged);
              checkForAllSelectedLists(value);
            }
          }
        }
      });
    } else if (mapping is List) {
      for (var element in mapping) {
        listType = getListType(element);
        if (listTypeChanged == listType) {
          selectedFilter.selectedAllLists?.remove(listType);
        }
        selectedMap =
            selectedFilter.optionsSelected[listType] ?? <Object, bool>{};
        resultList[element] = 1;
        if (selectedMap.containsKey(element) || takeAllAsSelected) {
          newSelectedMap[element] = true;
        }
      }
    }
    if (listType != null) {
      if (listType != listTypeChanged) {
        if (result.containsKey(listType)) {
          result[listType]!.addAll(resultList);
        } else {
          result[listType!] = resultList;
        }
      }

      if (optionsSelected.containsKey(listType)) {
        optionsSelected[listType]!.addAll(newSelectedMap);
      } else {
        optionsSelected[listType!] = newSelectedMap;
      }
    }
  }

  void updateSelectedOptionsCount() {
    for (var data in widget.filterData) {
      if (data.filterType == FilterType.checkboxList) {
        if (selectedFilter.optionsSelected[data.listType]?.containsKey(
                inject<StringManager>().getText(key: 'select_all')) ??
            false) {
          data.selectedCount =
              (selectedFilter.optionsSelected[data.listType]?.length ?? 0) - 1;
        } else {
          data.selectedCount =
              selectedFilter.optionsSelected[data.listType]?.length ?? 0;
        }
      }
    }
  }

  bool userAllowedToNavigate() {
    switch (widget.filterData[selectedIndex].filterType) {
      case FilterType.checkboxList:
        final listType = widget.filterData[selectedIndex].listType;
        if (selectedFilter.optionsSelected[listType]?.isEmpty ?? true) {
          HbUtils.showToast(
              inject<StringManager>().getText(key: 'select_atleast_one') +
                  listType.value);
          return false;
        }
        return true;
      case FilterType.selectedFilters:
      case FilterType.datePicker:
      case FilterType.dateRangePicker:
        return true;
    }
  }
}
