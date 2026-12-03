import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import 'package:core_logic/features/documents/model/document_entry.dart';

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
      color = HBColors.yellowPrimary;
    } else {
      status = 'Valid';
      detail = '';
      color = HBColors.purplePrimary;
    }

    final statusWidgets = [
      HBTextView(
        data: status,
        style: isWeb
            ? TextStyles.getButtonTextSmallStyle()
            : TextStyles.getBodyB5Style(),
        textColor: color,
      ),
      if (detail.isNotEmpty)
        HBTextView(
          data: detail,
          style:
              isWeb ? TextStyles.getBodyB5Style() : TextStyles.getBodyB6Style(),
          textColor: color,
          maxLines: 1,
          textOverflow: TextOverflow.ellipsis,
        ),
    ];

    if (!isWeb) {
      return Row(
        children: [
          for (var index = 0; index < statusWidgets.length; index++) ...[
            if (index > 0) SizedBox(width: Dimens.dimen_4),
            statusWidgets[index],
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: statusWidgets,
    );
  }
}
