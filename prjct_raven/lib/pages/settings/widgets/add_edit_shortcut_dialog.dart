import 'package:flutter/material.dart';
import '../../../config/app_icons.dart';
import 'page_shortcut.dart';
import 'icon_picker_dialog.dart';

/// Add/Edit Shortcut Dialog
class AddEditShortcutDialog extends StatefulWidget {
  final PageShortcut? existingShortcut;
  final Function(PageShortcut)? onShortcutCreated;
  final Function(PageShortcut)? onShortcutUpdated;

  const AddEditShortcutDialog({
    super.key,
    this.existingShortcut,
    this.onShortcutCreated,
    this.onShortcutUpdated,
  });

  @override
  State<AddEditShortcutDialog> createState() => _AddEditShortcutDialogState();
}

class _AddEditShortcutDialogState extends State<AddEditShortcutDialog> {
  late TextEditingController _titleController;
  late TextEditingController _routeController;
  IconData _selectedIcon = AppIcons.link;
  Color _selectedColor = Colors.blue;

  // Available page routes
  final List<Map<String, String>> _availableRoutes = [
    {'route': '/template', 'name': 'Template Page'},
    {'route': '/goals', 'name': 'Daily Goals'},
    {'route': '/markdown', 'name': 'Markdown Editor'},
    {'route': '/links', 'name': 'Link Manager'},
    {'route': '/files', 'name': 'File Receiver'},
    {'route': '/email', 'name': 'Email Templates'},
    {'route': '/settings', 'name': 'Settings'},
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existingShortcut?.title ?? '',
    );
    _routeController = TextEditingController(
      text: widget.existingShortcut?.route ?? '',
    );
    if (widget.existingShortcut != null) {
      _selectedIcon = widget.existingShortcut!.icon;
      _selectedColor = widget.existingShortcut!.color;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _routeController.dispose();
    super.dispose();
  }

  void _saveShortcut() {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    final shortcut = PageShortcut(
      id: widget.existingShortcut?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text,
      description: '', // Description is no longer used
      icon: _selectedIcon,
      color: _selectedColor,
      route: _routeController.text,
    );

    if (widget.existingShortcut != null) {
      widget.onShortcutUpdated?.call(shortcut);
    } else {
      widget.onShortcutCreated?.call(shortcut);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existingShortcut != null ? 'Edit Shortcut' : 'Add Shortcut'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Enter title...',
                hintStyle: TextStyle(color: Colors.grey),
                filled: false,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _routeController.text.isNotEmpty ? _routeController.text : null,
              decoration: const InputDecoration(
                labelText: 'Page Route',
                border: OutlineInputBorder(),
              ),
              items: _availableRoutes.map((route) {
                return DropdownMenuItem(
                  value: route['route'],
                  child: Text(route['name']!),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  _routeController.text = value;
                }
              },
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
                    final selectedIcon = await showDialog<IconData>(
                      context: context,
                      builder: (context) => IconPickerDialog(currentIcon: _selectedIcon),
                    );
                    if (selectedIcon != null) {
                      setState(() {
                        _selectedIcon = selectedIcon;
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
                        Icon(_selectedIcon, size: 24),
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
                  children: ['blue', 'green', 'orange', 'purple', 'red', 'teal', 'grey'].map((colorName) {
                    final colors = {
                      'blue': Colors.blue,
                      'green': Colors.green,
                      'orange': Colors.orange,
                      'purple': Colors.purple,
                      'red': Colors.red,
                      'teal': Colors.teal,
                      'grey': Colors.grey,
                    };
                    final color = colors[colorName]!;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedColor = color;
                        });
                      },
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: _selectedColor == color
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
          onPressed: _saveShortcut,
          child: Text(widget.existingShortcut != null ? 'Update' : 'Add'),
        ),
      ],
    );
  }
}
