import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../../utils/feature_images.dart';
import '../../model/insight_item.dart';
import '../dashboard_error_tile.dart';
import '../insight_filter_chip.dart';
import '../insight_tag.dart';
import '../titled_panel.dart';

class MobileInsightsList extends StatelessWidget {
  /// The insights loaded so far.
  final List<InsightItem> items;

  /// How many insights each gap type has in total, for the chip labels.
  final Map<InsightType, int> countsByType;
  final int totalCount;

  /// The selected gap type; null means all.
  final InsightType? selectedType;
  final ValueChanged<InsightType?> onSelectType;
  final bool isLoadingMore;

  /// Whether the last request failed. An error tile with a retry is shown
  /// under the insights loaded before it.
  final bool loadFailed;

  /// Sends the failed request again.
  final VoidCallback onRetry;

  const MobileInsightsList({
    super.key,
    required this.items,
    required this.countsByType,
    required this.totalCount,
    required this.selectedType,
    required this.onSelectType,
    required this.isLoadingMore,
    required this.onRetry,
    this.loadFailed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: SectionTitle(
            iconPath: FeatureImages.disclaimer,
            title: inject<StringManager>().getText(key: 'insights_actionable'),
            compact: true,
          ),
        ),
        SizedBox(height: Dimens.dimen_8),
        _buildChips(),
        SizedBox(height: Dimens.dimen_8),
        if (items.isEmpty && !isLoadingMore && !loadFailed)
          _buildEmpty()
        else
          for (final item in items) ...[
            _InsightCard(item: item),
            SizedBox(height: Dimens.dimen_8),
          ],
        if (isLoadingMore) _buildLoader(),
        if (loadFailed)
          DashboardErrorTile(onRetry: onRetry, minHeight: Dimens.dimen_200),
      ],
    );
  }

  Widget _buildChips() {
    final strings = inject<StringManager>();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(vertical: Dimens.dimen_6),
      child: Row(
        children: [
          InsightFilterChip(
            label: '${strings.getText(key: 'filter_all')} ($totalCount)',
            selected: selectedType == null,
            onTap: () => onSelectType(null),
            compact: true,
          ),
          for (final type in InsightType.values) ...[
            SizedBox(width: Dimens.dimen_6),
            InsightFilterChip(
              label: '${strings.getText(key: type.labelKey)} '
                  '(${countsByType[type] ?? 0})',
              selected: selectedType == type,
              onTap: () => onSelectType(type),
              compact: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: EdgeInsets.all(Dimens.dimen_24),
      child: Center(
        child: HBTextView(
          data: inject<StringManager>().getText(key: 'no_results'),
          style: TextStyles.getBodyB3Style(),
          textColor: HBColors.blackLow,
        ),
      ),
    );
  }

  Widget _buildLoader() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimens.dimen_16),
      child: Center(
        child: SizedBox(
          width: Dimens.dimen_24,
          height: Dimens.dimen_24,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            color: HBColors.purplePrimary,
          ),
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final InsightItem item;

  const _InsightCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_12),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HBTextView(
                  data: item.cafeteriaName,
                  style: TextStyles.getSubHeadingS2Style(),
                  textColor: HBColors.purplePrimary,
                  maxLines: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: Dimens.dimen_2),
                HBTextView(
                  data: item.city,
                  style: TextStyles.getBodyB3Style(),
                  textColor: HBColors.blackMedium,
                ),
                SizedBox(height: Dimens.dimen_2),
                HBTextView(
                  data: item.description,
                  style: TextStyles.getBodyB3Style(),
                  textColor: HBColors.blackMedium,
                ),
              ],
            ),
          ),
          SizedBox(width: Dimens.dimen_4),
          InsightTag(type: item.type, label: item.label, compact: true),
          SizedBox(width: Dimens.dimen_6),
          HBImages.getLocalSVGImage(
            HBImages.rightArrow,
            context,
            width: Dimens.dimen_20,
            height: Dimens.dimen_20,
          ),
        ],
      ),
    );
  }
}
