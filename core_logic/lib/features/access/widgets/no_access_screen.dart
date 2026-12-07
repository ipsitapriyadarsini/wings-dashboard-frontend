import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../utils/feature_images.dart';
import '../bloc/access_state.dart';

/// Shown in place of the whole dashboard to a signed-in user who may not use
/// it, with the [reason].
class NoAccessScreen extends StatelessWidget {
  final AccessDeniedReason reason;

  const NoAccessScreen({super.key, required this.reason});

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final (titleKey, messageKey) = switch (reason) {
      AccessDeniedReason.noRole => ('no_access_title', 'no_access_message'),
      AccessDeniedReason.nothingMapped => (
          'no_cafeterias_mapped_title',
          'no_cafeterias_mapped_message',
        ),
    };

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: Dimens.dimen_400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HBImages.getLocalSVGImage(
              FeatureImages.disclaimer,
              context,
              width: Dimens.dimen_48,
              height: Dimens.dimen_48,
            ),
            SizedBox(height: Dimens.dimen_16),
            HBTextView(
              data: strings.getText(key: titleKey),
              style: TextStyles.getHeadingH2Style(),
              textColor: HBColors.blackHigh,
              textAlignment: TextAlign.center,
            ),
            SizedBox(height: Dimens.dimen_8),
            HBTextView(
              data: strings.getText(key: messageKey),
              style: TextStyles.getSubHeadingS3Style(),
              textColor: HBColors.blackMedium,
              textAlignment: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
