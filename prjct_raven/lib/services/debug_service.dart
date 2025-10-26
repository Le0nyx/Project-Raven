import 'package:flutter/foundation.dart';

/// Debug log levels
enum DebugLevel {
  info,
  warning,
  error,
  debug,
}

/// Debug log entry model
class DebugLogEntry {
  final DateTime timestamp;
  final DebugLevel level;
  final String message;
  final String source;
  final String? stackTrace;

  DebugLogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    required this.source,
    this.stackTrace,
  });

  @override
  String toString() {
    final timeStr = '${timestamp.hour.toString().padLeft(2, '0')}:'
        '${timestamp.minute.toString().padLeft(2, '0')}:'
        '${timestamp.second.toString().padLeft(2, '0')}';
    return '[$timeStr] [${level.name.toUpperCase()}] [$source] $message';
  }
}

/// Service for collecting and managing debug logs across the application
class DebugService {
  static final DebugService _instance = DebugService._internal();
  factory DebugService() => _instance;
  DebugService._internal();

  // Store logs in memory (limit to last 1000 entries to prevent memory issues)
  final List<DebugLogEntry> _logs = [];
  static const int _maxLogs = 1000;

  // Listeners for real-time log updates
  final List<VoidCallback> _listeners = [];

  /// Get all logs
  List<DebugLogEntry> get logs => List.unmodifiable(_logs);

  /// Add a listener for log updates
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  /// Remove a listener
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  /// Notify all listeners of log updates
  void _notifyListeners() {
    for (final listener in _listeners) {
      listener();
    }
  }

  /// Log an info message
  void info(String message, {required String source}) {
    _addLog(DebugLevel.info, message, source);
  }

  /// Log a warning message
  void warning(String message, {required String source}) {
    _addLog(DebugLevel.warning, message, source);
  }

  /// Log an error message
  void error(String message, {required String source, String? stackTrace}) {
    _addLog(DebugLevel.error, message, source, stackTrace: stackTrace);
  }

  /// Log a debug message
  void debug(String message, {required String source}) {
    _addLog(DebugLevel.debug, message, source);
  }

  /// Add a log entry
  void _addLog(DebugLevel level, String message, String source, {String? stackTrace}) {
    final entry = DebugLogEntry(
      timestamp: DateTime.now(),
      level: level,
      message: message,
      source: source,
      stackTrace: stackTrace,
    );

    _logs.add(entry);

    // Remove oldest logs if we exceed the limit
    if (_logs.length > _maxLogs) {
      _logs.removeAt(0);
    }

    // Print to console in debug mode
    if (kDebugMode) {
      debugPrint(entry.toString());
      if (stackTrace != null) {
        debugPrint('Stack trace: $stackTrace');
      }
    }

    // Notify listeners
    _notifyListeners();
  }

  /// Clear all logs
  void clear() {
    _logs.clear();
    _notifyListeners();
  }

  /// Get logs filtered by level
  List<DebugLogEntry> getLogsByLevel(DebugLevel level) {
    return _logs.where((log) => log.level == level).toList();
  }

  /// Get logs filtered by source
  List<DebugLogEntry> getLogsBySource(String source) {
    return _logs.where((log) => log.source == source).toList();
  }

  /// Search logs by text
  List<DebugLogEntry> searchLogs(String query) {
    final lowerQuery = query.toLowerCase();
    return _logs.where((log) {
      return log.message.toLowerCase().contains(lowerQuery) ||
          log.source.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Export logs as string
  String exportLogs() {
    final buffer = StringBuffer();
    buffer.writeln('=== Debug Log Export ===');
    buffer.writeln('Generated: ${DateTime.now()}');
    buffer.writeln('Total entries: ${_logs.length}');
    buffer.writeln('=' * 50);
    buffer.writeln();

    for (final log in _logs) {
      buffer.writeln(log.toString());
      if (log.stackTrace != null) {
        buffer.writeln('  Stack: ${log.stackTrace}');
      }
    }

    return buffer.toString();
  }
}
