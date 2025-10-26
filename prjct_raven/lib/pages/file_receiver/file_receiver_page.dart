import 'dart:io';

import 'package:flutter/material.dart';
import '../../models/received_file.dart';
import '../../services/file_service.dart';
import '../../services/preferences_service.dart';
import '../../config/app_icons.dart';
import 'widgets/received_file_card.dart';

/// File Receiver page - Receives files shared from other apps
class FileReceiverPage extends StatefulWidget {
  const FileReceiverPage({super.key});

  @override
  State<FileReceiverPage> createState() => _FileReceiverPageState();
}

class _FileReceiverPageState extends State<FileReceiverPage> {
  // ============================================================================
  // STATE VARIABLES & SERVICES
  // ============================================================================

  final FileService _fileService = FileService();
  final PreferencesService _prefs = PreferencesService();

  List<ReceivedFile> _files = [];
  bool _isLoading = true;
  String _searchQuery = '';

  // ============================================================================
  // LIFECYCLE METHODS
  // ============================================================================

  @override
  void initState() {
    super.initState();
    _checkForSharedFiles();
    _loadFiles();
    _cleanupExpiredFiles();
  }

  // ============================================================================
  // DATA MANAGEMENT
  // ============================================================================

  /// Check for files shared via intent from other apps
  Future<void> _checkForSharedFiles() async {
    try {
      final sharedFiles = _prefs.getPendingSharedFiles();
      final timestamp = _prefs.getSharedFilesTimestamp();

      if (sharedFiles != null && sharedFiles.isNotEmpty && timestamp != null) {
        final sharedTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
        final difference = DateTime.now().difference(sharedTime);

        if (difference.inMinutes < 5) {
          await _processSharedFiles(sharedFiles);
          await _prefs.clearSharedFilesData();
        } else {
          await _prefs.clearSharedFilesData();
        }
      }
    } catch (e) {
      debugPrint("Error checking for shared files: $e");
    }
  }

  /// Process shared files from other apps
  Future<void> _processSharedFiles(List<String> filePaths) async {
    try {
      final newFiles = await _fileService.processSharedFiles(filePaths);

      setState(() {
        _files.insertAll(0, newFiles);
      });

      await _fileService.saveMetadata(_files);

      if (mounted && newFiles.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Received ${newFiles.length} file(s)'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing shared files: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  /// Load files from storage
  Future<void> _loadFiles() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final files = await _fileService.loadFiles();
      setState(() {
        _files = files;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading files: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Clean up expired files (older than 30 days)
  Future<void> _cleanupExpiredFiles() async {
    try {
      final deletedCount = await _fileService.cleanupExpiredFiles(_files);
      
      if (deletedCount > 0) {
        // Reload files to update the UI
        await _loadFiles();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Cleaned up $deletedCount expired file(s)'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error cleaning up files: $e');
    }
  }

  /// Add a file manually (simulating received file for demo)
  Future<void> _addFileManually() async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController contentController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Demo File'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'File Name',
                    hintText: 'Enter filename...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(
                    labelText: 'Content',
                    hintText: 'Enter content...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 5,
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
              onPressed: () async {
                final fileName = nameController.text.trim();
                final content = contentController.text.trim();
                
                if (fileName.isNotEmpty) {
                  Navigator.pop(context);
                  await _saveReceivedFile(fileName, content.codeUnits);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  /// Save received file (for demo purposes)
  Future<void> _saveReceivedFile(String fileName, List<int> bytes) async {
    try {
      final directory = await _fileService.getReceivedFilesDirectory();
      
      // Create unique filename to avoid conflicts
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final uniqueFileName = '${timestamp}_$fileName';
      final filePath = '${directory.path}/$uniqueFileName';
      
      // Write file
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      // Create metadata entry
      final receivedFile = ReceivedFile(
        id: timestamp.toString(),
        fileName: fileName,
        filePath: filePath,
        fileType: fileName.split('.').last.toLowerCase(),
        fileSizeBytes: bytes.length,
        receivedAt: DateTime.now(),
      );

      setState(() {
        _files.insert(0, receivedFile);
      });

      await _fileService.saveMetadata(_files);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File "$fileName" saved successfully'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving file: $e')),
        );
      }
    }
  }

  /// Download file to device downloads
  Future<void> _downloadFile(ReceivedFile file) async {
    try {
      final downloadPath = await _fileService.exportFile(file);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File downloaded to:\n${downloadPath.split('/').last}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error downloading file: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// Delete file
  Future<void> _deleteFile(ReceivedFile file) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete File'),
          content: Text('Are you sure you want to delete "${file.fileName}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        await _fileService.deleteFile(file);

        setState(() {
          _files.remove(file);
        });

        await _fileService.saveMetadata(_files);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('File deleted')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting file: $e')),
          );
        }
      }
    }
  }

  /// Get filtered files based on search
  List<ReceivedFile> get _filteredFiles {
    if (_searchQuery.isEmpty) {
      return _files;
    }
    
    return _files.where((file) {
      return file.fileName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          file.fileType.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  // ============================================================================
  // UI BUILD METHOD
  // ============================================================================
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ========================================================================
      // APP BAR
      // ========================================================================
      appBar: AppBar(
        title: const Text('File Receiver'),
        actions: [
          IconButton(
            icon: const Icon(AppIcons.add),
            tooltip: 'Add Demo File',
            onPressed: _addFileManually,
          ),
          IconButton(
            icon: const Icon(AppIcons.settings),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),
      
      // ========================================================================
      // MAIN CONTENT
      // ========================================================================
      body: Column(
        children: [
          // Info banner about 30-day expiry
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            color: Colors.orange.withValues(alpha: 0.2),
            child: Row(
              children: [
                const Icon(AppIcons.info, color: Colors.orange, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Files are automatically deleted after 30 days',
                    style: TextStyle(
                      color: Colors.orange[200],
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Search bar
          if (_files.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search files...',
                  prefixIcon: const Icon(AppIcons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey.withValues(alpha: 0.1),
                ),
              ),
            ),
          
          // Files list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredFiles.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadFiles,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: _filteredFiles.length,
                          itemBuilder: (context, index) {
                            return _buildFileCard(_filteredFiles[index]);
                          },
                        ),
                      ),
          ),
        ],
      ),
      
      // ========================================================================
      // FLOATING ACTION BUTTON - Removed (using NavigationWrapper FAB)
      // ========================================================================
      // Uncomment if you want a separate add button:
      // floatingActionButton: FloatingActionButton(
      //   onPressed: _addFileManually,
      //   tooltip: 'Add File',
      //   child: const Icon(AppIcons.add),
      // ),
    );
  }

  // ============================================================================
  // HELPER WIDGETS
  // ============================================================================

  /// Build empty state widget
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            AppIcons.inbox,
            size: 64,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isEmpty ? 'No files received yet' : 'No files found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[400],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty
                ? 'Share files to this app from other apps'
                : 'Try a different search term',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _addFileManually,
            icon: const Icon(AppIcons.add),
            label: const Text('Add Demo File'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  /// Build file card widget
  Widget _buildFileCard(ReceivedFile file) {
    return ReceivedFileCard(
      file: file,
      onDownload: () => _downloadFile(file),
      onDelete: () => _deleteFile(file),
    );
  }
}
