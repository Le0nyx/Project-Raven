import 'package:flutter/material.dart';

/// Helper class for managing icons with codePoint serialization
class IconHelper {
  /// Map of commonly used icon codepoints to their const IconData
  /// This allows tree-shaking to work properly while supporting serialization
  static final Map<int, IconData> _iconMap = {
    // Common icons
    0xe047: Icons.star,
    0xe838: Icons.fitness_center,
    0xe0be: Icons.book,
    0xe8f9: Icons.work,
    0xe3b8: Icons.brush,
    0xe8b5: Icons.access_time,
    0xe5ca: Icons.check_circle,
    0xe56c: Icons.restaurant,
    0xef63: Icons.attach_money,
    0xe88a: Icons.home,
    0xe0ca: Icons.people,
    0xe63c: Icons.flight,
    0xe55d: Icons.nature,
    0xea5b: Icons.self_improvement,
    0xe30a: Icons.computer,
    0xe405: Icons.movie,
    0xe8cc: Icons.shopping_cart,
    0xe8b8: Icons.build,
    0xe157: Icons.lightbulb,
    0xe87c: Icons.school,
    0xe87d: Icons.local_hospital,
    0xe5d2: Icons.favorite,
    0xe53f: Icons.flag,
    0xe8d3: Icons.emoji_events,
    0xe30b: Icons.analytics,
    0xe32a: Icons.dashboard,
    0xe547: Icons.settings,
    0xe7f4: Icons.category,
    // Shortcut/Link icons
    0xe3c9: Icons.edit_document,
    0xe89f: Icons.link,
    0xe2c7: Icons.folder_shared,
    // Communication icons
    0xe0b0: Icons.phone,
    0xe0b7: Icons.email,
    0xe0cd: Icons.message,
    // Media icons
    0xe410: Icons.music_note,
    0xe3fc: Icons.photo,
    0xe04b: Icons.videocam,
    // Action icons
    0xe145: Icons.add,
    0xe15b: Icons.remove,
    0xe872: Icons.edit,
    0xe14c: Icons.delete,
    0xe5c9: Icons.save,
    0xe5d4: Icons.cancel,
    // Navigation icons
    0xe88e: Icons.map,
    0xe0c3: Icons.location_on,
    0xe569: Icons.navigation,
    // Document icons
    0xe24d: Icons.description,
    0xe873: Icons.article,
    0xe226: Icons.folder,
    // Task icons
    0xe876: Icons.assignment,
    0xe8f4: Icons.checklist,
    // Language
    0xe8e2: Icons.translate,
  };

  /// Convert a codePoint to IconData
  /// Uses mapped const icons only - this ensures tree-shaking works
  static IconData fromCodePoint(int codePoint) {
    // Return from map if available, otherwise use a default icon
    return _iconMap[codePoint] ?? Icons.help_outline;
  }

  /// Get the codePoint from an IconData
  static int toCodePoint(IconData icon) {
    return icon.codePoint;
  }

  /// Check if an icon is in the const map (for tree-shaking optimization)
  static bool isConstIcon(int codePoint) {
    return _iconMap.containsKey(codePoint);
  }
}
