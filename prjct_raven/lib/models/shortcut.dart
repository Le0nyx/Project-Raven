import 'package:flutter/material.dart';
import '../utils/icon_helper.dart';

/// Model class for page shortcuts - used across pages for navigation
class Shortcut {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String targetPage;

  const Shortcut({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.targetPage,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon.codePoint,
      'color': color.toARGB32(),
      'targetPage': targetPage,
    };
  }

  /// Create from JSON
  factory Shortcut.fromJson(Map<String, dynamic> json) {
    return Shortcut(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      icon: IconHelper.fromCodePoint(json['icon'] as int),
      color: Color(json['color'] as int),
      targetPage: json['targetPage'] as String,
    );
  }

  /// Create a copy with optional field updates
  Shortcut copyWith({
    String? id,
    String? title,
    String? description,
    IconData? icon,
    Color? color,
    String? targetPage,
  }) {
    return Shortcut(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      targetPage: targetPage ?? this.targetPage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Shortcut &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
