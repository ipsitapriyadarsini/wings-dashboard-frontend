
class LeaderboardResponse {
  final LeaderboardData? data;
  final bool? cacheData;

  LeaderboardResponse({
    this.data,
    this.cacheData,
  });

  factory LeaderboardResponse.fromJson(Map<String, dynamic> json) {
    return LeaderboardResponse(
      data: json['data'] != null
          ? LeaderboardData.fromJson(json['data'])
          : null,
      cacheData: json['cache_data'],
    );
  }
}

class LeaderboardData {
  final Week? week;
  final String? lastUpdatedOn;
  final String? nextUpdateOn;
  final String? message;
  final List<Rows>? rows;
  final Labels? labels;

  LeaderboardData({
    this.week,
    this.lastUpdatedOn,
    this.nextUpdateOn,
    this.message,
    this.rows,
    this.labels,
  });

  factory LeaderboardData.fromJson(Map<String, dynamic> json) {
    return LeaderboardData(
      week: json['week'] != null
          ? Week.fromJson(json['week'])
          : null,
      lastUpdatedOn: json['last_updated_on'],
      nextUpdateOn: json['next_update_on'],
      message: json['message'],
      rows: json['rows'] != null
          ? (json['rows'] as List).map((e) => Rows.fromJson(e)).toList()
          : null,
      labels: json['labels'] != null
          ? Labels.fromJson(json['labels'])
          : null,
    );
  }
}

class Week {
  final String? start;
  final String? end;

  Week({
    this.start,
    this.end,
  });

  factory Week.fromJson(Map<String, dynamic> json) {
    return Week(
      start: json['start'],
      end: json['end'],
    );
  }
}

class Rows {
  final int? rank;
  final String? userId;
  final String? name;
  final int? totalRosters;
  final String? grade;
  final Movement? movement;

  Rows({
    this.rank,
    this.userId,
    this.name,
    this.totalRosters,
    this.grade,
    this.movement,
  });

  factory Rows.fromJson(Map<String, dynamic> json) {
    return Rows(
      rank: json['rank']?.toInt(),
      userId: json['user_id']?.toString(),
      name: json['name']?.toString(),
      totalRosters: json['total_rosters']?.toInt(),
      grade: json['grade']?.toString(),
      movement: json['movement'] != null
          ? Movement.fromJson(json['movement'])
          : null,
    );
  }
}

class Movement {
  final String? kind;
  final int? positions;

  Movement({
    this.kind,
    this.positions,
  });

  factory Movement.fromJson(Map<String, dynamic> json) {
    return Movement(
      kind: json['kind'],
      positions: (json['positions'] as num?)?.toInt(),
    );
  }
}

class Labels {
  final String? rank;
  final String? userId;
  final String? name;
  final String? totalRosters;
  final String? grade;
  final String? movement;

  Labels({
    this.rank,
    this.userId,
    this.name,
    this.totalRosters,
    this.grade,
    this.movement,
  });

  factory Labels.fromJson(Map<String, dynamic> json) {
    return Labels(
      rank: json['rank']?.toString(),
      userId: json['user_id']?.toString(),
      name: json['name']?.toString(),
      totalRosters: json['total_rosters']?.toString(),
      grade: json['grade']?.toString(),
      movement: json['movement']?.toString(),
    );
  }
}
