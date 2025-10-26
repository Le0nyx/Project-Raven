import 'package:flutter/material.dart';
import '../../../config/theme_config.dart';
import '../daily_goals/daily_goals_page.dart';
import '../markdown_editor/markdown_editor_page.dart';
import '../link_manager/link_manager_page.dart';
import '../file_receiver/file_receiver_page.dart';
import '../email_template/email_template_page.dart';
import '../../../config/app_config.dart';

/// Navigation wrapper that adds a floating navigation button to all pages
class NavigationWrapper extends StatelessWidget {
  final Widget child;

  const NavigationWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.grey.withValues(alpha: ThemeConfig.fabOpacity),
        onPressed: () => _showNavigationMenu(context),
        child: const Icon(Icons.apps, color: ThemeConfig.textColor),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  /// Show navigation menu
  void _showNavigationMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            color: ThemeConfig.navigationItemBackground,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(ThemeConfig.bottomSheetBorderRadius),
              topRight: Radius.circular(ThemeConfig.bottomSheetBorderRadius),
            ),
          ),
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: ThemeConfig.handleBarWidth,
                  height: ThemeConfig.handleBarHeight,
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(ThemeConfig.handleBarBorderRadius),
                  ),
                ),
                const SizedBox(height: 20),

                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: ThemeConfig.iconBackgroundOpacity),
                        borderRadius: BorderRadius.circular(ThemeConfig.smallBorderRadius),
                      ),
                      child: const Icon(Icons.apps, color: Colors.blue, size: 24),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Navigate To',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ThemeConfig.textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Navigation items
                _buildNavItem(
                  context,
                  'Daily Goals',
                  'Track your progress',
                  Icons.today,
                  Colors.blue,
                  () => _navigateToPage(context, const DailyGoalsPage()),
                ),
                _buildNavItem(
                  context,
                  'Markdown Editor',
                  'Write and edit documents',
                  Icons.edit_note,
                  Colors.green,
                  () => _navigateToPage(context, const MarkdownEditorPage()),
                ),
                _buildNavItem(
                  context,
                  'Link Manager',
                  'Save and organize links',
                  Icons.link,
                  Colors.purple,
                  () => _navigateToPage(context, const LinkManagerPage()),
                ),
                _buildNavItem(
                  context,
                  'File Receiver',
                  'Receive and manage files',
                  Icons.folder_shared,
                  Colors.cyan,
                  () => _navigateToPage(context, const FileReceiverPage()),
                ),
                _buildNavItem(
                  context,
                  'Email Templates',
                  'Send emails with templates',
                  Icons.email,
                  Colors.pink,
                  () => _navigateToPage(context, const EmailTemplatePage()),
                ),
                _buildNavItem(
                  context,
                  'Settings',
                  'Customize your experience',
                  Icons.settings,
                  Colors.orange,
                  () => Navigator.pushNamed(context, AppConfig.routeSettings),
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Navigate to a page with navigation wrapper
  void _navigateToPage(BuildContext context, Widget page) {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            NavigationWrapper(child: page),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: Duration(
          milliseconds: AppConfig.navigationTransitionDurationMs,
        ),
      ),
    );
  }

  /// Build navigation item
  Widget _buildNavItem(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: ThemeConfig.navigationItemOpacity),
        borderRadius: BorderRadius.circular(ThemeConfig.cardBorderRadius),
        border: Border.all(
          color: Colors.grey.withValues(alpha: ThemeConfig.navigationItemBorderOpacity),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: ThemeConfig.iconBackgroundOpacity),
            borderRadius: BorderRadius.circular(ThemeConfig.smallBorderRadius),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: ThemeConfig.textColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 13,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: Colors.grey[500],
          size: 16,
        ),
        onTap: () {
          Navigator.pop(context);
          onTap();
        },
      ),
    );
  }
}
