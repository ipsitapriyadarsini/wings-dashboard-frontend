import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../model/insight_item.dart';

/// A small coloured label naming an insight's gap type. Checklist gaps are
/// red; attendance and punctuality gaps are yellow. [compact] is the phone
/// size.
class InsightTag extends StatelessWidget {
  final InsightType type;

  /// The API's name for the gap; ours is shown when it is null.
  final String? label;
  final bool compact;

  const InsightTag({
    super.key,
    required this.type,
    this.label,
    this.compact = false,
  });

  (Color background, Color text) _colors() {
    switch (type) {
      case InsightType.checklistFillGap:
      case InsightType.checklistQualityGap:
        return (HBColors.redSecondary, HBColors.redPrimary);
      case InsightType.attendanceGap:
      case InsightType.punctualityGap:
        return (HBColors.yellowSecondary, HBColors.orangePrimary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (background, text) = _colors();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? Dimens.dimen_6 : Dimens.dimen_8,
        vertical: compact ? Dimens.dimen_4 : Dimens.dimen_6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(Dimens.dimen_4),
      ),
      child: HBTextView(
        data: label ?? inject<StringManager>().getText(key: type.labelKey),
        style: compact
            ? TextStyles.getBodyB5Style()
            : TextStyles.getButtonTextSmallStyle(),
        textColor: text,
      ),
    );
  }
}
