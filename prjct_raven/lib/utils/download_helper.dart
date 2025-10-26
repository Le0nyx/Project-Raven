import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Centralized download utility for saving files to PUBLIC Downloads folder
/// Files saved here will appear in Android's Files app under "Recent" and "Downloads"
class DownloadHelper {
  /// Request storage permission for Android (no longer needed for scoped storage)
  static Future<bool> _requestStoragePermission() async {
    // Android 10+ uses scoped storage - no permission needed for public Downloads
    // iOS doesn't need permission for app documents
    return true;
  }

  /// Download a file to the PUBLIC Downloads folder (visible in file manager)
  /// Files will appear in Android's "Recent" files and "Downloads" folder
  /// 
  /// Returns the path where the file was saved
  /// Throws an exception if the download fails
  static Future<String> downloadFile({
    required String fileName,
    required List<int> bytes,
  }) async {
    String filePath;

    if (Platform.isAndroid) {
      try {
        // Request permission (no-op on Android 10+, but kept for backwards compatibility)
        await _requestStoragePermission();
        
        // Use the public Downloads folder - this is the KEY to making files appear in "Recent"
        // On Android 10+ (API 29+), apps can write to public Downloads with scoped storage
        final publicDownloads = Directory('/storage/emulated/0/Download');
        
        if (await publicDownloads.exists()) {
          // Generate unique filename if file already exists
          filePath = '${publicDownloads.path}/$fileName';
          var counter = 1;
          while (await File(filePath).exists()) {
            final nameParts = fileName.split('.');
            final ext = nameParts.length > 1 ? nameParts.last : '';
            final nameWithoutExt = nameParts.length > 1
                ? nameParts.sublist(0, nameParts.length - 1).join('.')
                : fileName;
            filePath = ext.isNotEmpty
                ? '${publicDownloads.path}/${nameWithoutExt}_$counter.$ext'
                : '${publicDownloads.path}/${fileName}_$counter';
            counter++;
          }
          
          final file = File(filePath);
          await file.writeAsBytes(bytes);
          
          // Set file permissions to be readable by other apps (important for "Recent" files)
          if (await file.exists()) {
            // This ensures the file is visible to the Files app
            await Process.run('chmod', ['644', filePath]);
          }
          
          return filePath;
        }
        
        // Fallback: Use app-specific external storage (still visible in file manager)
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          final downloadDir = Directory('${externalDir.path}/Downloads');
          if (!await downloadDir.exists()) {
            await downloadDir.create(recursive: true);
          }
          
          filePath = '${downloadDir.path}/$fileName';
          var counter = 1;
          while (await File(filePath).exists()) {
            final nameParts = fileName.split('.');
            final ext = nameParts.length > 1 ? nameParts.last : '';
            final nameWithoutExt = nameParts.length > 1
                ? nameParts.sublist(0, nameParts.length - 1).join('.')
                : fileName;
            filePath = ext.isNotEmpty
                ? '${downloadDir.path}/${nameWithoutExt}_$counter.$ext'
                : '${downloadDir.path}/${fileName}_$counter';
            counter++;
          }
          
          final file = File(filePath);
          await file.writeAsBytes(bytes);
          return filePath;
        }
        
        throw Exception('Could not access any downloads directory');
        
      } catch (e) {
        throw Exception('Failed to download file: $e');
      }
    } else if (Platform.isIOS) {
      // iOS uses app documents directory (accessible via Files app)
      final appDir = await getApplicationDocumentsDirectory();
      filePath = '${appDir.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(bytes);
      return filePath;
    } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // Desktop platforms use system Downloads folder
      final downloadsDir = await getDownloadsDirectory();
      if (downloadsDir == null) {
        throw Exception('Could not access downloads directory');
      }
      filePath = '${downloadsDir.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(bytes);
      return filePath;
    } else {
      throw Exception('Platform not supported');
    }
  }

  /// Download a text file to the PUBLIC Downloads folder
  /// 
  /// Returns the path where the file was saved
  /// Throws an exception if the download fails
  static Future<String> downloadTextFile({
    required String fileName,
    required String content,
  }) async {
    return downloadFile(
      fileName: fileName,
      bytes: content.codeUnits,
    );
  }

  /// Copy an existing file to the PUBLIC Downloads folder
  /// 
  /// Returns the path where the file was saved
  /// Throws an exception if the copy fails
  static Future<String> copyFileToDownloads({
    required String sourceFilePath,
    required String destinationFileName,
  }) async {
    final sourceFile = File(sourceFilePath);
    
    if (!await sourceFile.exists()) {
      throw Exception('Source file not found: $sourceFilePath');
    }

    final bytes = await sourceFile.readAsBytes();
    return downloadFile(
      fileName: destinationFileName,
      bytes: bytes,
    );
  }

  /// Sanitize a filename by removing invalid characters
  static String sanitizeFileName(String fileName) {
    // Remove invalid characters for file systems
    return fileName.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
  }
}
