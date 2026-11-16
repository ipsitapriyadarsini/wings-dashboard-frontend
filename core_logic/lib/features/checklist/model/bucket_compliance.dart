/// One bar of the "Compliance by Bucket" card.
class BucketCompliance {
  String label = '';
  double? percent;

  BucketCompliance();

  BucketCompliance.fromJson(Map<String, dynamic> json) {
    if (json['category'] is String) {
      label = (json['category'] as String).trim();
    }
    if (json['quality_pct'] is num) {
      percent = (json['quality_pct'] as num).toDouble();
    }
  }
}

/// The `wings/checklist_buckets` API.
class BucketComplianceResponse {
  List<BucketCompliance> buckets = [];

  BucketComplianceResponse();

  BucketComplianceResponse.fromJson(Map<String, dynamic> json) {
    if (json['data'] is Map<String, dynamic> &&
        json['data']['buckets'] is List) {
      buckets = (json['data']['buckets'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => BucketCompliance.fromJson(e))
          .toList();
    }
  }
}
