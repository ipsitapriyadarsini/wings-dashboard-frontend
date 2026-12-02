import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../model/document_category.dart';

class CategoryChip extends StatelessWidget {
  final DocumentCategory category;
  const CategoryChip({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final tone = _toneFor(category);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_8,
        vertical: Dimens.dimen_6,
      ),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(Dimens.dimen_4),
      ),
      child: HBTextView(
        data: inject<StringManager>().getText(key: category.labelKey),
        style: TextStyles.getButtonTextSmallStyle(),
        textColor: tone.foreground,
      ),
    );
  }

  _ChipTone _toneFor(DocumentCategory category) {
    switch (category) {
      case DocumentCategory.compliance:
        return const _ChipTone(HBColors.purpleSecondary, HBColors.purplePrimary);
      case DocumentCategory.foodSafety:
        return const _ChipTone(HBColors.greenSecondary, HBColors.greenPrimary);
      case DocumentCategory.business:
        return const _ChipTone(HBColors.yellowSecondary, HBColors.orangePrimary);
      case DocumentCategory.itSecurity:
        return const _ChipTone(HBColors.redSecondary, HBColors.redPrimary);
      case DocumentCategory.policies:
        return const _ChipTone(HBColors.greenSecondary, HBColors.greenPrimary);
      case DocumentCategory.incident:
        return const _ChipTone(HBColors.redSecondary, HBColors.redPrimary);
      case DocumentCategory.all:
        return const _ChipTone(HBColors.greyLow, HBColors.blackHigh);
    }
  }
}

class _ChipTone {
  final Color background;
  final Color foreground;
  const _ChipTone(this.background, this.foreground);
}
