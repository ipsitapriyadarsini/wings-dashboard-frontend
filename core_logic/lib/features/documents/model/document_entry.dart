import 'package:equatable/equatable.dart';
import 'package:core_logic/features/dashboard/utils/score_date_format.dart';
import '../shared/model/table_entity.dart';
import 'document_category.dart';

class DocumentEntry extends Equatable implements TableEntry {
  static const String _noValue = '--';

  final String name;
  final String startDate;
  final String endDate;

  /// For an incident only (else "--"): when it happened (`valid_from`) and
  /// when it was resolved (`valid_till`), as Nexus reads them.
  final String incidentDate;
  final String resolutionDate;

  final DateTime? expiryDate;
  final String? uploadedBy;
  final String? vendorName;
  final String? cafeteriaName;
  final String? companyIds;
  final String? downloadUrl;
  final DocumentCategory category;

  const DocumentEntry({
    required this.name,
    required this.startDate,
    required this.endDate,
    this.incidentDate = _noValue,
    this.resolutionDate = _noValue,
    required this.expiryDate,
    required this.uploadedBy,
    required this.vendorName,
    required this.cafeteriaName,
    required this.companyIds,
    required this.downloadUrl,
    required this.category,
  });

  factory DocumentEntry.fromJson(Map<String, dynamic> json) {
    final category = DocumentCategoryExtension.fromValue(json['type']);
    // `upload_date` is when the document was created on the server.
    final uploadedDate = _parseDate(json['upload_date']);
    final isIncident = category == DocumentCategory.incident;
    // An incident's `valid_till` is when it was resolved, not an expiry.
    final expiryDate = isIncident ? null : _parseDate(json['valid_till']);
    return DocumentEntry(
      name: json['name'],
      startDate: _formatDate(uploadedDate),
      endDate: _formatDate(expiryDate),
      incidentDate:
          isIncident ? _formatDate(_parseDate(json['valid_from'])) : _noValue,
      resolutionDate:
          isIncident ? _formatDate(_parseDate(json['valid_till'])) : _noValue,
      expiryDate: expiryDate,
      uploadedBy: json['uploaded_by']?.toString() ??
          json['uploaded_by_name']?.toString(),
      vendorName: json['vendor_name'],
      cafeteriaName: json['location_name'],
      companyIds: json['company_ids'],
      downloadUrl: json['download_url'],
      category: category,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    final epoch = value is num ? value.toInt() : int.tryParse('$value');
    if (epoch != null) {
      final milliseconds = epoch.abs() >= 10000000000 ? epoch : epoch * 1000;
      return DateTime.fromMillisecondsSinceEpoch(milliseconds);
    }

    final date = DateTime.tryParse(value.toString());
    return date?.toLocal();
  }

  bool get isIncident => category == DocumentCategory.incident;

  static String _formatDate(DateTime? date) {
    if (date == null) return _noValue;
    return ScoreDateFormat.dayMonthYear(date);
  }

  int? get daysUntilExpiry {
    final date = expiryDate;
    if (date == null) return null;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final expiryDay = DateTime(date.year, date.month, date.day);
    return expiryDay.difference(todayDate).inDays;
  }

  @override
  Map<String, dynamic> getValueMap() {
    return {
      'name': name,
      'startDate': startDate,
      'endDate': endDate,
      'uploadedBy': uploadedBy ?? '--',
      'downloadUrl': downloadUrl ?? '',
      'category': category,
      'vendorName': vendorName ?? '',
      'cafeteriaName': cafeteriaName ?? '',
    };
  }

  @override
  List<Object?> get props => [
        name,
        startDate,
        endDate,
        incidentDate,
        resolutionDate,
        expiryDate,
        uploadedBy,
        vendorName,
        cafeteriaName,
        companyIds,
        downloadUrl,
        category,
      ];
}
