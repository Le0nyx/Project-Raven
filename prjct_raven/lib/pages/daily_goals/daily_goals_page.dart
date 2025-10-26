import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/daily_goal.dart';
import '../../models/calendar_event.dart';
import '../../services/settings_service.dart';
import '../../services/preferences_service.dart';
import '../../services/debug_service.dart';
import '../../services/in_app_calendar_service.dart';
import '../../config/app_icons.dart';
import '../../utils/icon_helper.dart';
import 'widgets/goal_icon_picker_dialog.dart';
import 'widgets/goal_card_widget.dart';
import 'widgets/shortcuts_section_widget.dart';

/// Daily Goals page for tracking daily activities and shortcuts
class DailyGoalsPage extends StatefulWidget {
  const DailyGoalsPage({super.key});

  @override
  State<DailyGoalsPage> createState() => _DailyGoalsPageState();
}

class _DailyGoalsPageState extends State<DailyGoalsPage> {
  // ============================================================================
  // STATE VARIABLES
  // ============================================================================
  
  List<DailyGoal> _dailyGoals = [];
  List<PageShortcut> _shortcuts = [];
  List<CalendarEvent> _upcomingEvents = [];
  bool _isLoading = true;

  /// Debug service instance
  final DebugService _debugService = DebugService();
  
  /// Calendar service instance
  final InAppCalendarService _calendarService = InAppCalendarService();

  // ============================================================================
  // LIFECYCLE METHODS
  // ============================================================================
  
  @override
  void initState() {
    super.initState();
    _debugService.info('DailyGoalsPage initialized', source: 'DailyGoalsPage');
    _loadDailyGoals();
    _loadShortcuts();
    _loadUpcomingEvents();
  }

  // ============================================================================
  // DATA MANAGEMENT
  // ============================================================================
  
  /// Load daily goals from shared preferences
  Future<void> _loadDailyGoals() async {
    try {
      _debugService.debug('Loading daily goals...', source: 'DailyGoalsPage');
      setState(() {
        _isLoading = true;
      });

      final settingsService = SettingsService();
      // Load goals using SettingsService
      List<DailyGoal> goals = await settingsService.loadDailyGoals();
      _debugService.debug('Loaded ${goals.length} goals from storage', source: 'DailyGoalsPage');
      
      // Check if it's a new day and reset goals if needed
      final prefs = PreferencesService();
      final lastResetDate = prefs.getString('last_goals_reset_date');
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final isNewDay = lastResetDate != today;
      
      if (goals.isNotEmpty) {
        // Reset completion status if it's a new day
        if (isNewDay) {
          _debugService.info('New day detected - resetting goal completion status', source: 'DailyGoalsPage');
          for (var goal in goals) {
            goal.isCompleted = false;
          }
          await prefs.setString('last_goals_reset_date', today);
          await settingsService.saveDailyGoals(goals);
        }
        
        setState(() {
          _dailyGoals = goals;
          _isLoading = false;
        });
        _debugService.info('Successfully loaded ${goals.length} daily goals', source: 'DailyGoalsPage');
      } else {
        // Load default goals
        _debugService.info('No saved goals found - loading defaults', source: 'DailyGoalsPage');
        setState(() {
          _dailyGoals = _getDefaultGoals();
          _isLoading = false;
        });
        await prefs.setString('last_goals_reset_date', today);
        await settingsService.saveDailyGoals(_dailyGoals);
      }
    } catch (e) {
      // If loading fails, show default goals
      _debugService.error('Failed to load daily goals: $e', source: 'DailyGoalsPage');
      if (mounted) {
        setState(() {
          _dailyGoals = _getDefaultGoals();
          _isLoading = false;
        });
      }
    }
  }

  /// Save daily goals to shared preferences
  Future<void> _saveDailyGoals() async {
    await SettingsService().saveDailyGoals(_dailyGoals);
  }

  /// Load shortcuts from shared preferences
  Future<void> _loadShortcuts() async {
    final prefs = PreferencesService();
    final shortcutsJson = prefs.getStringList('page_shortcuts');
    
    if (shortcutsJson != null && shortcutsJson.isNotEmpty) {
      setState(() {
        _shortcuts = shortcutsJson.map((shortcutStr) {
          final parts = shortcutStr.split('|');
          if (parts.length >= 6) {
            return PageShortcut(
              id: parts[0],
              title: parts[1],
              description: parts[2],
              icon: IconHelper.fromCodePoint(int.parse(parts[3])),
              color: Color(int.parse(parts[4])),
              route: parts[5],
            );
          }
          return null;
        }).where((shortcut) => shortcut != null).cast<PageShortcut>().toList();
      });
    } else {
      // Load default shortcuts
      setState(() {
        _shortcuts = _getDefaultShortcuts();
      });
      _saveShortcuts();
    }
  }

  /// Save shortcuts to shared preferences
  Future<void> _saveShortcuts() async {
    final prefs = PreferencesService();
    final shortcutsJson = _shortcuts.map((shortcut) {
      return '${shortcut.id}|${shortcut.title}|${shortcut.description}|${shortcut.icon.codePoint}|${shortcut.color.toARGB32()}|${shortcut.route}';
    }).toList();
    await prefs.setStringList('page_shortcuts', shortcutsJson);
  }

  /// Load upcoming calendar events
  Future<void> _loadUpcomingEvents() async {
    try {
      _debugService.debug('Loading upcoming events...', source: 'DailyGoalsPage');
      final events = await _calendarService.getUpcomingEvents(days: 30);
      // Sort events by date/time (chronological order)
      events.sort((a, b) => a.fullDateTime.compareTo(b.fullDateTime));
      setState(() {
        _upcomingEvents = events;
      });
      _debugService.info('Loaded ${events.length} upcoming events', source: 'DailyGoalsPage');
    } catch (e) {
      _debugService.error('Failed to load upcoming events: $e', source: 'DailyGoalsPage');
      setState(() {
        _upcomingEvents = [];
      });
    }
  }

  /// Get default shortcuts
  List<PageShortcut> _getDefaultShortcuts() {
    return [
      PageShortcut(
        id: 'markdown',
        title: 'Markdown Editor',
        description: 'Write and edit documents',
        icon: AppIcons.markdownEditor,
        color: Colors.blue,
        route: '/markdown',
      ),
      PageShortcut(
        id: 'links',
        title: 'Link Manager',
        description: 'Save and organize links',
        icon: AppIcons.linkManager,
        color: Colors.purple,
        route: '/links',
      ),
      PageShortcut(
        id: 'files',
        title: 'File Receiver',
        description: 'Manage received files',
        icon: AppIcons.fileReceiver,
        color: Colors.cyan,
        route: '/files',
      ),
      PageShortcut(
        id: 'settings',
        title: 'Settings',
        description: 'App configuration',
        icon: AppIcons.settings,
        color: Colors.grey,
        route: '/settings',
      ),
    ];
  }

  /// Get default daily goals
  List<DailyGoal> _getDefaultGoals() {
    return [
      DailyGoal(
        id: 'gym',
        title: 'Gym Workout',
        description: 'Complete today\'s workout session',
        icon: AppIcons.fitnessCenter,
        color: Colors.red,
      ),
      DailyGoal(
        id: 'duolingo',
        title: 'Duolingo',
        description: 'Practice language learning',
        icon: AppIcons.translate,
        color: Colors.green,
      ),
      DailyGoal(
        id: 'reading',
        title: 'Reading',
        description: 'Read for 30 minutes',
        icon: AppIcons.book,
        color: Colors.blue,
      ),
      DailyGoal(
        id: 'meditation',
        title: 'Meditation',
        description: '10 minutes of mindfulness',
        icon: AppIcons.selfImprovement,
        color: Colors.purple,
      ),
    ];
  }

  /// Toggle goal completion status
  Future<void> _toggleGoalCompletion(String goalId) async {
    setState(() {
      final goalIndex = _dailyGoals.indexWhere((goal) => goal.id == goalId);
      if (goalIndex != -1) {
        _dailyGoals[goalIndex].isCompleted = !_dailyGoals[goalIndex].isCompleted;
      }
    });
    await _saveDailyGoals();
  }

  /// Calculate completion percentage
  double _getCompletionPercentage() {
    if (_dailyGoals.isEmpty) return 0.0;
    final completedCount = _dailyGoals.where((goal) => goal.isCompleted).length;
    return completedCount / _dailyGoals.length;
  }

  @override
  void dispose() {
    super.dispose();
  }

  // ============================================================================
  // GOAL MANAGEMENT METHODS
  // ============================================================================
  
  /// Add a new goal
  void _addNewGoal() {
    showDialog(
      context: context,
      builder: (context) {
        String title = '';
        String description = '';
        IconData selectedIcon = AppIcons.star;
        Color selectedColor = Colors.blue;
        
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add New Goal'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      onChanged: (value) => title = value,
                      decoration: const InputDecoration(
                        labelText: 'Goal Title',
                        hintText: 'Enter goal title...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (value) => description = value,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Enter description...',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    // Icon picker
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Icon: '),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () async {
                            final selectedIconData = await showDialog<IconData>(
                              context: context,
                              builder: (context) => GoalIconPickerDialog(currentIcon: selectedIcon),
                            );
                            if (selectedIconData != null) {
                              setDialogState(() {
                                selectedIcon = selectedIconData;
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(selectedIcon, size: 24),
                                const SizedBox(width: 8),
                                const Text('Tap to choose icon'),
                                const SizedBox(width: 8),
                                const Icon(AppIcons.arrowDropDown),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Color: '),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: ['blue', 'green', 'orange', 'purple', 'red', 'teal'].map((colorName) {
                            final colors = {
                              'blue': Colors.blue,
                              'green': Colors.green,
                              'orange': Colors.orange,
                              'purple': Colors.purple,
                              'red': Colors.red,
                              'teal': Colors.teal,
                            };
                            final color = colors[colorName]!;
                            return GestureDetector(
                              onTap: () {
                                setDialogState(() {
                                  selectedColor = color;
                                });
                              },
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: selectedColor == color
                                      ? Border.all(color: Colors.white, width: 3)
                                      : null,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    if (title.isNotEmpty) {
                      final newGoal = DailyGoal(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: title,
                        description: description,
                        icon: selectedIcon,
                        color: selectedColor,
                      );
                      setState(() {
                        _dailyGoals.add(newGoal);
                      });
                      _saveDailyGoals();
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  
  /// Edit an existing goal
  void _editGoal(DailyGoal goal) {
    showDialog(
      context: context,
      builder: (context) {
        String title = goal.title;
        String description = goal.description;
        IconData selectedIcon = goal.icon;
        Color selectedColor = goal.color;
        
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Goal'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      initialValue: title,
                      onChanged: (value) => title = value,
                      decoration: const InputDecoration(
                        labelText: 'Goal Title',
                        hintText: 'Enter goal title...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: description,
                      onChanged: (value) => description = value,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Enter description...',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    // Icon picker
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Icon: '),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () async {
                            final selectedIconData = await showDialog<IconData>(
                              context: context,
                              builder: (context) => GoalIconPickerDialog(currentIcon: selectedIcon),
                            );
                            if (selectedIconData != null) {
                              setDialogState(() {
                                selectedIcon = selectedIconData;
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(selectedIcon, size: 24),
                                const SizedBox(width: 8),
                                const Text('Tap to choose icon'),
                                const SizedBox(width: 8),
                                const Icon(AppIcons.arrowDropDown),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Color: '),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: ['blue', 'green', 'orange', 'purple', 'red', 'teal'].map((colorName) {
                            final colors = {
                              'blue': Colors.blue,
                              'green': Colors.green,
                              'orange': Colors.orange,
                              'purple': Colors.purple,
                              'red': Colors.red,
                              'teal': Colors.teal,
                            };
                            final color = colors[colorName]!;
                            return GestureDetector(
                              onTap: () {
                                setDialogState(() {
                                  selectedColor = color;
                                });
                              },
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: selectedColor == color
                                      ? Border.all(color: Colors.white, width: 3)
                                      : null,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    if (title.isNotEmpty) {
                      setState(() {
                        final index = _dailyGoals.indexOf(goal);
                        if (index != -1) {
                          _dailyGoals[index] = DailyGoal(
                            id: goal.id,
                            title: title,
                            description: description,
                            icon: selectedIcon,
                            color: selectedColor,
                            isCompleted: goal.isCompleted,
                          );
                        }
                      });
                      _saveDailyGoals();
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  
  /// Delete a goal
  void _deleteGoal(DailyGoal goal) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Goal'),
          content: Text('Are you sure you want to delete "${goal.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _dailyGoals.remove(goal);
                });
                _saveDailyGoals();
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================================
  // EVENT MANAGEMENT METHODS
  // ============================================================================

  /// Show event creation dialog
  void _showAddEventDialog() {
    String title = '';
    DateTime selectedDate = DateTime.now();
    TimeOfDay? selectedTime;
    Color selectedColor = Colors.blue;
    RecurrenceType recurrenceType = RecurrenceType.none;
    DateTime? recurrenceEndDate;
    NotificationTiming notificationTiming = NotificationTiming.day1;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Event'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Event Title',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => title = value,
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Date'),
                      subtitle: Text(DateFormat('MMM dd, yyyy').format(selectedDate)),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setDialogState(() => selectedDate = date);
                        }
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.access_time),
                      title: const Text('Time (Optional)'),
                      subtitle: Text(selectedTime?.format(context) ?? 'All day'),
                      trailing: selectedTime != null
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => setDialogState(() => selectedTime = null),
                            )
                          : null,
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: selectedTime ?? TimeOfDay.now(),
                        );
                        if (time != null) {
                          setDialogState(() => selectedTime = time);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    // Notification Timing Dropdown
                    DropdownButtonFormField<NotificationTiming>(
                      value: notificationTiming,
                      decoration: const InputDecoration(
                        labelText: 'Reminder',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.notifications_active),
                      ),
                      items: NotificationTiming.values.map((timing) {
                        return DropdownMenuItem(
                          value: timing,
                          child: Text(timing.label),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => notificationTiming = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    // Recurrence Type Dropdown
                    DropdownButtonFormField<RecurrenceType>(
                      value: recurrenceType,
                      decoration: const InputDecoration(
                        labelText: 'Repeat',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.repeat),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: RecurrenceType.none,
                          child: Text('Does not repeat'),
                        ),
                        DropdownMenuItem(
                          value: RecurrenceType.daily,
                          child: Text('Daily'),
                        ),
                        DropdownMenuItem(
                          value: RecurrenceType.weekly,
                          child: Text('Weekly'),
                        ),
                        DropdownMenuItem(
                          value: RecurrenceType.monthly,
                          child: Text('Monthly'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => recurrenceType = value);
                        }
                      },
                    ),
                    // Show end date option if recurring
                    if (recurrenceType != RecurrenceType.none) ...[
                      const SizedBox(height: 16),
                      ListTile(
                        leading: const Icon(Icons.event_busy),
                        title: const Text('End Date (Optional)'),
                        subtitle: Text(
                          recurrenceEndDate != null
                              ? DateFormat('MMM dd, yyyy').format(recurrenceEndDate!)
                              : 'Never',
                        ),
                        trailing: recurrenceEndDate != null
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () => setDialogState(() => recurrenceEndDate = null),
                              )
                            : null,
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: recurrenceEndDate ?? selectedDate.add(const Duration(days: 30)),
                            firstDate: selectedDate.add(const Duration(days: 1)),
                            lastDate: DateTime.now().add(const Duration(days: 730)), // 2 years
                          );
                          if (date != null) {
                            setDialogState(() => recurrenceEndDate = date);
                          }
                        },
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Text('Event Color'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        Colors.blue,
                        Colors.green,
                        Colors.red,
                        Colors.orange,
                        Colors.purple,
                        Colors.teal,
                        Colors.pink,
                        Colors.amber,
                      ].map((color) {
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedColor = color),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: selectedColor == color
                                  ? Border.all(color: Colors.white, width: 3)
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () async {
                    if (title.trim().isNotEmpty) {
                      final navigator = Navigator.of(context);
                      final event = CalendarEvent(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: title.trim(),
                        date: selectedDate,
                        time: selectedTime,
                        color: selectedColor,
                        recurrenceType: recurrenceType,
                        recurrenceEndDate: recurrenceEndDate,
                        notificationTiming: notificationTiming,
                      );
                      await _calendarService.addEvent(event);
                      await _loadUpcomingEvents();
                      navigator.pop();
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Delete an event
  Future<void> _deleteEvent(CalendarEvent event) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Event'),
          content: Text('Are you sure you want to delete "${event.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await _calendarService.deleteEvent(event.id);
      await _loadUpcomingEvents();
    }
  }

  // ============================================================================
  // UI BUILD METHOD
  // ============================================================================
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ========================================================================
      // APP BAR
      // ========================================================================
      appBar: AppBar(
        title: const Text('Daily Goals'),
        actions: [
          IconButton(
            icon: const Icon(AppIcons.settings),
            onPressed: () async {
              await Navigator.pushNamed(context, '/settings');
              // Refresh data when returning from settings
              _loadDailyGoals();
            },
          ),
        ],
      ),
      
      // ========================================================================
      // MAIN CONTENT
      // ========================================================================
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Main scrollable content
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadDailyGoals,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                    // ============================================================
                    // PROGRESS SECTION
                    // ============================================================
                    _buildProgressSection(),
                    const SizedBox(height: 24),
                    
                    // ============================================================
                    // SHORTCUTS SECTION
                    // ============================================================
                    _buildShortcutsSection(),
                    const SizedBox(height: 24),
                    
                    // ============================================================
                    // UPCOMING EVENTS SECTION
                    // ============================================================
                    _buildEventsSection(),
                    const SizedBox(height: 24),
                    
                    // ============================================================
                    // GOALS SECTION
                    // ============================================================
                    const Text(
                      'Today\'s Goals',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Goals list
                    ..._dailyGoals.map((goal) => _buildGoalCard(goal)),
                    
                    const SizedBox(height: 100), // Space for FAB
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // ============================================================================
  // HELPER WIDGETS
  // ============================================================================

  /// Build progress section widget
  Widget _buildProgressSection() {
    final percentage = _getCompletionPercentage();
    final completedCount = _dailyGoals.where((goal) => goal.isCompleted).length;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Daily Goals Progress
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(AppIcons.dailyGoals, size: 20, color: Colors.grey),
                    const SizedBox(width: 8),
                    const Text(
                      'Today\'s Progress',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$completedCount/${_dailyGoals.length}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(AppIcons.add, size: 20),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: _addNewGoal,
                      tooltip: 'Add Goal',
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      '${(percentage * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 18,
                        color: percentage == 1.0 ? Colors.green : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (percentage == 1.0)
                      const Text(
                        ' 🎉',
                        style: TextStyle(fontSize: 18),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: percentage,
              backgroundColor: Colors.grey.withValues(alpha: 0.3),
              valueColor: AlwaysStoppedAnimation<Color>(
                percentage == 1.0 ? Colors.green : Colors.blue,
              ),
              minHeight: 8,
            ),
          ],
        ),
      ),
    );
  }

  /// Build individual goal card widget
  Widget _buildGoalCard(DailyGoal goal) {
    return GoalCardWidget(
      goal: goal,
      onToggleComplete: () => _toggleGoalCompletion(goal.id),
      onEdit: () => _editGoal(goal),
      onDelete: () => _deleteGoal(goal),
    );
  }

  /// Build shortcuts section widget
  Widget _buildShortcutsSection() {
    return ShortcutsSectionWidget(
      shortcuts: _shortcuts,
      onShortcutTap: _navigateToShortcut,
    );
  }

  /// Build events section widget
  Widget _buildEventsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.event, size: 20, color: Colors.grey),
                    const SizedBox(width: 8),
                    const Text(
                      'Upcoming Events',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${_upcomingEvents.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.add, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _showAddEventDialog,
                  tooltip: 'Add Event',
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_upcomingEvents.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_note,
                        size: 48,
                        color: Colors.grey.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No upcoming events',
                        style: TextStyle(
                          color: Colors.grey.withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap + to add an event',
                        style: TextStyle(
                          color: Colors.grey.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _upcomingEvents.length,
                  itemBuilder: (context, index) {
                    return _buildEventItem(_upcomingEvents[index]);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Build individual event item
  Widget _buildEventItem(CalendarEvent event) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: event.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: event.color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 50,
            decoration: BoxDecoration(
              color: event.color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        event.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    // Recurring event badge
                    if (event.isRecurring) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: event.color.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: event.color.withValues(alpha: 0.4),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.repeat,
                              size: 10,
                              color: event.color,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              event.recurrenceType.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: event.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: Colors.grey.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      event.formatDate(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.access_time,
                      size: 12,
                      color: Colors.grey.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      event.formatTime(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 12,
                      color: event.color.withValues(alpha: 0.8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      event.getTimeUntil(),
                      style: TextStyle(
                        fontSize: 12,
                        color: event.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                // Show recurrence info if recurring
                if (event.isRecurring) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.repeat,
                        size: 12,
                        color: Colors.grey.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        event.formatRecurrence(),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.withValues(alpha: 0.7),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: () => _deleteEvent(event),
            tooltip: 'Delete Event',
          ),
        ],
      ),
    );
  }

  /// Navigate to shortcut
  void _navigateToShortcut(PageShortcut shortcut) {
    Navigator.pushNamed(context, shortcut.route);
  }
}
