import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import 'package:core_logic/features/documents/model/document_category.dart';
import 'package:core_logic/features/documents/model/document_entry.dart';
import 'package:core_logic/features/documents/shared/model/table_column_config.dart';
import 'package:core_logic/features/documents/widget/document_ category_chip.dart';
import 'package:core_logic/features/documents/widget/document_status_cell.dart';
import 'package:core_logic/features/documents/widget/incident_dates.dart';
import 'package:core_logic/features/utils/feature_images.dart';

/// The columns of the documents table on web. Every column has a fixed width
/// except the document name, which takes what is left.
class DocumentTableColumns {
  const DocumentTableColumns._();

  static List<TableColumnConfig<DocumentEntry>> build({
    required DocumentCategory selectedCategory,
    required ValueChanged<DocumentEntry> onDownload,
  }) {
    final strings = inject<StringManager>();
    final columnWidth = Dimens.dimen_80;

    DocumentCategory resolvedCategory(DocumentEntry entry) {
      if (entry.category != DocumentCategory.all) return entry.category;
      return selectedCategory;
    }

    return [
      TableColumnConfig<DocumentEntry>(
        keyName: 'category',
        headerText: strings.getText(key: 'documents_column_category'),
        headerFlex: 1,
        valueFlex: 1,
        width: columnWidth,
        columnType: ColumnType.custom,
        customCellBuilder: (context, entry) => Align(
          alignment: Alignment.centerLeft,
          // Scaled down rather than cut when a label is wider than the column.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CategoryChip(category: resolvedCategory(entry)),
          ),
        ),
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'name',
        headerText: strings.getText(key: 'documents_column_name'),
        headerFlex: 1,
        valueFlex: 1,
        columnType: ColumnType.custom,
        customCellBuilder: (context, entry) => _nameCell(entry),
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'uploadedBy',
        headerText: strings.getText(key: 'documents_column_uploaded_by'),
        headerFlex: 1,
        valueFlex: 1,
        width: columnWidth,
        columnType: ColumnType.text,
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'startDate',
        headerText: strings.getText(key: 'documents_column_upload_date'),
        headerFlex: 1,
        valueFlex: 1,
        width: columnWidth,
        headerAlignment: Alignment.centerRight,
        valueAlignment: Alignment.centerRight,
        maxLines: 1,
        columnType: ColumnType.text,
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'endDate',
        headerText: strings.getText(key: 'documents_column_expiry_date'),
        headerFlex: 1,
        valueFlex: 1,
        width: columnWidth,
        headerAlignment: Alignment.centerRight,
        valueAlignment: Alignment.centerRight,
        maxLines: 1,
        columnType: ColumnType.text,
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'status',
        headerText: strings.getText(key: 'documents_column_status'),
        headerFlex: 1,
        valueFlex: 1,
        width: columnWidth,
        columnType: ColumnType.custom,
        customCellBuilder: (context, entry) =>
            DocumentStatusCell(entry: entry, isWeb: true),
      ),
      // The download icon; its column has no heading.
      TableColumnConfig<DocumentEntry>(
        keyName: 'downloadUrl',
        headerText: '',
        headerFlex: 1,
        valueFlex: 1,
        width: Dimens.dimen_24,
        columnType: ColumnType.image,
        cellImagePath: FeatureImages.downloadIcon,
        onCellClick: onDownload,
      ),
    ];
  }

  /// The name as the table's other text cells show it. An incident also
  /// shows when it happened and when it was resolved at the cell's right, as
  /// in Nexus; its Expiry Date and Status columns stay "--".
  static Widget _nameCell(DocumentEntry entry) {
    final name = HBTextView(
      data: entry.name.trim().isEmpty ? '--' : entry.name,
      style: TextStyles.getSubHeadingS3Style(),
      textColor: HBColors.blackMedium,
      maxLines: 2,
      textOverflow: TextOverflow.ellipsis,
    );
    if (!entry.isIncident) {
      return Align(alignment: Alignment.centerLeft, child: name);
    }
    return Row(
      children: [
        Expanded(child: name),
        SizedBox(width: Dimens.dimen_16),
        IncidentDates(entry: entry),
      ],
    );
  }
}
