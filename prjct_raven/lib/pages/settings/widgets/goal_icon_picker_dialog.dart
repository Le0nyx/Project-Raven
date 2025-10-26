import 'package:flutter/material.dart';
import '../../../config/app_icons.dart';

/// Goal Icon Picker Dialog with grid view
class GoalIconPickerDialog extends StatefulWidget {
  final IconData currentIcon;

  const GoalIconPickerDialog({
    super.key,
    required this.currentIcon,
  });

  @override
  State<GoalIconPickerDialog> createState() => _GoalIconPickerDialogState();
}

class _GoalIconPickerDialogState extends State<GoalIconPickerDialog> {
  late IconData selectedIcon;

  // Use centralized goal icon configuration
  final List<IconData> availableIcons = AppIcons.goalIcons;

  @override
  void initState() {
    super.initState();
    selectedIcon = widget.currentIcon;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 500,
        height: 600,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                const Text(
                  'Choose Goal Icon',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Selected icon preview
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Selected: '),
                  const SizedBox(width: 8),
                  Icon(selectedIcon, size: 32, color: Colors.blue),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Icon grid - simplified single list
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: availableIcons.length,
                itemBuilder: (context, index) {
                  final icon = availableIcons[index];
                  final isSelected = icon == selectedIcon;
                  
                  return InkWell(
                    onTap: () {
                      setState(() {
                        selectedIcon = icon;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.blue.withValues(alpha: 0.2)
                            : Colors.grey.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? Colors.blue
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: 24,
                        color: isSelected ? Colors.blue : Colors.grey[700],
                      ),
                    ),
                  );
                },
              ),
            ),
            
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, selectedIcon),
                  child: const Text('Select'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
