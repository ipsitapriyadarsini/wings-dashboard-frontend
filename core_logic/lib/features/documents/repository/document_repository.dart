import 'package:core_logic/features/documents/model/document_request_params.dart';
import 'package:core_logic/features/documents/model/documents_summary.dart';
import 'package:dartz/dartz.dart';
import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_flutter/core/network/model/network_response.dart';
import 'package:core_flutter/core/network/network_manager.dart';
import 'package:core_logic/url_constants/url_constants.dart';

class DocumentsRepository {
  /// One page of the documents the tiles count.
  Future<Either<Failure, NetworkResponse>> getDocuments(
    DocumentsRequestParams params,
  ) async {
    return NetworkManager.getInstance().request(
      URLConstants.wingsDocumentsList,
      RequestMethod.post,
      data: params.toJson(),
    );
  }

  /// The counts for the tiles at the top of the page.
  Future<Either<Failure, NetworkResponse>> getSummary(
    DocumentsSummaryRequestParams params,
  ) async {
    return NetworkManager.getInstance().request(
      URLConstants.wingsDocumentsSummary,
      RequestMethod.post,
      data: params.toJson(),
    );
  }
}
