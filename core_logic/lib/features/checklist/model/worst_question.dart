/// One row of the `wings/checklist_worst_questions` API.
class WorstQuestion {
  String question = '';
  String category = '';

  /// Times the question was answered non-compliantly.
  int instances = 0;

  WorstQuestion();

  WorstQuestion.fromJson(Map<String, dynamic> json) {
    if (json['question'] is String) {
      question = (json['question'] as String).trim();
    }
    if (json['category'] is String) {
      category = (json['category'] as String).trim();
    }
    if (json['non_compliant'] is num) {
      instances = (json['non_compliant'] as num).toInt();
    }
  }
}

class WorstQuestionsResponse {
  List<WorstQuestion> questions = [];

  WorstQuestionsResponse();

  WorstQuestionsResponse.fromJson(Map<String, dynamic> json) {
    if (json['data'] is Map<String, dynamic> &&
        json['data']['questions'] is List) {
      questions = (json['data']['questions'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => WorstQuestion.fromJson(e))
          .toList();
    }
  }
}
