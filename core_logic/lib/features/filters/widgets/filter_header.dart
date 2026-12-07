import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../screen/filter_home_screen/model/models.dart';
import '../screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../utils/feature_images.dart';
import '../utils/filter_presets.dart';
import 'filter_header_chip.dart';

/// The row of filter chips under a page's title: the date, then one chip per
/// list the signed-in user may filter by. [scrollable] is the phone variant:
/// smaller chips in one horizontally scrolling row.
class FilterHeader extends StatelessWidget {
  final String dateLabel;

  /// Called with the date chip's own context when it is tapped, so the menu
  /// of date ranges can open under it.
  final void Function(BuildContext chipContext)? onPickDate;

  /// Called when one of the other chips is tapped, with the list to open the
  /// filter on.
  final void Function(ListType? initialType)? onOpenFilter;
  final bool scrollable;

  final bool showVendor;

  /// Space around the chips; defaults to each variant's own padding.
  final EdgeInsetsGeometry? padding;

  /// When given, a chip shows how many of its options are picked, e.g.
  /// "City (3)". Without it, and while everything is picked, it shows "All".
  final SelectedFilter? selectedFilter;

  const FilterHeader({
    super.key,
    required this.dateLabel,
    this.onPickDate,
    this.onOpenFilter,
    this.scrollable = false,
    this.showVendor = false,
    this.padding,
    this.selectedFilter,
  });

  VoidCallback? _tap(ListType type) =>
      onOpenFilter == null ? null : () => onOpenFilter!(type);

  /// How many options of [type] are picked, or "All".
  String _countLabel(StringManager strings, ListType type) {
    final all = strings.getText(key: 'all');
    final filter = selectedFilter;
    if (filter == null || filter.isAllSelected(type)) return all;

    // A String key is the list's own "Select All" row, not an option.
    final picked = filter.optionsSelected[type]?.entries
            .where((entry) => entry.value && entry.key is! String)
            .length ??
        0;
    return picked == 0 ? all : '$picked';
  }

  /// The icon and the name of the chip that opens the list of [type].
  (String, String) _chipOf(ListType type) => switch (type) {
        ListType.city => (FeatureImages.location, 'city'),
        ListType.company => (FeatureImages.company, 'company'),
        ListType.vendor => (FeatureImages.vendor, 'vendor'),
        _ => (FeatureImages.cafeteria, 'cafeteria'),
      };

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();

    FilterHeaderChip listChip(ListType type) {
      final (iconPath, nameKey) = _chipOf(type);

      return FilterHeaderChip(
        iconPath: iconPath,
        label:
            '${strings.getText(key: nameKey)} (${_countLabel(strings, type)})',
        onTap: _tap(type),
        compact: scrollable,
      );
    }

    final chips = <Widget>[
      // A Builder, so the menu is placed under this chip and not the row.
      Builder(
        builder: (chipContext) => FilterHeaderChip(
          iconPath: FeatureImages.attendanceActive,
          label: dateLabel,
          onTap: onPickDate == null ? null : () => onPickDate!(chipContext),
          compact: scrollable,
        ),
      ),
      // The same lists the filter itself offers this user.
      for (final type in FilterPresets.listTypes(vendor: showVendor))
        listChip(type),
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
