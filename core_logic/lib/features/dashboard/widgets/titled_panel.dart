import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

/// A dashboard section's title: an icon and the title text. [compact] is the
/// phone size.
class SectionTitle extends StatelessWidget {
  final String iconPath;
  final String title;
  final bool compact;

  const SectionTitle({
    super.key,
    required this.iconPath,
    required this.title,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = compact ? Dimens.dimen_24 : Dimens.dimen_28;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HBImages.getLocalSVGImage(
            iconPath,
            context,
            width: iconSize,
            height: iconSize,
          ),
          SizedBox(width: compact ? Dimens.dimen_4 : Dimens.dimen_8),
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
        ],
      ),
    );
  }
}

/// A [SectionTitle] above a [child] panel.
class TitledPanel extends StatelessWidget {
  final String iconPath;
  final String title;
  final Widget child;
  final bool compact;

  const TitledPanel({
    super.key,
    required this.iconPath,
    required this.title,
    required this.child,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: SectionTitle(
            iconPath: iconPath,
            title: title,
            compact: compact,
          ),
        ),
        SizedBox(height: Dimens.dimen_8),
        child,
      ],
    );
  }
}
