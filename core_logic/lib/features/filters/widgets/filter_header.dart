import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../screen/filter_home_screen/model/models.dart';
import '../screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../utils/feature_images.dart';
import 'filter_header_chip.dart';

class FilterHeader extends StatelessWidget {
  final String dateLabel;
  final SelectedFilter selectedFilter;
  final void Function(ListType? initialType)? onOpenFilter;
  final bool scrollable;

  const FilterHeader({
    super.key,
    required this.dateLabel,
    required this.selectedFilter,
    this.onOpenFilter,
    this.scrollable = false,
  });

  VoidCallback? _tap(ListType? type) =>
      onOpenFilter == null ? null : () => onOpenFilter!(type);

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final labelColor = scrollable ? HBColors.purplePrimary : HBColors.blackHigh;
    final selectAllLabel = strings.getText(key: 'select_all');

    final chips = [
      FilterHeaderChip(
        iconPath: FeatureImages.attendanceActive,
        label: dateLabel,
        onTap: _tap(null),
        labelColor: labelColor,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.location,
        label: _filterLabel(
          strings.getText(key: 'city'),
          ListType.city,
          selectAllLabel,
        ),
        onTap: _tap(ListType.city),
        labelColor: labelColor,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.company,
        label: _filterLabel(
          strings.getText(key: 'company'),
          ListType.company,
          selectAllLabel,
        ),
        onTap: _tap(ListType.company),
        labelColor: labelColor,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.cafeteria,
        label: _filterLabel(
          strings.getText(key: 'cafeteria'),
          ListType.cafe,
          selectAllLabel,
        ),
        onTap: _tap(ListType.cafe),
        labelColor: labelColor,
      ),
    ];

    if (scrollable) {
      return Container(
        color: HBColors.whitePrimary,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < chips.length; i++) ...[
                if (i > 0) SizedBox(width: Dimens.dimen_8),
                chips[i],
              ],
            ],
          ),
        ),
      );
    }

    return Wrap(
      spacing: Dimens.dimen_8,
      runSpacing: Dimens.dimen_8,
      children: chips,
    );
  }

  String _filterLabel(String label, ListType listType, String selectAllLabel) {
    final count = selectedFilter.selectedOptionsCount(listType, selectAllLabel);
    return count == 0 ? label : '$label ($count)';
  }
}
