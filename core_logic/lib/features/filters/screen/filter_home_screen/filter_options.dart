import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import 'model/enums.dart';

class OptionWidget extends StatefulWidget {
  final String label;
  final OptionWidgetState state;
  final Function() onClicked;

  const OptionWidget({
    super.key,
    required this.label,
    required this.state,
    required this.onClicked,
  });

  @override
  State<OptionWidget> createState() => _OptionWidgetState();
}

class _OptionWidgetState extends State<OptionWidget> {
  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color bgColor;
    TextStyle textStyle;
    switch (widget.state) {
      case OptionWidgetState.unselected:
        textColor = HBColors.blackMedium;
        textStyle = TextStyles.getBodyB3Style();
        bgColor = HBColors.greyLow;
      case OptionWidgetState.selected:
        textColor = HBColors.purplePrimary;
        textStyle = TextStyles.getBodyB1Style();
        bgColor = HBColors.purpleSecondary;
      case OptionWidgetState.disabled:
        textColor = HBColors.blackLow;
        textStyle = TextStyles.getBodyB3Style();
        bgColor = HBColors.greyLow;
    }
    return GestureDetector(
      onTap: widget.state == OptionWidgetState.disabled
          ? null
          : () {
              if (widget.state == OptionWidgetState.unselected) {
                widget.onClicked();
              }
            },
      child: Container(
        color: bgColor,
        padding: EdgeInsets.fromLTRB(
            Dimens.dimen_12, Dimens.dimen_18, Dimens.dimen_12, Dimens.dimen_18),
        child: HBTextView(
          data: widget.label,
          style: textStyle,
          textColor: textColor,
        ),
      ),
    );
  }
}
