import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Model for permission information
class PermissionInfo {
  final Permission permission;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isOptional;

  const PermissionInfo({
    required this.permission,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.isOptional = false,
  });
}
