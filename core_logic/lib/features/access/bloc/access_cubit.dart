import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_flutter/core/network/failure/network_failure.dart';
import 'package:core_flutter/core/network/model/network_response.dart';
import 'package:core_flutter/core/network/network_manager.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../url_constants/url_constants.dart';
import '../model/wings_access.dart';
import '../model/wings_role.dart';
import 'access_state.dart';

/// Finds out what the signed-in user may see, once, before any page loads.
///
/// The filters API is asked, because its reply carries the role the backend
/// worked out for the user and the cafeterias mapped to them.
class AccessCubit extends Cubit<AccessState> {
  /// The status the API answers with for a user who holds no dashboard role.
  static const int _forbiddenStatus = 403;

  AccessCubit() : super(const AccessChecking());

  Future<void> check() async {
    emit(const AccessChecking());

    final Either<Failure, NetworkResponse> result =
        await NetworkManager.getInstance().request(
      URLConstants.wingsDashboardFilters,
      RequestMethod.post,
      data: const <String, dynamic>{},
    );
    if (isClosed) return;

    final state = result.fold(
      _stateForFailure,
      (response) => _stateForReply(response.response.data),
    );
    if (state is AccessGranted) WingsAccess.current = state.access;
    emit(state);
  }

  AccessState _stateForFailure(Failure failure) {
    final refused =
        failure is NetworkFailure && failure.status == _forbiddenStatus;
    return refused
        ? const AccessDenied(AccessDeniedReason.noRole)
        : const AccessCheckFailed();
  }

  AccessState _stateForReply(Object? reply) {
    final data = reply is Map ? reply['data'] : null;
    if (data is! Map) return const AccessCheckFailed();

    final role = WingsRole.fromApi(data['role']);
    if (role == null) return const AccessDenied(AccessDeniedReason.noRole);

    final cities = data['cities'];
    if (cities is! List || cities.isEmpty) {
      return const AccessDenied(AccessDeniedReason.nothingMapped);
    }
    return AccessGranted(WingsAccess(role));
  }
}
