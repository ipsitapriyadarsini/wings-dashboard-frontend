import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../checklist/widgets/cafeteria_fill_rate_table.dart'
    show TopBottomToggle;
import '../model/rating_insights.dart';

/// Collapsible card ranking cafeterias or vendors by average rating.
class CafeVendorBreakdownCard extends StatefulWidget {
  final List<RatingRankRow> rows;
  final bool loading;
  final bool byCafeteria;
  final bool showTop;
  final ValueChanged<bool> onGroupChanged;
  final ValueChanged<bool> onTopChanged;
  final bool compact;

  const CafeVendorBreakdownCard({
    super.key,
    required this.rows,
    required this.loading,
    required this.byCafeteria,
    required this.showTop,
    required this.onGroupChanged,
    required this.onTopChanged,
    this.compact = false,
  });

  @override
  State<CafeVendorBreakdownCard> createState() =>
      _CafeVendorBreakdownCardState();
}

class _CafeVendorBreakdownCardState extends State<CafeVendorBreakdownCard> {
  late bool _expanded = !widget.compact;

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final compact = widget.compact;
    return Container(
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          HbGestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding:
                  EdgeInsets.all(compact ? Dimens.dimen_12 : Dimens.dimen_20),
              child: Row(
                children: [
                  Expanded(
                    child: HBTextView(
                      data: strings.getText(key: 'cafe_vendor_breakdown'),
                      style: compact
                          ? TextStyles.getSubHeadingS2Style()
                          : TextStyles.getHeadingH4Style(),
                      textColor: HBColors.blackHigh,
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: HBColors.blackMedium,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            Divider(height: 1, color: HBColors.grayHigh),
            Padding(
              padding:
                  EdgeInsets.all(compact ? Dimens.dimen_12 : Dimens.dimen_20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _toggles(strings),
                  SizedBox(height: Dimens.dimen_20),
                  _body(strings),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _toggles(StringManager strings) {
    final group = _GroupToggle(
      byCafeteria: widget.byCafeteria,
      cafeLabel: strings.getText(key: 'cafe_wise_avg_rating'),
      vendorLabel: strings.getText(key: 'vendor_wise_avg_rating'),
      onChanged: widget.onGroupChanged,
    );
    final topBottom = TopBottomToggle(
      showTop: widget.showTop,
      onChanged: widget.onTopChanged,
    );
    return Wrap(
      spacing: Dimens.dimen_16,
      runSpacing: Dimens.dimen_8,
      children: [group, topBottom],
    );
  }

  Widget _body(StringManager strings) {
    if (widget.loading) {
      return SizedBox(
        height: 120,
        child: Center(child: ProgressLoader.getFullScreenLoader()),
      );
    }
    if (widget.rows.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Dimens.dimen_24),
        child: Center(
          child: HBTextView(
            data: strings.getText(key: 'no_data'),
            style: TextStyles.getBodyB3Style(),
            textColor: HBColors.blackMedium,
          ),
        ),
      );
    }
    return Column(
      children: [
        for (final r in widget.rows)
          _RankBar(row: r, nameWidth: widget.compact ? 90 : 140),
      ],
    );
  }
}

class _GroupToggle extends StatelessWidget {
  final bool byCafeteria;
  final String cafeLabel;
  final String vendorLabel;
  final ValueChanged<bool> onChanged;

  const _GroupToggle({
    required this.byCafeteria,
    required this.cafeLabel,
    required this.vendorLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    Widget tab(String label, bool cafe) {
      final selected = byCafeteria == cafe;
      return HbGestureDetector(
        onTap: () => onChanged(cafe),
        child: Container(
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

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_2),
      decoration: BoxDecoration(
        color: HBColors.greyLow,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [tab(cafeLabel, true), tab(vendorLabel, false)],
      ),
    );
  }
}

class _RankBar extends StatelessWidget {
  final RatingRankRow row;
  final double nameWidth;
  const _RankBar({required this.row, required this.nameWidth});

  static const Color _bar = Color(0xFFF3DFA8);
  static const Color _cap = Color(0xFFF5B83D);

  @override
  Widget build(BuildContext context) {
    final fraction = (row.average / 5).clamp(0, 1).toDouble();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimens.dimen_6),
      child: Row(
        children: [
          SizedBox(
            width: nameWidth,
            child: HBTextView(
              data: row.name,
              style: TextStyles.getBodyB6Style(),
              textColor: HBColors.blackMedium,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: Dimens.dimen_8),
          Expanded(
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(height: 14, color: HBColors.greyLow),
                FractionallySizedBox(
                  widthFactor: fraction,
                  child: Container(
                    height: 14,
                    decoration: const BoxDecoration(
                      color: _bar,
                      border: Border(right: BorderSide(color: _cap, width: 3)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: Dimens.dimen_8),
          SizedBox(
            width: 28,
            child: HBTextView(
              data: '${row.average}',
              style: TextStyles.getBodyB6Style(),
              textColor: HBColors.blackHigh,
            ),
          ),
        ],
      ),
    );
  }
}
