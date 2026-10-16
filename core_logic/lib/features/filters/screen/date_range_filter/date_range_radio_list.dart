import 'package:core_flutter/core/ds_widgets/radiobutton/widget/hb_radio_button.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../../model/date_filter_option.dart';

/// Single-select list of the API's preset date ranges.
class DateRangeRadioList extends StatelessWidget {
  final List<DateFilterOption> options;
  final String? selectedKey;
  final ValueChanged<DateFilterOption> onSelected;

  const DateRangeRadioList({
    super.key,
    required this.options,
    required this.selectedKey,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.only(top: Dimens.dimen_20),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onSelected(option),
          child: Padding(
            padding: EdgeInsets.only(bottom: Dimens.dimen_12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HBTextView(
                        data: option.label,
                        style: TextStyles.getSubHeadingS1Style(),
                        textColor: HBColors.blackMedium,
                      ),
                      SizedBox(height: Dimens.dimen_4),
                      HBTextView(
                        data: option.rangeDisplay,
                        style: TextStyles.getBodyB5Style(),
                        textColor: HBColors.blackLow,
                      ),
                    ],
                  ),
                ),
                HBRadioButton(
                  value: option.key,
                  groupValue: selectedKey,
                  onChanged: (_) => onSelected(option),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
