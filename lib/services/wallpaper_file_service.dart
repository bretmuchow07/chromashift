import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Helper service to safely persist user-selected wallpapers inside the app's
/// private internal storage sandbox. This eliminates the need for broad storage
/// permissions (READ_MEDIA_IMAGES / READ_EXTERNAL_STORAGE) and ensures files
/// persist across device reboots and cache purges.
class WallpaperFileService {
  static Future<String> persistPickedImage({
    required String sourcePath,
    required String fileName,
  }) async {
    if (kIsWeb) return sourcePath;

    try {
      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) {
        return sourcePath;
      }

      final appDocDir = await getApplicationDocumentsDirectory();
      final wallpapersDir = Directory(p.join(appDocDir.path, 'wallpapers'));

      if (!await wallpapersDir.exists()) {
        await wallpapersDir.create(recursive: true);
      }

      // Sanitize file name to prevent directory traversal
      final cleanName = p.basename(fileName).replaceAll(RegExp(r'[^\w\.-]'), '_');
      final uniqueFileName = '${DateTime.now().millisecondsSinceEpoch}_$cleanName';
      final targetPath = p.join(wallpapersDir.path, uniqueFileName);

      final targetFile = await sourceFile.copy(targetPath);
      debugPrint('WallpaperFileService: Persisted wallpaper to internal storage: ${targetFile.path}');
      return targetFile.path;
    } catch (e) {
      debugPrint('WallpaperFileService: Failed to persist image to internal storage: $e');
      return sourcePath;
    }
  }

  /// Safely removes a wallpaper file from internal storage when deleted by the user.
  static Future<void> deleteWallpaperFile(String filePath) async {
    if (kIsWeb) return;

    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        debugPrint('WallpaperFileService: Deleted wallpaper file: $filePath');
      }
    } catch (e) {
      debugPrint('WallpaperFileService: Could not delete file $filePath: $e');
    }
  }

  /// Calculates the total bytes stored in the private wallpapers directory.
  static Future<int> getTotalStorageBytes() async {
    if (kIsWeb) return 0;

    try {
      final appDocDir = await getApplicationDocumentsDirectory();
      final wallpapersDir = Directory(p.join(appDocDir.path, 'wallpapers'));
      if (!await wallpapersDir.exists()) return 0;

      int total = 0;
      await for (final entity in wallpapersDir.list(recursive: false, followLinks: false)) {
        if (entity is File) {
          total += await entity.length();
        }
      }
      return total;
    } catch (e) {
      debugPrint('WallpaperFileService: Error calculating storage size: $e');
      return 0;
    }
  }

  /// Formats byte count into human-readable string (e.g. "4.2 MB").
  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = 0;
    double d = bytes.toDouble();
    while (d >= 1024 && i < suffixes.length - 1) {
      d /= 1024;
      i++;
    }
    return '${d.toStringAsFixed(1)} ${suffixes[i]}';
  }
}
