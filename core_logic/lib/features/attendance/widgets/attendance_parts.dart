import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../../base_widget/pill_tabs.dart';
import '../model/attendance_breakdown_model.dart';
import '../model/attendance_breakdown_request_params.dart';

/// The "Top 10 | Bottom 10" switch of an attendance table. [expand] is the
/// phone variant, across the card's full width.
class AttendanceBucketTabs extends StatelessWidget {
  /// The bucket shown now: `top` or `bottom`.
  final String bucket;
  final ValueChanged<String> onChanged;
  final bool expand;

  const AttendanceBucketTabs({
    super.key,
    required this.bucket,
    required this.onChanged,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();

    return PillTabs<String>(
      tabs: {
        AttendanceBreakdownRequestParams.topBucket:
            strings.getText(key: 'top_10'),
        AttendanceBreakdownRequestParams.bottomBucket:
            strings.getText(key: 'bottom_10'),
      },
      selected: bucket,
      onSelected: onChanged,
      expand: expand,
    );
  }
}

/// The name shown for [row], or a dash when the API sent none.
String attendanceRowName(AttendanceBreakdownRow row) {
  final name = row.name?.trim() ?? '';
  return name.isEmpty ? '—' : name;
}

/// Where the area manager of [row] works, e.g. "Hyderabad, 21 cafes": the
/// city with most of their cafeterias and how many they have in all. Null
/// when the API sent neither.
String? attendanceRowCluster(AttendanceBreakdownRow row) {
  final city = row.city?.trim() ?? '';
  final count = row.cafeCount ?? 0;

  final parts = [
    if (city.isNotEmpty) city,
    if (count > 0)
      '$count ${inject<StringManager>().getText(
        key: count == 1 ? 'cafe_count_one' : 'cafe_count_many',
      )}',
  ];
  return parts.isEmpty ? null : parts.join(', ');
}
