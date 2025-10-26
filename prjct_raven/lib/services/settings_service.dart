import 'package:flutter/material.dart';
import '../services/preferences_service.dart';
import '../services/debug_service.dart';
import '../models/daily_goal.dart';
import '../models/shortcut.dart';
import '../utils/icon_helper.dart';

/// Service for managing application settings and preferences
class SettingsService {
  static final SettingsService _instance = SettingsService._internal();
  factory SettingsService() => _instance;
  SettingsService._internal();

  final PreferencesService _prefs = PreferencesService();
  final DebugService _debugService = DebugService();

  // ============================================================================
  // STARTING PAGE SETTINGS
  // ============================================================================

  /// Get the configured starting page
  String getStartingPage() {
    final page = _prefs.getStartingPage();
    _debugService.debug('Getting starting page: $page', source: 'SettingsService');
    return page;
  }

  /// Set the starting page
  Future<void> setStartingPage(String page) async {
    _debugService.info('Setting starting page to: $page', source: 'SettingsService');
    await _prefs.setStartingPage(page);
  }

  // ============================================================================
  // DAILY GOALS MANAGEMENT
  // ============================================================================

  /// Load all daily goals
  Future<List<DailyGoal>> loadDailyGoals() async {
    _debugService.debug('Loading daily goals...', source: 'SettingsService');
    final goalsJson = _prefs.prefs.getStringList('daily_goals');
    
    if (goalsJson == null || goalsJson.isEmpty) {
      _debugService.debug('No daily goals found in storage', source: 'SettingsService');
      return [];
    }

    try {
      // Try parsing as pipe-separated format (legacy)
      final goals = goalsJson.map((str) => DailyGoal.fromString(str)).toList();
      _debugService.info('Loaded ${goals.length} daily goals', source: 'SettingsService');
      return goals;
    } catch (e) {
      // If parsing fails, return empty list
      _debugService.error('Failed to parse daily goals: $e', source: 'SettingsService');
      return [];
    }
  }

  /// Save daily goals
  Future<void> saveDailyGoals(List<DailyGoal> goals) async {
    _debugService.info('Saving ${goals.length} daily goals', source: 'SettingsService');
    final goalsStrings = goals.map((goal) => goal.toStringFormat()).toList();
    await _prefs.prefs.setStringList('daily_goals', goalsStrings);
  }

  /// Reset all daily goals to incomplete
  Future<void> resetDailyGoals() async {
    _debugService.info('Resetting all daily goals to incomplete', source: 'SettingsService');
    final goals = await loadDailyGoals();
    for (final goal in goals) {
      goal.isCompleted = false;
    }
    await saveDailyGoals(goals);
  }

  /// Add a new daily goal
  Future<void> addDailyGoal(DailyGoal goal) async {
    _debugService.info('Adding new daily goal: ${goal.title}', source: 'SettingsService');
    final goals = await loadDailyGoals();
    goals.add(goal);
    await saveDailyGoals(goals);
  }

  /// Update an existing daily goal
  Future<void> updateDailyGoal(String goalId, DailyGoal updatedGoal) async {
    _debugService.info('Updating daily goal: ${updatedGoal.title} (ID: $goalId)', source: 'SettingsService');
    final goals = await loadDailyGoals();
    final index = goals.indexWhere((g) => g.id == goalId);
    
    if (index != -1) {
      goals[index] = updatedGoal;
      await saveDailyGoals(goals);
    } else {
      _debugService.warning('Goal ID not found for update: $goalId', source: 'SettingsService');
    }
  }

  /// Delete a daily goal
  Future<void> deleteDailyGoal(String goalId) async {
    _debugService.info('Deleting daily goal: $goalId', source: 'SettingsService');
    final goals = await loadDailyGoals();
    goals.removeWhere((g) => g.id == goalId);
    await saveDailyGoals(goals);
  }

  /// Toggle goal completion status
  Future<void> toggleGoalCompletion(String goalId) async {
    _debugService.debug('Toggling goal completion: $goalId', source: 'SettingsService');
    final goals = await loadDailyGoals();
    final goal = goals.firstWhere((g) => g.id == goalId);
    goal.toggle();
    await saveDailyGoals(goals);
  }

  // ============================================================================
  // SHORTCUTS MANAGEMENT
  // ============================================================================

  /// Load all shortcuts
  Future<List<Shortcut>> loadShortcuts() async {
    _debugService.debug('Loading shortcuts...', source: 'SettingsService');
    final shortcutsJson = _prefs.prefs.getStringList('page_shortcuts');
    
    if (shortcutsJson == null || shortcutsJson.isEmpty) {
      _debugService.debug('No shortcuts found - loading defaults', source: 'SettingsService');
      return _getDefaultShortcuts();
    }

    try {
      // Parse shortcuts from JSON strings
      final shortcuts = shortcutsJson.map((jsonStr) {
        final parts = jsonStr.split('|');
        if (parts.length < 6) {
          throw FormatException('Invalid shortcut format');
        }
        return Shortcut(
          id: parts[0],
          title: parts[1],
          description: parts[2],
          icon: IconHelper.fromCodePoint(int.parse(parts[3])),
          color: Color(int.parse(parts[4])),
          targetPage: parts[5],
        );
      }).toList();
      _debugService.info('Loaded ${shortcuts.length} shortcuts', source: 'SettingsService');
      return shortcuts;
    } catch (e) {
      _debugService.error('Failed to parse shortcuts: $e', source: 'SettingsService');
      return _getDefaultShortcuts();
    }
  }

  /// Save shortcuts
  Future<void> saveShortcuts(List<Shortcut> shortcuts) async {
    _debugService.info('Saving ${shortcuts.length} shortcuts', source: 'SettingsService');
    final shortcutsStrings = shortcuts.map((shortcut) {
      return '${shortcut.id}|${shortcut.title}|${shortcut.description}|'
          '${shortcut.icon.codePoint}|${shortcut.color.toARGB32()}|${shortcut.targetPage}';
    }).toList();
    
    await _prefs.prefs.setStringList('page_shortcuts', shortcutsStrings);
  }

  /// Add a new shortcut
  Future<void> addShortcut(Shortcut shortcut) async {
    _debugService.info('Adding new shortcut: ${shortcut.title}', source: 'SettingsService');
    final shortcuts = await loadShortcuts();
    shortcuts.add(shortcut);
    await saveShortcuts(shortcuts);
  }

  /// Update an existing shortcut
  Future<void> updateShortcut(String shortcutId, Shortcut updatedShortcut) async {
    _debugService.info('Updating shortcut: ${updatedShortcut.title} (ID: $shortcutId)', source: 'SettingsService');
    final shortcuts = await loadShortcuts();
    final index = shortcuts.indexWhere((s) => s.id == shortcutId);
    
    if (index != -1) {
      shortcuts[index] = updatedShortcut;
      await saveShortcuts(shortcuts);
    }
  }

  /// Delete a shortcut
  Future<void> deleteShortcut(String shortcutId) async {
    final shortcuts = await loadShortcuts();
    shortcuts.removeWhere((s) => s.id == shortcutId);
    await saveShortcuts(shortcuts);
  }

  /// Reset shortcuts to defaults
  Future<void> resetShortcutsToDefaults() async {
    final defaults = _getDefaultShortcuts();
    await saveShortcuts(defaults);
  }

  /// Get default shortcuts
  List<Shortcut> _getDefaultShortcuts() {
    return [
      Shortcut(
        id: '1',
        title: 'Daily Goals',
        description: 'Track your daily tasks',
        icon: Icons.check_circle,
        color: const Color(0xFF4CAF50), // Green
        targetPage: '/daily-goals',
      ),
      Shortcut(
        id: '2',
        title: 'Link Manager',
        description: 'Manage saved links',
        icon: Icons.link,
        color: const Color(0xFF2196F3), // Blue
        targetPage: '/link-manager',
      ),
      Shortcut(
        id: '3',
        title: 'Notes',
        description: 'Create and edit notes',
        icon: Icons.edit_document,
        color: const Color(0xFFFFC107), // Amber
        targetPage: '/markdown-editor',
      ),
      Shortcut(
        id: '4',
        title: 'File Receiver',
        description: 'Manage received files',
        icon: Icons.folder_shared,
        color: const Color(0xFF9C27B0), // Purple
        targetPage: '/file-receiver',
      ),
    ];
  }

  // ============================================================================
  // APP VERSION & INFO
  // ============================================================================

  /// Get app version (hardcoded to match pubspec.yaml)
  /// Update this value when updating the version in pubspec.yaml
  String getAppVersion() {
    return '1.0.0';
  }

  /// Get app build number (hardcoded to match pubspec.yaml)
  /// Update this value when updating the build number in pubspec.yaml
  String getBuildNumber() {
    return '1';
  }
}
