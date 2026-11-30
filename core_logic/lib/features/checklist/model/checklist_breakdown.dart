/// Checklists by how much of each was filled.
class ChecklistBreakdown {
  int filled = 0;
  int partiallyFilled = 0;
  int notFilled = 0;

  ChecklistBreakdown();

  ChecklistBreakdown.fromJson(Map<String, dynamic> json) {
    if (json['fully_filled'] is num) {
      filled = (json['fully_filled'] as num).toInt();
    }
    if (json['partially_filled'] is num) {
      partiallyFilled = (json['partially_filled'] as num).toInt();
    }
    if (json['not_filled'] is num) {
      notFilled = (json['not_filled'] as num).toInt();
    }
  }

  int get total => filled + partiallyFilled + notFilled;

  /// Share of [count] in [total], 0–100.
  double percentOf(int count) => total == 0 ? 0 : count * 100 / total;
}

/// One bar of the partially filled distribution, e.g. "26-50%" at 74%.
class FillRangeShare {
  String label = '';
  double percent = 0;

  FillRangeShare();

  FillRangeShare.fromJson(Map<String, dynamic> json) {
    if (json['bucket'] is String) {
      label = (json['bucket'] as String).trim();
    }
    if (json['pct'] is num) {
      percent = (json['pct'] as num).toDouble();
    }
  }
}

/// One cafeteria in the top/bottom fill-rate table.
class CafeteriaFillRate {
  String name = '';
  int checklists = 0;
  double? fillRate;
  double? qualityScore;

  CafeteriaFillRate();

  CafeteriaFillRate.fromJson(Map<String, dynamic> json) {
    if (json['name'] is String) {
      name = (json['name'] as String).trim();
    }
    if (json['checklists'] is num) {
      checklists = (json['checklists'] as num).toInt();
    }
    if (json['fill_rate_pct'] is num) {
      fillRate = (json['fill_rate_pct'] as num).toDouble();
    }
    if (json['quality_pct'] is num) {
      qualityScore = (json['quality_pct'] as num).toDouble();
    }
  }
}

class CafeteriaFillRateResponse {
  List<CafeteriaFillRate> rows = [];

  CafeteriaFillRateResponse();

  CafeteriaFillRateResponse.fromJson(Map<String, dynamic> json) {
    if (json['data'] is Map<String, dynamic> && json['data']['rows'] is List) {
      rows = (json['data']['rows'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => CafeteriaFillRate.fromJson(e))
          .toList();
    }
  }
}

class ChecklistCompletion {
  ChecklistBreakdown breakdown = ChecklistBreakdown();
  List<FillRangeShare> partialDistribution = [];

  ChecklistCompletion();

  ChecklistCompletion.fromJson(Map<String, dynamic> json) {
    if (json['data'] is! Map<String, dynamic>) return;
    final data = json['data'] as Map<String, dynamic>;

    breakdown = ChecklistBreakdown.fromJson(data);
    if (data['partial_distribution'] is List) {
      partialDistribution = (data['partial_distribution'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => FillRangeShare.fromJson(e))
          .toList();
    }
  }
}
