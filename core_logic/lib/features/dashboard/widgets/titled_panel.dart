import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

/// An icon and title above a [child] panel.
class TitledPanel extends StatelessWidget {
  final Widget icon;
  final String title;
  final Widget child;

  const TitledPanel({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            icon,
            SizedBox(width: Dimens.dimen_12),
            Flexible(
              child: HBTextView(
                data: title,
                style: TextStyles.getHeadingH2Style(),
                textColor: HBColors.blackHigh,
                maxLines: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: Dimens.dimen_12),
        child,
      ],
    );
  }
}
