import 'package:core_flutter/core/ds_widgets/button/buttonTypeEnum/hb_button_type.dart';
import 'package:core_flutter/core/ds_widgets/button/widget/hb_button.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

class DocumentsErrorTile extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final bool isWeb;

  const DocumentsErrorTile({
    super.key,
    required this.message,
    required this.onRetry,
    required this.isWeb,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        minHeight: isWeb ? Dimens.dimen_280 : Dimens.dimen_360,
      ),
      padding: EdgeInsets.all(Dimens.dimen_24),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        borderRadius: BorderRadius.circular(Dimens.dimen_12),
        border: Border.all(color: HBColors.grayHigh),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HBTextView(
              data: message,
              style: TextStyles.getHeadingH4Style(),
              textColor: HBColors.blackHigh,
              textAlignment: TextAlign.center,
            ),
            SizedBox(height: Dimens.dimen_16),
            HBButton(
              buttonType: ButtonType.primary,
              buttonState: ButtonState.defaultState,
              buttonSize: ButtonSize.half,
              label: inject<StringManager>().getText(key: 'retry'),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
