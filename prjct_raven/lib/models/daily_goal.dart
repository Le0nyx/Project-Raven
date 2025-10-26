import 'package:flutter/material.dart';
import '../utils/icon_helper.dart';

/// Model class for daily goals - tracks user's daily tasks/habits
class DailyGoal {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  bool isCompleted;

  DailyGoal({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.isCompleted = false,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon.codePoint,
      'color': color.toARGB32(),
      'isCompleted': isCompleted,
    };
  }

  /// Create from JSON
  factory DailyGoal.fromJson(Map<String, dynamic> json) {
    return DailyGoal(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      icon: IconHelper.fromCodePoint(json['icon'] as int),
      color: Color(json['color'] as int),
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  /// Create from pipe-separated string format (legacy support)
  factory DailyGoal.fromString(String str) {
    final parts = str.split('|');
    if (parts.length < 6) {
      throw FormatException('Invalid goal string format');
    }
    return DailyGoal(
      id: parts[0],
      title: parts[1],
      description: parts[2],
      icon: IconHelper.fromCodePoint(int.parse(parts[3])),
      color: Color(int.parse(parts[4])),
      isCompleted: parts[5].toLowerCase() == 'true',
    );
  }

  /// Convert to pipe-separated string (legacy support)
  String toStringFormat() {
    return '$id|$title|$description|${icon.codePoint}|${color.toARGB32()}|$isCompleted';
  }

  /// Create a copy with optional field updates
  DailyGoal copyWith({
    String? id,
    String? title,
    String? description,
    IconData? icon,
    Color? color,
    bool? isCompleted,
  }) {
    return DailyGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  /// Toggle completion status
  void toggle() {
    isCompleted = !isCompleted;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyGoal &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
