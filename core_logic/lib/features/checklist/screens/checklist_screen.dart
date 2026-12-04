import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../attendance/shared/widgets/summary_shimmer.dart';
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
import '../../utils/section_bloc.dart';
import '../../utils/section_view.dart';
import '../../utils/shimmer_block.dart';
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

/// The checklist page: the summary tiles, compliance by bucket, the worst
/// questions, the fill rate breakdown and the cafeterias table. Each has its
/// own request; the five are sent together, and a section whose request fails
/// shows a retry in its own place while the others carry on.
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

  /// Heights of the grey blocks shown while a section loads, close to the
  /// loaded section's own so the page does not jump.
  static const double _listPlaceholderHeight = 280;
  static const double _breakdownPlaceholderHeight = 380;

  // No date range until the user picks one. The APIs then use yesterday,
  // which is also what the date chip shows.
  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  // One bloc per API, so each section loads and fails on its own.
  final SectionBloc<ChecklistSummary> _summary = SectionBloc();
  final SectionBloc<ChecklistCompletion> _completion = SectionBloc();
  final SectionBloc<List<BucketCompliance>> _buckets = SectionBloc();
  final SectionBloc<List<WorstQuestion>> _questions = SectionBloc();
  final SectionBloc<List<CafeteriaFillRate>> _cafeterias = SectionBloc();

  bool _showTopCafeterias = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _summary.close();
    _completion.close();
    _buckets.close();
    _questions.close();
    _cafeterias.close();
    super.dispose();
  }

  ChecklistFilters get _filters => ChecklistFilters.fromFilter(_selectedFilter);

  /// Sends all five requests together, for the filters on screen.
  void _load() {
    _loadSummary();
    _loadCompletion();
    _loadBuckets();
    _loadQuestions();
    _loadCafeterias();
  }

  void _loadSummary() {
    final filters = _filters;
    _summary.load(() => ChecklistApi.fetchSummary(filters));
  }

  void _loadCompletion() {
    final filters = _filters;
    _completion.load(() => ChecklistApi.fetchCompletion(filters));
  }

  void _loadBuckets() {
    final filters = _filters;
    _buckets.load(() => ChecklistApi.fetchBuckets(filters));
  }

  void _loadQuestions() {
    final filters = _filters;
    _questions.load(() => ChecklistApi.fetchWorstQuestions(filters));
  }

  void _loadCafeterias() {
    final filters = _filters;
    final top = _showTopCafeterias;
    _cafeterias.load(() => ChecklistApi.fetchCafeterias(filters, top: top));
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
    final strings = inject<StringManager>();
    final bucketPanel = _titled(
      strings.getText(key: 'compliance_by_bucket'),
      SectionView<List<BucketCompliance>>(
        bloc: _buckets,
        onRetry: _loadBuckets,
        placeholder: const ShimmerBlock(height: _listPlaceholderHeight),
        builder: (buckets) =>
            ComplianceByBucketCard(buckets: buckets, compact: !isWeb),
      ),
      compact: !isWeb,
    );
    final questionsPanel = _titled(
      strings.getText(key: 'worst_performing_questions'),
      SectionView<List<WorstQuestion>>(
        bloc: _questions,
        onRetry: _loadQuestions,
        placeholder: const ShimmerBlock(height: _listPlaceholderHeight),
        builder: (questions) =>
            WorstQuestionsCard(questions: questions, compact: !isWeb),
      ),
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
          SectionView<ChecklistSummary>(
            bloc: _summary,
            onRetry: _loadSummary,
            errorMinHeight: isWeb ? Dimens.dimen_120 : Dimens.dimen_200,
            placeholder: SummaryCardsShimmer(itemCount: 4, compact: !isWeb),
            builder: (summary) =>
                ChecklistSummarySection(summary: summary, compact: !isWeb),
          ),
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

  /// The breakdown donut and the partial-fill chart, which share one request.
  Widget _buildFillRateBreakdown(bool isWeb) {
    return _titled(
      inject<StringManager>().getText(key: 'fill_rate_breakdown'),
      SectionView<ChecklistCompletion>(
        bloc: _completion,
        onRetry: _loadCompletion,
        placeholder: const ShimmerBlock(height: _breakdownPlaceholderHeight),
        builder: (completion) => _buildFillRateCards(completion, isWeb),
      ),
      compact: !isWeb,
    );
  }

  Widget _buildFillRateCards(ChecklistCompletion completion, bool isWeb) {
    Widget breakdown({required bool compact}) => ChecklistBreakdownCard(
          breakdown: completion.breakdown,
          compact: compact,
        );
    Widget distribution({required bool compact}) => FillDistributionCard(
          ranges: completion.partialDistribution,
          compact: compact,
        );

    // Phone: the two cards one under the other, straight on the page.
    if (!isWeb) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          breakdown(compact: true),
          SizedBox(height: Dimens.dimen_8),
          distribution(compact: true),
        ],
      );
    }

    return Container(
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
        SectionView<List<CafeteriaFillRate>>(
          bloc: _cafeterias,
          onRetry: _loadCafeterias,
          // The table keeps its headings and shows its own loader.
          placeholder: CafeteriaFillRateTable(
            rows: const [],
            loading: true,
            compact: !isWeb,
            header: isWeb ? null : toggle,
          ),
          builder: (rows) => CafeteriaFillRateTable(
            rows: rows,
            compact: !isWeb,
            header: isWeb ? null : toggle,
          ),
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
}
