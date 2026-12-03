import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../dashboard/widgets/panel_frame.dart';
import '../model/worst_question.dart';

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
    return PanelFrame(
      showBorder: !compact,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimens.dimen_16,
              vertical: Dimens.dimen_16,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: Dimens.dimen_36,
                  child: HBTextView(
                    data: '#',
                    style: TextStyles.getSubHeadingS2Style(),
                    textColor: HBColors.blackHigh,
                  ),
                ),
                Expanded(
                  child: HBTextView(
                    data: strings.getText(key: 'question'),
                    style: TextStyles.getSubHeadingS2Style(),
                    textColor: HBColors.blackHigh,
                  ),
                ),
                HBTextView(
                  data: strings.getText(key: 'num_instances'),
                  style: TextStyles.getSubHeadingS2Style(),
                  textColor: HBColors.blackHigh,
                ),
              ],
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
            _QuestionRow(
              rank: i + 1,
              question: questions[i],
              shaded: i.isEven,
              maxLines: compact ? 2 : 1,
            ),
        ],
      ),
    );
  }
}

class _QuestionRow extends StatelessWidget {
  final int rank;
  final WorstQuestion question;
  final bool shaded;
  final int maxLines;

  const _QuestionRow({
    required this.rank,
    required this.question,
    required this.shaded,
    required this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: shaded ? HBColors.greyLow : HBColors.whitePrimary,
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_16,
        vertical: Dimens.dimen_12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: Dimens.dimen_36,
            child: HBTextView(
              data: '$rank.',
              style: TextStyles.getSubHeadingS3Style(),
              textColor: HBColors.blackLow,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HBTextView(
                  data: question.question,
                  style: TextStyles.getSubHeadingS3Style(),
                  textColor: HBColors.blackMedium,
                  maxLines: maxLines,
                  textOverflow: TextOverflow.ellipsis,
                ),
                HBTextView(
                  data: question.category,
                  style: TextStyles.getBodyB3Style(),
                  textColor: HBColors.blackLow,
                  maxLines: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: Dimens.dimen_8),
          HBTextView(
            data: '${question.instances}',
            style: TextStyles.getSubHeadingS2Style(),
            textColor: HBColors.redPrimary,
          ),
        ],
      ),
    );
  }
}
