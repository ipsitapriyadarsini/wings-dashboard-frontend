import 'dart:async';
import 'package:core_logic/features/documents/model/documents_summary.dart';
import 'package:dartz/dartz.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_flutter/core/network/model/network_response.dart';
import 'package:core_logic/features/documents/bloc/document_event.dart';
import 'package:core_logic/features/documents/bloc/document_state.dart';
import 'package:core_logic/features/documents/model/document_category.dart';
import 'package:core_logic/features/documents/model/document_request_params.dart';
import 'package:core_logic/features/documents/model/document_response.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_logic/features/documents/repository/document_repository.dart';

class DocumentsBloc extends Bloc<DocumentsEvent, DocumentsState> {
  final DocumentsRepository repository;
  Timer? _searchDebounce;

  DocumentsBloc({required this.repository}) : super(const DocumentsState()) {
    on<LoadDocuments>(_onLoadDocuments, transformer: restartable());
    on<RetryDocuments>(_onRetryDocuments, transformer: restartable());
    on<ChangeDocumentsCategory>(_onChangeCategory, transformer: restartable());
    on<ChangeDocumentsPage>(_onChangePage, transformer: restartable());
    on<ChangeDocumentsPageSize>(_onChangePageSize, transformer: restartable());
    on<ApplyDocumentsFilter>(_onApplyFilter, transformer: restartable());
    on<LoadNextDocumentsPageMobile>(_onLoadNextPageMobile,
        transformer: restartable());
    on<LoadDocumentsSummary>(_onLoadSummary, transformer: restartable());
  }

  Future<void> _onLoadSummary(
    LoadDocumentsSummary event,
    Emitter<DocumentsState> emit,
  ) async {
    // Clear the previous counts while the new filters load.
    emit(state.copyWith(
      summary: DocumentsSummary.empty,
      summaryLoading: true,
      clearSummaryFailure: true,
    ));

    final result = await repository.getSummary(event.params);
    result.fold(
      (failure) => emit(state.copyWith(
        summaryLoading: false,
        summaryFailure: failure,
      )),
      (response) {
        final data = response.response.data;
        if (data is Map<String, dynamic>) {
          emit(state.copyWith(
            summary: DocumentsSummary.fromJson(data),
            summaryLoading: false,
            clearSummaryFailure: true,
          ));
        } else {
          emit(state.copyWith(summaryLoading: false));
        }
      },
    );
  }

  Future<void> _onLoadDocuments(
    LoadDocuments event,
    Emitter<DocumentsState> emit,
  ) async {
    if (event.searchText != null) {
      final updatedParams =
          state.params.copyWith(page: 1, searchText: event.searchText!);
      emit(_loadingState(
        params: updatedParams,
        searchQuery: event.searchText!,
        clearEntries: true,
      ));
    } else {
      emit(state.copyWith(
        status: event.fullScreen
            ? DocumentsStatus.loading
            : DocumentsStatus.tableLoading,
        clearFailure: true,
      ));
    }
    await _fetchAndEmit(emit, appendForMobile: false);
  }

  Future<void> _onRetryDocuments(
    RetryDocuments event,
    Emitter<DocumentsState> emit,
  ) async {
    emit(_loadingState(clearEntries: true));
    await _fetchAndEmit(emit, appendForMobile: false);
  }

  Future<void> _onChangeCategory(
    ChangeDocumentsCategory event,
    Emitter<DocumentsState> emit,
  ) async {
    final updatedParams = state.params.copyWith(
      category: event.category,
      page: 1,
    );
    emit(_loadingState(
      category: event.category,
      params: updatedParams,
      clearEntries: true,
    ));
    await _fetchAndEmit(emit, appendForMobile: false);
  }

  Future<void> _onChangePage(
    ChangeDocumentsPage event,
    Emitter<DocumentsState> emit,
  ) async {
    final updatedParams = state.params.copyWith(page: event.page);
    emit(_loadingState(params: updatedParams, clearEntries: true));
    await _fetchAndEmit(emit, appendForMobile: false);
  }

  Future<void> _onChangePageSize(
    ChangeDocumentsPageSize event,
    Emitter<DocumentsState> emit,
  ) async {
    final updatedParams = state.params.copyWith(
      page: 1,
      limit: event.pageSize,
    );
    emit(_loadingState(params: updatedParams, clearEntries: true));
    await _fetchAndEmit(emit, appendForMobile: false);
  }

  void onSearchChanged(String searchText) {
    if (_searchDebounce?.isActive ?? false) {
      _searchDebounce?.cancel();
    }
    if (searchText.length >= 3) {
      _searchDebounce = Timer(const Duration(milliseconds: 300), () {
        add(LoadDocuments(fullScreen: false, searchText: searchText));
      });
    } else {
      final prevCount = state.searchQuery.length;
      if (prevCount >= 3) {
        add(LoadDocuments(fullScreen: false, searchText: ''));
      }
    }
  }

  Future<void> _onApplyFilter(
    ApplyDocumentsFilter event,
    Emitter<DocumentsState> emit,
  ) async {
    final updatedParams = state.params.copyWith(
      page: 1,
      companyIds: event.companyIds,
      cityIds: event.cityIds,
      vendorIds: event.vendorIds,
      cafeteriaIds: event.cafeteriaIds,
      startDate: event.startDate,
      endDate: event.endDate,
    );
    emit(_loadingState(params: updatedParams, clearEntries: true));
    await _fetchAndEmit(emit, appendForMobile: false);
  }

  Future<void> _onLoadNextPageMobile(
    LoadNextDocumentsPageMobile event,
    Emitter<DocumentsState> emit,
  ) async {
    if (!state.pageContext.hasMorePage ||
        state.status == DocumentsStatus.tableLoading) {
      return;
    }
    final nextPage = state.params.page + 1;
    final updatedParams = state.params.copyWith(page: nextPage);
    emit(state.copyWith(
      params: updatedParams,
      status: DocumentsStatus.tableLoading,
      clearFailure: true,
    ));
    await _fetchAndEmit(emit, appendForMobile: true);
  }

  DocumentsState _loadingState({
    DocumentsRequestParams? params,
    DocumentCategory? category,
    String? searchQuery,
    bool clearEntries = false,
    bool fullScreen = false,
  }) {
    return state.copyWith(
      status:
          fullScreen ? DocumentsStatus.loading : DocumentsStatus.tableLoading,
      params: params,
      category: category,
      searchQuery: searchQuery,
      currentPageEntries: clearEntries ? const [] : null,
      allPageEntries: clearEntries ? const [] : null,
      clearFailure: true,
    );
  }

  DocumentsRequestParams _requestParams() {
    final trimmedSearch = state.searchQuery.trim();
    return state.params.copyWith(
      searchText: trimmedSearch.length >= 3 ? trimmedSearch : '',
    );
  }

  Future<void> _fetchAndEmit(
    Emitter<DocumentsState> emit, {
    required bool appendForMobile,
  }) async {
    final Either<Failure, NetworkResponse> documentsResponse =
        await repository.getDocuments(_requestParams());
    documentsResponse.fold(
      (failure) {
        emit(state.copyWith(
          status: DocumentsStatus.error,
          failure: failure,
        ));
      },
      (responseObject) {
        final response =
            DocumentResponse.fromJson(responseObject.response.data);
        final allEntries = appendForMobile
            ? [...state.allPageEntries, ...response.documents]
            : response.documents;

        emit(state.copyWith(
          status: DocumentsStatus.success,
          currentPageEntries: response.documents,
          allPageEntries: allEntries,
          pageContext: response.pageContext ?? state.pageContext,
          typeCounts: response.typeCounts ?? state.typeCounts,
          clearFailure: true,
        ));
      },
    );
  }
}
