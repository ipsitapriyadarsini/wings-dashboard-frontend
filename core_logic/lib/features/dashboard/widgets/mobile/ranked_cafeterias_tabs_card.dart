import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../model/cafeteria_rank.dart';
import '../cafeteria_rank_row.dart';

/// Phone version of the Top/Bottom 3 cafeterias: one card with a tab switch
/// between the two lists, and a "View all scorecards" link underneath.
class RankedCafeteriasTabsCard extends StatefulWidget {
  final List<CafeteriaRank> topCafeterias;
  final List<CafeteriaRank> bottomCafeterias;
  final VoidCallback onViewAll;

  const RankedCafeteriasTabsCard({
    super.key,
    required this.topCafeterias,
    required this.bottomCafeterias,
    required this.onViewAll,
  });

  @override
  State<RankedCafeteriasTabsCard> createState() =>
      _RankedCafeteriasTabsCardState();
}

class _RankedCafeteriasTabsCardState extends State<RankedCafeteriasTabsCard> {
  bool _showTop = true;

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final cafeterias =
        _showTop ? widget.topCafeterias : widget.bottomCafeterias;
    final dotColor = _showTop ? HBColors.greenPrimary : HBColors.redPrimary;

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_12),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTabs(strings),
          for (final cafeteria in cafeterias) ...[
            SizedBox(height: Dimens.dimen_16),
            CafeteriaRankRow(rank: cafeteria, dotColor: dotColor),
          ],
          SizedBox(height: Dimens.dimen_16),
          _buildViewAll(strings),
        ],
      ),
    );
  }

  Widget _buildTabs(StringManager strings) {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_4),
      decoration: BoxDecoration(
        color: HBColors.greyLow,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Tab(
              label: strings.getText(key: 'top_3_cafeterias'),
              selected: _showTop,
              onTap: () => setState(() => _showTop = true),
            ),
          ),
          Expanded(
            child: _Tab(
              label: strings.getText(key: 'bottom_3_cafeterias'),
              selected: !_showTop,
              onTap: () => setState(() => _showTop = false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewAll(StringManager strings) {
    return HbGestureDetector(
      onTap: widget.onViewAll,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_12,
          vertical: Dimens.dimen_12,
        ),
        decoration: BoxDecoration(
          color: HBColors.purpleSecondary,
          borderRadius: BorderRadius.circular(Dimens.dimen_12),
        ),
        child: Row(
          children: [
            HBTextView(
              data: strings.getText(key: 'view_all_scorecards'),
              style: TextStyles.getBodyB1Style(),
              textColor: HBColors.purplePrimary,
            ),
            SizedBox(width: Dimens.dimen_4),
            Icon(
              Icons.chevron_right,
              size: Dimens.dimen_16,
              color: HBColors.purplePrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HbGestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: Dimens.dimen_8),
        alignment: Alignment.center,
        decoration: selected
            ? BoxDecoration(
                color: HBColors.whitePrimary,
                border: Border.all(color: HBColors.purplePrimary),
                borderRadius: BorderRadius.circular(Dimens.dimen_20),
              )
            : null,
        child: HBTextView(
          data: label,
          style: selected
              ? TextStyles.getBodyB1Style()
              : TextStyles.getBodyB2Style(),
          textColor: selected ? HBColors.blackHigh : HBColors.blackLow,
          maxLines: 1,
          textOverflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
