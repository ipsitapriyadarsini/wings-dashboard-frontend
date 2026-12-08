import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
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
/// The link is greyed out and does nothing while [onViewAll] is null. Without
/// [showRankings] the card holds the link alone.
class RankedCafeteriasTabsCard extends StatefulWidget {
  final List<CafeteriaRank> topCafeterias;
  final List<CafeteriaRank> bottomCafeterias;
  final VoidCallback? onViewAll;

  /// False when there is nothing to rank, e.g. one scored cafeteria.
  final bool showRankings;

  const RankedCafeteriasTabsCard({
    super.key,
    required this.topCafeterias,
    required this.bottomCafeterias,
    required this.onViewAll,
    this.showRankings = true,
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
          if (widget.showRankings) ...[
            _buildTabs(strings),
            SizedBox(height: Dimens.dimen_8),
            _buildRows(strings, cafeterias, dotColor),
            SizedBox(height: Dimens.dimen_8),
          ],
          _buildViewAll(context, strings),
        ],
      ),
    );
  }

  Widget _buildRows(
    StringManager strings,
    List<CafeteriaRank> cafeterias,
    Color dotColor,
  ) {
    if (cafeterias.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(Dimens.dimen_16),
        child: HBTextView(
          data: strings.getText(key: 'no_data'),
          style: TextStyles.getBodyB3Style(),
          textColor: HBColors.blackLow,
          textAlignment: TextAlign.center,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(Dimens.dimen_3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < cafeterias.length; i++) ...[
            if (i > 0) SizedBox(height: Dimens.dimen_2),
            Padding(
              padding: EdgeInsets.all(Dimens.dimen_4),
              child: CafeteriaRankRow(rank: cafeterias[i], dotColor: dotColor),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTabs(StringManager strings) {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_4),
      decoration: BoxDecoration(
        color: HBColors.secondaryBackground,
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
          SizedBox(width: Dimens.dimen_2),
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

  Widget _buildViewAll(BuildContext context, StringManager strings) {
    final enabled = widget.onViewAll != null;
    final color = enabled ? HBColors.purplePrimary : HBColors.blackLow;

    return HbGestureDetector(
      onTap: widget.onViewAll,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_16,
          vertical: Dimens.dimen_8,
        ),
        decoration: BoxDecoration(
          color:
              enabled ? HBColors.purpleSecondary : HBColors.secondaryBackground,
          borderRadius: BorderRadius.circular(Dimens.dimen_12),
        ),
        child: Row(
          children: [
            HBTextView(
              data: strings.getText(key: 'view_all_scorecards'),
              style: TextStyles.getBodyB2Style()
                  .copyWith(fontStyle: FontStyle.italic),
              textColor: color,
            ),
            // The shared arrow is grey; tint it like the label.
            ColorFiltered(
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              child: HBImages.getLocalSVGImage(
                HBImages.rightArrow,
                context,
                width: Dimens.dimen_24,
                height: Dimens.dimen_24,
              ),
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
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_10,
          vertical: Dimens.dimen_6,
        ),
        alignment: Alignment.center,
        decoration: selected
            ? BoxDecoration(
                color: HBColors.purpleSecondary,
                border: Border.all(
                  color: HBColors.purplePrimary,
                  width: Dimens.dimen_0_5,
                ),
                borderRadius: BorderRadius.circular(Dimens.dimen_20),
              )
            : null,
        child: HBTextView(
          data: label,
          style: selected
              ? TextStyles.getBodyB1Style()
              : TextStyles.getBodyB2Style(),
          textColor: selected ? HBColors.purplePrimary : HBColors.blackLow,
          maxLines: 1,
          textOverflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
