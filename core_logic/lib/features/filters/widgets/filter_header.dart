import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../utils/feature_images.dart';
import 'filter_header_chip.dart';

/// The row of filter chips under a page's title. [scrollable] is the phone
/// variant: smaller chips in one horizontally scrolling row.
class FilterHeader extends StatelessWidget {
  final String dateLabel;
  final void Function(ListType? initialType)? onOpenFilter;
  final bool scrollable;

  final bool showVendor;

  /// Space around the chips; defaults to each variant's own padding.
  final EdgeInsetsGeometry? padding;

  const FilterHeader({
    super.key,
    required this.dateLabel,
    this.onOpenFilter,
    this.scrollable = false,
    this.showVendor = false,
    this.padding,
  });

  VoidCallback? _tap(ListType? type) =>
      onOpenFilter == null ? null : () => onOpenFilter!(type);

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final all = strings.getText(key: 'all');

    FilterHeaderChip chip(String iconPath, String label, ListType? type) =>
        FilterHeaderChip(
          iconPath: iconPath,
          label: label,
          onTap: _tap(type),
          compact: scrollable,
        );

    final chips = [
      chip(FeatureImages.attendanceActive, dateLabel, null),
      chip(
        FeatureImages.location,
        '${strings.getText(key: 'city')} ($all)',
        ListType.city,
      ),
      chip(
        FeatureImages.company,
        '${strings.getText(key: 'company')} ($all)',
        ListType.company,
      ),
      chip(
        FeatureImages.cafeteria,
        '${strings.getText(key: 'cafeteria')} ($all)',
        ListType.cafe,
      ),
      if (showVendor)
        chip(
          FeatureImages.vendor,
          '${strings.getText(key: 'vendor')} ($all)',
          ListType.vendor,
        ),
    ];

    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding ?? EdgeInsets.symmetric(vertical: Dimens.dimen_12),
        child: Row(
          children: [
            for (var i = 0; i < chips.length; i++) ...[
              if (i > 0) SizedBox(width: Dimens.dimen_6),
              chips[i],
            ],
          ],
        ),
      );
    }

    return Padding(
      padding: padding ?? EdgeInsets.symmetric(vertical: Dimens.dimen_16),
      child: Wrap(
        spacing: Dimens.dimen_8,
        runSpacing: Dimens.dimen_8,
        children: chips,
      ),
    );
  }
}
