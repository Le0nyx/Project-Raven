import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import 'debug_service.dart';

/// Service for managing app preferences
class PreferencesService {
  static final PreferencesService _instance = PreferencesService._internal();
  factory PreferencesService() => _instance;
  PreferencesService._internal();

  SharedPreferences? _prefs;
  final DebugService _debugService = DebugService();

  /// Initialize the preferences service
  Future<void> initialize() async {
    _debugService.info('Initializing PreferencesService...', source: 'PreferencesService');
    _prefs = await SharedPreferences.getInstance();
    _debugService.info('PreferencesService initialized successfully', source: 'PreferencesService');
  }

  /// Get SharedPreferences instance
  SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('PreferencesService not initialized. Call initialize() first.');
    }
    return _prefs!;
  }

  // ============================================================================
  // STARTING PAGE PREFERENCES
  // ============================================================================

  /// Get the starting page preference
  String getStartingPage() {
    return prefs.getString(AppConfig.prefKeyStartingPage) ?? AppConfig.defaultStartingPage;
  }

  /// Set the starting page preference
  Future<void> setStartingPage(String page) async {
    await prefs.setString(AppConfig.prefKeyStartingPage, page);
  }

  // ============================================================================
  // PERMISSIONS PREFERENCES
  // ============================================================================

  /// Check if permissions have been requested
  bool hasRequestedPermissions() {
    return prefs.getBool(AppConfig.prefKeyPermissionsRequested) ?? false;
  }

  /// Mark permissions as requested
  Future<void> markPermissionsRequested() async {
    await prefs.setBool(AppConfig.prefKeyPermissionsRequested, true);
  }

  /// Reset permissions requested flag (for testing/debugging)
  Future<void> resetPermissionsRequested() async {
    await prefs.setBool(AppConfig.prefKeyPermissionsRequested, false);
  }

  // ============================================================================
  // SHARED FILES PREFERENCES
  // ============================================================================

  /// Get pending shared files
  List<String>? getPendingSharedFiles() {
    return prefs.getStringList(AppConfig.prefKeyPendingSharedFiles);
  }

  /// Set pending shared files
  Future<void> setPendingSharedFiles(List<String> filePaths) async {
    await prefs.setStringList(AppConfig.prefKeyPendingSharedFiles, filePaths);
  }

  /// Get shared files timestamp
  int? getSharedFilesTimestamp() {
    return prefs.getInt(AppConfig.prefKeySharedFilesTimestamp);
  }

  /// Set shared files timestamp
  Future<void> setSharedFilesTimestamp(int timestamp) async {
    await prefs.setInt(AppConfig.prefKeySharedFilesTimestamp, timestamp);
  }

  /// Clear shared files data
  Future<void> clearSharedFilesData() async {
    await prefs.remove(AppConfig.prefKeyPendingSharedFiles);
    await prefs.remove(AppConfig.prefKeySharedFilesTimestamp);
  }

  // ============================================================================
  // SHARED TEXT PREFERENCES
  // ============================================================================

  /// Get pending shared text
  String? getPendingSharedText() {
    return prefs.getString(AppConfig.prefKeyPendingSharedText);
  }

  /// Set pending shared text
  Future<void> setPendingSharedText(String text) async {
    await prefs.setString(AppConfig.prefKeyPendingSharedText, text);
  }

  /// Get shared text timestamp
  int? getSharedTextTimestamp() {
    return prefs.getInt(AppConfig.prefKeySharedTextTimestamp);
  }

  /// Set shared text timestamp
  Future<void> setSharedTextTimestamp(int timestamp) async {
    await prefs.setInt(AppConfig.prefKeySharedTextTimestamp, timestamp);
  }

  /// Clear shared text data
  Future<void> clearSharedTextData() async {
    await prefs.remove(AppConfig.prefKeyPendingSharedText);
    await prefs.remove(AppConfig.prefKeySharedTextTimestamp);
  }

  // ============================================================================
  // GENERIC UTILITY METHODS
  // ============================================================================

  /// Generic getString method
  String? getString(String key) {
    final value = prefs.getString(key);
    _debugService.debug('Getting string: $key = ${value ?? "null"}', source: 'PreferencesService');
    return value;
  }

  /// Generic setString method
  Future<bool> setString(String key, String value) async {
    _debugService.debug('Setting string: $key = $value', source: 'PreferencesService');
    return await prefs.setString(key, value);
  }

  /// Generic getStringList method
  List<String>? getStringList(String key) {
    final value = prefs.getStringList(key);
    _debugService.debug('Getting string list: $key = ${value?.length ?? 0} items', source: 'PreferencesService');
    return value;
  }

  /// Generic setStringList method
  Future<bool> setStringList(String key, List<String> value) async {
    _debugService.debug('Setting string list: $key = ${value.length} items', source: 'PreferencesService');
    return await prefs.setStringList(key, value);
  }

  /// Generic getInt method
  int? getInt(String key) {
    final value = prefs.getInt(key);
    _debugService.debug('Getting int: $key = ${value ?? "null"}', source: 'PreferencesService');
    return value;
  }

  /// Generic getBool method
  bool? getBool(String key) {
    final value = prefs.getBool(key);
    _debugService.debug('Getting bool: $key = ${value ?? "null"}', source: 'PreferencesService');
    return value;
  }

  /// Generic setBool method
  Future<bool> setBool(String key, bool value) async {
    _debugService.debug('Setting bool: $key = $value', source: 'PreferencesService');
    return await prefs.setBool(key, value);
  }

  /// Generic remove method
  Future<bool> remove(String key) async {
    _debugService.debug('Removing key: $key', source: 'PreferencesService');
    return await prefs.remove(key);
  }

  // ============================================================================
  // UTILITY METHODS
  // ============================================================================

  /// Clear all preferences (for testing)
  Future<void> clearAll() async {
    _debugService.warning('Clearing all preferences!', source: 'PreferencesService');
    await prefs.clear();
  }
}
