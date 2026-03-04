import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import '../providers/theme_provider.dart';

/// In-app file viewer showing all saved photos and videos.
/// Also shows the directory path so users can navigate via file manager.
class SavedFilesScreen extends StatefulWidget {
  const SavedFilesScreen({super.key});

  @override
  State<SavedFilesScreen> createState() => _SavedFilesScreenState();
}

class _SavedFilesScreenState extends State<SavedFilesScreen> {
  final StorageService _storageService = StorageService();
  List<FileSystemEntity> _files = [];
  String _storagePath = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    final files = await _storageService.listSavedFiles();
    final path = await _storageService.getStoragePath();
    if (mounted) {
      setState(() {
        _files = files;
        _storagePath = path;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Saved Files', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: theme.primaryColor))
          : Column(
              children: [
                // Path info card — tap to copy
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: _storagePath));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Path copied! Open your file manager and paste this path.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.buttonBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: theme.primaryColor.withAlpha(100)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.folder_open, color: theme.primaryColor, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Storage Location', style: TextStyle(color: Colors.white70, fontSize: 12)),
                              const SizedBox(height: 4),
                              Text(
                                _storagePath,
                                style: TextStyle(color: theme.primaryColor, fontSize: 11),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.copy, color: theme.primaryColor.withAlpha(150), size: 20),
                      ],
                    ),
                  ),
                ),

                // File count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(
                        '${_files.length} file${_files.length != 1 ? 's' : ''} saved',
                        style: const TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(Icons.refresh, color: theme.primaryColor, size: 22),
                        onPressed: () {
                          setState(() => _loading = true);
                          _loadFiles();
                        },
                      ),
                    ],
                  ),
                ),

                // File list
                Expanded(
                  child: _files.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.folder_off, color: Colors.white24, size: 64),
                              const SizedBox(height: 12),
                              const Text('No files yet', style: TextStyle(color: Colors.white38)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _files.length,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemBuilder: (context, index) {
                            final file = _files[index];
                            final name = file.path.split('/').last;
                            final isVideo = name.endsWith('.mp4');
                            final stat = File(file.path).statSync();
                            final sizeKB = (stat.size / 1024).toStringAsFixed(1);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF252545),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: (isVideo ? theme.accentColor : theme.primaryColor).withAlpha(40),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      isVideo ? Icons.videocam : Icons.photo_camera,
                                      color: isVideo ? theme.accentColor : theme.primaryColor,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${isVideo ? "Video" : "Photo"} • $sizeKB KB',
                                          style: const TextStyle(color: Colors.white38, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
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
