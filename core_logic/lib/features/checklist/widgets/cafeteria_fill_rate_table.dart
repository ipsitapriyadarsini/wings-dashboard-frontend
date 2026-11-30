import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../dashboard/widgets/panel_frame.dart';
import '../model/checklist_breakdown.dart';
import '../utils/percent_format.dart';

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
    Widget tab(String key, bool top) {
      final child = _ToggleTab(
        label: strings.getText(key: key),
        selected: showTop == top,
        onTap: () => onChanged(top),
      );
      return expand ? Expanded(child: child) : child;
    }

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_2),
      decoration: BoxDecoration(
        color: HBColors.greyLow,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [tab('top_10', true), tab('bottom_10', false)],
      ),
    );
  }
}

class _ToggleTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HbGestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_12,
          vertical: Dimens.dimen_6,
        ),
        decoration: BoxDecoration(
          color: selected ? HBColors.whitePrimary : Colors.transparent,
          border: Border.all(
            color: selected ? HBColors.purplePrimary : Colors.transparent,
          ),
          borderRadius: BorderRadius.circular(Dimens.dimen_24),
        ),
        child: HBTextView(
          data: label,
          style: TextStyles.getBodyB6Style(),
          textColor: selected ? HBColors.purplePrimary : HBColors.blackLow,
        ),
      ),
    );
  }
}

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
    final hPad = compact ? Dimens.dimen_8 : Dimens.dimen_16;
    return PanelFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null)
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, Dimens.dimen_12, hPad, 0),
              child: header,
            ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: hPad,
              vertical: compact ? Dimens.dimen_12 : Dimens.dimen_16,
            ),
            child: _row(
              rank: '#',
              name: strings.getText(key: 'cafeteria_name'),
              checklists: strings.getText(key: 'num_checklist'),
              fillRate: strings.getText(key: 'fill_rate'),
              quality: strings.getText(key: 'quality_score'),
              isHeader: true,
            ),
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
            for (var i = 0; i < rows.length; i++)
              Container(
                color: i.isEven ? HBColors.greyLow : HBColors.whitePrimary,
                padding: EdgeInsets.symmetric(
                  horizontal: hPad,
                  vertical: compact ? Dimens.dimen_8 : Dimens.dimen_12,
                ),
                child: _row(
                  rank: '${i + 1}.',
                  name: rows[i].name,
                  checklists: '${rows[i].checklists}',
                  fillRate: PercentFormat.format(rows[i].fillRate),
                  quality: PercentFormat.format(rows[i].qualityScore),
                ),
              ),
        ],
      ),
    );
  }

  Widget _row({
    required String rank,
    required String name,
    required String checklists,
    required String fillRate,
    required String quality,
    bool isHeader = false,
  }) {
    final style = isHeader
        ? (compact
            ? TextStyles.getSubHeadingS2Style()
            : TextStyles.getBodyB2Style())
        : TextStyles.getSubHeadingS3Style();
    Widget cell(String text, Color color, {TextStyle? s}) => HBTextView(
          data: text,
          style: s ?? style,
          textColor: color,
          textAlignment: TextAlign.end,
        );
    final muted = isHeader ? HBColors.blackHigh : HBColors.blackLow;

    return Row(
      children: [
        SizedBox(
          width: compact ? Dimens.dimen_24 : Dimens.dimen_48,
          child: HBTextView(
            data: rank,
            style: style,
            textColor: isHeader ? HBColors.blackHigh : HBColors.blackMedium,
          ),
        ),
        Expanded(
          flex: compact ? 3 : 5,
          child: HBTextView(
            data: name,
            style: style,
            textColor: isHeader ? HBColors.blackHigh : HBColors.blackMedium,
            maxLines: compact ? 2 : 1,
            textOverflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(flex: 2, child: cell(checklists, muted)),
        Expanded(flex: compact ? 1 : 2, child: cell(fillRate, muted)),
        Expanded(
          flex: 2,
          child: cell(
            quality,
            HBColors.blackHigh,
            s: isHeader ? style : style.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
