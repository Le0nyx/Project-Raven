import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/received_file.dart';
import '../utils/download_helper.dart';

/// Service for managing received files
class FileService {
  // Singleton pattern
  FileService._();
  static final FileService _instance = FileService._();
  factory FileService() => _instance;

  static const String _metadataFileName = 'received_files_metadata.json';
  static const String _receivedFilesDir = 'received_files';

  // ============================================================================
  // DIRECTORY MANAGEMENT
  // ============================================================================

  /// Get the received files directory
  Future<Directory> getReceivedFilesDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final receivedDir = Directory('${appDir.path}/$_receivedFilesDir');

    if (!await receivedDir.exists()) {
      await receivedDir.create(recursive: true);
    }

    return receivedDir;
  }

  /// Get the metadata file
  Future<File> _getMetadataFile() async {
    final appDir = await getApplicationDocumentsDirectory();
    return File('${appDir.path}/$_metadataFileName');
  }

  // ============================================================================
  // METADATA MANAGEMENT
  // ============================================================================

  /// Load files metadata from storage
  Future<List<ReceivedFile>> loadFiles() async {
    try {
      final metadataFile = await _getMetadataFile();

      if (await metadataFile.exists()) {
        final contents = await metadataFile.readAsString();
        final List<dynamic> jsonList = json.decode(contents);

        final files =
            jsonList.map((json) => ReceivedFile.fromJson(json)).toList();

        // Sort by most recent first
        files.sort((a, b) => b.receivedAt.compareTo(a.receivedAt));

        return files;
      }
    } catch (e) {
      throw Exception('Error loading files: $e');
    }

    return [];
  }

  /// Save files metadata to storage
  Future<void> saveMetadata(List<ReceivedFile> files) async {
    try {
      final metadataFile = await _getMetadataFile();
      final jsonList = files.map((file) => file.toJson()).toList();
      await metadataFile.writeAsString(json.encode(jsonList));
    } catch (e) {
      throw Exception('Error saving metadata: $e');
    }
  }

  // ============================================================================
  // FILE OPERATIONS
  // ============================================================================

  /// Process shared files from other apps
  Future<List<ReceivedFile>> processSharedFiles(
      List<String> sourcePaths) async {
    final newFiles = <ReceivedFile>[];

    try {
      final receivedDir = await getReceivedFilesDirectory();

      for (final sourcePath in sourcePaths) {
        final sourceFile = File(sourcePath);

        if (await sourceFile.exists()) {
          // Get file name
          final fileName = sourcePath.split(Platform.pathSeparator).last;

          // Generate unique filename if necessary
          var destPath = '${receivedDir.path}/$fileName';
          var counter = 1;
          while (await File(destPath).exists()) {
            final nameParts = fileName.split('.');
            final ext = nameParts.length > 1 ? nameParts.last : '';
            final nameWithoutExt = nameParts.length > 1
                ? nameParts.sublist(0, nameParts.length - 1).join('.')
                : fileName;
            destPath = ext.isNotEmpty
                ? '${receivedDir.path}/${nameWithoutExt}_$counter.$ext'
                : '${receivedDir.path}/${fileName}_$counter';
            counter++;
          }

          // Copy file to our storage
          final destFile = await sourceFile.copy(destPath);

          // Get file stats
          final stat = await destFile.stat();
          final fileSize = stat.size;

          // Create file record
          final newFile = ReceivedFile(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            fileName: destPath.split(Platform.pathSeparator).last,
            filePath: destPath,
            fileType: fileName.split('.').last.toLowerCase(),
            fileSizeBytes: fileSize,
            receivedAt: DateTime.now(),
          );

          newFiles.add(newFile);
        }
      }
    } catch (e) {
      throw Exception('Error processing shared files: $e');
    }

    return newFiles;
  }

  /// Delete a file
  Future<void> deleteFile(ReceivedFile file) async {
    try {
      final fileToDelete = File(file.filePath);
      if (await fileToDelete.exists()) {
        await fileToDelete.delete();
      }
    } catch (e) {
      throw Exception('Error deleting file: $e');
    }
  }

  /// Delete multiple files
  Future<void> deleteFiles(List<ReceivedFile> files) async {
    for (final file in files) {
      await deleteFile(file);
    }
  }

  /// Export file to downloads using DownloadHelper
  /// This ensures files appear in Android's "Recent" files
  Future<String> exportFile(ReceivedFile file) async {
    try {
      final sourceFile = File(file.filePath);
      if (!await sourceFile.exists()) {
        throw Exception('File not found');
      }

      // Read file bytes
      final bytes = await sourceFile.readAsBytes();
      
      // Use DownloadHelper to save to public Downloads folder
      // This will handle filename conflicts automatically
      final filePath = await DownloadHelper.downloadFile(
        fileName: file.fileName,
        bytes: bytes,
      );
      
      return filePath;
    } catch (e) {
      throw Exception('Error exporting file: $e');
    }
  }

  /// Rename a file
  Future<ReceivedFile> renameFile(ReceivedFile file, String newFileName) async {
    try {
      final sourceFile = File(file.filePath);
      if (!await sourceFile.exists()) {
        throw Exception('File not found');
      }

      final receivedDir = await getReceivedFilesDirectory();
      final newPath = '${receivedDir.path}/$newFileName';

      // Check if a file with the new name already exists
      if (await File(newPath).exists()) {
        throw Exception('A file with this name already exists');
      }

      final renamedFile = await sourceFile.rename(newPath);

      return file.copyWith(
        fileName: newFileName,
        filePath: renamedFile.path,
        fileType: newFileName.split('.').last.toLowerCase(),
      );
    } catch (e) {
      throw Exception('Error renaming file: $e');
    }
  }

  // ============================================================================
  // CLEANUP & MAINTENANCE
  // ============================================================================

  /// Clean up expired files
  Future<int> cleanupExpiredFiles(List<ReceivedFile> files) async {
    final expiredFiles = files.where((file) => file.isExpired).toList();

    await deleteFiles(expiredFiles);

    return expiredFiles.length;
  }

  /// Get total storage used
  Future<int> getTotalStorageUsed(List<ReceivedFile> files) async {
    return files.fold<int>(0, (sum, file) => sum + file.fileSizeBytes);
  }

  // ============================================================================
  // SEARCH & FILTER
  // ============================================================================

  /// Filter files based on search query
  List<ReceivedFile> filterFiles(List<ReceivedFile> files, String query) {
    if (query.isEmpty) {
      return files;
    }

    final lowerQuery = query.toLowerCase();
    return files.where((file) {
      return file.fileName.toLowerCase().contains(lowerQuery) ||
          file.fileType.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Filter files by type
  List<ReceivedFile> filterByType(List<ReceivedFile> files, String type) {
    return files.where((file) => file.fileType == type).toList();
  }

  /// Get list of unique file types
  List<String> getFileTypes(List<ReceivedFile> files) {
    return files.map((file) => file.fileType).toSet().toList()..sort();
  }

  // ============================================================================
  // FILE TYPE DETECTION
  // ============================================================================

  /// Get MIME type from file extension
  String? getMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
      case 'docx':
        return 'application/msword';
      case 'xls':
      case 'xlsx':
        return 'application/vnd.ms-excel';
      case 'ppt':
      case 'pptx':
        return 'application/vnd.ms-powerpoint';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'txt':
        return 'text/plain';
      case 'md':
        return 'text/markdown';
      case 'zip':
        return 'application/zip';
      default:
        return null;
    }
  }

  /// Check if file type is supported for preview
  bool isPreviewable(String fileType) {
    final previewableTypes = ['jpg', 'jpeg', 'png', 'gif', 'txt', 'md'];
    return previewableTypes.contains(fileType.toLowerCase());
  }
}
