import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/received_file.dart';
import '../../../config/theme_config.dart';

/// Widget for displaying a received file card
class FileCard extends StatelessWidget {
  final ReceivedFile file;
  final VoidCallback onTap;
  final VoidCallback onExport;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  const FileCard({
    super.key,
    required this.file,
    required this.onTap,
    required this.onExport,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      color: ThemeConfig.surfaceColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ThemeConfig.cardBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // File icon with color
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: file.color.withValues(alpha: 0.2),
                  borderRadius:
                      BorderRadius.circular(ThemeConfig.smallBorderRadius),
                ),
                child: Icon(
                  file.icon,
                  color: file.color,
                  size: 32,
                ),
              ),

              const SizedBox(width: 16),

              // File information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // File name
                    Text(
                      file.fileName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: ThemeConfig.textColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // File size and type
                    Row(
                      children: [
                        Text(
                          file.formattedSize,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            file.fileType.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Received date and expiry warning
                    Row(
                      children: [
                        Text(
                          'Received ${_formatDate(file.receivedAt)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.withValues(alpha: 0.5),
                          ),
                        ),
                        if (file.willExpireSoon) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 14,
                            color: Colors.orange.withValues(alpha: 0.8),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Expires in ${file.daysUntilExpiry}d',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Actions menu
              PopupMenuButton(
                icon: Icon(
                  Icons.more_vert,
                  color: Colors.grey.withValues(alpha: 0.6),
                  size: 20,
                ),
                onSelected: (value) {
                  if (value == 'export') {
                    onExport();
                  } else if (value == 'rename') {
                    onRename();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'export',
                    child: Row(
                      children: [
                        Icon(Icons.download, size: 16),
                        SizedBox(width: 8),
                        Text('Export'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'rename',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 16),
                        SizedBox(width: 8),
                        Text('Rename'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 16, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Format date for display
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'today at ${DateFormat('HH:mm').format(date)}';
    } else if (difference.inDays == 1) {
      return 'yesterday at ${DateFormat('HH:mm').format(date)}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return DateFormat('MMM d, yyyy').format(date);
    }
  }
}
