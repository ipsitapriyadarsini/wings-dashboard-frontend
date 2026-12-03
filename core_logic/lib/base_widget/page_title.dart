import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

/// The title at the top of a page's content on web.
class PageTitle extends StatelessWidget {
  final String title;

  const PageTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return HBTextView(
      data: title,
      style: TextStyles.getDisplayD3Style(),
      textColor: HBColors.blackHigh,
      maxLines: 1,
      textOverflow: TextOverflow.ellipsis,
    );
  }
}
