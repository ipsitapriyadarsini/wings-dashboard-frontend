import 'package:core_flutter/core/ds_widgets/button/buttonTypeEnum/hb_button_type.dart';
import 'package:core_flutter/core/ds_widgets/button/widget/hb_button.dart';
import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dashboard/widgets/table_pagination.dart';
import '../../filters/model/filter_date_range.dart';
import '../../filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/utils/filter_launcher.dart';
import '../../filters/utils/filter_presets.dart';
import '../../filters/widgets/filter_header.dart';
import '../../utils/app_utils.dart';
import '../bloc/scorecard_bloc.dart';
import '../bloc/scorecard_event.dart';
import '../bloc/scorecard_state.dart';
import '../model/scorecard.dart';
import '../widgets/scorecard_card.dart';
import '../widgets/sm_scorecard_card.dart';

class ScorecardsScreen extends StatefulWidget {
  const ScorecardsScreen({super.key});

  @override
  State<ScorecardsScreen> createState() => _ScorecardsScreenState();
}

class _ScorecardsScreenState extends State<ScorecardsScreen> {
  static const List<int> _pageSizes = [10, 20, 50];

  static const String _defaultDateFilter = 'last_week';

  // TODO: sm_scorecards takes no filters yet, and cafe_scorecards gets only the
  // date. Pass the rest once the parameters are known.
  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );

  final FilterDateRange _dateRange = FilterDateRange.yesterday();
  final ScorecardBloc _bloc = ScorecardBloc();

  bool _smTab = false;

  int _page = 1;
  int _pageSize = _pageSizes.first;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  void _load() => _bloc.add(LoadScorecards(
        siteManagers: _smTab,
        page: _page,
        limit: _pageSize,
        dateFilter: _selectedFilter.selectedDateFilterKey ?? _defaultDateFilter,
      ));

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);
    final strings = inject<StringManager>();
    final tabs = _tabs(strings, expand: !isWeb);
    // Without a Material ancestor Flutter underlines every Text.
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: isWeb ? 0 : Dimens.dimen_16,
              right: isWeb ? 0 : Dimens.dimen_16,
              top: Dimens.dimen_16,
            ),
            child: Align(
              alignment: isWeb ? Alignment.centerRight : Alignment.centerLeft,
              child: tabs,
            ),
          ),
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: isWeb ? 0 : Dimens.dimen_16),
            child: FilterHeader(
              scrollable: !isWeb,
              dateLabel: _selectedFilter.selectedDateFilterKey == null
                  ? strings.getText(key: 'last_week')
                  : FilterLauncher.dateRangeLabel(_selectedFilter),
              onOpenFilter: _openFilter,
            ),
          ),
          const Separator(separatorType: SeparatorType.single),
          Expanded(
            child: BlocBuilder<ScorecardBloc, ScorecardState>(
              bloc: _bloc,
              builder: (context, state) => switch (state) {
                ScorecardInitial() ||
                ScorecardLoading() =>
                  Center(child: ProgressLoader.getFullScreenLoader()),
                ScorecardError() => _buildError(),
                ScorecardLoaded() => _buildLoaded(state.page, isWeb),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoaded(ScorecardPage data, bool isWeb) {
    final padding = isWeb ? Dimens.dimen_28 : Dimens.dimen_16;
    final scroll = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        isWeb ? 0 : Dimens.dimen_8,
        padding,
        isWeb ? 0 : Dimens.dimen_8,
        isWeb ? Dimens.dimen_200 : padding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (data.items.isEmpty) _buildEmpty(data.noScoreMessage),
          for (final card in data.items) ...[
            if (_smTab)
              SmScorecardCard(
                  key: ValueKey(card.userId), card: card, compact: !isWeb)
            else
              ScorecardCard(card: card, page: data, compact: !isWeb),
            SizedBox(height: Dimens.dimen_24),
          ],
          // Kept on an empty page past the first, so the user can go back.
          if (data.items.isNotEmpty || _page > 1)
            TablePagination(
              currentPage: _page,
              totalPages: (data.total / _pageSize).ceil().clamp(1, 1 << 30),
              pageSize: _pageSize,
              pageSizeOptions: _pageSizes,
              onPageChanged: (p) {
                setState(() => _page = p);
                _load();
              },
              onPageSizeChanged: (size) {
                setState(() {
                  _pageSize = size;
                  _page = 1;
                });
                _load();
              },
            ),
        ],
      ),
    );
    return isWeb
        ? scroll
        : ColoredBox(color: HBColors.secondaryBackground, child: scroll);
  }

  /// [expand] splits the full width between the two tabs, for a phone.
  Widget _tabs(StringManager strings, {required bool expand}) {
    Widget tab(String key, bool sm) {
      final selected = _smTab == sm;
      final button = HbGestureDetector(
        onTap: () {
          if (_smTab == sm) return;
          setState(() {
            _smTab = sm;
            _page = 1;
          });
          _load();
        },
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
              horizontal: Dimens.dimen_20, vertical: Dimens.dimen_8),
          decoration: BoxDecoration(
            color: selected ? HBColors.whitePrimary : null,
            border: selected ? Border.all(color: HBColors.purplePrimary) : null,
            borderRadius: BorderRadius.circular(Dimens.dimen_24),
          ),
          child: HBTextView(
            data: strings.getText(key: key),
            style: TextStyles.getBodyB1Style(),
            textColor: selected ? HBColors.purplePrimary : HBColors.blackLow,
          ),
        ),
      );
      return expand ? Expanded(child: button) : button;
    }

    return Container(
      padding: EdgeInsets.all(Dimens.dimen_6),
      decoration: BoxDecoration(
        color: HBColors.greyLow,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          tab('cafeteria_scorecard', false),
          tab('sm_scorecard', true),
        ],
      ),
    );
  }

  Future<void> _openFilter([ListType? initialType]) async {
    final updated = await FilterLauncher.open(
      context,
      filters: FilterPresets.dateAndLocation(),
      selectedFilter: _selectedFilter,
      screen: filter_enums.Screen.rating,
      dateRange: _dateRange,
      initialType: initialType,
    );
    if (updated != null && mounted) {
      setState(() {
        _selectedFilter = updated;
        _page = 1;
      });
      _load();
    }
  }

  /// No rows: the API's own reason when it sends one, else "No data available".
  Widget _buildEmpty(String message) {
    return Padding(
      padding: EdgeInsets.all(Dimens.dimen_24),
      child: Center(
        child: HBTextView(
          data: message.isNotEmpty
              ? message
              : inject<StringManager>().getText(key: 'no_data'),
          style: TextStyles.getBodyB3Style(),
          textColor: HBColors.blackLow,
          textAlignment: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildError() {
    final strings = inject<StringManager>();
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Dimens.dimen_24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HBTextView(
              data: strings.getText(key: 'something_went_wrong'),
              style: TextStyles.getHeadingH4Style(),
              textColor: HBColors.blackHigh,
              textAlignment: TextAlign.center,
            ),
            SizedBox(height: Dimens.dimen_16),
            HBButton(
              buttonType: ButtonType.primary,
              buttonState: ButtonState.defaultState,
              buttonSize: ButtonSize.half,
              onPressed: _load,
              label: strings.getText(key: 'retry'),
            ),
          ],
        ),
      ),
    );
  }
}
