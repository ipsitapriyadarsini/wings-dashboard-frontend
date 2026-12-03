/// The `wings/sm_leaderboard` API. The screen shows each row's rank, name,
/// rostered days and grade; the week, the message and the rank movement are
/// read but not shown, as the design has no place for them yet.
class LeaderboardResponse {
  final LeaderboardData? data;
  final bool? cacheData;

  LeaderboardResponse({
    this.data,
    this.cacheData,
  });

  factory LeaderboardResponse.fromJson(Map<String, dynamic> json) {
    return LeaderboardResponse(
      data: _map(json['data'], LeaderboardData.fromJson),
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

  LeaderboardData({
    this.week,
    this.lastUpdatedOn,
    this.nextUpdateOn,
    this.message,
    this.rows,
  });

  factory LeaderboardData.fromJson(Map<String, dynamic> json) {
    return LeaderboardData(
      week: _map(json['week'], Week.fromJson),
      lastUpdatedOn: json['last_updated_on'],
      nextUpdateOn: json['next_update_on'],
      message: json['message'],
      rows: json['rows'] is List
          ? (json['rows'] as List)
              .whereType<Map>()
              .map((e) => Rows.fromJson(e.cast<String, dynamic>()))
              .toList()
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
      movement: _map(json['movement'], Movement.fromJson),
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

/// [parse] of [value] when it is a JSON object, else null.
T? _map<T>(dynamic value, T Function(Map<String, dynamic> json) parse) =>
    value is Map ? parse(value.cast<String, dynamic>()) : null;
