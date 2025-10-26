/// Model for saved links
class SavedLink {
  final String id;
  final String title;
  final String url;
  final String description;
  final DateTime createdAt;
  final String? faviconUrl;

  const SavedLink({
    required this.id,
    required this.title,
    required this.url,
    required this.description,
    required this.createdAt,
    this.faviconUrl,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'url': url,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'faviconUrl': faviconUrl,
    };
  }

  /// Create from JSON (supports both createdAt and legacy savedAt field)
  factory SavedLink.fromJson(Map<String, dynamic> json) {
    return SavedLink(
      id: json['id'] as String,
      title: json['title'] as String,
      url: json['url'] as String,
      description: json['description'] as String,
      createdAt: DateTime.parse(
        (json['createdAt'] ?? json['savedAt']) as String,
      ),
      faviconUrl: json['faviconUrl'] as String?,
    );
  }

  /// Export as markdown format
  String toMarkdown() {
    return '- [$title]($url)';
  }

  /// Getter for backward compatibility
  DateTime get savedAt => createdAt;

  /// Create a copy with optional field updates
  SavedLink copyWith({
    String? id,
    String? title,
    String? url,
    String? description,
    DateTime? createdAt,
    String? faviconUrl,
  }) {
    return SavedLink(
      id: id ?? this.id,
      title: title ?? this.title,
      url: url ?? this.url,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      faviconUrl: faviconUrl ?? this.faviconUrl,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedLink &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
