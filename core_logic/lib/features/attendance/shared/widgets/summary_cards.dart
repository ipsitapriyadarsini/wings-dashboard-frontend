
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_logic/features/utils/app_utils.dart';
import 'package:flutter/material.dart';

class SummaryCardsWidget extends StatelessWidget {
  final List<SummaryCardItem> items;

  const SummaryCardsWidget({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);
    return isWeb ? _buildBannerWeb(items) : _buildBannerMobile(items);
  }

  Widget _buildBannerWeb(List<SummaryCardItem> items) {
    return Container(
          width: double.infinity,
          height: Dimens.dimen_128,
          padding: EdgeInsets.fromLTRB(
            Dimens.dimen_12,
            Dimens.dimen_12,
            Dimens.dimen_0,
            Dimens.dimen_12,
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: HBColors.grayHigh,
              width: Dimens.dimen_1,
            ),
            borderRadius: BorderRadius.circular(Dimens.dimen_24),
            color: HBColors.secondaryBackground,
          ),
          child: Row(
            children: items.map((item) {
              return Expanded(
                child: _buildBannerItemWeb(
                  item.title,
                  item.value,
                ),
              );
            }).toList(),
          ),
        );
  }

  Widget _buildBannerItemWeb(String title, String value) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: HBColors.grayHigh,
          width: Dimens.dimen_1,
        ),
        borderRadius: BorderRadius.circular(Dimens.dimen_12),
        color: Colors.white,
      ),
      margin: EdgeInsets.only(right: Dimens.dimen_12),
      padding: EdgeInsets.all(Dimens.dimen_12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HBTextView(
            data: title,
            style: TextStyles.getHeadingH4Style(),
            textColor: HBColors.blackLow,
          ),
          SizedBox(height: Dimens.dimen_8),
          HBTextView(
            data: value,
            style: TextStyles.getDisplayD2BoldStyle(),
            textColor: HBColors.blackHigh,
          ),
        ],
      ),
    );
  }

  Widget _buildBannerMobile(List<SummaryCardItem> items) {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_8),
      decoration: BoxDecoration(
            border: Border.all(
              color: HBColors.grayHigh,
              width: Dimens.dimen_0_5,
            ),
            borderRadius: BorderRadius.circular(Dimens.dimen_12),
            color: HBColors.primaryBackground,
          ),
      child: GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: Dimens.dimen_8,
        mainAxisSpacing: Dimens.dimen_8,
        childAspectRatio: 2.2,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
      
        return _buildBannerItemMobile(
          item.title,
          item.value,
        );
      },
        ),
    );
  
   }

  Widget _buildBannerItemMobile(String title, String value) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: HBColors.grayHigh,
          width: Dimens.dimen_0_5,
        ),
        borderRadius: BorderRadius.circular(Dimens.dimen_8),
        color: HBColors.secondaryBackground,
      ),
      padding: EdgeInsets.all(Dimens.dimen_10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HBTextView(
            data: title,
            style: TextStyles.getBodyB2Style(),
            textColor: HBColors.blackLow,
          ),
          SizedBox(height: Dimens.dimen_4),
          HBTextView(
            data: value,
            style: TextStyles.getHeadingH1Style(),
            textColor: HBColors.blackHigh,
          ),
        ],
      ),
    );
  }
}

class SummaryCardItem {
  final String title;
  final String value;

  const SummaryCardItem({
    required this.title,
    required this.value,
  });
}