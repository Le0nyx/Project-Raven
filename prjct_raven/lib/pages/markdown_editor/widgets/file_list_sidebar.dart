import 'package:flutter/material.dart';
import '../../../config/app_icons.dart';
import '../../../models/markdown_file.dart';

/// Sidebar widget displaying the list of markdown files
class FileListSidebar extends StatelessWidget {
  final List<MarkdownFile> files;
  final MarkdownFile? currentFile;
  final Function(MarkdownFile) onFileSelected;
  final Function(MarkdownFile) onRenameFile;
  final Function(MarkdownFile) onExportFile;
  final Function(MarkdownFile) onDeleteFile;

  const FileListSidebar({
    super.key,
    required this.files,
    required this.currentFile,
    required this.onFileSelected,
    required this.onRenameFile,
    required this.onExportFile,
    required this.onDeleteFile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
      ),
      child: Column(
        children: [
          // File list header
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              border: Border(
                bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
              ),
            ),
            child: const Row(
              children: [
                Icon(AppIcons.folder, size: 20),
                SizedBox(width: 8),
                Text(
                  'Files',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          
          // File list
          Expanded(
            child: ListView.builder(
              itemCount: files.length,
              itemBuilder: (context, index) {
                final file = files[index];
                final isSelected = currentFile == file;
                
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue.withValues(alpha: 0.2) : null,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: ListTile(
                    dense: true,
                    leading: const Icon(AppIcons.description, size: 18),
                    title: Text(
                      file.title,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      'Modified: ${file.lastModified.day}/${file.lastModified.month}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: PopupMenuButton(
                      icon: const Icon(AppIcons.moreVert, size: 16),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          child: const Row(
                            children: [
                              Icon(AppIcons.edit, size: 16, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Rename'),
                            ],
                          ),
                          onTap: () => onRenameFile(file),
                        ),
                        PopupMenuItem(
                          child: const Row(
                            children: [
                              Icon(AppIcons.fileCopy, size: 16, color: Colors.blue),
                              SizedBox(width: 8),
                              Text('Export'),
                            ],
                          ),
                          onTap: () => onExportFile(file),
                        ),
                        PopupMenuItem(
                          child: const Row(
                            children: [
                              Icon(AppIcons.delete, size: 16, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Delete'),
                            ],
                          ),
                          onTap: () {
                            if (files.length > 1) {
                              onDeleteFile(file);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Cannot delete the last file'),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    onTap: () => onFileSelected(file),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
