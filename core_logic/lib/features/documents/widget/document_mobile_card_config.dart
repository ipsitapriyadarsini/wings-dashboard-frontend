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
import 'package:core_logic/features/documents/widget/incident_dates.dart';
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
        customBuilder: (context, entry) {
          // An incident's labels need room for "Resolution Date"; other
          // cards keep the room for their status line.
          final labelWidth =
              entry.isIncident ? Dimens.dimen_80 : Dimens.dimen_64;

          return Row(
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
                                  labelWidth,
                                  strings.getText(
                                      key: 'documents_column_uploaded_by'),
                                  value: entry.uploadedBy?.trim().isNotEmpty ==
                                          true
                                      ? entry.uploadedBy!
                                      : '--',
                                ),
                                lineGap,
                                _detail(
                                  labelWidth,
                                  strings.getText(
                                      key: 'documents_column_upload_date'),
                                  value: entry.startDate,
                                ),
                                lineGap,
                                // An incident has no expiry or status: its
                                // two dates take their place.
                                if (entry.isIncident) ...[
                                  _detail(
                                    labelWidth,
                                    strings.getText(
                                        key: 'documents_incident_date'),
                                    value: entry.incidentDate,
                                    valueColor: IncidentDates.incidentColor,
                                  ),
                                  lineGap,
                                  _detail(
                                    labelWidth,
                                    strings.getText(
                                        key: 'documents_resolution_date'),
                                    value: entry.resolutionDate,
                                    valueColor: IncidentDates.resolutionColor,
                                  ),
                                ] else ...[
                                  _detail(
                                    labelWidth,
                                    strings.getText(
                                        key: 'documents_column_expiry_date'),
                                    value: entry.endDate,
                                  ),
                                  lineGap,
                                  _detail(
                                    labelWidth,
                                    strings.getText(
                                        key: 'documents_column_status'),
                                    valueWidget: DocumentStatusCell(
                                      entry: entry,
                                      isWeb: false,
                                    ),
                                  ),
                                ],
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
          );
        },
      ),
    ];
  }

  /// "Label : value", with the labels in one column [labelWidth] wide.
  static Widget _detail(
    double labelWidth,
    String label, {
    String value = '',
    Widget? valueWidget,
    Color valueColor = HBColors.blackMedium,
  }) {
    final style = TextStyles.getBodyB6Style();
    final gap = SizedBox(width: Dimens.dimen_2);

    return Row(
      children: [
        SizedBox(
          width: labelWidth,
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
                textColor: valueColor,
                maxLines: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
        ),
      ],
    );
  }
}
