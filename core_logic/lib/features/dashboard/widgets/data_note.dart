import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../utils/feature_images.dart';

/// The info icon and the note that dashboard data is up to the previous day.
class DataNote extends StatelessWidget {
  const DataNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HBImages.getLocalSVGImage(
          FeatureImages.info,
          context,
          width: Dimens.dimen_16,
          height: Dimens.dimen_16,
        ),
        SizedBox(width: Dimens.dimen_8),
        Expanded(
          child: HBTextView(
            data: inject<StringManager>().getText(key: 'ops_data_note'),
            style: TextStyles.getBodyB3Style(),
            textColor: HBColors.blackLow,
          ),
        ),
      ],
    );
  }
}
