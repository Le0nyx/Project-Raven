import 'package:flutter/material.dart';

/// Model for page shortcuts (temporary - can be moved to models folder)
class PageShortcut {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String route;

  PageShortcut({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.route,
  });
}

/// Widget displaying horizontal scrollable shortcuts section
class ShortcutsSectionWidget extends StatelessWidget {
  final List<PageShortcut> shortcuts;
  final Function(PageShortcut) onShortcutTap;

  const ShortcutsSectionWidget({
    super.key,
    required this.shortcuts,
    required this.onShortcutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Shortcuts',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        
        // Horizontal scrollable shortcuts
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: shortcuts.length,
            itemBuilder: (context, index) {
              final shortcut = shortcuts[index];
              return Container(
                width: 110,
                margin: const EdgeInsets.only(right: 12),
                child: Card(
                  child: InkWell(
                    onTap: () => onShortcutTap(shortcut),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: shortcut.color.withValues(alpha: 0.2),
                            child: Icon(
                              shortcut.icon,
                              color: shortcut.color,
                              size: 18,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            shortcut.title,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
