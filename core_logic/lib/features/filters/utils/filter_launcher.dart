import 'dart:math';

import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../utility/hb_router.dart';
import '../../utils/app_utils.dart';
import '../model/cafeteria_filters_response.dart';
import '../model/filter_date_range.dart';
import '../screen/filter_home_screen/filters.dart';
import '../screen/filter_home_screen/model/enums.dart';
import '../screen/filter_home_screen/model/models.dart';
import '../screen/multi_selection_filter/model/mutli_selection_list_type.dart';

/// Opens the shared filter UI from any screen: a centered dialog on web, the
/// full-screen filter route on mobile.
class FilterLauncher {
  FilterLauncher._();

  /// Returns the applied [SelectedFilter], or `null` when the user dismissed
  /// or reset the filter.
  static Future<SelectedFilter?> open(
    BuildContext context, {
    required List<FilterData> filters,
    required SelectedFilter selectedFilter,
    required Screen screen,
    required FilterDateRange dateRange,
    ListType? initialType,
  }) async {
    if (AppUtils.isWebView(context)) {
      // Uses the root navigator (the default) so the barrier dims the whole
      // page (sidebar + top bar), not just the ShellRoute's content area.
      final size = MediaQuery.of(context).size;
      final updated = await showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 300),
        transitionBuilder: (context, animation, _, child) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeInOut))
              .animate(animation),
          child: child,
        ),
        pageBuilder: (dialogContext, _, __) => Dialog(
          backgroundColor: HBColors.whitePrimary,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimens.dimen_16),
          ),
          child: SizedBox(
            width: max(size.width * 0.4, Dimens.dimen_400),
            height: size.height * 0.7,
            child: _FilterDialogBody(
              filters: filters,
              selectedFilter: selectedFilter,
              screen: screen,
              dateRange: dateRange,
              initialType: initialType,
            ),
          ),
        ),
      );
      return updated is SelectedFilter ? updated : null;
    }

    final result = await GoRouter.of(context).pushNamed(
      AppRoutes.filter.name,
      extra: <String, dynamic>{
        'filtersList': filters,
        'mappingRequiredTypes': null,
        'selectedFilter': selectedFilter,
        'screenName': screen,
        'dateRange': dateRange,
        if (initialType != null) 'initialFilterType': initialType,
      },
    );
    if (result is List && result.isNotEmpty && result[0] is SelectedFilter) {
      return result[0] as SelectedFilter;
    }
    return null;
  }

  /// Label of the applied API date range; `Yesterday` (the API default) until
  /// the filter has been applied once.
  static String dateRangeLabel(SelectedFilter selectedFilter) {
    final response = selectedFilter.responseObject;
    if (response is CafeteriaFiltersResponse) {
      final option = response.dateFilters
          .optionForKey(selectedFilter.selectedDateFilterKey);
      if (option != null) return option.label;
    }
    return inject<StringManager>().getText(key: 'yesterday');
  }
}

class _FilterDialogBody extends StatelessWidget {
  final List<FilterData> filters;
  final SelectedFilter selectedFilter;
  final Screen screen;
  final FilterDateRange dateRange;
  final ListType? initialType;

  const _FilterDialogBody({
    required this.filters,
    required this.selectedFilter,
    required this.screen,
    required this.dateRange,
    this.initialType,
  });

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final navigator = Navigator.of(context, rootNavigator: true);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_28),
      child: Column(
        children: [
          Expanded(
            flex: 5,
            child: Row(
              children: [
                Expanded(
                  child: HBTextView(
                    data: strings.getText(key: 'filters'),
                    style: TextStyles.getHeadingH2Style(),
                    textColor: HBColors.blackHigh,
                  ),
                ),
                InkWell(
                  onTap: () => navigator.pop(),
                  child: HBImages.getLocalSVGImage(HBImages.redCross, context),
                ),
              ],
            ),
          ),
          Divider(height: Dimens.dimen_1, color: HBColors.grayHigh),
          Expanded(
            flex: 34,
            child: Filter(
              filterData: filters,
              originalSelectedFilter: selectedFilter,
              initialFilterType: initialType,
              onFilterApplyClick: (updated, mapping) => navigator.pop(updated),
              onFilterResetClick: () => navigator.pop(),
              screen: screen,
              dateRange: dateRange,
            ),
          ),
        ],
      ),
    );
  }
}
