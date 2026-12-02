import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import 'package:core_logic/features/documents/model/document_category.dart';
import 'package:core_logic/features/documents/model/document_entry.dart';
import 'package:core_logic/features/documents/shared/model/mobile_card_config.dart';
import 'package:core_logic/features/documents/widget/document_ category_chip.dart';
import 'package:core_logic/features/documents/widget/document_status_cell.dart';
import 'package:core_logic/features/utils/feature_images.dart';

class DocumentMobileCardConfig {
  const DocumentMobileCardConfig._();

  static List<MobileCardConfig<DocumentEntry>> build({
    required DocumentCategory selectedCategory,
    required ValueChanged<DocumentEntry> onDownload,
  }) {
    DocumentCategory resolvedCategory(DocumentEntry entry) {
      if (entry.category != DocumentCategory.all) return entry.category;
      return selectedCategory;
    }

    return [
      MobileCardConfig<DocumentEntry>(
        keyName: 'custom',
        fieldType: CardFieldType.custom,
        customBuilder: (context, entry) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  HBTextView(
                    data: entry.name,
                    style: TextStyles.getBodyB2Style(),
                    textColor: HBColors.blackHigh,
                    maxLines: 2,
                    textOverflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: Dimens.dimen_8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: Dimens.dimen_1,
                        height: Dimens.dimen_52,
                        color: HBColors.purplePrimary,
                      ),
                      SizedBox(width: Dimens.dimen_6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _keyValue(
                              inject<StringManager>()
                                  .getText(key: 'documents_column_uploaded_by'),
                              entry.uploadedBy?.trim().isNotEmpty == true
                                  ? entry.uploadedBy!
                                  : '--',
                            ),
                            _keyValue(
                              inject<StringManager>()
                                  .getText(key: 'documents_column_upload_date'),
                              entry.startDate,
                            ),
                            SizedBox(height: Dimens.dimen_2),
                            _keyValue(
                              inject<StringManager>()
                                  .getText(key: 'documents_column_expiry_date'),
                              entry.endDate,
                            ),
                            _keyValue(
                              inject<StringManager>()
                                  .getText(key: 'documents_column_status'),
                              '',
                              valueWidget: DocumentStatusCell(
                                entry: entry,
                                isWeb: false,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CategoryChip(category: resolvedCategory(entry)),
                SizedBox(width: Dimens.dimen_10),
                HbGestureDetector(
                  onTap: () => onDownload(entry),
                  child: HBImages.getLocalSVGImage(
                    FeatureImages.downloadIcon,
                    context,
                    width: Dimens.dimen_24,
                    height: Dimens.dimen_24,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ];
  }

  static Widget _keyValue(
    String key,
    String value, {
    Widget? valueWidget,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: HBTextView(
            textAlignment: TextAlign.start,
            data: key,
            style: TextStyles.getBodyB6Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
        HBTextView(
          data: ':',
          style: TextStyles.getBodyB6Style(),
          textColor: HBColors.blackHigh,
        ),
        Expanded(
          flex: 2,
          child: valueWidget ??
              HBTextView(
                textAlignment: TextAlign.start,
                data: value,
                style: TextStyles.getBodyB6Style(),
                textColor: HBColors.blackMedium,
              ),
        ),
      ],
    );
  }
}
