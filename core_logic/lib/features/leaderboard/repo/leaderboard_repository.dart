import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_flutter/core/network/model/network_response.dart';
import 'package:core_flutter/core/network/network_manager.dart';
import 'package:core_logic/features/leaderboard/model/leaderboard_params.dart';
import 'package:core_logic/url_constants/url_constants.dart';
import 'package:dartz/dartz.dart';

class LeaderboardRepository {
  Future<Either<Failure, NetworkResponse>> getLeaderboard(
  LeaderboardRequestParams params,
) async {
  final response = await NetworkManager.getInstance().request(
    URLConstants.leaderboard,
    RequestMethod.get,
    data: params.toJson(),
  );

  return response;
}
}