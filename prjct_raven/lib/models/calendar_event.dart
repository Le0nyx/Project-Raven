import 'package:flutter/material.dart';

/// Recurrence pattern for events
enum RecurrenceType {
  none,
  daily,
  weekly,
  monthly,
}

/// Notification timing options
enum NotificationTiming {
  none,           // No notification
  atTime,         // At event time
  minutes30,      // 30 minutes before
  hour1,          // 1 hour before
  hours3,         // 3 hours before
  day1,           // 1 day before (24 hours)
  days2,          // 2 days before
  week1,          // 1 week before
}

extension NotificationTimingExtension on NotificationTiming {
  String get label {
    switch (this) {
      case NotificationTiming.none:
        return 'None';
      case NotificationTiming.atTime:
        return 'At time of event';
      case NotificationTiming.minutes30:
        return '30 minutes before';
      case NotificationTiming.hour1:
        return '1 hour before';
      case NotificationTiming.hours3:
        return '3 hours before';
      case NotificationTiming.day1:
        return '1 day before';
      case NotificationTiming.days2:
        return '2 days before';
      case NotificationTiming.week1:
        return '1 week before';
    }
  }

  Duration? get duration {
    switch (this) {
      case NotificationTiming.none:
        return null;
      case NotificationTiming.atTime:
        return Duration.zero;
      case NotificationTiming.minutes30:
        return const Duration(minutes: 30);
      case NotificationTiming.hour1:
        return const Duration(hours: 1);
      case NotificationTiming.hours3:
        return const Duration(hours: 3);
      case NotificationTiming.day1:
        return const Duration(days: 1);
      case NotificationTiming.days2:
        return const Duration(days: 2);
      case NotificationTiming.week1:
        return const Duration(days: 7);
    }
  }
}

/// Simple in-app calendar event model
class CalendarEvent {
  final String id;
  final String title;
  final DateTime date;
  final TimeOfDay? time; // null = all-day event
  final Color color;
  final RecurrenceType recurrenceType;
  final DateTime? recurrenceEndDate; // null = no end date
  final NotificationTiming notificationTiming;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.date,
    this.time,
    required this.color,
    this.recurrenceType = RecurrenceType.none,
    this.recurrenceEndDate,
    this.notificationTiming = NotificationTiming.day1, // Default: 1 day before
  });

  /// Check if this event is recurring
  bool get isRecurring => recurrenceType != RecurrenceType.none;

  /// Check if this is an all-day event
  bool get isAllDay => time == null;

  /// Get display date (just the date part without time)
  DateTime get dateOnly => DateTime(date.year, date.month, date.day);

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'time': time != null ? '${time!.hour}:${time!.minute}' : null,
      'color': color.toARGB32().toRadixString(16).padLeft(8, '0'),
      'recurrenceType': recurrenceType.name,
      'recurrenceEndDate': recurrenceEndDate?.toIso8601String(),
      'notificationTiming': notificationTiming.name,
    };
  }

  /// Create from JSON
  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    TimeOfDay? time;
    if (json['time'] != null) {
      final parts = (json['time'] as String).split(':');
      time = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }

    // Parse color from hex string or int
    Color color;
    final colorData = json['color'];
    if (colorData is String) {
      color = Color(int.parse(colorData, radix: 16));
    } else {
      color = Color(colorData);
    }

    // Parse recurrence type
    RecurrenceType recurrenceType = RecurrenceType.none;
    if (json['recurrenceType'] != null) {
      recurrenceType = RecurrenceType.values.firstWhere(
        (e) => e.name == json['recurrenceType'],
        orElse: () => RecurrenceType.none,
      );
    }

    // Parse recurrence end date
    DateTime? recurrenceEndDate;
    if (json['recurrenceEndDate'] != null) {
      recurrenceEndDate = DateTime.parse(json['recurrenceEndDate']);
    }

    // Parse notification timing
    NotificationTiming notificationTiming = NotificationTiming.day1;
    if (json['notificationTiming'] != null) {
      notificationTiming = NotificationTiming.values.firstWhere(
        (e) => e.name == json['notificationTiming'],
        orElse: () => NotificationTiming.day1,
      );
    }

    return CalendarEvent(
      id: json['id'],
      title: json['title'],
      date: DateTime.parse(json['date']),
      time: time,
      color: color,
      recurrenceType: recurrenceType,
      recurrenceEndDate: recurrenceEndDate,
      notificationTiming: notificationTiming,
    );
  }

  /// Create a copy with modified fields
  CalendarEvent copyWith({
    String? id,
    String? title,
    DateTime? date,
    TimeOfDay? time,
    Color? color,
    RecurrenceType? recurrenceType,
    DateTime? recurrenceEndDate,
    NotificationTiming? notificationTiming,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      color: color ?? this.color,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      recurrenceEndDate: recurrenceEndDate ?? this.recurrenceEndDate,
      notificationTiming: notificationTiming ?? this.notificationTiming,
    );
  }

  /// Format time for display
  String formatTime() {
    if (time == null) return 'All day';
    return '${time!.hour.toString().padLeft(2, '0')}:${time!.minute.toString().padLeft(2, '0')}';
  }

  /// Format date for display
  String formatDate() {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Get the full DateTime for this event
  DateTime get fullDateTime {
    if (time == null) {
      return DateTime(date.year, date.month, date.day);
    }
    return DateTime(date.year, date.month, date.day, time!.hour, time!.minute);
  }

  /// Get time until event (returns a human-readable string)
  String getTimeUntil() {
    final now = DateTime.now();
    final eventTime = fullDateTime;
    final difference = eventTime.difference(now);

    if (difference.isNegative) {
      final absDiff = difference.abs();
      if (absDiff.inDays > 0) {
        return '${absDiff.inDays}d ago';
      } else if (absDiff.inHours > 0) {
        return '${absDiff.inHours}h ago';
      } else if (absDiff.inMinutes > 0) {
        return '${absDiff.inMinutes}m ago';
      } else {
        return 'Just now';
      }
    }

    if (difference.inDays > 0) {
      return 'in ${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return 'in ${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return 'in ${difference.inMinutes}m';
    } else {
      return 'Now';
    }
  }

  /// Get the next occurrence of this event (for recurring events)
  DateTime? getNextOccurrence({DateTime? after}) {
    if (!isRecurring) return null;
    
    final startFrom = after ?? DateTime.now();
    DateTime candidate = fullDateTime;
    
    // Find the next occurrence after the start date
    while (candidate.isBefore(startFrom)) {
      switch (recurrenceType) {
        case RecurrenceType.daily:
          candidate = candidate.add(const Duration(days: 1));
          break;
        case RecurrenceType.weekly:
          candidate = candidate.add(const Duration(days: 7));
          break;
        case RecurrenceType.monthly:
          candidate = DateTime(
            candidate.year,
            candidate.month + 1,
            candidate.day,
            candidate.hour,
            candidate.minute,
          );
          break;
        case RecurrenceType.none:
          return null;
      }
    }
    
    // Check if this occurrence is within the end date
    if (recurrenceEndDate != null && candidate.isAfter(recurrenceEndDate!)) {
      return null;
    }
    
    return candidate;
  }

  /// Generate all occurrences within a date range
  List<DateTime> getOccurrencesInRange(DateTime start, DateTime end) {
    final occurrences = <DateTime>[];
    
    // For non-recurring events, just check if it's in range
    if (!isRecurring) {
      if (fullDateTime.isAfter(start) && fullDateTime.isBefore(end)) {
        occurrences.add(fullDateTime);
      }
      return occurrences;
    }
    
    // For recurring events, generate all occurrences
    DateTime candidate = fullDateTime;
    
    while (candidate.isBefore(end)) {
      if (candidate.isAfter(start)) {
        // Check if within recurrence end date
        if (recurrenceEndDate == null || candidate.isBefore(recurrenceEndDate!)) {
          occurrences.add(candidate);
        }
      }
      
      // Move to next occurrence
      switch (recurrenceType) {
        case RecurrenceType.daily:
          candidate = candidate.add(const Duration(days: 1));
          break;
        case RecurrenceType.weekly:
          candidate = candidate.add(const Duration(days: 7));
          break;
        case RecurrenceType.monthly:
          candidate = DateTime(
            candidate.year,
            candidate.month + 1,
            candidate.day,
            candidate.hour,
            candidate.minute,
          );
          break;
        case RecurrenceType.none:
          break;
      }
      
      // Safety check to prevent infinite loops
      if (occurrences.length > 1000) break;
    }
    
    return occurrences;
  }

  /// Format recurrence pattern for display
  String formatRecurrence() {
    if (!isRecurring) return '';
    
    String pattern = switch (recurrenceType) {
      RecurrenceType.daily => 'Daily',
      RecurrenceType.weekly => 'Weekly',
      RecurrenceType.monthly => 'Monthly',
      RecurrenceType.none => '',
    };
    
    if (recurrenceEndDate != null) {
      final endStr = '${recurrenceEndDate!.day}/${recurrenceEndDate!.month}/${recurrenceEndDate!.year}';
      return '$pattern until $endStr';
    }
    
    return pattern;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CalendarEvent && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
