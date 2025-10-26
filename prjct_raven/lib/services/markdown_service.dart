import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/markdown_file.dart';

/// Service for managing markdown files
class MarkdownService {
  static final MarkdownService _instance = MarkdownService._internal();
  factory MarkdownService() => _instance;
  MarkdownService._internal();

  static const String _storageKey = 'markdown_files';
  static const String _activeFileKey = 'active_markdown_file';

  // ============================================================================
  // FILE OPERATIONS
  // ============================================================================

  /// Load all markdown files from storage
  Future<List<MarkdownFile>> loadFiles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final filesJson = prefs.getString(_storageKey);
      
      if (filesJson == null || filesJson.isEmpty) {
        return [];
      }

      final List<dynamic> filesList = json.decode(filesJson);
      return filesList.map((json) => MarkdownFile.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error loading markdown files: $e');
    }
  }

  /// Save a markdown file
  Future<void> saveFile(MarkdownFile file) async {
    try {
      final files = await loadFiles();
      
      // Update existing file or add new one
      final index = files.indexWhere((f) => f.id == file.id);
      if (index != -1) {
        files[index] = file;
      } else {
        files.add(file);
      }

      await _saveAllFiles(files);
    } catch (e) {
      throw Exception('Error saving markdown file: $e');
    }
  }

  /// Delete a markdown file
  Future<void> deleteFile(String fileId) async {
    try {
      final files = await loadFiles();
      files.removeWhere((file) => file.id == fileId);
      await _saveAllFiles(files);
    } catch (e) {
      throw Exception('Error deleting markdown file: $e');
    }
  }

  /// Duplicate a markdown file
  Future<MarkdownFile> duplicateFile(MarkdownFile originalFile) async {
    try {
      final newFile = MarkdownFile(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: '${originalFile.title} (Copy)',
        content: originalFile.content,
        lastModified: DateTime.now(),
      );

      await saveFile(newFile);
      return newFile;
    } catch (e) {
      throw Exception('Error duplicating markdown file: $e');
    }
  }

  /// Create a new empty markdown file
  Future<MarkdownFile> createNewFile() async {
    try {
      final newFile = MarkdownFile(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Untitled',
        content: '',
        lastModified: DateTime.now(),
      );

      await saveFile(newFile);
      return newFile;
    } catch (e) {
      throw Exception('Error creating markdown file: $e');
    }
  }

  /// Get a specific file by ID
  Future<MarkdownFile?> getFileById(String fileId) async {
    try {
      final files = await loadFiles();
      return files.firstWhere(
        (file) => file.id == fileId,
        orElse: () => throw Exception('File not found'),
      );
    } catch (e) {
      return null;
    }
  }

  // ============================================================================
  // ACTIVE FILE MANAGEMENT
  // ============================================================================

  /// Get the currently active file ID
  Future<String?> getActiveFileId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_activeFileKey);
    } catch (e) {
      return null;
    }
  }

  /// Set the currently active file ID
  Future<void> setActiveFileId(String? fileId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (fileId == null) {
        await prefs.remove(_activeFileKey);
      } else {
        await prefs.setString(_activeFileKey, fileId);
      }
    } catch (e) {
      throw Exception('Error setting active file: $e');
    }
  }

  // ============================================================================
  // IMPORT/EXPORT OPERATIONS
  // ============================================================================

  /// Import markdown files from JSON string
  Future<int> importFiles(String jsonString) async {
    try {
      final List<dynamic> importedList = json.decode(jsonString);
      final importedFiles = importedList.map((json) => MarkdownFile.fromJson(json)).toList();
      
      final existingFiles = await loadFiles();
      
      // Add imported files that don't already exist (by ID)
      int addedCount = 0;
      for (final importedFile in importedFiles) {
        if (!existingFiles.any((file) => file.id == importedFile.id)) {
          existingFiles.add(importedFile);
          addedCount++;
        }
      }

      await _saveAllFiles(existingFiles);
      return addedCount;
    } catch (e) {
      throw Exception('Error importing markdown files: $e');
    }
  }

  /// Export all markdown files to JSON string
  Future<String> exportFiles() async {
    try {
      final files = await loadFiles();
      final filesList = files.map((file) => file.toJson()).toList();
      return json.encode(filesList);
    } catch (e) {
      throw Exception('Error exporting markdown files: $e');
    }
  }

  // ============================================================================
  // PRIVATE HELPER METHODS
  // ============================================================================

  /// Save all files to storage
  Future<void> _saveAllFiles(List<MarkdownFile> files) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final filesList = files.map((file) => file.toJson()).toList();
      final filesJson = json.encode(filesList);
      await prefs.setString(_storageKey, filesJson);
    } catch (e) {
      throw Exception('Error saving files to storage: $e');
    }
  }
}
