import 'package:permission_handler/permission_handler.dart';
import '../services/preferences_service.dart';

/// Service for managing app permissions
class PermissionsService {
  static final PermissionsService _instance = PermissionsService._internal();
  factory PermissionsService() => _instance;
  PermissionsService._internal();

  final PreferencesService _prefs = PreferencesService();

  /// Check if permissions have been requested before
  bool hasRequestedPermissions() {
    return _prefs.hasRequestedPermissions();
  }

  /// Mark permissions as requested
  Future<void> markPermissionsRequested() async {
    await _prefs.markPermissionsRequested();
  }

  /// Check status of a single permission
  Future<PermissionStatus> checkPermission(Permission permission) async {
    try {
      return await permission.status;
    } catch (e) {
      // Permission not available on this device/Android version
      return PermissionStatus.denied;
    }
  }

  /// Check status of multiple permissions
  Future<Map<Permission, PermissionStatus>> checkPermissions(
    List<Permission> permissions,
  ) async {
    final Map<Permission, PermissionStatus> statuses = {};
    for (var permission in permissions) {
      statuses[permission] = await checkPermission(permission);
    }
    return statuses;
  }

  /// Request a single permission
  Future<PermissionStatus> requestPermission(Permission permission) async {
    try {
      return await permission.request();
    } catch (e) {
      // Some permissions might not be available on all devices/Android versions
      return PermissionStatus.denied;
    }
  }

  /// Request multiple permissions
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    final Map<Permission, PermissionStatus> statuses = {};
    for (var permission in permissions) {
      statuses[permission] = await requestPermission(permission);
    }
    return statuses;
  }

  /// Check if all required permissions are granted
  bool areRequiredPermissionsGranted(
    Map<Permission, PermissionStatus> statuses,
    Map<Permission, bool> requiredMap,
  ) {
    for (var entry in requiredMap.entries) {
      if (!entry.value) continue; // Skip optional permissions
      final status = statuses[entry.key];
      if (status == null || !status.isGranted) {
        return false;
      }
    }
    return true;
  }

  /// Open app settings
  Future<bool> openSettings() async {
    return await openAppSettings();
  }
}
