import 'package:flutter/material.dart';
import '../../../config/app_icons.dart';
import 'page_shortcut.dart';
import 'add_edit_shortcut_dialog.dart';

/// Shortcuts Management Dialog
class ShortcutManagementDialog extends StatefulWidget {
  final List<PageShortcut> shortcuts;
  final Function(List<PageShortcut>) onShortcutsUpdated;

  const ShortcutManagementDialog({
    super.key,
    required this.shortcuts,
    required this.onShortcutsUpdated,
  });

  @override
  State<ShortcutManagementDialog> createState() => _ShortcutManagementDialogState();
}

class _ShortcutManagementDialogState extends State<ShortcutManagementDialog> {
  List<PageShortcut> shortcuts = [];

  @override
  void initState() {
    super.initState();
    shortcuts = List.from(widget.shortcuts);
  }

  void _addShortcut() {
    showDialog(
      context: context,
      builder: (context) => AddEditShortcutDialog(
        onShortcutCreated: (shortcut) {
          setState(() {
            shortcuts.add(shortcut);
          });
          // Immediately save the new shortcut
          widget.onShortcutsUpdated(shortcuts);
        },
      ),
    );
  }

  void _editShortcut(PageShortcut shortcut) {
    showDialog(
      context: context,
      builder: (context) => AddEditShortcutDialog(
        existingShortcut: shortcut,
        onShortcutUpdated: (updatedShortcut) {
          setState(() {
            final index = shortcuts.indexWhere((s) => s.id == shortcut.id);
            if (index != -1) {
              shortcuts[index] = updatedShortcut;
            }
          });
          // Immediately save the updated shortcuts
          widget.onShortcutsUpdated(shortcuts);
        },
      ),
    );
  }

  void _deleteShortcut(PageShortcut shortcut) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Shortcut'),
        content: Text('Are you sure you want to delete "${shortcut.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                shortcuts.removeWhere((s) => s.id == shortcut.id);
              });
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
      title: const Text('Manage Shortcuts'),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: Column(
          children: [
            Expanded(
              child: shortcuts.isEmpty
                  ? const Center(
                      child: Text(
                        'No shortcuts yet.\nTap + to add your first shortcut.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: shortcuts.length,
                      itemBuilder: (context, index) {
                        final shortcut = shortcuts[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: shortcut.color.withValues(alpha: 0.2),
                              child: Icon(shortcut.icon, color: shortcut.color, size: 20),
                            ),
                            title: Text(shortcut.title),
                            subtitle: Text(shortcut.route, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            trailing: PopupMenuButton(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _editShortcut(shortcut);
                                } else if (value == 'delete') {
                                  _deleteShortcut(shortcut);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(AppIcons.edit, size: 16),
                                      SizedBox(width: 8),
                                      Text('Edit'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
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
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _addShortcut,
          child: const Text('Add Shortcut'),
        ),
        TextButton(
          onPressed: () {
            widget.onShortcutsUpdated(shortcuts);
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
