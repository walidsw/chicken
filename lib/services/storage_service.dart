import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// Saves captured files to the app's external storage directory.
/// Path: /storage/emulated/0/Android/data/<package>/files/SurveillanceCamera/
class StorageService {
  /// Returns the storage directory, creating it if needed
  /// Returns the public Documents directory
  Future<Directory> getStorageDirectory() async {
    // We use the universal Android public Documents directory path.
    // Creating folders and files here is allowed on Android 11+ for files the app owns.
    final dir = Directory('/storage/emulated/0/Documents/SurveillanceCamera');
    
    if (!await dir.exists()) {
      try {
        await dir.create(recursive: true);
      } catch (e) {
        // Fallback to internal app docs dir if permission fails
        final appDir = await getApplicationDocumentsDirectory();
        final fallbackDir = Directory(p.join(appDir.path, 'SurveillanceCamera'));
        if (!await fallbackDir.exists()) await fallbackDir.create(recursive: true);
        return fallbackDir;
      }
    }
    return dir;
  }

  /// Returns the full path to the storage directory as a string
  Future<String> getStoragePath() async {
    final dir = await getStorageDirectory();
    return dir.path;
  }

  /// Save a captured file with a timestamped mission-coded name
  Future<File> saveFile(File sourceFile, String extension) async {
    final dir = await getStorageDirectory();
    String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    String fileName = 'MISSION_$timestamp.$extension';
    final String filePath = p.join(dir.path, fileName);
    return await sourceFile.copy(filePath);
  }

  /// List all saved files
  Future<List<FileSystemEntity>> listSavedFiles() async {
    final dir = await getStorageDirectory();
    if (!await dir.exists()) return [];
    return dir.listSync()..sort((a, b) => b.path.compareTo(a.path));
  }
}
