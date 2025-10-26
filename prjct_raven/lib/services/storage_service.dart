import 'dart:convert';
import '../models/daily_goal.dart';
import '../models/shortcut.dart';
import '../models/saved_link.dart';
import '../models/email_template.dart';
import '../models/markdown_file.dart';
import 'preferences_service.dart';

/// Service for managing app data storage (goals, shortcuts, links, etc.)
/// Uses PreferencesService as the underlying storage mechanism
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final PreferencesService _prefs = PreferencesService();

  // Storage keys
  static const String _keyDailyGoals = 'daily_goals';
  static const String _keyShortcuts = 'page_shortcuts';
  static const String _keySavedLinks = 'saved_links';
  static const String _keyEmailTemplates = 'email_templates';
  static const String _keyMarkdownFilePrefix = 'markdown_file_';
  static const String _keyLastOpenedMarkdown = 'last_opened_markdown_file';

  // ============================================================================
  // DAILY GOALS
  // ============================================================================

  /// Get all daily goals
  List<DailyGoal> getDailyGoals() {
    final goalsData = _prefs.prefs.getStringList(_keyDailyGoals);
    if (goalsData == null) return [];

    return goalsData.map((str) {
      try {
        return DailyGoal.fromString(str);
      } catch (e) {
        return null;
      }
    }).whereType<DailyGoal>().toList();
  }

  /// Save daily goals
  Future<void> saveDailyGoals(List<DailyGoal> goals) async {
    final goalsData = goals.map((goal) => goal.toStringFormat()).toList();
    await _prefs.prefs.setStringList(_keyDailyGoals, goalsData);
  }

  /// Add a daily goal
  Future<void> addDailyGoal(DailyGoal goal) async {
    final goals = getDailyGoals();
    goals.add(goal);
    await saveDailyGoals(goals);
  }

  /// Update a daily goal
  Future<void> updateDailyGoal(DailyGoal goal) async {
    final goals = getDailyGoals();
    final index = goals.indexWhere((g) => g.id == goal.id);
    if (index != -1) {
      goals[index] = goal;
      await saveDailyGoals(goals);
    }
  }

  /// Delete a daily goal
  Future<void> deleteDailyGoal(String id) async {
    final goals = getDailyGoals();
    goals.removeWhere((g) => g.id == id);
    await saveDailyGoals(goals);
  }

  /// Reset all daily goals to incomplete
  Future<void> resetDailyGoals() async {
    final goals = getDailyGoals();
    for (var goal in goals) {
      goal.isCompleted = false;
    }
    await saveDailyGoals(goals);
  }

  // ============================================================================
  // SHORTCUTS
  // ============================================================================

  /// Get all shortcuts
  List<Shortcut> getShortcuts() {
    final shortcutsData = _prefs.prefs.getStringList(_keyShortcuts);
    if (shortcutsData == null) return [];

    return shortcutsData.map((jsonStr) {
      try {
        return Shortcut.fromJson(json.decode(jsonStr));
      } catch (e) {
        return null;
      }
    }).whereType<Shortcut>().toList();
  }

  /// Save shortcuts
  Future<void> saveShortcuts(List<Shortcut> shortcuts) async {
    final shortcutsData = shortcuts.map((s) => json.encode(s.toJson())).toList();
    await _prefs.prefs.setStringList(_keyShortcuts, shortcutsData);
  }

  /// Add a shortcut
  Future<void> addShortcut(Shortcut shortcut) async {
    final shortcuts = getShortcuts();
    shortcuts.add(shortcut);
    await saveShortcuts(shortcuts);
  }

  /// Update a shortcut
  Future<void> updateShortcut(Shortcut shortcut) async {
    final shortcuts = getShortcuts();
    final index = shortcuts.indexWhere((s) => s.id == shortcut.id);
    if (index != -1) {
      shortcuts[index] = shortcut;
      await saveShortcuts(shortcuts);
    }
  }

  /// Delete a shortcut
  Future<void> deleteShortcut(String id) async {
    final shortcuts = getShortcuts();
    shortcuts.removeWhere((s) => s.id == id);
    await saveShortcuts(shortcuts);
  }

  // ============================================================================
  // SAVED LINKS
  // ============================================================================

  /// Get all saved links
  List<SavedLink> getSavedLinks() {
    final linksData = _prefs.prefs.getStringList(_keySavedLinks);
    if (linksData == null) return [];

    return linksData.map((jsonStr) {
      try {
        return SavedLink.fromJson(json.decode(jsonStr));
      } catch (e) {
        return null;
      }
    }).whereType<SavedLink>().toList();
  }

  /// Save links
  Future<void> saveSavedLinks(List<SavedLink> links) async {
    final linksData = links.map((l) => json.encode(l.toJson())).toList();
    await _prefs.prefs.setStringList(_keySavedLinks, linksData);
  }

  /// Add a saved link
  Future<void> addSavedLink(SavedLink link) async {
    final links = getSavedLinks();
    links.add(link);
    await saveSavedLinks(links);
  }

  /// Update a saved link
  Future<void> updateSavedLink(SavedLink link) async {
    final links = getSavedLinks();
    final index = links.indexWhere((l) => l.id == link.id);
    if (index != -1) {
      links[index] = link;
      await saveSavedLinks(links);
    }
  }

  /// Delete a saved link
  Future<void> deleteSavedLink(String id) async {
    final links = getSavedLinks();
    links.removeWhere((l) => l.id == id);
    await saveSavedLinks(links);
  }

  // ============================================================================
  // EMAIL TEMPLATES
  // ============================================================================

  /// Get all email templates
  List<EmailTemplate> getEmailTemplates() {
    final templatesData = _prefs.prefs.getStringList(_keyEmailTemplates);
    if (templatesData == null) return [];

    return templatesData.map((jsonStr) {
      try {
        return EmailTemplate.fromJson(json.decode(jsonStr));
      } catch (e) {
        return null;
      }
    }).whereType<EmailTemplate>().toList();
  }

  /// Save email templates
  Future<void> saveEmailTemplates(List<EmailTemplate> templates) async {
    final templatesData = templates.map((t) => json.encode(t.toJson())).toList();
    await _prefs.prefs.setStringList(_keyEmailTemplates, templatesData);
  }

  /// Add an email template
  Future<void> addEmailTemplate(EmailTemplate template) async {
    final templates = getEmailTemplates();
    templates.add(template);
    await saveEmailTemplates(templates);
  }

  /// Update an email template
  Future<void> updateEmailTemplate(EmailTemplate template) async {
    final templates = getEmailTemplates();
    final index = templates.indexWhere((t) => t.id == template.id);
    if (index != -1) {
      templates[index] = template;
      await saveEmailTemplates(templates);
    }
  }

  /// Delete an email template
  Future<void> deleteEmailTemplate(String id) async {
    final templates = getEmailTemplates();
    templates.removeWhere((t) => t.id == id);
    await saveEmailTemplates(templates);
  }

  // ============================================================================
  // MARKDOWN FILES
  // ============================================================================

  /// Get all markdown file titles
  List<String> getMarkdownFileTitles() {
    final keys = _prefs.prefs.getKeys();
    return keys
        .where((key) => key.startsWith(_keyMarkdownFilePrefix))
        .map((key) => key.substring(_keyMarkdownFilePrefix.length))
        .toList();
  }

  /// Get a markdown file by title
  MarkdownFile? getMarkdownFile(String title) {
    final content = _prefs.prefs.getString('$_keyMarkdownFilePrefix$title');
    if (content == null) return null;

    return MarkdownFile(
      id: title, // Use title as ID for backwards compatibility
      title: title,
      content: content,
      lastModified: DateTime.now(), // Could be enhanced with actual timestamp
    );
  }

  /// Save a markdown file
  Future<void> saveMarkdownFile(MarkdownFile file) async {
    await _prefs.prefs.setString(
      '$_keyMarkdownFilePrefix${file.title}',
      file.content,
    );
  }

  /// Delete a markdown file
  Future<void> deleteMarkdownFile(String title) async {
    await _prefs.prefs.remove('$_keyMarkdownFilePrefix$title');
  }

  /// Rename a markdown file
  Future<void> renameMarkdownFile(String oldTitle, String newTitle) async {
    final file = getMarkdownFile(oldTitle);
    if (file != null) {
      await deleteMarkdownFile(oldTitle);
      await saveMarkdownFile(file.copyWith(title: newTitle));
    }
  }

  /// Get last opened markdown file
  String? getLastOpenedMarkdownFile() {
    return _prefs.prefs.getString(_keyLastOpenedMarkdown);
  }

  /// Set last opened markdown file
  Future<void> setLastOpenedMarkdownFile(String title) async {
    await _prefs.prefs.setString(_keyLastOpenedMarkdown, title);
  }

  // ============================================================================
  // UTILITY METHODS
  // ============================================================================

  /// Clear all data (for testing/debugging)
  Future<void> clearAll() async {
    await _prefs.clearAll();
  }
}
