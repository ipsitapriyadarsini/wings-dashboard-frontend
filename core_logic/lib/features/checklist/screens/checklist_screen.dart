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
import '../../filters/utils/date_range_menu.dart';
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
  /// The breakdown and distribution cards sit side by side from this content
  /// width; below it they stack, as on a phone.
  static const double _sideBySideMinWidth = 760;

  /// Width of the breakdown card when it sits beside the distribution chart.
  static const double _breakdownCardWidth = 328;

  // No date range until the user picks one. The APIs then use yesterday,
  // which is also what the date chip shows.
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

  /// Bumped per page load, so an answer for older filters is dropped.
  int _requestId = 0;

  bool _showTopCafeterias = true;
  List<CafeteriaFillRate> _cafeterias = const [];
  bool _cafeteriasLoading = true;
  int _cafeteriasRequestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  ChecklistFilters get _filters => ChecklistFilters.fromFilter(_selectedFilter);

  Future<void> _load() async {
    final id = ++_requestId;
    setState(() {
      _loading = true;
      _failed = false;
    });
    _loadCafeterias();

    final filters = _filters;
    final results = await Future.wait<Object?>([
      ChecklistApi.fetchSummary(filters),
      ChecklistApi.fetchCompletion(filters),
      ChecklistApi.fetchBuckets(filters),
      ChecklistApi.fetchWorstQuestions(filters),
    ]);
    if (!mounted || id != _requestId) return;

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
      _filters,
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
        FilterHeader(
          scrollable: !isWeb,
          showVendor: true,
          dateLabel: DateRangeMenu.label(_selectedFilter),
          selectedFilter: _selectedFilter,
          onPickDate: _pickDate,
          onOpenFilter: _openFilter,
          padding: isWeb
              ? EdgeInsets.only(
                  top: Dimens.dimen_24,
                  bottom: Dimens.dimen_28,
                )
              : EdgeInsets.fromLTRB(
                  Dimens.dimen_16,
                  Dimens.dimen_8,
                  Dimens.dimen_16,
                  Dimens.dimen_12,
                ),
        ),
        Separator(
          separatorType: SeparatorType.single,
          separatorColor:
              isWeb ? HBColors.grayHigh : HBColors.purpleAccentPrimary,
        ),
        Expanded(child: _buildBody(isWeb)),
      ],
    );
  }

  Widget _buildBody(bool isWeb) {
    if (_loading) return Center(child: ProgressLoader.getFullScreenLoader());
    if (_failed) return _buildError();

    final strings = inject<StringManager>();
    final bucketPanel = _titled(
      strings.getText(key: 'compliance_by_bucket'),
      ComplianceByBucketCard(buckets: _buckets, compact: !isWeb),
      compact: !isWeb,
    );
    final questionsPanel = _titled(
      strings.getText(key: 'worst_performing_questions'),
      WorstQuestionsCard(questions: _questions, compact: !isWeb),
      compact: !isWeb,
    );
    final sectionGap =
        SizedBox(height: isWeb ? Dimens.dimen_56 : Dimens.dimen_36);

    final scroll = SingleChildScrollView(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChecklistSummarySection(summary: _summary!, compact: !isWeb),
          sectionGap,
          if (isWeb)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: bucketPanel),
                SizedBox(width: Dimens.dimen_20),
                Expanded(flex: 2, child: questionsPanel),
              ],
            )
          else ...[
            bucketPanel,
            sectionGap,
            questionsPanel,
          ],
          sectionGap,
          _buildFillRateBreakdown(isWeb),
          sectionGap,
          _buildCafeterias(isWeb),
        ],
      ),
    );
    return isWeb
        ? scroll
        : ColoredBox(color: HBColors.secondaryBackground, child: scroll);
  }

  Widget _buildFillRateBreakdown(bool isWeb) {
    final heading = SectionHeading(
      title: inject<StringManager>().getText(key: 'fill_rate_breakdown'),
      compact: !isWeb,
    );

    Widget breakdown({required bool compact}) => ChecklistBreakdownCard(
          breakdown: _completion!.breakdown,
          compact: compact,
        );
    Widget distribution({required bool compact}) => FillDistributionCard(
          ranges: _completion!.partialDistribution,
          compact: compact,
        );

    // Phone: the two cards one under the other, straight on the page.
    if (!isWeb) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          SizedBox(height: Dimens.dimen_8),
          breakdown(compact: true),
          SizedBox(height: Dimens.dimen_8),
          distribution(compact: true),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading,
        SizedBox(height: Dimens.dimen_12),
        Container(
          padding: EdgeInsets.all(Dimens.dimen_12),
          decoration: BoxDecoration(
            color: HBColors.secondaryBackground,
            border: Border.all(color: HBColors.grayHigh),
            borderRadius: BorderRadius.circular(Dimens.dimen_24),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // A narrow web window stacks the cards too.
              if (constraints.maxWidth < _sideBySideMinWidth) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    breakdown(compact: false),
                    SizedBox(height: Dimens.dimen_16),
                    distribution(compact: false),
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: Dimens.getAdjustedDimen(_breakdownCardWidth),
                      child: breakdown(compact: false),
                    ),
                    SizedBox(width: Dimens.dimen_16),
                    Expanded(child: distribution(compact: false)),
                  ],
                ),
              );
            },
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
        SizedBox(height: isWeb ? Dimens.dimen_12 : Dimens.dimen_8),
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
      filters: FilterPresets.locationAndVendor(),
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

  /// Opens the menu of date ranges under the date chip.
  Future<void> _pickDate(BuildContext chipContext) async {
    final updated = await DateRangeMenu.pick(chipContext, _selectedFilter);
    if (updated != null && mounted) {
      setState(() => _selectedFilter = updated);
      _load();
    }
  }

  /// A section title above [child].
  Widget _titled(String title, Widget child, {required bool compact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeading(title: title, compact: compact),
        SizedBox(height: compact ? Dimens.dimen_8 : Dimens.dimen_12),
        child,
      ],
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
