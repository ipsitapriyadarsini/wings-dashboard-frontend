import 'package:core_flutter/core/ds_widgets/button/buttonTypeEnum/hb_button_type.dart';
import 'package:core_flutter/core/ds_widgets/button/widget/hb_button.dart';
import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../filters/model/filter_date_range.dart';
import '../../filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/utils/filter_launcher.dart';
import '../../filters/utils/filter_presets.dart';
import '../../filters/widgets/filter_header.dart';
import '../../utils/app_utils.dart';
import '../api/checklist_api.dart';
import '../model/bucket_compliance.dart';
import '../model/checklist_breakdown.dart';
import '../model/checklist_summary.dart';
import '../model/worst_question.dart';
import '../widgets/cafeteria_fill_rate_table.dart';
import '../widgets/checklist_breakdown_card.dart';
import '../widgets/checklist_summary_section.dart';
import '../widgets/compliance_by_bucket_card.dart';
import '../widgets/fill_distribution_card.dart';
import '../widgets/section_heading.dart';
import '../widgets/worst_questions_card.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  static const String _defaultDateFilter = 'last_month';

  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  ChecklistSummary? _summary;
  ChecklistCompletion? _completion;
  List<BucketCompliance> _buckets = const [];
  List<WorstQuestion> _questions = const [];
  bool _loading = true;
  bool _failed = false;

  bool _showTopCafeterias = true;
  List<CafeteriaFillRate> _cafeterias = const [];
  bool _cafeteriasLoading = true;

  int _cafeteriasRequestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String get _dateFilterKey =>
      _selectedFilter.selectedDateFilterKey ?? _defaultDateFilter;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    _loadCafeterias();

    final dateFilter = _dateFilterKey;
    final results = await Future.wait<Object?>([
      ChecklistApi.fetchSummary(dateFilter: dateFilter),
      ChecklistApi.fetchCompletion(dateFilter: dateFilter),
      ChecklistApi.fetchBuckets(dateFilter: dateFilter),
      ChecklistApi.fetchWorstQuestions(dateFilter: dateFilter),
    ]);
    if (!mounted || dateFilter != _dateFilterKey) return;

    setState(() {
      _loading = false;
      _failed = results.contains(null);
      _summary = results[0] as ChecklistSummary?;
      _completion = results[1] as ChecklistCompletion?;
      _buckets = results[2] as List<BucketCompliance>? ?? const [];
      _questions = results[3] as List<WorstQuestion>? ?? const [];
    });
  }

  Future<void> _loadCafeterias() async {
    final id = ++_cafeteriasRequestId;
    setState(() => _cafeteriasLoading = true);
    final rows = await ChecklistApi.fetchCafeterias(
      dateFilter: _dateFilterKey,
      top: _showTopCafeterias,
    );
    if (!mounted || id != _cafeteriasRequestId) return;
    setState(() {
      _cafeteriasLoading = false;
      _cafeterias = rows ?? const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isWeb ? 0 : Dimens.dimen_16),
          child: FilterHeader(
            scrollable: !isWeb,
            showVendor: true,
            dateLabel: FilterLauncher.dateRangeLabel(_selectedFilter),
            onOpenFilter: _openFilter,
          ),
        ),
        const Separator(separatorType: SeparatorType.single),
        Expanded(child: _buildBody(isWeb)),
      ],
    );
  }

  Widget _buildBody(bool isWeb) {
    if (_loading) return Center(child: ProgressLoader.getFullScreenLoader());
    if (_failed) return _buildError();

  
    final bucketPanel = _titled(
      inject<StringManager>().getText(key: 'compliance_by_bucket'),
      ComplianceByBucketCard(buckets: _buckets, compact: !isWeb),
    );
    final questionsPanel = _titled(
      inject<StringManager>().getText(key: 'worst_performing_questions'),
      WorstQuestionsCard(questions: _questions, compact: !isWeb),
    );

    final padding = isWeb ? Dimens.dimen_28 : Dimens.dimen_16;
    final hPadding = isWeb ? 0.0 : Dimens.dimen_8;
    final scroll = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        hPadding,
        padding,
        hPadding,
        isWeb ? Dimens.dimen_200 : padding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChecklistSummarySection(summary: _summary!, compact: !isWeb),
          SizedBox(height: isWeb ? Dimens.dimen_48 : Dimens.dimen_24),
          if (isWeb)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: bucketPanel),
                SizedBox(width: Dimens.dimen_24),
                Expanded(flex: 5, child: questionsPanel),
              ],
            )
          else ...[
            bucketPanel,
            SizedBox(height: Dimens.dimen_24),
            questionsPanel,
          ],
          SizedBox(height: isWeb ? Dimens.dimen_48 : Dimens.dimen_24),
          _buildFillRateBreakdown(isWeb),
          SizedBox(height: isWeb ? Dimens.dimen_48 : Dimens.dimen_24),
          _buildCafeterias(isWeb),
        ],
      ),
    );
    return isWeb
        ? scroll
        : ColoredBox(color: HBColors.secondaryBackground, child: scroll);
  }

  Widget _buildFillRateBreakdown(bool isWeb) {
    final breakdown = ChecklistBreakdownCard(
      breakdown: _completion!.breakdown,
      compact: !isWeb,
    );
    final distribution = FillDistributionCard(
      ranges: _completion!.partialDistribution,
      compact: !isWeb,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          title: inject<StringManager>().getText(key: 'fill_rate_breakdown'),
          compact: !isWeb,
        ),
        SizedBox(height: Dimens.dimen_12),
        Container(
          padding: EdgeInsets.all(isWeb ? Dimens.dimen_12 : Dimens.dimen_8),
          decoration: BoxDecoration(
            color: HBColors.secondaryBackground,
            border: isWeb ? Border.all(color: HBColors.greyLight) : null,
            borderRadius: BorderRadius.circular(Dimens.dimen_20),
          ),
          child: isWeb
              ? IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 2, child: breakdown),
                      SizedBox(width: Dimens.dimen_16),
                      Expanded(flex: 5, child: distribution),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    breakdown,
                    SizedBox(height: Dimens.dimen_8),
                    distribution,
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildCafeterias(bool isWeb) {
    final toggle = TopBottomToggle(
      showTop: _showTopCafeterias,
      expand: !isWeb,
      onChanged: (top) {
        if (top == _showTopCafeterias) return;
        setState(() => _showTopCafeterias = top);
        _loadCafeterias();
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          title: inject<StringManager>().getText(key: 'cafeterias_title'),
          trailing: isWeb ? toggle : null,
          compact: !isWeb,
        ),
        SizedBox(height: Dimens.dimen_12),
        CafeteriaFillRateTable(
          rows: _cafeterias,
          loading: _cafeteriasLoading,
          compact: !isWeb,
          header: isWeb ? null : toggle,
        ),
      ],
    );
  }

  Future<void> _openFilter([ListType? initialType]) async {
    final updated = await FilterLauncher.open(
      context,
      filters: FilterPresets.dateLocationAndVendor(),
      selectedFilter: _selectedFilter,
      screen: filter_enums.Screen.checklist,
      dateRange: _dateRange,
      initialType: initialType,
    );
    if (updated != null && mounted) {
      setState(() => _selectedFilter = updated);
      _load();
    }
  }

  Widget _titled(String title, Widget child) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          HBTextView(
            data: title,
            style: TextStyles.getHeadingH2Style(),
            textColor: HBColors.blackHigh,
          ),
          SizedBox(height: Dimens.dimen_12),
          child,
        ],
      );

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
