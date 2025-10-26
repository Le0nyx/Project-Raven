import 'package:flutter/material.dart';
import '../../../models/daily_goal.dart';
import '../../../config/theme_config.dart';
import '../../../config/app_icons.dart';
import 'add_edit_goal_dialog.dart';

/// Goal Management Dialog Widget
class GoalManagementDialog extends StatefulWidget {
  final List<DailyGoal> goals;
  final Function(List<DailyGoal>) onGoalsUpdated;

  const GoalManagementDialog({
    super.key,
    required this.goals,
    required this.onGoalsUpdated,
  });

  @override
  State<GoalManagementDialog> createState() => _GoalManagementDialogState();
}

class _GoalManagementDialogState extends State<GoalManagementDialog> {
  List<DailyGoal> goals = [];

  @override
  void initState() {
    super.initState();
    goals = List.from(widget.goals);
  }

  void _saveGoals() {
    widget.onGoalsUpdated(goals);
  }

  void _addGoal() {
    showDialog(
      context: context,
      builder: (context) => AddEditGoalDialog(
        onGoalCreated: (goal) {
          setState(() {
            goals.add(goal);
          });
          _saveGoals();
        },
      ),
    );
  }

  void _editGoal(DailyGoal goal) {
    showDialog(
      context: context,
      builder: (context) => AddEditGoalDialog(
        existingGoal: goal,
        onGoalUpdated: (updatedGoal) {
          setState(() {
            final index = goals.indexWhere((g) => g.id == goal.id);
            if (index != -1) {
              goals[index] = updatedGoal;
            }
          });
          _saveGoals();
        },
      ),
    );
  }

  void _deleteGoal(DailyGoal goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ThemeConfig.cardBackgroundColor,
        title: const Text('Delete Goal', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to delete "${goal.title}"?',
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                goals.removeWhere((g) => g.id == goal.id);
              });
              _saveGoals();
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ThemeConfig.cardBackgroundColor,
      title: const Text(
        'Manage Daily Goals',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: Column(
          children: [
            // Add new goal button
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              child: ElevatedButton.icon(
                onPressed: _addGoal,
                icon: const Icon(AppIcons.add, color: Colors.white),
                label: const Text('Add New Goal', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            // Goals list
            Expanded(
              child: goals.isEmpty
                  ? const Center(
                      child: Text(
                        'No goals yet\nTap "Add New Goal" to get started!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        final goal = goals[index];
                        return Card(
                          color: Colors.grey[800],
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: goal.color.withValues(alpha: 0.3),
                              child: Icon(goal.icon, color: goal.color, size: 20),
                            ),
                            title: Text(
                              goal.title,
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                            ),
                            subtitle: Text(
                              goal.description,
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () => _editGoal(goal),
                                  icon: const Icon(AppIcons.edit, color: Colors.blue, size: 18),
                                ),
                                IconButton(
                                  onPressed: () => _deleteGoal(goal),
                                  icon: const Icon(AppIcons.delete, color: Colors.red, size: 18),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done', style: TextStyle(color: Colors.blueAccent)),
        ),
      ],
    );
  }
}
