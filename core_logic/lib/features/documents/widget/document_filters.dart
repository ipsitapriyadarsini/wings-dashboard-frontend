import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import 'package:core_logic/features/documents/bloc/document_event.dart';
import 'package:core_logic/features/filters/model/cafeteria_filters_response.dart';
import 'package:core_logic/features/filters/model/filter_date_range.dart';
import 'package:core_logic/features/filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import 'package:core_logic/features/filters/screen/filter_home_screen/model/models.dart';
import 'package:core_logic/features/filters/screen/multi_selection_filter/model/list_data_types.dart';
import 'package:core_logic/features/filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import 'package:core_logic/features/filters/utils/filter_launcher.dart';
import 'package:core_logic/features/filters/utils/filter_presets.dart';
import 'package:core_logic/features/filters/widgets/filter_header_chip.dart';
import 'package:core_logic/features/utils/feature_images.dart';

class DocumentFilters extends StatefulWidget {
  final bool isWeb;
  final ValueChanged<ApplyDocumentsFilter> onApply;

  const DocumentFilters({
    super.key,
    required this.isWeb,
    required this.onApply,
  });

  @override
  State<DocumentFilters> createState() => _DocumentFiltersState();
}

class _DocumentFiltersState extends State<DocumentFilters> {
  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );
  late final FilterDateRange _filterDateRange = _lastThreeMonths();

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final selectAllLabel = strings.getText(key: 'select_all');
    final chips = [
      FilterHeaderChip(
        iconPath: FeatureImages.attendanceActive,
        label: _dateFilterLabel(strings),
        onTap: () => _openFilter(),
        labelColor: HBColors.purplePrimary,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.location,
        label:
            '${strings.getText(key: 'city')} (${_selectedFilter.selectedOptionsCount(ListType.city, selectAllLabel)})',
        onTap: () => _openFilter(ListType.city),
        labelColor: HBColors.purplePrimary,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.company,
        label:
            '${strings.getText(key: 'company')} (${_selectedFilter.selectedOptionsCount(ListType.company, selectAllLabel)})',
        onTap: () => _openFilter(ListType.company),
        labelColor: HBColors.purplePrimary,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.cafeteria,
        label:
            '${strings.getText(key: 'cafeteria')} (${_selectedFilter.selectedOptionsCount(ListType.cafe, selectAllLabel)})',
        onTap: () => _openFilter(ListType.cafe),
        labelColor: HBColors.purplePrimary,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.chipVendor,
        label:
            '${strings.getText(key: 'vendor')} (${_selectedFilter.selectedOptionsCount(ListType.vendor, selectAllLabel)})',
        onTap: () => _openFilter(ListType.vendor),
        labelColor: HBColors.purplePrimary,
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(
        horizontal: widget.isWeb ? 0 : Dimens.dimen_16,
        vertical: Dimens.dimen_12,
      ),
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) SizedBox(width: Dimens.dimen_8),
            chips[i],
          ],
        ],
      ),
    );
  }

  FilterDateRange _lastThreeMonths() {
    final now = DateTime.now();
    return FilterDateRange.custom(
      DateTime(now.year, now.month - 3, 1),
      DateTime(now.year, now.month, now.day),
    );
  }

  String _dateFilterLabel(StringManager strings) {
    final response = _selectedFilter.responseObject;
    if (response is CafeteriaFiltersResponse) {
      final option = response.dateFilters
          .optionForKey(_selectedFilter.selectedDateFilterKey);
      if (option != null) return option.label;
    }
    return strings.getText(key: 'last_3_months');
  }

  Future<void> _openFilter([ListType? initialType]) async {
    final updated = await FilterLauncher.open(
      context,
      filters: [
        FilterPresets.selectedFilters(),
        FilterPresets.dateRange(),
        FilterPresets.cities(),
        FilterPresets.companies(),
        FilterPresets.cafeterias(),
        FilterPresets.vendors(),
      ],
      selectedFilter: _selectedFilter,
      screen: filter_enums.Screen.documents,
      dateRange: _filterDateRange,
      initialType: initialType,
    );
    if (updated == null || !mounted) return;

    setState(() => _selectedFilter = updated);
    final response = updated.responseObject;
    final dateOption = response is CafeteriaFiltersResponse
        ? response.dateFilters.optionForKey(updated.selectedDateFilterKey)
        : null;
    widget.onApply(ApplyDocumentsFilter(
      cityIds: _selectedIds(updated, ListType.city),
      companyIds: _selectedIds(updated, ListType.company),
      cafeteriaIds: _selectedIds(updated, ListType.cafe),
      vendorIds: _selectedIds(updated, ListType.vendor),
      startDate: dateOption?.startDate ?? '',
      endDate: dateOption?.endDate ?? '',
    ));
  }

  List<int> _selectedIds(SelectedFilter filter, ListType type) {
    final ids = <int>{};
    for (final option
        in filter.optionsSelected[type]?.keys ?? const <Object>[]) {
      String? id;
      if (option is CityForFilter) {
        id = option.id;
      } else if (option is CompanyForFilter) {
        id = option.id;
      } else if (option is LocationForFilter) {
        id = option.id;
      } else if (option is VendorForFilter) {
        id = option.vendorId;
      }
      final parsedId = id == null ? null : int.tryParse(id);
      if (parsedId != null) ids.add(parsedId);
    }
    return ids.toList();
  }
}