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
import '../insight_filter_chip.dart';
import '../insight_tag.dart';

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

  /// Whether the last request failed; shown instead of the empty message.
  final bool loadFailed;

  const MobileInsightsList({
    super.key,
    required this.items,
    required this.countsByType,
    required this.totalCount,
    required this.selectedType,
    required this.onSelectType,
    required this.isLoadingMore,
    this.loadFailed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTitle(context),
        SizedBox(height: Dimens.dimen_12),
        _buildChips(),
        SizedBox(height: Dimens.dimen_12),
        if (items.isEmpty && !isLoadingMore)
          _buildEmpty(
            loadFailed ? 'something_went_wrong' : 'no_results',
          )
        else
          for (final item in items) ...[
            _InsightCard(item: item),
            SizedBox(height: Dimens.dimen_8),
          ],
        if (isLoadingMore) _buildLoader(),
      ],
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Row(
      children: [
        HBImages.getLocalSVGImage(
          FeatureImages.disclaimer,
          context,
          width: Dimens.dimen_20,
          height: Dimens.dimen_20,
        ),
        SizedBox(width: Dimens.dimen_8),
        Flexible(
          child: HBTextView(
            data: inject<StringManager>().getText(key: 'insights_actionable'),
            style: TextStyles.getSubHeadingS2Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
      ],
    );
  }

  Widget _buildChips() {
    final strings = inject<StringManager>();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          InsightFilterChip(
            label: '${strings.getText(key: 'filter_all')} ($totalCount)',
            selected: selectedType == null,
            onTap: () => onSelectType(null),
          ),
          for (final type in InsightType.values) ...[
            SizedBox(width: Dimens.dimen_8),
            InsightFilterChip(
              label: '${strings.getText(key: type.labelKey)} '
                  '(${countsByType[type] ?? 0})',
              selected: selectedType == type,
              onTap: () => onSelectType(type),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmpty(String messageKey) {
    return Padding(
      padding: EdgeInsets.all(Dimens.dimen_24),
      child: Center(
        child: HBTextView(
          data: inject<StringManager>().getText(key: messageKey),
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
                Row(
                  children: [
                    Expanded(
                      child: HBTextView(
                        data: item.cafeteriaName,
                        style: TextStyles.getSubHeadingS2Style(),
                        textColor: HBColors.purplePrimary,
                        maxLines: 1,
                        textOverflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: Dimens.dimen_8),
                    InsightTag(type: item.type),
                  ],
                ),
                SizedBox(height: Dimens.dimen_4),
                HBTextView(
                  data: item.city,
                  style: TextStyles.getBodyB3Style(),
                  textColor: HBColors.blackMedium,
                ),
                SizedBox(height: Dimens.dimen_4),
                HBTextView(
                  data: item.description,
                  style: TextStyles.getBodyB3Style(),
                  textColor: HBColors.blackMedium,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: Dimens.dimen_24,
            color: HBColors.blackLow,
          ),
        ],
      ),
    );
  }
}
