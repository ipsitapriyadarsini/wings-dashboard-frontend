
class SummaryItem {
  final String title;
  final String value;

  const SummaryItem({
    required this.title,
    required this.value,
  });

  factory SummaryItem.fromJson(Map<String, dynamic> json) {
    return SummaryItem(
      title: json['title'].toString(),
      value: json['value'].toString(),
    );
  }

  static List<SummaryItem> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => SummaryItem.fromJson(
              json as Map<String, dynamic>,
            ))
        .toList();
  }
}
