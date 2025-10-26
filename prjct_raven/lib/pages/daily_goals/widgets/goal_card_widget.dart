import 'package:flutter/material.dart';
import '../../../models/daily_goal.dart';
import '../../../config/app_icons.dart';

/// Widget for displaying individual goal card
class GoalCardWidget extends StatelessWidget {
  final DailyGoal goal;
  final VoidCallback onToggleComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const GoalCardWidget({
    super.key,
    required this.goal,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: goal.color.withValues(alpha: 0.2),
          child: Icon(
            goal.icon,
            color: goal.color,
          ),
        ),
        title: Text(
          goal.title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            decoration: goal.isCompleted ? TextDecoration.lineThrough : null,
            color: goal.isCompleted ? Colors.grey : Colors.white,
          ),
        ),
        subtitle: Text(
          goal.description,
          style: TextStyle(
            color: goal.isCompleted ? Colors.grey : Colors.grey[400],
            fontSize: 12,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                goal.isCompleted ? AppIcons.checkCircle : AppIcons.unchecked,
                color: goal.isCompleted ? Colors.green : Colors.grey,
              ),
              onPressed: onToggleComplete,
            ),
            PopupMenuButton<String>(
              icon: const Icon(AppIcons.moreVert, size: 20),
              onSelected: (String value) {
                if (value == 'edit') {
                  onEdit();
                } else if (value == 'delete') {
                  onDelete();
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(AppIcons.edit, size: 16),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(AppIcons.delete, size: 16, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
