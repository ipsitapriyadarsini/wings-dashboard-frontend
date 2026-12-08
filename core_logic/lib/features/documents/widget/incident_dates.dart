import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import 'package:core_logic/features/documents/model/document_entry.dart';

/// When an incident happened and when it was resolved, one under the other
/// and right-aligned, as Nexus shows them beside the document's name.
class IncidentDates extends StatelessWidget {
  final DocumentEntry entry;

  const IncidentDates({super.key, required this.entry});

  /// The colour of the incident date: an open incident, in red.
  static const Color incidentColor = HBColors.redPrimary;

  /// The colour of the resolution date: a closed incident, in green.
  static const Color resolutionColor = HBColors.greenPrimary;

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        _line(
          strings.getText(key: 'documents_incident_date'),
          entry.incidentDate,
          incidentColor,
        ),
        _line(
          strings.getText(key: 'documents_resolution_date'),
          entry.resolutionDate,
          resolutionColor,
        ),
      ],
    );
  }

  Widget _line(String label, String value, Color valueColor) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style:
                TextStyles.getBodyB6Style().copyWith(color: HBColors.blackHigh),
          ),
          TextSpan(
            text: value,
            style: TextStyles.getBodyB5Style().copyWith(color: valueColor),
          ),
        ],
      ),
      maxLines: 1,
    );
  }
}
