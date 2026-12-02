import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../../base_widget/pill_tabs.dart';
import '../../dashboard/widgets/panel_frame.dart';
import '../model/checklist_breakdown.dart';
import '../utils/percent_format.dart';

/// The "Top 10 | Bottom 10" switch. [expand] is the phone variant, across
/// the card's full width.
class TopBottomToggle extends StatelessWidget {
  final bool showTop;
  final ValueChanged<bool> onChanged;
  final bool expand;

  const TopBottomToggle({
    super.key,
    required this.showTop,
    required this.onChanged,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();

    return PillTabs<bool>(
      tabs: {
        true: strings.getText(key: 'top_10'),
        false: strings.getText(key: 'bottom_10'),
      },
      selected: showTop,
      onSelected: onChanged,
      expand: expand,
    );
  }
}

/// The cafeterias with the best or worst fill rates. On web it is a framed
/// table; [compact] is the phone card, with [header] (the Top / Bottom
/// switch) inside it.
class CafeteriaFillRateTable extends StatelessWidget {
  final List<CafeteriaFillRate> rows;
  final bool loading;
  final bool compact;
  final Widget? header;

  const CafeteriaFillRateTable({
    super.key,
    required this.rows,
    this.loading = false,
    this.compact = false,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final headerStyle =
        compact ? TextStyles.getBodyB5Style() : TextStyles.getSubHeadingS2Style();

    Widget heading(String key, {TextAlign align = TextAlign.left}) =>
        HBTextView(
          data: strings.getText(key: key),
          style: headerStyle,
          textColor: HBColors.blackHigh,
          textAlignment: align,
          maxLines: 2,
          textOverflow: TextOverflow.ellipsis,
        );

    final table = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCells(
          rank: HBTextView(
            data: '#',
            style: headerStyle,
            textColor: HBColors.blackHigh,
          ),
          name: heading('cafeteria_name'),
          checklists: heading(
            compact ? 'no_of_checklist' : 'num_checklist',
            align: TextAlign.right,
          ),
          fillRate: heading('fill_rate', align: TextAlign.right),
          quality: heading('quality_score_column', align: TextAlign.right),
        ),
        if (loading)
          Padding(
            padding: EdgeInsets.all(Dimens.dimen_24),
            child: Center(child: ProgressLoader.getFullScreenLoader()),
          )
        else if (rows.isEmpty)
          Padding(
            padding: EdgeInsets.all(Dimens.dimen_24),
            child: Center(
              child: HBTextView(
                data: strings.getText(key: 'no_data'),
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackLow,
              ),
            ),
          )
        else
          for (var i = 0; i < rows.length; i++) ...[
            if (compact) SizedBox(height: Dimens.dimen_2),
            _buildRow(i, rows[i]),
          ],
      ],
    );

    if (!compact) return PanelFrame(child: table);

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_12),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null) ...[
            header!,
            SizedBox(height: Dimens.dimen_8),
          ],
          Padding(padding: EdgeInsets.all(Dimens.dimen_3), child: table),
        ],
      ),
    );
  }

  Widget _buildRow(int index, CafeteriaFillRate row) {
    final style =
        compact ? TextStyles.getBodyB3Style() : TextStyles.getSubHeadingS3Style();
    final nameColor = compact ? HBColors.blackHigh : HBColors.blackMedium;
    final numberColor = compact ? HBColors.blackLow : HBColors.blackMedium;

    // A figure a little wider than its column is scaled down, not cut.
    Widget number(String text, TextStyle style, Color color) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: HBTextView(data: text, style: style, textColor: color),
        );

    return _buildCells(
      // On web, grey and white rows alternate, starting with grey.
      color: !compact && index.isEven ? HBColors.secondaryBackground : null,
      rank: HBTextView(
        data: '${index + 1}.',
        style: style,
        textColor: nameColor,
      ),
      name: HBTextView(
        data: row.name.isEmpty ? '—' : row.name,
        style: style,
        textColor: nameColor,
        maxLines: 1,
        textOverflow: TextOverflow.ellipsis,
      ),
      checklists: number('${row.checklists}', style, numberColor),
      fillRate: number(PercentFormat.format(row.fillRate), style, numberColor),
      quality: number(
        PercentFormat.format(row.qualityScore),
        compact
            ? TextStyles.getBodyB2Style()
            : TextStyles.getSubHeadingS2Style(),
        HBColors.blackHigh,
      ),
    );
  }

  /// One line of the table with the five cells in their columns.
  Widget _buildCells({
    required Widget rank,
    required Widget name,
    required Widget checklists,
    required Widget fillRate,
    required Widget quality,
    Color? color,
  }) {
    final gap = SizedBox(width: compact ? Dimens.dimen_8 : Dimens.dimen_36);
    // Wide enough on a phone for a figure like "93.33%".
    final numberWidth = compact ? Dimens.dimen_44 : Dimens.dimen_100;

    return Container(
      color: color,
      padding: compact
          ? EdgeInsets.all(Dimens.dimen_4)
          : EdgeInsets.symmetric(
              horizontal: Dimens.dimen_16,
              vertical: Dimens.dimen_12,
            ),
      child: Row(
        children: [
          SizedBox(
            width: compact ? Dimens.dimen_18 : Dimens.dimen_24,
            child: rank,
          ),
          if (!compact) gap,
          Expanded(child: name),
          gap,
          SizedBox(
            width: compact ? Dimens.dimen_52 : numberWidth,
            child: checklists,
          ),
          gap,
          SizedBox(width: numberWidth, child: fillRate),
          gap,
          SizedBox(width: numberWidth, child: quality),
        ],
      ),
    );
  }
}
