import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'config/theme_config.dart';
import 'config/routes.dart';
import 'services/preferences_service.dart';
import 'services/sharing_service.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  await PreferencesService().initialize();
  await NotificationService().initialize();
  await NotificationService().requestPermissions();
  
  runApp(const MyApp());
}
 

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => MyAppState();
  static MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<MyAppState>();
}

class MyAppState extends State<MyApp> {
  final PreferencesService _prefsService = PreferencesService();
  final SharingService _sharingService = SharingService();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  
  String _startingPage = AppConfig.defaultStartingPage;
  bool _checkPermissions = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }
  
  @override
  void dispose() {
    _sharingService.dispose();
    super.dispose();
  }

  /// Load saved settings when app starts
  Future<void> _loadSettings() async {
    setState(() {
      _startingPage = _prefsService.getStartingPage();
      _checkPermissions = !_prefsService.hasRequestedPermissions();
    });
  }

  /// Update and save the starting page preference
  Future<void> _updateStartingPage(String page) async {
    await _prefsService.setStartingPage(page);
    setState(() {
      _startingPage = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Initialize sharing service with navigator key after first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sharingService.initialize(_navigatorKey);
    });

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: AppConfig.appName,
      theme: ThemeConfig.darkTheme,
      home: AppRoutes.getInitialHome(
        startingPageId: _startingPage,
        checkPermissions: _checkPermissions,
      ),
      routes: AppRoutes.getRoutes(context, _startingPage, _updateStartingPage),
    );
  }
}




