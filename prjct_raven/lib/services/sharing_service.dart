import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import '../config/app_config.dart';

/// Service for handling shared files from other apps
class SharingService {
  static final SharingService _instance = SharingService._internal();
  factory SharingService() => _instance;
  SharingService._internal();

  StreamSubscription? _intentFileStreamSubscription;
  GlobalKey<NavigatorState>? _navigatorKey;

  /// Initialize sharing intent listeners with navigator key
  void initialize(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
    
    // For sharing files (File Receiver)
    _intentFileStreamSubscription = ReceiveSharingIntent.instance
        .getMediaStream()
        .listen((List<SharedMediaFile> value) {
      if (value.isNotEmpty) {
        _handleSharedFilesAsync(value);
      }
    }, onError: (err) {
      debugPrint("Error receiving shared files: $err");
    });

    // Check if app was opened with shared content (cold start)
    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      if (value.isNotEmpty) {
        _handleSharedFilesAsync(value);
        // Reset so it doesn't trigger again
        ReceiveSharingIntent.instance.reset();
      }
    });
  }

  /// Handle shared files async (for File Receiver)
  Future<void> _handleSharedFilesAsync(List<SharedMediaFile> files) async {
    // Store the shared file paths
    await _storeSharedFiles(files);
    
    // Delay to ensure UI is ready
    await Future.delayed(Duration(milliseconds: AppConfig.sharingIntentDelayMs));
    
    // Navigate using navigator key (no context needed)
    _navigatorKey?.currentState?.pushReplacementNamed(AppConfig.routeFiles);
  }

  /// Handle shared files (for File Receiver) - public API
  void handleSharedFiles(List<SharedMediaFile> files) {
    _handleSharedFilesAsync(files);
  }

  /// Store shared file paths for File Receiver to process
  Future<void> _storeSharedFiles(List<SharedMediaFile> files) async {
    final prefs = await SharedPreferences.getInstance();
    final filePaths = files.map((file) => file.path).toList();
    await prefs.setStringList(AppConfig.prefKeyPendingSharedFiles, filePaths);
    await prefs.setInt(
      AppConfig.prefKeySharedFilesTimestamp,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Dispose of stream subscriptions
  void dispose() {
    _intentFileStreamSubscription?.cancel();
  }
}
