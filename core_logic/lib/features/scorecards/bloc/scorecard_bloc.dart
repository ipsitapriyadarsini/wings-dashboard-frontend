import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../api/scorecard_api.dart';
import 'scorecard_event.dart';
import 'scorecard_state.dart';

/// `restartable()` so a newer page or tab cancels an older in-flight load.
class ScorecardBloc extends Bloc<ScorecardEvent, ScorecardState> {
  ScorecardBloc() : super(const ScorecardInitial()) {
    on<LoadScorecards>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(
    LoadScorecards event,
    Emitter<ScorecardState> emit,
  ) async {
    emit(const ScorecardLoading());
    final page = event.siteManagers
        ? await ScorecardApi.fetchSiteManagers(
            page: event.page, limit: event.limit)
        : await ScorecardApi.fetchCafeterias(
            dateFilter: event.dateFilter,
            page: event.page,
            limit: event.limit,
          );
    if (page == null) {
      emit(const ScorecardError());
      return;
    }
    // TODO: remove the dummy fallback once the APIs return real rows.
    emit(ScorecardLoaded(page.items.isEmpty
        ? page.withDummyRows(siteManagers: event.siteManagers)
        : page));
  }
}
