import 'package:flutter/material.dart';

/// Model for navigation menu items
class NavigationItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget page;
  final String? routeName;

  const NavigationItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.page,
    this.routeName,
  });
}
