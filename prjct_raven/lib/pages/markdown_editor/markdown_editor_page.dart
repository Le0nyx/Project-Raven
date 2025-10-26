import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../../models/markdown_file.dart';
import '../../services/markdown_service.dart';
import '../../config/app_icons.dart';
import '../../utils/download_helper.dart';
import 'widgets/markdown_preview_widget.dart';
import 'widgets/markdown_editor_widget.dart';
import 'widgets/file_list_sidebar.dart';

/// Markdown Editor page for creating and editing markdown documents
class MarkdownEditorPage extends StatefulWidget {
  const MarkdownEditorPage({super.key});

  @override
  State<MarkdownEditorPage> createState() => _MarkdownEditorPageState();
}

class _MarkdownEditorPageState extends State<MarkdownEditorPage> {
  // ============================================================================
  // STATE VARIABLES & SERVICES
  // ============================================================================
  
  /// Service for markdown file operations
  final MarkdownService _markdownService = MarkdownService();
  
  /// Controller for the markdown text input
  final TextEditingController _markdownController = TextEditingController();
  
  /// Whether to show preview or editor
  bool _isPreviewMode = false;
  
  /// List of markdown files
  List<MarkdownFile> _markdownFiles = [];
  
  /// Currently selected file
  MarkdownFile? _currentFile;
  
  /// Whether to show file list
  bool _showFileList = false;
  
  /// Loading state
  bool _isLoading = true;
  
  /// Auto-save timer
  Timer? _autoSaveTimer;
  
  /// Debounce timer for auto-save
  Timer? _debounceTimer;

  // ============================================================================
  // HELPER METHODS
  // ============================================================================
  
  /// Extract title from the first line of markdown content
  String _extractTitleFromContent(String content) {
    if (content.isEmpty) return 'Untitled';
    
    final lines = content.split('\n');
    final firstLine = lines.first.trim();
    
    // Check if first line is a markdown header
    if (firstLine.startsWith('# ')) {
      final title = firstLine.substring(2).trim();
      return title.isEmpty ? 'Untitled' : title;
    }
    
    // If no header, use first few words as title
    if (firstLine.isNotEmpty) {
      final words = firstLine.split(' ').take(3).join(' ');
      return words.isEmpty ? 'Untitled' : words;
    }
    
    return 'Untitled';
  }
  
  /// Update current file title based on content
  void _updateFileTitle() {
    if (_currentFile != null) {
      final newTitle = _extractTitleFromContent(_markdownController.text);
      if (newTitle != _currentFile!.title) {
        setState(() {
          _currentFile = _currentFile!.copyWith(title: newTitle);
        });
      }
    }
  }

  // ============================================================================
  // LIFECYCLE METHODS
  // ============================================================================
  
  @override
  void initState() {
    super.initState();
    _loadMarkdownFiles();
    _setupAutoSave();
  }
  
  /// Setup auto-save functionality
  void _setupAutoSave() {
    // Listen to text changes for auto-save
    _markdownController.addListener(_onTextChanged);
    
    // Setup periodic auto-save (every 30 seconds)
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _saveCurrentFile(showSnackbar: false);
    });
  }
  
  /// Handle text changes with debounced auto-save
  void _onTextChanged() {
    // Update title based on content
    _updateFileTitle();
    
    // Cancel previous debounce timer
    _debounceTimer?.cancel();
    
    // Start new debounce timer (2 seconds delay)
    _debounceTimer = Timer(const Duration(seconds: 2), () {
      _saveCurrentFile(showSnackbar: false);
    });
  }
  
  // ============================================================================
  // DATA PERSISTENCE METHODS
  // ============================================================================
  
  /// Load all markdown files from MarkdownService
  Future<void> _loadMarkdownFiles() async {
    final files = await _markdownService.loadFiles();
    final lastOpenedFileId = await _markdownService.getActiveFileId();
    
    setState(() {
      _markdownFiles = files;
      
      // If no files exist, create a default one
      if (_markdownFiles.isEmpty) {
        final welcomeFile = MarkdownFile(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: 'Welcome to Markdown Editor',
          content: '''# Welcome to Markdown Editor

## Features
- **Bold text** and *italic text*
- Lists and bullet points
- Code blocks
- Links and more!
- Auto-save functionality
- Automatic title extraction from first line

### Sample Code Block
```dart
void main() {
  print('Hello, Markdown!');
}
```

> This is a blockquote example

Feel free to edit this content! Your changes are automatically saved.
The file title is automatically extracted from the first line header.
''',
          lastModified: DateTime.now(),
        );
        _markdownFiles.add(welcomeFile);
        _markdownService.saveFile(welcomeFile);
      }
      
      // Try to restore last opened file, fallback to first file
      if (lastOpenedFileId != null) {
        final lastFile = _markdownFiles.firstWhere(
          (file) => file.id == lastOpenedFileId,
          orElse: () => _markdownFiles.first,
        );
        _currentFile = lastFile;
      } else {
        _currentFile = _markdownFiles.first;
      }
      
      _markdownController.text = _currentFile!.content;
      _isLoading = false;
    });
  }
  
  /// Save last opened file preference
  Future<void> _saveLastOpenedFile(String fileId) async {
    await _markdownService.setActiveFileId(fileId);
  }
  
  /// Save a specific markdown file
  Future<void> _saveMarkdownFile(MarkdownFile file) async {
    final updatedFile = file.copyWith(lastModified: DateTime.now());
    await _markdownService.saveFile(updatedFile);
  }
  
  /// Save current file content
  Future<void> _saveCurrentFile({bool showSnackbar = true}) async {
    if (_currentFile != null) {
      _currentFile = _currentFile!.copyWith(content: _markdownController.text);
      await _saveMarkdownFile(_currentFile!);
      await _saveLastOpenedFile(_currentFile!.id);
      
      if (showSnackbar && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File saved successfully'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }
  
  /// Create a new markdown file
  void _createNewFile() {
    showDialog(
      context: context,
      builder: (context) {
        String fileName = '';
        return AlertDialog(
          title: const Text('Create New File'),
          content: TextField(
            onChanged: (value) => fileName = value,
            decoration: const InputDecoration(
              hintText: 'Enter title...',
              hintStyle: TextStyle(color: Colors.grey),
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (fileName.isNotEmpty) {
                  final content = '# $fileName\n\n';
                  final newFile = MarkdownFile(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: fileName, // This will be extracted from content
                    content: content,
                    lastModified: DateTime.now(),
                  );
                  setState(() {
                    _markdownFiles.add(newFile);
                    _currentFile = newFile;
                    _markdownController.text = newFile.content;
                  });
                  _saveMarkdownFile(newFile);
                  Navigator.pop(context);
                } else {
                  // Create untitled file
                  final content = '# Untitled\n\n';
                  final newFile = MarkdownFile(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: 'Untitled',
                    content: content,
                    lastModified: DateTime.now(),
                  );
                  setState(() {
                    _markdownFiles.add(newFile);
                    _currentFile = newFile;
                    _markdownController.text = newFile.content;
                  });
                  _saveMarkdownFile(newFile);
                  Navigator.pop(context);
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }
  
  /// Delete a markdown file
  Future<void> _deleteFile(MarkdownFile file) async {
    await _markdownService.deleteFile(file.id);
    
    setState(() {
      _markdownFiles.remove(file);
      if (_currentFile == file) {
        _currentFile = _markdownFiles.isNotEmpty ? _markdownFiles.first : null;
        _markdownController.text = _currentFile?.content ?? '';
      }
    });
  }
  
  /// Rename a markdown file by editing its first line
  void _renameFile(MarkdownFile file) {
    showDialog(
      context: context,
      builder: (context) {
        String newTitle = file.title;
        return AlertDialog(
          title: const Text('Rename File'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This will update the first line of your markdown file:',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: TextEditingController(text: newTitle),
                onChanged: (value) => newTitle = value,
                decoration: const InputDecoration(
                  hintText: 'Enter title...',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (newTitle.isNotEmpty && newTitle != file.title) {
                  final navigator = Navigator.of(context);
                  
                  // Delete the old file entry from storage
                  await _markdownService.deleteFile(file.id);
                  
                  // Update the content with new title
                  final lines = file.content.split('\n');
                  if (lines.isNotEmpty) {
                    if (lines.first.trim().startsWith('# ')) {
                      lines[0] = '# $newTitle';
                    } else {
                      lines.insert(0, '# $newTitle');
                    }
                    final newContent = lines.join('\n');
                    
                    // Update the file object using copyWith
                    final updatedFile = file.copyWith(
                      title: newTitle,
                      content: newContent,
                      lastModified: DateTime.now(),
                    );
                    
                    setState(() {
                      // Update the file in the list
                      final index = _markdownFiles.indexOf(file);
                      if (index != -1) {
                        _markdownFiles[index] = updatedFile;
                      }
                      
                      // If this is the current file, update the editor
                      if (_currentFile == file) {
                        _currentFile = updatedFile;
                        _markdownController.text = newContent;
                      }
                    });
                    
                    // Save with new title
                    await _saveMarkdownFile(updatedFile);
                    await _saveLastOpenedFile(updatedFile.id);
                  }
                  if (mounted) navigator.pop();
                }
              },
              child: const Text('Rename'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    // Save current file before disposing
    if (_currentFile != null) {
      _currentFile = _currentFile!.copyWith(content: _markdownController.text);
      _saveMarkdownFile(_currentFile!);
      _saveLastOpenedFile(_currentFile!.id);
    }
    
    // Clean up timers and controllers
    _autoSaveTimer?.cancel();
    _debounceTimer?.cancel();
    _markdownController.removeListener(_onTextChanged);
    _markdownController.dispose();
    super.dispose();
  }

  // ============================================================================
  // EXPORT METHODS
  // ============================================================================

  /// Show export options for a file
  void _showExportOptions(MarkdownFile file) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2E2E2E),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Export "${file.title}"',
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: Icon(AppIcons.code, color: Colors.blueAccent),
              title: const Text('Copy Markdown', style: TextStyle(color: Colors.white)),
              subtitle: const Text('Copy raw markdown with syntax', style: TextStyle(color: Colors.grey)),
              onTap: () {
                Navigator.pop(context);
                _copyMarkdown(file);
              },
            ),
            ListTile(
              leading: Icon(AppIcons.textFields, color: Colors.greenAccent),
              title: const Text('Copy Formatted Text', style: TextStyle(color: Colors.white)),
              subtitle: const Text('Copy as plain text without markdown', style: TextStyle(color: Colors.grey)),
              onTap: () {
                Navigator.pop(context);
                _copyFormattedText(file);
              },
            ),
            ListTile(
              leading: Icon(AppIcons.download, color: Colors.orangeAccent),
              title: const Text('Download File', style: TextStyle(color: Colors.white)),
              subtitle: const Text('Download as .md file', style: TextStyle(color: Colors.grey)),
              onTap: () {
                Navigator.pop(context);
                _downloadAsFile(file);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Copy raw markdown content to clipboard
  void _copyMarkdown(MarkdownFile file) {
    Clipboard.setData(ClipboardData(text: file.content));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Raw markdown of "${file.title}" copied to clipboard'),
        backgroundColor: const Color(0xFF424242),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.blueAccent,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  /// Copy formatted text (strip markdown syntax) to clipboard
  void _copyFormattedText(MarkdownFile file) {
    final formattedText = _stripMarkdownSyntax(file.content);
    Clipboard.setData(ClipboardData(text: formattedText));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Formatted text of "${file.title}" copied to clipboard'),
        backgroundColor: const Color(0xFF424242),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.greenAccent,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  /// Strip markdown syntax and return plain text
  String _stripMarkdownSyntax(String content) {
    String result = content;
    
    // Remove headers (# ## ### etc.)
    result = result.replaceAll(RegExp(r'^#{1,6}\s+'), '');
    result = result.replaceAll(RegExp(r'^#{1,6}\s+', multiLine: true), '');
    
    // Remove bold (**text** or __text__)
    result = result.replaceAll(RegExp(r'\*\*(.*?)\*\*'), r'$1');
    result = result.replaceAll(RegExp(r'__(.*?)__'), r'$1');
    
    // Remove italic (*text* or _text_)
    result = result.replaceAll(RegExp(r'\*(.*?)\*'), r'$1');
    result = result.replaceAll(RegExp(r'(?<!_)_([^_]+?)_(?!_)'), r'$1');
    
    // Remove strikethrough (~~text~~)
    result = result.replaceAll(RegExp(r'~~(.*?)~~'), r'$1');
    
    // Remove inline code (`code`)
    result = result.replaceAll(RegExp(r'`([^`]+)`'), r'$1');
    
    // Remove code blocks (```code```)
    result = result.replaceAll(RegExp(r'```[\s\S]*?```'), '');
    
    // Remove links [text](url)
    result = result.replaceAll(RegExp(r'\[([^\]]+)\]\([^\)]+\)'), r'$1');
    
    // Remove images ![alt](url)
    result = result.replaceAll(RegExp(r'!\[([^\]]*)\]\([^\)]+\)'), r'$1');
    
    // Remove list markers (- * +)
    result = result.replaceAll(RegExp(r'^[\s]*[-\*\+]\s+', multiLine: true), '');
    
    // Remove numbered list markers (1. 2. etc.)
    result = result.replaceAll(RegExp(r'^[\s]*\d+\.\s+', multiLine: true), '');
    
    // Remove blockquotes (>)
    result = result.replaceAll(RegExp(r'^[\s]*>\s*', multiLine: true), '');
    
    // Remove horizontal rules (--- or ***)
    result = result.replaceAll(RegExp(r'^[\s]*[-\*]{3,}[\s]*$', multiLine: true), '');
    
    // Clean up extra whitespace
    result = result.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    result = result.trim();
    
    return result;
  }

  /// Download file as actual markdown file
  Future<void> _downloadAsFile(MarkdownFile file) async {
    try {
      // Sanitize and prepare filename
      String fileName = DownloadHelper.sanitizeFileName(file.title);
      if (!fileName.endsWith('.md')) {
        fileName += '.md';
      }

      // Use the centralized download helper
      final filePath = await DownloadHelper.downloadTextFile(
        fileName: fileName,
        content: file.content,
      );

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded to Downloads folder:\n${filePath.split('/').last}'),
            backgroundColor: const Color(0xFF4CAF50),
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
      // Fallback to clipboard copy if file download fails
      Clipboard.setData(ClipboardData(text: file.content));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e\nContent copied to clipboard instead'),
            backgroundColor: Colors.orange,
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
    }
  }

  /// Download file content (copy to clipboard)

  // ============================================================================
  // IMPORT METHODS
  // ============================================================================

  /// Import markdown file from device storage
  Future<void> _importMarkdownFile() async {
    try {
      // Use file picker to select a text-based file (markdown, text, json, etc.)
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['md', 'markdown', 'txt', 'json', 'log', 'csv', 'xml', 'html', 'css', 'js', 'dart', 'py', 'java', 'c', 'cpp', 'h'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final content = await file.readAsString();
        final fileName = result.files.single.name;
        
        // Extract title from filename (remove extension)
        String title = fileName.replaceAll(RegExp(r'\.(md|markdown|txt|json|log|csv|xml|html|css|js|dart|py|java|c|cpp|h)$'), '');
        
        // For JSON files, format them nicely
        String formattedContent = content;
        if (fileName.toLowerCase().endsWith('.json')) {
          try {
            // Try to parse and pretty-print JSON
            final jsonData = json.decode(content);
            formattedContent = '# $title\n\n```json\n${JsonEncoder.withIndent('  ').convert(jsonData)}\n```\n\n';
          } catch (e) {
            // If JSON parsing fails, just use the raw content with code block
            formattedContent = '# $title\n\n```json\n$content\n```\n\n';
          }
        } else if (fileName.toLowerCase().endsWith('.dart') || 
                   fileName.toLowerCase().endsWith('.py') ||
                   fileName.toLowerCase().endsWith('.java') ||
                   fileName.toLowerCase().endsWith('.js') ||
                   fileName.toLowerCase().endsWith('.c') ||
                   fileName.toLowerCase().endsWith('.cpp') ||
                   fileName.toLowerCase().endsWith('.h')) {
          // Wrap code files in appropriate code blocks
          final ext = fileName.split('.').last.toLowerCase();
          formattedContent = '# $title\n\n```$ext\n$content\n```\n\n';
        } else {
          // For other text files, try to extract title from content
          final extractedTitle = _extractTitleFromContent(content);
          if (extractedTitle != 'Untitled') {
            title = extractedTitle;
          }
          formattedContent = content;
        }

        // Create new markdown file
        final newFile = MarkdownFile(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
          content: formattedContent,
          lastModified: DateTime.now(),
        );

        setState(() {
          _markdownFiles.add(newFile);
          _currentFile = newFile;
          _markdownController.text = formattedContent;
        });

        await _saveMarkdownFile(newFile);
        await _saveLastOpenedFile(newFile.title);

        if (mounted && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('File "$title" imported successfully'),
              backgroundColor: const Color(0xFF4CAF50),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        // User cancelled the picker
        if (mounted && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Import cancelled'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  // ============================================================================
  // UI BUILD METHOD
  // ============================================================================
  
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      // ========================================================================
      // APP BAR WITH FILE MANAGEMENT
      // ========================================================================
      appBar: AppBar(
        title: Text(_currentFile?.title ?? 'Markdown Editor'),
        actions: [
          // File list toggle
          IconButton(
            icon: Icon(_showFileList ? AppIcons.folderOpen : AppIcons.folder),
            onPressed: () {
              setState(() {
                _showFileList = !_showFileList;
              });
            },
            tooltip: 'File List',
          ),
          // Import file
          IconButton(
            icon: const Icon(AppIcons.input),
            onPressed: _importMarkdownFile,
            tooltip: 'Import File',
          ),
          // Add new file
          IconButton(
            icon: const Icon(AppIcons.add),
            onPressed: _createNewFile,
            tooltip: 'New File',
          ),
          // Toggle between edit and preview mode
          IconButton(
            icon: Icon(_isPreviewMode ? AppIcons.edit : AppIcons.preview),
            onPressed: () {
              setState(() {
                _isPreviewMode = !_isPreviewMode;
              });
            },
            tooltip: _isPreviewMode ? 'Edit Mode' : 'Preview Mode',
          ),
          // Settings button
          IconButton(
            icon: const Icon(AppIcons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),
      
      // ========================================================================
      // MAIN CONTENT WITH FILE LIST
      // ========================================================================
      body: Row(
        children: [
          // File list sidebar
          if (_showFileList)
            FileListSidebar(
              files: _markdownFiles,
              currentFile: _currentFile,
              onFileSelected: (file) {
                // Save current file before switching
                if (_currentFile != null) {
                  _currentFile = _currentFile!.copyWith(content: _markdownController.text);
                  _saveMarkdownFile(_currentFile!);
                }
                
                setState(() {
                  _currentFile = file;
                  _markdownController.text = file.content;
                  _showFileList = false; // Hide file list when selecting a file
                });
                
                // Save this as the last opened file
                _saveLastOpenedFile(file.id);
              },
              onRenameFile: _renameFile,
              onExportFile: _showExportOptions,
              onDeleteFile: _deleteFile,
            ),
          
          // Editor area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // ================================================================
                  // MODE INDICATOR
                  // ================================================================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isPreviewMode ? AppIcons.preview : AppIcons.edit,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isPreviewMode ? 'Preview Mode' : 'Edit Mode',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_markdownController.text.length} characters',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // ================================================================
                  // EDITOR/PREVIEW CONTENT
                  // ================================================================
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: _isPreviewMode
                          ? _buildPreview()
                          : _buildEditor(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // ============================================================================
  // HELPER WIDGETS
  // ============================================================================
  
  /// Build the markdown editor widget
  Widget _buildEditor() {
    return MarkdownEditorWidget(
      controller: _markdownController,
      onChanged: (value) {
        // Auto-save on changes
        if (_currentFile != null) {
          _currentFile = _currentFile!.copyWith(content: value);
        }
      },
    );
  }
  
  /// Build the markdown preview widget with proper formatting
  Widget _buildPreview() {
    return MarkdownPreviewWidget(content: _markdownController.text);
  }
}