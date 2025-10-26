import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../models/permission_info.dart';
import '../../services/permissions_service.dart';
import '../../config/theme_config.dart';

class PermissionsScreen extends StatefulWidget {
  final Widget nextScreen;

  const PermissionsScreen({super.key, required this.nextScreen});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  final PermissionsService _permissionsService = PermissionsService();
  
  bool _isChecking = true;
  bool _allGranted = false;
  Map<Permission, PermissionStatus> _permissionStatuses = {};

  // Define required permissions
  late final List<PermissionInfo> _permissionInfos;
  late final Map<Permission, bool> _requiredMap;

  @override
  void initState() {
    super.initState();
    _initializePermissions();
    _checkPermissions();
  }

  void _initializePermissions() {
    _permissionInfos = [
      const PermissionInfo(
        permission: Permission.photos,
        title: 'Photos & Media',
        description: 'Access to save and manage files',
        icon: Icons.photo_library,
        color: Colors.blue,
        isOptional: false,
      ),
      const PermissionInfo(
        permission: Permission.calendarFullAccess,
        title: 'Calendar',
        description: 'Optional: Display calendar events in Daily Goals',
        icon: Icons.calendar_today,
        color: Colors.green,
        isOptional: true,
      ),
    ];

    _requiredMap = {
      for (var info in _permissionInfos) info.permission: !info.isOptional
    };
  }

  Future<void> _checkPermissions() async {
    final hasRequestedBefore = _permissionsService.hasRequestedPermissions();

    // Check current permission statuses
    final permissions = _permissionInfos.map((info) => info.permission).toList();
    final statuses = await _permissionsService.checkPermissions(permissions);

    setState(() {
      _permissionStatuses = statuses;
      _isChecking = false;
      _allGranted = _permissionsService.areRequiredPermissionsGranted(
        statuses,
        _requiredMap,
      );
    });

    // If user has seen permissions before and required permissions are granted, auto-proceed
    if (hasRequestedBefore && _allGranted) {
      _proceedToApp();
    }
  }

  Future<void> _requestPermissions() async {
    // Request permissions that aren't granted
    final toRequest = _permissionInfos
        .where((info) => !(_permissionStatuses[info.permission]?.isGranted ?? false))
        .map((info) => info.permission)
        .toList();

    if (toRequest.isNotEmpty) {
      final newStatuses = await _permissionsService.requestPermissions(toRequest);
      setState(() {
        _permissionStatuses.addAll(newStatuses);
      });
    }

    // Mark that we've requested permissions
    await _permissionsService.markPermissionsRequested();

    setState(() {
      _allGranted = _permissionsService.areRequiredPermissionsGranted(
        _permissionStatuses,
        _requiredMap,
      );
    });

    if (_allGranted) {
      _proceedToApp();
    } else {
      _showPermissionDeniedDialog();
    }
  }

  void _proceedToApp() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => widget.nextScreen),
    );
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ThemeConfig.surfaceColor,
        title: const Text(
          'Permissions Required',
          style: TextStyle(color: ThemeConfig.textColor),
        ),
        content: const Text(
          'Photos & Media permission is required for the app to save and manage files. You can grant permissions in app settings or continue with limited functionality.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _proceedToApp(); // Continue anyway
            },
            child: const Text('Continue Anyway'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _permissionsService.openSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        backgroundColor: Color(0xFF121212),
        body: Center(
          child: CircularProgressIndicator(color: Colors.grey),
        ),
      );
    }

    return Scaffold(
      backgroundColor: ThemeConfig.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.security,
                      size: 48,
                      color: Colors.grey,
                    ),
                    SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Permissions',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Grant access to use all features',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Permission list
              Expanded(
                child: ListView(
                  children: _permissionInfos.map((info) {
                    final status = _permissionStatuses[info.permission];
                    final isGranted = status?.isGranted ?? false;
                    final isDenied = status?.isPermanentlyDenied ?? false;
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: ThemeConfig.surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isGranted
                              ? Colors.green.withValues(alpha: 0.5)
                              : Colors.grey.withValues(alpha: 0.2),
                          width: 2,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: info.color.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            info.icon,
                            color: info.color,
                            size: 28,
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              info.title,
                              style: const TextStyle(
                                color: ThemeConfig.textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            if (info.isOptional) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'OPTIONAL',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            info.description,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        trailing: _buildStatusIcon(isGranted, isDenied),
                      ),
                    );
                  }).toList(),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Grant permissions button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _allGranted ? _proceedToApp : _requestPermissions,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _allGranted ? Colors.green : Colors.grey,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(_allGranted ? Icons.check_circle : Icons.security),
                      const SizedBox(width: 12),
                      Text(
                        _allGranted ? 'Continue to App' : 'Grant Permissions',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              if (!_allGranted)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Center(
                    child: TextButton(
                      onPressed: _proceedToApp,
                      child: const Text(
                        'Skip for now',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon(bool isGranted, bool isDenied) {
    if (isGranted) {
      return const Icon(
        Icons.check_circle,
        color: Colors.green,
        size: 28,
      );
    } else if (isDenied) {
      return const Icon(
        Icons.cancel,
        color: Colors.red,
        size: 28,
      );
    } else {
      return Icon(
        Icons.circle_outlined,
        color: Colors.grey[600],
        size: 28,
      );
    }
  }
}
