import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import 'package:core_logic/features/documents/model/document_entry.dart';

/// How long a document is still valid: "Valid", "Expiring in 11 days" or
/// "Expired 12 days overdue", in the status's colour. On web the detail sits
/// under the status; on a phone they share one line.
class DocumentStatusCell extends StatelessWidget {
  final DocumentEntry entry;
  final bool isWeb;

  const DocumentStatusCell({
    super.key,
    required this.entry,
    required this.isWeb,
  });

  @override
  Widget build(BuildContext context) {
    final daysUntilExpiry = entry.daysUntilExpiry;
    final String status;
    final String detail;
    final Color color;

    if (daysUntilExpiry == null) {
      status = '--';
      detail = '';
      color = HBColors.blackMedium;
    } else if (daysUntilExpiry < 0) {
      final daysOverdue = -daysUntilExpiry;
      status = 'Expired';
      detail = '$daysOverdue ${daysOverdue == 1 ? 'day' : 'days'} overdue';
      color = HBColors.redPrimary;
    } else if (daysUntilExpiry <= 30) {
      status = 'Expiring';
      detail = 'in $daysUntilExpiry ${daysUntilExpiry == 1 ? 'day' : 'days'}';
      color = HBColors.orangePrimary;
    } else {
      status = 'Valid';
      detail = '';
      color = HBColors.purplePrimary;
    }

    final statusText = HBTextView(
      data: status,
      style: isWeb
          ? TextStyles.getButtonTextSmallStyle()
          : TextStyles.getBodyB5Style(),
      textColor: color,
      maxLines: 1,
      textOverflow: TextOverflow.ellipsis,
    );
    if (detail.isEmpty) return statusText;

    final detailText = HBTextView(
      data: detail,
      style: isWeb ? TextStyles.getBodyB5Style() : TextStyles.getBodyB6Style(),
      textColor: color,
      maxLines: 1,
      textOverflow: TextOverflow.ellipsis,
    );

    if (!isWeb) {
      return Row(
        children: [
          statusText,
          SizedBox(width: Dimens.dimen_3),
          Flexible(child: detailText),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        statusText,
        SizedBox(height: Dimens.dimen_2),
        // "124 days overdue" is a little wider than the column: scaled down
        // to fit rather than cut.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: detailText,
        ),
      ],
    );
  }
}
