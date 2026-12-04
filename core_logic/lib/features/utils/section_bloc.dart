// ignore_for_file: depend_on_referenced_packages

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Asks a [SectionBloc] to send its request. [request] answers null when the
/// request fails.
class LoadSection<T> {
  final Future<T?> Function() request;

  const LoadSection(this.request);
}

sealed class SectionState<T> {
  const SectionState();
}

class SectionLoading<T> extends SectionState<T> {
  const SectionLoading();
}

class SectionLoaded<T> extends SectionState<T> {
  final T data;

  const SectionLoaded(this.data);
}

class SectionFailed<T> extends SectionState<T> {
  const SectionFailed();
}

/// The request behind one section of a page. A page gives each of its APIs
/// its own bloc and loads them together, so every section shows as soon as
/// its own answer arrives, and one that fails does not take the others down.
class SectionBloc<T> extends Bloc<LoadSection<T>, SectionState<T>> {
  SectionBloc() : super(SectionLoading<T>()) {
    // restartable: a newer filter selection cancels the in-flight request.
    on<LoadSection<T>>(_onLoad, transformer: restartable());
  }

  /// Sends [request], which answers null when it fails.
  void load(Future<T?> Function() request) => add(LoadSection<T>(request));

  Future<void> _onLoad(
    LoadSection<T> event,
    Emitter<SectionState<T>> emit,
  ) async {
    emit(SectionLoading<T>());

    T? data;
    try {
      data = await event.request();
    } catch (_) {
      // A response that cannot be read counts as a failed request.
      data = null;
    }
    emit(data == null ? SectionFailed<T>() : SectionLoaded<T>(data));
  }
}
