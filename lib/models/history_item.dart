import 'dart:convert';

enum ActivityType { generate, scan }

class HistoryItem {
  final String id;
  final ActivityType activity;
  final String dataType; // Text, URL, WiFi, Contact, Phone
  final String content;
  final DateTime timestamp;

  HistoryItem({
    required this.id,
    required this.activity,
    required this.dataType,
    required this.content,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'activity': activity.name,
    'dataType': dataType,
    'content': content,
    'timestamp': timestamp.toIso8601String(),
  };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
    id: json['id'],
    activity: json['activity'] == 'generate'
        ? ActivityType.generate
        : ActivityType.scan,
    dataType: json['dataType'],
    content: json['content'],
    timestamp: DateTime.parse(json['timestamp']),
  );

  static String encodeList(List<HistoryItem> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<HistoryItem> decodeList(String source) {
    final data = jsonDecode(source) as List;
    return data.map((e) => HistoryItem.fromJson(e)).toList();
  }
}
