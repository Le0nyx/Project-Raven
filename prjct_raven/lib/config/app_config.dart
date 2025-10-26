/// Application-wide configuration constants
class AppConfig {
  // Prevent instantiation
  AppConfig._();

  /// Application name
  static const String appName = 'Project Raven';

  /// Default starting page
  static const String defaultStartingPage = 'template';

  /// Shared preferences keys
  static const String prefKeyStartingPage = 'starting_page';
  static const String prefKeyPermissionsRequested = 'permissions_requested';
  static const String prefKeyPendingSharedFiles = 'pending_shared_files';
  static const String prefKeySharedFilesTimestamp = 'shared_files_timestamp';
  static const String prefKeyPendingSharedText = 'pending_shared_text';
  static const String prefKeySharedTextTimestamp = 'shared_text_timestamp';

  /// Legacy key aliases for backward compatibility
  static const String pendingSharedTextKey = prefKeyPendingSharedText;
  static const String sharedTextTimestampKey = prefKeySharedTextTimestamp;

  /// Page route names
  static const String routeSettings = '/settings';
  static const String routeMarkdown = '/markdown';
  static const String routeGoals = '/goals';
  static const String routeTemplate = '/template';
  static const String routeLinks = '/links';
  static const String routeFiles = '/files';
  static const String routeEmail = '/email';

  /// Page identifiers (for starting page selection)
  static const String pageIdTemplate = 'template';
  static const String pageIdMarkdown = 'markdown';
  static const String pageIdGoals = 'goals';
  static const String pageIdLinks = 'links';
  static const String pageIdFiles = 'files';
  static const String pageIdEmail = 'email';

  /// Sharing intent delay (milliseconds)
  static const int sharingIntentDelayMs = 500;

  /// Animation durations (milliseconds)
  static const int navigationTransitionDurationMs = 300;
}
