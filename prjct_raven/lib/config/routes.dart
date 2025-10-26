import 'package:flutter/material.dart';
import '../pages/template/main_page_template.dart';
import '../pages/settings/settings_page.dart';
import '../pages/markdown_editor/markdown_editor_page.dart';
import '../pages/daily_goals/daily_goals_page.dart';
import '../pages/link_manager/link_manager_page.dart';
import '../pages/file_receiver/file_receiver_page.dart';
import '../pages/email_template/email_template_page.dart';
import '../pages/permissions/permissions_screen.dart';
import '../pages/debug/debug_console_page.dart';
import '../pages/main_widgets/navigation_wrapper.dart';
import '../config/app_config.dart';

/// Route configuration for the app
class AppRoutes {
  // Prevent instantiation
  AppRoutes._();

  /// Get the starting page widget based on the page identifier
  static Widget getStartingPage(String pageId) {
    switch (pageId) {
      case AppConfig.pageIdTemplate:
        return const MainPageTemplate();
      case AppConfig.pageIdMarkdown:
        return const MarkdownEditorPage();
      case AppConfig.pageIdGoals:
        return const DailyGoalsPage();
      case AppConfig.pageIdLinks:
        return const LinkManagerPage();
      case AppConfig.pageIdFiles:
        return const FileReceiverPage();
      case AppConfig.pageIdEmail:
        return const EmailTemplatePage();
      default:
        return const MainPageTemplate(); // Fallback to template
    }
  }

  /// Get the initial home widget (with permissions check if needed)
  static Widget getInitialHome({
    required String startingPageId,
    required bool checkPermissions,
  }) {
    final startingPage = getStartingPage(startingPageId);

    if (checkPermissions) {
      return PermissionsScreen(
        nextScreen: NavigationWrapper(child: startingPage),
      );
    }

    return NavigationWrapper(child: startingPage);
  }

  /// Get all route definitions for MaterialApp
  static Map<String, WidgetBuilder> getRoutes(
    BuildContext context,
    String currentStartingPage,
    Future<void> Function(String) onStartingPageChanged,
  ) {
    return {
      AppConfig.routeSettings: (context) => SettingsPage(
            currentStartingPage: currentStartingPage,
            onStartingPageChanged: onStartingPageChanged,
          ),
      AppConfig.routeMarkdown: (context) =>
          const NavigationWrapper(child: MarkdownEditorPage()),
      AppConfig.routeGoals: (context) =>
          const NavigationWrapper(child: DailyGoalsPage()),
      AppConfig.routeTemplate: (context) =>
          const NavigationWrapper(child: MainPageTemplate()),
      AppConfig.routeLinks: (context) =>
          const NavigationWrapper(child: LinkManagerPage()),
      AppConfig.routeFiles: (context) =>
          const NavigationWrapper(child: FileReceiverPage()),
      AppConfig.routeEmail: (context) =>
          const NavigationWrapper(child: EmailTemplatePage()),
      '/debug-console': (context) => const DebugConsolePage(),
    };
  }
}
