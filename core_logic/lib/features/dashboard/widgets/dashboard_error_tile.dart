import 'package:core_flutter/core/ds_widgets/button/buttonTypeEnum/hb_button_type.dart';
import 'package:core_flutter/core/ds_widgets/button/widget/hb_button.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../utils/feature_images.dart';

/// Shown in place of a section whose request failed: "Unable to fetch data"
/// and a button that sends the request again. Same as the Nexus tile.
class DashboardErrorTile extends StatelessWidget {
  final VoidCallback onRetry;
  final double minHeight;

  const DashboardErrorTile({
    super.key,
    required this.onRetry,
    this.minHeight = 220,
  });

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        color: HBColors.secondaryBackground,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      padding: EdgeInsets.all(Dimens.dimen_16),
      alignment: Alignment.center,
      child: SizedBox(
        width: Dimens.dimen_200,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HBImages.getLocalSVGImage(
              FeatureImages.errorRetryIcon,
              context,
              width: Dimens.dimen_28,
              height: Dimens.dimen_28,
            ),
            SizedBox(height: Dimens.dimen_8),
            HBTextView(
              data: strings.getText(key: 'unable_to_fetch_data'),
              style: TextStyles.getSubHeadingS1Style(),
              textColor: HBColors.blackHigh,
              textAlignment: TextAlign.center,
            ),
            SizedBox(height: Dimens.dimen_12),
            SizedBox(
              width: Dimens.dimen_80,
              height: Dimens.dimen_24,
              child: HBButton(
                buttonType: ButtonType.primary,
                buttonState: ButtonState.defaultState,
                buttonSize: ButtonSize.mini,
                onPressed: onRetry,
                label: strings.getText(key: 'try_again'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
