import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../../base_widget/page_title.dart';
import '../../../base_widget/pill_tabs.dart';
import '../../../utility/hb_router.dart';
import '../../dashboard/widgets/table_pagination.dart';
import '../../filters/model/date_filter_params.dart';
import '../../filters/model/filter_date_range.dart';
import '../../filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/utils/date_range_menu.dart';
import '../../filters/utils/filter_launcher.dart';
import '../../filters/utils/filter_presets.dart';
import '../../filters/utils/selected_filter_ids.dart';
import '../../filters/widgets/filter_header.dart';
import '../../utils/app_utils.dart';
import '../../utils/section_bloc.dart';
import '../../utils/section_view.dart';
import '../../utils/shimmer_block.dart';
import '../api/scorecard_api.dart';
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

  // The score card's own default range; the API's default too.
  static const String _defaultDateFilter = 'last_week';

  /// Below this width the web cards switch to the stacked phone layout.
  static const double _wideCardMinWidth = 900;

  /// How many grey cards stand in for the list while it loads.
  static const int _placeholderCards = 3;

  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  /// The list of the open tab: a newer page, tab or filter cancels the
  /// request still in flight.
  final SectionBloc<ScorecardPage> _bloc = SectionBloc();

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

  /// The picked score range, or the default one while none is picked.
  DateFilterParams get _date {
    final picked = DateFilterParams.fromFilter(_selectedFilter);
    return picked.dateFilter == null
        ? const DateFilterParams(dateFilter: _defaultDateFilter)
        : picked;
  }

  /// Loads the current page of the open tab.
  void _load() {
    final page = _page;
    final limit = _pageSize;
    final scope = ScorecardScope(
      cityIds: _selectedFilter.cityIds,
      companyIds: _selectedFilter.companyIds,
      locationIds: _selectedFilter.locationIds,
    );

    if (_smTab) {
      _bloc.load(() => ScorecardApi.fetchSiteManagers(
            page: page,
            limit: limit,
            scope: scope,
          ));
    } else {
      final date = _date;
      _bloc.load(() => ScorecardApi.fetchCafeterias(
            date: date,
            page: page,
            limit: limit,
            scope: scope,
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);
    final strings = inject<StringManager>();
    // Without a Material ancestor Flutter underlines every Text.
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isWeb)
            // The shell leaves the title to this page, so the tabs can share
            // its row.
            Row(
              children: [
                Expanded(
                  child: PageTitle(title: AppRoutes.scorecards.pageTitle),
                ),
                _tabs(strings, expand: false),
              ],
            )
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_16),
              child: _tabs(strings, expand: true),
            ),
          FilterHeader(
            scrollable: !isWeb,
            dateLabel: DateRangeMenu.label(
              _selectedFilter,
              defaultRange: _defaultDateFilter,
            ),
            onPickDate: _pickDate,
            onOpenFilter: _openFilter,
            selectedFilter: _selectedFilter,
            padding: isWeb
                ? EdgeInsets.only(
                    top: Dimens.dimen_24,
                    bottom: Dimens.dimen_28,
                  )
                : EdgeInsets.symmetric(
                    horizontal: Dimens.dimen_16,
                    vertical: Dimens.dimen_12,
                  ),
          ),
          Separator(
            separatorType: SeparatorType.single,
            separatorColor:
                isWeb ? HBColors.grayHigh : HBColors.purpleAccentPrimary,
          ),
          Expanded(child: _buildBody(isWeb)),
        ],
      ),
    );
  }

  /// The list for the state of its request: grey cards while it loads, the
  /// error tile with Try Again when it fails, else the cards and the pages.
  Widget _buildBody(bool isWeb) {
    final scroll = LayoutBuilder(
      builder: (context, constraints) {
        // A narrow web window gets the stacked cards too.
        final compact = !isWeb || constraints.maxWidth < _wideCardMinWidth;

        return SingleChildScrollView(
          padding: isWeb
              ? EdgeInsets.only(
                  top: Dimens.dimen_28,
                  bottom: Dimens.dimen_200,
                )
              : EdgeInsets.fromLTRB(
                  Dimens.dimen_8,
                  Dimens.dimen_24,
                  Dimens.dimen_8,
                  Dimens.dimen_24,
                ),
          child: SectionView<ScorecardPage>(
            bloc: _bloc,
            placeholder: _buildPlaceholder(isWeb: isWeb, compact: compact),
            onRetry: _load,
            errorMinHeight: Dimens.getAdjustedDimen(_cardHeight(compact)),
            builder: (data) =>
                _buildCards(data, isWeb: isWeb, compact: compact),
          ),
        );
      },
    );
    return isWeb
        ? scroll
        : ColoredBox(color: HBColors.secondaryBackground, child: scroll);
  }

  SizedBox _cardGap(bool isWeb) =>
      SizedBox(height: isWeb ? Dimens.dimen_36 : Dimens.dimen_32);

  /// About the height of one card of the open tab, title included, so the
  /// grey cards and the error tile take the room the real ones will.
  double _cardHeight(bool compact) => switch ((_smTab, compact)) {
        (false, false) => 216,
        (false, true) => 316,
        (true, false) => 360,
        (true, true) => 340,
      };

  Widget _buildPlaceholder({required bool isWeb, required bool compact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _placeholderCards; i++) ...[
          if (i > 0) _cardGap(isWeb),
          ShimmerBlock(height: _cardHeight(compact)),
        ],
      ],
    );
  }

  Widget _buildCards(
    ScorecardPage data, {
    required bool isWeb,
    required bool compact,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data.items.isEmpty) _buildEmpty(data.noScoreMessage),
        for (final card in data.items) ...[
          if (_smTab)
            SmScorecardCard(
              key: ValueKey(card.id),
              card: card,
              compact: compact,
            )
          else
            ScorecardCard(card: card, page: data, compact: compact),
          _cardGap(isWeb),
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
    );
  }

  /// The Cafeteria / SM switch. [expand] splits the full width between the
  /// two tabs, for a phone.
  Widget _tabs(StringManager strings, {required bool expand}) {
    return PillTabs<bool>(
      tabs: {
        false: strings.getText(key: 'cafeteria_scorecard'),
        true: strings.getText(key: 'sm_scorecard'),
      },
      selected: _smTab,
      expand: expand,
      onSelected: (sm) {
        setState(() {
          _smTab = sm;
          _page = 1;
        });
        _load();
      },
    );
  }

  Future<void> _openFilter([ListType? initialType]) async {
    final updated = await FilterLauncher.open(
      context,
      filters: FilterPresets.location(),
      selectedFilter: _selectedFilter,
      screen: filter_enums.Screen.scorecards,
      dateRange: _dateRange,
      initialType: initialType,
    );
    if (updated != null && mounted) _applyFilter(updated);
  }

  /// Opens the menu of the score card's date ranges under the date chip.
  Future<void> _pickDate(BuildContext chipContext) async {
    final updated = await DateRangeMenu.pick(
      chipContext,
      _selectedFilter,
      ranges: DateRangeMenu.scoreRanges,
      wholeWeeks: true,
    );
    if (updated != null && mounted) _applyFilter(updated);
  }

  /// Shows [filter] in the chips and loads the first page for it.
  void _applyFilter(SelectedFilter filter) {
    setState(() {
      _selectedFilter = filter;
      _page = 1;
    });
    _load();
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
}
