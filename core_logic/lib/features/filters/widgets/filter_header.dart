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
  final void Function(ListType? initialType)? onOpenFilter;
  final bool scrollable;

  final bool showVendor;

  const FilterHeader({
    super.key,
    required this.dateLabel,
    this.onOpenFilter,
    this.scrollable = false,
    this.showVendor = false,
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
        label:
            '${strings.getText(key: 'city')} (${strings.getText(key: 'all')})',
        onTap: _tap(ListType.city),
        labelColor: labelColor,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.company,
        label:
            '${strings.getText(key: 'company')} (${strings.getText(key: 'all')})',
        onTap: _tap(ListType.company),
        labelColor: labelColor,
      ),
      FilterHeaderChip(
        iconPath: FeatureImages.cafeteria,
        label:
            '${strings.getText(key: 'cafeteria')} (${strings.getText(key: 'all')})',
        onTap: _tap(ListType.cafe),
        labelColor: labelColor,
      ),
      if (showVendor)
        FilterHeaderChip(
          iconPath: FeatureImages.vendor,
          label:
              '${strings.getText(key: 'vendor')} (${strings.getText(key: 'all')})',
          onTap: _tap(ListType.vendor),
          labelColor: labelColor,
        ),
    ];

    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          vertical: Dimens.dimen_12,
        ),
        child: Row(
          children: [
            for (var i = 0; i < chips.length; i++) ...[
              if (i > 0) SizedBox(width: Dimens.dimen_8),
              chips[i],
            ],
            ]
          ),
        );
    
    }

    return Padding(
      padding: EdgeInsets.only(
        top: Dimens.dimen_16,
        bottom: Dimens.dimen_16,
      ),
      child: Wrap(
        spacing: Dimens.dimen_8,
        runSpacing: Dimens.dimen_8,
        children: chips,
      ),
    );
  }

}
