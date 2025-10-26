import 'package:flutter/material.dart';

/// Model class for received files
class ReceivedFile {
  final String id;
  final String fileName;
  final String filePath;
  final String fileType;
  final int fileSizeBytes;
  final DateTime receivedAt;

  const ReceivedFile({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.fileType,
    required this.fileSizeBytes,
    required this.receivedAt,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'filePath': filePath,
      'fileType': fileType,
      'fileSizeBytes': fileSizeBytes,
      'receivedAt': receivedAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory ReceivedFile.fromJson(Map<String, dynamic> json) {
    return ReceivedFile(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      filePath: json['filePath'] as String,
      fileType: json['fileType'] as String,
      fileSizeBytes: json['fileSizeBytes'] as int,
      receivedAt: DateTime.parse(json['receivedAt'] as String),
    );
  }

  /// Create a copy with optional field updates
  ReceivedFile copyWith({
    String? id,
    String? fileName,
    String? filePath,
    String? fileType,
    int? fileSizeBytes,
    DateTime? receivedAt,
  }) {
    return ReceivedFile(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      fileType: fileType ?? this.fileType,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      receivedAt: receivedAt ?? this.receivedAt,
    );
  }

  // ============================================================================
  // FILE INFORMATION
  // ============================================================================

  /// Get file extension icon
  IconData get icon {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Icons.image;
      case 'mp4':
      case 'avi':
      case 'mov':
      case 'mkv':
        return Icons.video_file;
      case 'mp3':
      case 'wav':
      case 'ogg':
        return Icons.audio_file;
      case 'zip':
      case 'rar':
      case '7z':
        return Icons.folder_zip;
      case 'txt':
      case 'md':
        return Icons.text_snippet;
      default:
        return Icons.insert_drive_file;
    }
  }

  /// Get file extension color
  Color get color {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'pdf':
        return Colors.red;
      case 'doc':
      case 'docx':
        return Colors.blue;
      case 'xls':
      case 'xlsx':
        return Colors.green;
      case 'ppt':
      case 'pptx':
        return Colors.orange;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Colors.purple;
      case 'mp4':
      case 'avi':
      case 'mov':
      case 'mkv':
        return Colors.pink;
      case 'mp3':
      case 'wav':
      case 'ogg':
        return Colors.teal;
      case 'zip':
      case 'rar':
      case '7z':
        return Colors.amber;
      case 'txt':
      case 'md':
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }

  /// Get formatted file size
  String get formattedSize {
    if (fileSizeBytes < 1024) {
      return '$fileSizeBytes B';
    } else if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    } else if (fileSizeBytes < 1024 * 1024 * 1024) {
      return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(fileSizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  // ============================================================================
  // EXPIRY MANAGEMENT
  // ============================================================================

  static const int expiryDays = 30;
  static const int expiryWarnDays = 3;

  /// Get expiry date
  DateTime get expiryDate => receivedAt.add(const Duration(days: expiryDays));

  /// Check if file will expire soon (within 3 days)
  bool get willExpireSoon {
    final daysLeft = daysUntilExpiry;
    return daysLeft <= expiryWarnDays && daysLeft >= 0;
  }

  /// Check if file is expired
  bool get isExpired => DateTime.now().isAfter(expiryDate);

  /// Get days until expiry
  int get daysUntilExpiry => expiryDate.difference(DateTime.now()).inDays;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceivedFile &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
