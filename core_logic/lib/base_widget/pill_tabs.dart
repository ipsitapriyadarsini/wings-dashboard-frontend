import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

/// A switch between a few options, drawn as pills in a rounded track with the
/// picked one highlighted, e.g. "Top 10 | Bottom 10". [expand] shares the full
/// width between the pills, for a phone.
class PillTabs<T> extends StatelessWidget {
  /// Each option's label, in the order shown.
  final Map<T, String> tabs;
  final T selected;

  /// Called with an option other than [selected] when it is tapped.
  final ValueChanged<T> onSelected;
  final bool expand;

  const PillTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final pills = <Widget>[];
    for (final tab in tabs.entries) {
      if (pills.isNotEmpty) pills.add(SizedBox(width: Dimens.dimen_2));
      final pill = _pill(tab.key, tab.value);
      pills.add(expand ? Expanded(child: pill) : pill);
    }

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_4),
      decoration: BoxDecoration(
        color: HBColors.secondaryBackground,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: pills,
      ),
    );
  }

  Widget _pill(T value, String label) {
    final isSelected = value == selected;

    return HbGestureDetector(
      onTap: () {
        if (!isSelected) onSelected(value);
      },
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_10,
          vertical: Dimens.dimen_6,
        ),
        decoration: BoxDecoration(
          color: isSelected ? HBColors.purpleSecondary : null,
          border: isSelected
              ? Border.all(
                  color: HBColors.purplePrimary,
                  width: Dimens.dimen_0_5,
                )
              : null,
          borderRadius: BorderRadius.circular(Dimens.dimen_24),
        ),
        child: HBTextView(
          data: label,
          style: isSelected
              ? TextStyles.getBodyB1Style()
              : TextStyles.getBodyB2Style(),
          textColor: isSelected ? HBColors.purplePrimary : HBColors.blackLow,
          maxLines: 1,
          textOverflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
