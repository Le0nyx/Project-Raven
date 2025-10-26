import 'package:flutter/material.dart';
import '../../../models/daily_goal.dart';
import '../../../config/theme_config.dart';
import '../../../config/app_icons.dart';
import 'goal_icon_picker_dialog.dart';

/// Add/Edit Goal Dialog
class AddEditGoalDialog extends StatefulWidget {
  final DailyGoal? existingGoal;
  final Function(DailyGoal)? onGoalCreated;
  final Function(DailyGoal)? onGoalUpdated;

  const AddEditGoalDialog({
    super.key,
    this.existingGoal,
    this.onGoalCreated,
    this.onGoalUpdated,
  });

  @override
  State<AddEditGoalDialog> createState() => _AddEditGoalDialogState();
}

class _AddEditGoalDialogState extends State<AddEditGoalDialog> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late IconData selectedIcon;
  late Color selectedColor;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.existingGoal?.title ?? '');
    descriptionController = TextEditingController(text: widget.existingGoal?.description ?? '');
    selectedIcon = widget.existingGoal?.icon ?? AppIcons.star;
    selectedColor = widget.existingGoal?.color ?? Colors.blue;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _saveGoal() {
    if (titleController.text.trim().isEmpty) return;

    final goal = DailyGoal(
      id: widget.existingGoal?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      icon: selectedIcon,
      color: selectedColor,
    );

    if (widget.existingGoal != null) {
      widget.onGoalUpdated?.call(goal);
    } else {
      widget.onGoalCreated?.call(goal);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ThemeConfig.cardBackgroundColor,
      title: Text(
        widget.existingGoal != null ? 'Edit Goal' : 'Add New Goal',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Goal Title',
                hintText: 'Enter goal title...',
                hintStyle: TextStyle(color: Colors.grey),
                labelStyle: TextStyle(color: Colors.grey),
                filled: false,
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Enter description...',
                hintStyle: TextStyle(color: Colors.grey),
                labelStyle: TextStyle(color: Colors.grey),
                filled: false,
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            // Icon selection
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Icon: ', style: TextStyle(color: Colors.white)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final selectedIconData = await showDialog<IconData>(
                      context: context,
                      builder: (context) => GoalIconPickerDialog(currentIcon: selectedIcon),
                    );
                    if (selectedIconData != null) {
                      setState(() {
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
                        Icon(selectedIcon, size: 24, color: Colors.white),
                        const SizedBox(width: 8),
                        const Text('Tap to choose icon', style: TextStyle(color: Colors.white)),
                        const SizedBox(width: 8),
                        const Icon(AppIcons.arrowDropDown, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Color selection
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Color: ', style: TextStyle(color: Colors.white)),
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
                        setState(() {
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
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
        TextButton(
          onPressed: _saveGoal,
          child: Text(
            widget.existingGoal != null ? 'Update' : 'Add',
            style: const TextStyle(color: Colors.blue),
          ),
        ),
      ],
    );
  }
}
