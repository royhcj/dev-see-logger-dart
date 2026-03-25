import 'log_event.dart';

class TextLogEvent extends LogEvent {
  const TextLogEvent({
    required this.type,
    required this.text,
    this.tags = const <String>[],
  });

  final String type;
  final String text;
  final List<String> tags;

  @override
  Map<String, Object?> toJson() {
    final json = <String, Object?>{
      'type': type,
      'text': text,
    };
    if (tags.isNotEmpty) {
      json['tags'] = tags;
    }
    return json;
  }
}
