/// Model for markdown files
class MarkdownFile {
  final String id;
  final String title;
  final String content;
  final DateTime lastModified;

  const MarkdownFile({
    required this.id,
    required this.title,
    required this.content,
    required this.lastModified,
  });

  /// Create a copy with optional field updates
  MarkdownFile copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? lastModified,
  }) {
    return MarkdownFile(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      lastModified: lastModified ?? this.lastModified,
    );
  }

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'lastModified': lastModified.millisecondsSinceEpoch,
    };
  }

  /// Create from JSON
  factory MarkdownFile.fromJson(Map<String, dynamic> json) {
    return MarkdownFile(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      lastModified: DateTime.fromMillisecondsSinceEpoch(json['lastModified'] as int),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarkdownFile &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
