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

/// One document on a phone: its name over the details, with the category tag
/// and the download icon at the right.
class DocumentMobileCardConfig {
  const DocumentMobileCardConfig._();

  static List<MobileCardConfig<DocumentEntry>> build({
    required DocumentCategory selectedCategory,
    required ValueChanged<DocumentEntry> onDownload,
  }) {
    final strings = inject<StringManager>();

    DocumentCategory resolvedCategory(DocumentEntry entry) {
      if (entry.category != DocumentCategory.all) return entry.category;
      return selectedCategory;
    }

    final lineGap = SizedBox(height: Dimens.dimen_2);
    final sideGap = SizedBox(width: Dimens.dimen_8);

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
                  // The purple rule runs the full height of the details.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: Dimens.dimen_1,
                          color: HBColors.purplePrimary,
                        ),
                        SizedBox(width: Dimens.dimen_6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _detail(
                                strings.getText(
                                    key: 'documents_column_uploaded_by'),
                                value:
                                    entry.uploadedBy?.trim().isNotEmpty == true
                                        ? entry.uploadedBy!
                                        : '--',
                              ),
                              lineGap,
                              _detail(
                                strings.getText(
                                    key: 'documents_column_upload_date'),
                                value: entry.startDate,
                              ),
                              lineGap,
                              _detail(
                                strings.getText(
                                    key: 'documents_column_expiry_date'),
                                value: entry.endDate,
                              ),
                              lineGap,
                              _detail(
                                strings.getText(key: 'documents_column_status'),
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
                  ),
                ],
              ),
            ),
            sideGap,
            CategoryChip(category: resolvedCategory(entry)),
            sideGap,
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
      ),
    ];
  }

  /// "Label : value", with the labels in one column.
  static Widget _detail(String label, {String value = '', Widget? valueWidget}) {
    final style = TextStyles.getBodyB6Style();
    final gap = SizedBox(width: Dimens.dimen_2);

    return Row(
      children: [
        SizedBox(
          width: Dimens.dimen_64,
          child: HBTextView(
            data: label,
            style: style,
            textColor: HBColors.blackHigh,
            maxLines: 1,
            textOverflow: TextOverflow.ellipsis,
          ),
        ),
        gap,
        HBTextView(data: ':', style: style, textColor: HBColors.blackHigh),
        gap,
        Expanded(
          child: valueWidget ??
              HBTextView(
                data: value,
                style: style,
                textColor: HBColors.blackMedium,
                maxLines: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
        ),
      ],
    );
  }
}
