import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

/// The title above a section of the page, with an optional [trailing] widget
/// at the right, e.g. the Top / Bottom switch. [compact] is the phone size.
class SectionHeading extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final bool compact;

  const SectionHeading({
    super.key,
    required this.title,
    this.trailing,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = HBTextView(
      data: title,
      style: compact
          ? TextStyles.getSubHeadingS2Style()
          : TextStyles.getHeadingH2Style(),
      textColor: HBColors.blackHigh,
      maxLines: 1,
      textOverflow: TextOverflow.ellipsis,
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_4),
      child: Row(
        children: [
          Expanded(child: text),
          if (trailing != null) ...[
            SizedBox(width: Dimens.dimen_12),
            trailing!,
          ],
        ],
      ),
    );
  }
}
