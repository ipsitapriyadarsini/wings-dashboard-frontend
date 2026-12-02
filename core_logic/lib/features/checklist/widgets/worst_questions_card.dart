import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../dashboard/widgets/panel_frame.dart';
import '../model/worst_question.dart';

/// The questions failed most often, each with its category and how many
/// times it was failed. [compact] is the phone card.
class WorstQuestionsCard extends StatelessWidget {
  final List<WorstQuestion> questions;
  final bool compact;

  const WorstQuestionsCard({
    super.key,
    required this.questions,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final headerStyle =
        compact ? TextStyles.getBodyB5Style() : TextStyles.getSubHeadingS2Style();

    final table = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCells(
          padding: compact
              ? EdgeInsets.symmetric(
                  horizontal: Dimens.dimen_12,
                  vertical: Dimens.dimen_4,
                )
              : EdgeInsets.symmetric(
                  horizontal: Dimens.dimen_16,
                  vertical: Dimens.dimen_12,
                ),
          rank: HBTextView(
            data: '#',
            style: headerStyle,
            textColor: HBColors.blackHigh,
          ),
          question: HBTextView(
            data: strings.getText(key: 'question'),
            style: headerStyle,
            textColor: HBColors.blackHigh,
          ),
          // Scaled down rather than cut when it is wider than its column.
          instances: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: HBTextView(
              data: strings.getText(key: 'num_instances'),
              style: headerStyle,
              textColor: HBColors.blackHigh,
            ),
          ),
        ),
        if (questions.isEmpty)
          Padding(
            padding: EdgeInsets.all(Dimens.dimen_24),
            child: Center(
              child: HBTextView(
                data: strings.getText(key: 'no_data'),
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackLow,
              ),
            ),
          ),
        for (var i = 0; i < questions.length; i++)
          _buildRow(i, questions[i]),
      ],
    );

    if (!compact) return PanelFrame(child: table);

    return Container(
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.only(top: Dimens.dimen_8),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_16),
      ),
      child: table,
    );
  }

  Widget _buildRow(int index, WorstQuestion question) {
    final textStyle =
        compact ? TextStyles.getBodyB3Style() : TextStyles.getSubHeadingS3Style();

    return _buildCells(
      // Grey and white rows alternate, starting with grey.
      color: index.isEven ? HBColors.secondaryBackground : null,
      padding: compact
          ? EdgeInsets.symmetric(
              horizontal: Dimens.dimen_12,
              vertical: Dimens.dimen_8,
            )
          : EdgeInsets.symmetric(
              horizontal: Dimens.dimen_16,
              vertical: Dimens.dimen_12,
            ),
      alignTop: compact,
      rank: HBTextView(
        data: '${index + 1}.',
        style: textStyle,
        textColor: compact ? HBColors.blackHigh : HBColors.blackMedium,
      ),
      question: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HBTextView(
            data: question.question,
            style: textStyle,
            textColor: HBColors.blackMedium,
            maxLines: compact ? 2 : 1,
            textOverflow: TextOverflow.ellipsis,
          ),
          if (question.category.isNotEmpty) ...[
            if (compact) SizedBox(height: Dimens.dimen_2),
            HBTextView(
              data: compact ? '(${question.category})' : question.category,
              style: compact
                  ? TextStyles.getBodyB5Style()
                  : TextStyles.getBodyB3Style(),
              textColor: HBColors.blackLow,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
      instances: HBTextView(
        data: '${question.instances}',
        style: compact
            ? TextStyles.getBodyB2Style()
            : TextStyles.getSubHeadingS2Style(),
        textColor: HBColors.redPrimary,
        textAlignment: TextAlign.right,
      ),
    );
  }

  /// One line of the table with the three cells in their columns.
  Widget _buildCells({
    required Widget rank,
    required Widget question,
    required Widget instances,
    required EdgeInsetsGeometry padding,
    Color? color,
    bool alignTop = false,
  }) {
    return Container(
      color: color,
      padding: padding,
      child: Row(
        crossAxisAlignment:
            alignTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: compact ? Dimens.dimen_18 : Dimens.dimen_24,
            child: rank,
          ),
          if (!compact) SizedBox(width: Dimens.dimen_12),
          Expanded(child: question),
          SizedBox(width: compact ? Dimens.dimen_8 : Dimens.dimen_12),
          SizedBox(
            width: compact ? Dimens.dimen_52 : Dimens.dimen_80,
            child: instances,
          ),
        ],
      ),
    );
  }
}
