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
import 'package:core_logic/features/utils/feature_images.dart';

class DocumentTableColumns {
  const DocumentTableColumns._();

  static List<TableColumnConfig<DocumentEntry>> build({
    required DocumentCategory selectedCategory,
    required ValueChanged<DocumentEntry> onDownload,
  }) {
    DocumentCategory resolvedCategory(DocumentEntry entry) {
      if (entry.category != DocumentCategory.all) return entry.category;
      return selectedCategory;
    }

    return [
      TableColumnConfig<DocumentEntry>(
        keyName: 'category',
        headerText:
            inject<StringManager>().getText(key: 'documents_column_category'),
        headerFlex: 2,
        valueFlex: 2,
        columnType: ColumnType.custom,
        headerPadding: EdgeInsets.only(left: Dimens.dimen_12),
        valuePadding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_8,
          vertical: Dimens.dimen_8,
        ),
        customCellBuilder: (context, entry) => Align(
          alignment: Alignment.centerLeft,
          child: CategoryChip(category: resolvedCategory(entry)),
        ),
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'name',
        headerText:
            inject<StringManager>().getText(key: 'documents_column_name'),
        headerFlex: 8,
        valueFlex: 8,
        columnType: ColumnType.text,
        headerPadding: EdgeInsets.only(left: Dimens.dimen_12),
        valuePadding: EdgeInsets.only(
          left: Dimens.dimen_12,
          right: Dimens.dimen_6,
          top: Dimens.dimen_8,
          bottom: Dimens.dimen_8,
        ),
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'uploadedBy',
        headerText: inject<StringManager>()
            .getText(key: 'documents_column_uploaded_by'),
        headerFlex: 2,
        valueFlex: 2,
        columnType: ColumnType.custom,
        customCellBuilder: (context, entry) => HBTextView(
          data: entry.uploadedBy?.trim().isNotEmpty == true
              ? entry.uploadedBy!
              : '--',
          style: TextStyles.getSubHeadingS3Style(),
          textColor: HBColors.blackMedium,
          maxLines: 1,
          textOverflow: TextOverflow.ellipsis,
        ),
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'startDate',
        headerText: inject<StringManager>()
            .getText(key: 'documents_column_upload_date'),
        headerFlex: 2,
        valueFlex: 2,
        columnType: ColumnType.text,
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'endDate',
        headerText: inject<StringManager>()
            .getText(key: 'documents_column_expiry_date'),
        headerFlex: 2,
        valueFlex: 2,
        columnType: ColumnType.text,
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'status',
        headerText:
            inject<StringManager>().getText(key: 'documents_column_status'),
        headerFlex: 2,
        valueFlex: 2,
        columnType: ColumnType.custom,
        customCellBuilder: (context, entry) =>
            DocumentStatusCell(entry: entry, isWeb: true),
      ),
      TableColumnConfig<DocumentEntry>(
        keyName: 'downloadUrl',
        headerText:
            inject<StringManager>().getText(key: 'documents_column_action'),
        headerFlex: 1,
        valueFlex: 1,
        columnType: ColumnType.image,
        headerPadding: EdgeInsets.only(left: Dimens.dimen_12),
        valuePadding: EdgeInsets.only(
          left: Dimens.dimen_12,
          right: Dimens.dimen_6,
          top: Dimens.dimen_11,
          bottom: Dimens.dimen_11,
        ),
        cellImagePath: FeatureImages.downloadIcon,
        onCellClick: onDownload,
      ),
    ];
  }
}
