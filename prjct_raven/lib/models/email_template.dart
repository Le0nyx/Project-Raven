/// Model for email templates
class EmailTemplate {
  final String id;
  final String name;
  final String subject;
  final String body;
  final List<String> placeholders;

  const EmailTemplate({
    required this.id,
    required this.name,
    required this.subject,
    required this.body,
    required this.placeholders,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'subject': subject,
      'body': body,
      'placeholders': placeholders,
    };
  }

  /// Create from JSON
  factory EmailTemplate.fromJson(Map<String, dynamic> json) {
    return EmailTemplate(
      id: json['id'] as String,
      name: json['name'] as String,
      subject: json['subject'] as String,
      body: json['body'] as String,
      placeholders: List<String>.from(json['placeholders'] ?? []),
    );
  }

  /// Create a copy with optional field updates
  EmailTemplate copyWith({
    String? id,
    String? name,
    String? subject,
    String? body,
    List<String>? placeholders,
  }) {
    return EmailTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      subject: subject ?? this.subject,
      body: body ?? this.body,
      placeholders: placeholders ?? this.placeholders,
    );
  }

  /// Extract placeholders from text (format: {{placeholder}})
  static List<String> extractPlaceholders(String text) {
    final regex = RegExp(r'\{\{(\w+)\}\}');
    final matches = regex.allMatches(text);
    return matches.map((match) => match.group(1)!).toSet().toList();
  }

  /// Replace placeholders in body with values
  String fillPlaceholders(Map<String, String> values) {
    String result = body;
    for (final entry in values.entries) {
      result = result.replaceAll('{{${entry.key}}}', entry.value);
    }
    return result;
  }

  /// Replace placeholders in subject with values
  String fillSubjectPlaceholders(Map<String, String> values) {
    String result = subject;
    for (final entry in values.entries) {
      result = result.replaceAll('{{${entry.key}}}', entry.value);
    }
    return result;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EmailTemplate &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
