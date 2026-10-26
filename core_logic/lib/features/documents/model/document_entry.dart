import 'package:equatable/equatable.dart';
import 'package:core_flutter/core/utility/date_time_util.dart';
import '../shared/model/table_entity.dart';
import 'document_category.dart';

class DocumentEntry extends Equatable implements TableEntry {
  final String name;
  final String startDate;
  final String endDate;
  final String? vendorName;
  final String? cafeteriaName;
  final String? companyIds;
  final String? downloadUrl;
  final DocumentCategory category;

  const DocumentEntry({
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.vendorName,
    required this.cafeteriaName,
    required this.companyIds,
    required this.downloadUrl,
    required this.category,
  });

  factory DocumentEntry.fromJson(Map<String, dynamic> json) {
    return DocumentEntry(
      name: json['name'],
      startDate: _formatDate(json['valid_from']),
      endDate: _formatDate(json['valid_till']),
      vendorName: json['vendor_name'],
      cafeteriaName: json['location_name'],
      companyIds: json['company_ids'],
      downloadUrl: json['download_url'],
      category: DocumentCategoryExtension.fromValue(json['type']),
    );
  }

  static String _formatDate(dynamic value) {
    if (value == null) return '--';

    final epoch = value is num ? value.toInt() : int.tryParse('$value');
    if (epoch != null) {
      return DateTimeUtil.getDateWithSuffix(
        DateTime.fromMillisecondsSinceEpoch(epoch * 1000),
      );
    }

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();
    return DateTimeUtil.getDateWithSuffix(
      date,
    );
  }

  @override
  Map<String, dynamic> getValueMap() {
    return {
      'name': name,
      'startDate': startDate,
      'endDate': endDate,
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
        vendorName,
        cafeteriaName,
        companyIds,
        downloadUrl,
        category,
      ];
}
