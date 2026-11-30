import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

class SectionHeading extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool compact;

  const SectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final left = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: HBTextView(
            data: title,
            style: compact
                ? TextStyles.getSubHeadingS2Style()
                : TextStyles.getHeadingH2Style(),
            textColor: HBColors.blackHigh,
            maxLines: 1,
            textOverflow: TextOverflow.ellipsis,
          ),
        ),
        if (subtitle != null) ...[
          HBTextView(
            data: '  •  ',
            style: TextStyles.getBodyB6Style(),
            textColor: HBColors.blackLow,
          ),
          Flexible(
            child: HBTextView(
              data: subtitle!,
              style: compact
                  ? TextStyles.getBodyB6Style()
                  : TextStyles.getBodyB2Style(),
              textColor: HBColors.blackLow,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );

    if (trailing == null) return Row(children: [Flexible(child: left)]);

    return Row(
      children: [
        Expanded(
          child: Align(alignment: Alignment.centerLeft, child: left),
        ),
        SizedBox(width: Dimens.dimen_8),
        trailing!,
      ],
    );
  }
}
