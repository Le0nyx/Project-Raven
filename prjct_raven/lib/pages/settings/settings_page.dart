import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../services/settings_service.dart';
import '../../services/debug_service.dart';
import '../../services/notification_service.dart';
import '../../models/shortcut.dart';
import '../../config/app_icons.dart';
import 'widgets/goal_management_dialog.dart';
import 'widgets/shortcut_management_dialog.dart';
import 'widgets/page_shortcut.dart';

class SettingsPage extends StatefulWidget {
  /// Current starting page selected by user
  final String currentStartingPage;
  
  /// Callback function to notify parent when starting page changes
  final Future<void> Function(String) onStartingPageChanged;

  const SettingsPage({
    super.key,
    required this.currentStartingPage,
    required this.onStartingPageChanged,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // ============================================================================
  // STATE VARIABLES & SERVICES
  // ============================================================================
  
  final SettingsService _settingsService = SettingsService();
  final DebugService _debugService = DebugService();
  
  late String _selectedStartingPage;
  bool _hasUnsavedChanges = false;
  bool _isSaving = false;
  
  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Convert Shortcut to PageShortcut
  PageShortcut _toPageShortcut(Shortcut shortcut) {
    return PageShortcut(
      id: shortcut.id,
      title: shortcut.title,
      description: shortcut.description,
      icon: shortcut.icon,
      color: shortcut.color,
      route: shortcut.targetPage,
    );
  }

  /// Convert PageShortcut to Shortcut
  Shortcut _fromPageShortcut(PageShortcut pageShortcut) {
    return Shortcut(
      id: pageShortcut.id,
      title: pageShortcut.title,
      description: pageShortcut.description,
      icon: pageShortcut.icon,
      color: pageShortcut.color,
      targetPage: pageShortcut.route,
    );
  }

  /// Show success message
  void _showSuccessMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Show error message
  void _showErrorMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }
  
  // ============================================================================
  // LIFECYCLE METHODS
  // ============================================================================
  
  @override
  void initState() {
    super.initState();
    _debugService.info('SettingsPage initialized', source: 'SettingsPage');
    // Initialize with the current starting page from parent
    _selectedStartingPage = widget.currentStartingPage;
    _debugService.debug('Current starting page: $_selectedStartingPage', source: 'SettingsPage');
  }

  @override
  void dispose() {
    _debugService.debug('SettingsPage disposed', source: 'SettingsPage');
    super.dispose();
  }

  // ============================================================================
  // SETTINGS METHODS
  // ============================================================================
  
  /// Handle page selection change
  void _onPageSelectionChanged(String? value) {
    if (value != null && value != _selectedStartingPage) {
      _debugService.info('Starting page changed: $value', source: 'SettingsPage');
      setState(() {
        _selectedStartingPage = value;
        _hasUnsavedChanges = true;
      });
    }
  }

  /// Show confirmation dialog for resetting daily goals
  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Daily Progress'),
        content: const Text('Are you sure you want to mark all daily goals as incomplete? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetDailyGoals();
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// Reset all daily goals to incomplete
  Future<void> _resetDailyGoals() async {
    try {
      await _settingsService.resetDailyGoals();
      _showSuccessMessage('Daily goals reset successfully!');
    } catch (e) {
      _showErrorMessage('Error resetting goals: $e');
    }
  }

  /// Save settings and provide user feedback
  Future<void> _saveSettings() async {
    _debugService.info('Saving settings...', source: 'SettingsPage');
    setState(() {
      _isSaving = true;
    });

    try {
      // Save the settings through the parent callback
      await widget.onStartingPageChanged(_selectedStartingPage);
      
      setState(() {
        _hasUnsavedChanges = false;
        _isSaving = false;
      });

      _debugService.info('Settings saved successfully', source: 'SettingsPage');
      _showSuccessMessage('Settings saved successfully!');
    } catch (error) {
      _debugService.error('Failed to save settings: $error', source: 'SettingsPage');
      setState(() {
        _isSaving = false;
      });

      _showErrorMessage('Failed to save settings: $error');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: Icon(AppIcons.back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      
      // ========================================================================
      // MAIN CONTENT
      // ========================================================================
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================================================================
            // STARTING PAGE SELECTION SECTION
            // ================================================================
            _buildSectionHeader('Starting Page', AppIcons.home),
            const SizedBox(height: 12),
            
            // Compact starting page options
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 300), // Set max height for scrolling
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Template page option
                        _buildCompactRadioTile(
                          'Template Page',
                          'First-time setup page',
                          AppIcons.templatePage,
                          'template',
                        ),
                        
                        // Daily goals page option
                        _buildCompactRadioTile(
                          'Daily Goals',
                          'Track daily activities',
                          AppIcons.dailyGoals,
                          'goals',
                        ),
                        
                        // Markdown editor page option
                        _buildCompactRadioTile(
                          'Markdown Editor',
                          'Write and edit documents',
                          AppIcons.markdownEditor,
                          'markdown',
                        ),
                        
                        // Link manager page option
                        _buildCompactRadioTile(
                          'Link Manager',
                          'Save and organize links',
                          AppIcons.link,
                          'links',
                        ),
                        
                        // File receiver page option
                        _buildCompactRadioTile(
                          'File Receiver',
                          'Manage received files',
                          AppIcons.fileReceiver,
                          'files',
                        ),
                        
                        // Email templates page option
                        _buildCompactRadioTile(
                          'Email Templates',
                          'Send emails with templates',
                          AppIcons.email,
                          'email',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // ================================================================
            // DAILY GOALS MANAGEMENT SECTION
            // ================================================================
            _buildSectionHeader('Daily Goals Management', AppIcons.trackChanges),
            const SizedBox(height: 12),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(AppIcons.addTask, color: Colors.grey),
                      title: const Text('Manage Goals'),
                      subtitle: const Text('Add, edit, or remove daily goals'),
                      trailing: const Icon(AppIcons.arrowForwardIos, size: 16),
                      contentPadding: EdgeInsets.zero,
                      onTap: () {
                        _showGoalManagementDialog();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(AppIcons.refresh, color: Colors.grey),
                      title: const Text('Reset Daily Progress'),
                      subtitle: const Text('Mark all goals as incomplete'),
                      trailing: const Icon(AppIcons.arrowForwardIos, size: 16),
                      contentPadding: EdgeInsets.zero,
                      onTap: () {
                        _showResetConfirmation();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(AppIcons.addLink, color: Colors.grey),
                      title: const Text('Manage Shortcuts'),
                      subtitle: const Text('Add, edit, or remove page shortcuts'),
                      trailing: const Icon(AppIcons.arrowForwardIos, size: 16),
                      contentPadding: EdgeInsets.zero,
                      onTap: () {
                        _showShortcutManagementDialog();
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // ================================================================
            // PERMISSIONS SECTION
            // ================================================================
            _buildSectionHeader('App Permissions', AppIcons.security),
            const SizedBox(height: 12),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(AppIcons.settings, color: Colors.blue),
                      title: const Text('Open App Permissions'),
                      subtitle: const Text('Manage all app permissions in system settings'),
                      trailing: const Icon(AppIcons.arrowForwardIos, size: 16),
                      contentPadding: EdgeInsets.zero,
                      onTap: () {
                        openAppSettings();
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // ================================================================
            // DEBUG & TESTING SECTION
            // ================================================================
            _buildSectionHeader('Debug & Testing', Icons.bug_report),
            const SizedBox(height: 12),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.notifications_active, color: Colors.green),
                      title: const Text('Test Notification'),
                      subtitle: const Text('Send a test notification immediately'),
                      trailing: const Icon(Icons.send, size: 16),
                      contentPadding: EdgeInsets.zero,
                      onTap: () async {
                        await _sendTestNotification();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.bug_report, color: Colors.purple),
                      title: const Text('Debug Console'),
                      subtitle: const Text('View detailed debug logs'),
                      trailing: const Icon(AppIcons.arrowForwardIos, size: 16),
                      contentPadding: EdgeInsets.zero,
                      onTap: () {
                        Navigator.pushNamed(context, '/debug-console');
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            // ================================================================
            // UNSAVED CHANGES INDICATOR
            // ================================================================
            const SizedBox(height: 24),
            
            // Unsaved changes indicator
            if (_hasUnsavedChanges)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12.0),
                margin: const EdgeInsets.only(bottom: 16.0),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
                ),
                child: const Row(
                  children: [
                    Icon(AppIcons.warningAmber, color: Colors.orange, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'You have unsaved changes',
                      style: TextStyle(color: Colors.orange, fontSize: 14),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      
      // ========================================================================
      // FLOATING ACTION BUTTON - SAVE SETTINGS
      // ========================================================================
      floatingActionButton: _hasUnsavedChanges
          ? FloatingActionButton.extended(
              onPressed: _isSaving ? null : _saveSettings,
              backgroundColor: _isSaving ? Colors.grey.withValues(alpha: 0.5) : Colors.grey,
              foregroundColor: Colors.black,
              icon: _isSaving 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                      ),
                    )
                  : const Icon(AppIcons.save),
              label: Text(_isSaving ? 'Saving...' : 'Save'),
            )
          : null,
    );
  }

  // ============================================================================
  // HELPER WIDGETS
  // ============================================================================
  
  /// Build a section header with icon and title
  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  /// Build a compact radio tile for starting page selection
  Widget _buildCompactRadioTile(String title, String subtitle, IconData icon, String value) {
    final isSelected = _selectedStartingPage == value;
    
    return InkWell(
      onTap: () => _onPageSelectionChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
        child: Row(
          children: [
            Radio<String>(
              value: value,
              groupValue: _selectedStartingPage,
              onChanged: _onPageSelectionChanged,
              activeColor: Colors.grey,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 8),
            Icon(
              icon,
              color: isSelected ? Colors.grey : Colors.grey.withValues(alpha: 0.6),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : Colors.grey,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Show shortcuts management dialog
  void _showShortcutManagementDialog() async {
    if (!mounted) return;
    final currentContext = context;  // Capture context before async
    
    // Load shortcuts using SettingsService
    final shortcuts = await _settingsService.loadShortcuts();
    final pageShortcuts = shortcuts.map(_toPageShortcut).toList();
    
    if (!currentContext.mounted) return;
    
    // ignore: use_build_context_synchronously
    showDialog(
      context: currentContext,
      builder: (dialogContext) => ShortcutManagementDialog(
        shortcuts: pageShortcuts,
        onShortcutsUpdated: (updatedShortcuts) async {
          final shortcuts = updatedShortcuts.map(_fromPageShortcut).toList();
          await _settingsService.saveShortcuts(shortcuts);
          _showSuccessMessage('Shortcuts updated successfully!');
        },
      ),
    );
  }

  /// Show goal management dialog
  void _showGoalManagementDialog() async {
    if (!mounted) return;
    final currentContext = context;  // Capture context before async
    
    // Load goals using SettingsService
    final goals = await _settingsService.loadDailyGoals();
    
    if (!currentContext.mounted) return;
    
    // ignore: use_build_context_synchronously
    showDialog(
      context: currentContext,
      builder: (dialogContext) => GoalManagementDialog(
        goals: goals,
        onGoalsUpdated: (updatedGoals) async {
          await _settingsService.saveDailyGoals(updatedGoals);
          _showSuccessMessage('Goals updated successfully');
        },
      ),
    );
  }

  /// Send test notification
  Future<void> _sendTestNotification() async {
    try {
      final notificationService = NotificationService();
      await notificationService.showTestNotification();
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Test notification sent!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to send notification: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}






