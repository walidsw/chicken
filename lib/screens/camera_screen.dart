import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/camera_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/neon_button.dart';
import '../core/constants.dart';
import '../services/permission_service.dart';
import '../services/storage_service.dart';
import '../screens/theme_selector_screen.dart';
import '../widgets/bubble_game_overlay.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  final PermissionService _permissionService = PermissionService();
  final StorageService _storageService = StorageService();
  bool _initialized = false;
  bool _showSuccess = false;
  String _successMessage = "";
  bool _isCapturing = false;

  static const MethodChannel _fileManagerChannel =
      MethodChannel('com.surveillance.app/filemanager');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissionsAndInit();

    // Listen for camera errors
    context.read<CameraProvider>().addListener(_onCameraProviderChange);
  }

  void _onCameraProviderChange() {
    final provider = context.read<CameraProvider>();
    if (provider.errorMessage != null && provider.errorMessage!.isNotEmpty) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera Error: ${provider.errorMessage}')),
        );
        provider.clearError();
      }
    }
  }

  Future<void> _checkPermissionsAndInit() async {
    bool hasPermission = await _permissionService.hasPermissions();
    if (!hasPermission) {
      hasPermission = await _permissionService.requestCameraAndMicrophonePermissions();
    }

    if (hasPermission) {
      if (mounted) {
        await context.read<CameraProvider>().initialize();
        setState(() => _initialized = true);
      }
    } else {
      _showPermissionDeniedDialog();
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF151525),
        title: const Text("Oops!", style: TextStyle(color: Colors.redAccent)),
        content: const Text("This app needs camera and microphone access to work properly."),
        actions: [
          TextButton(
            onPressed: () => _permissionService.openSettings(),
            child: const Text("OPEN SETTINGS", style: TextStyle(color: Colors.blueAccent)),
          ),
        ],
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cameraProvider = context.read<CameraProvider>();
    if (cameraProvider.controller == null || !cameraProvider.controller!.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      cameraProvider.releaseCamera();
    } else if (state == AppLifecycleState.resumed) {
      cameraProvider.initialize();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _showSuccessIndicator(String message) {
    setState(() {
      _showSuccess = true;
      _successMessage = message;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _showSuccess = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;

    return Scaffold(
      body: Consumer<CameraProvider>(
        builder: (context, provider, child) {
          return Stack(
            children: [
              // FULL SCREEN cartoon background — this is ALL the user sees
              Positioned.fill(
                child: Image.asset(
                  theme.backgroundAsset,
                  fit: BoxFit.cover,
                ),
              ),

              // Loading spinner while camera initializes (blends into background)
              if (provider.state == CameraState.initial || !_initialized)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(120),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: CircularProgressIndicator(color: theme.primaryColor),
                  ),
                ),



              // Saved files shortcut button (top-right) - hidden during game and game over
              if (provider.state != CameraState.recording && provider.state != CameraState.gameOver)
                Positioned(
                  top: 50,
                  right: 16,
                  child: GestureDetector(
                    onTap: () => _openFileManager(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.buttonBackgroundColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: theme.accentColor.withAlpha(150), width: 1.5),
                        boxShadow: [
                          BoxShadow(color: theme.accentColor.withAlpha(50), blurRadius: 10),
                        ],
                      ),
                      child: Icon(Icons.star, color: theme.accentColor, size: 24),
                    ),
                  ),
                ),

              // The Bubble Game Overlay - strictly visible ONLY when recording
              if (provider.state == CameraState.recording)
                const Positioned.fill(
                  child: BubbleGameOverlay(),
                ),

              // Game Over Screen Overlay
              if (provider.state == CameraState.gameOver)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withAlpha(200),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "GAME OVER",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "TOTAL SCORE: ${provider.score}",
                          style: TextStyle(
                            color: theme.accentColor,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 60),
                        NeonButton(
                          label: "CONTINUE",
                          primaryColor: theme.primaryColor,
                          backgroundColor: theme.buttonBackgroundColor,
                          onPressed: () => provider.resetToReady(),
                        ),
                      ],
                    ),
                  ),
                ),

              // Success animation overlay
              if (_showSuccess)
                Center(
                  child: AnimatedOpacity(
                    opacity: _showSuccess ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: theme.buttonBackgroundColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: theme.primaryColor, width: 1.5),
                        boxShadow: [
                          BoxShadow(color: theme.primaryColor.withAlpha(80), blurRadius: 20),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, color: theme.primaryColor, size: 28),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              _successMessage,
                              style: TextStyle(color: theme.overlayTextColor, fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Action buttons at the bottom. Hidden when game/recording is active or game over
              if (provider.state != CameraState.recording && provider.state != CameraState.gameOver)
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      NeonButton(
                        label: AppConstants.photoButtonLabel,
                        primaryColor: theme.primaryColor,
                        backgroundColor: theme.buttonBackgroundColor,
                        onPressed: (!_initialized || _isCapturing) ? () {} : () => _takePhoto(provider),
                      ),
                      NeonButton(
                        label: AppConstants.videoButtonLabel,
                        isRecording: provider.state == CameraState.recording,
                        primaryColor: theme.accentColor,
                        backgroundColor: theme.buttonBackgroundColor,
                        onPressed: (!_initialized || _isCapturing) ? () {} : () => _showDurationPicker(provider),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _takePhoto(CameraProvider provider) async {
    setState(() => _isCapturing = true);
    await provider.takePhoto();
    _showSuccessIndicator(AppConstants.photoSavedMessage);
    
    // Navigate strictly after photo is taken
    if (mounted) {
      setState(() => _isCapturing = false);
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ThemeSelectorScreen()),
      );
    }
  }

  void _showDurationPicker(CameraProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF151525),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white24, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "CHOOSE GAME TIME",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
            ),
            _buildDurationOption(provider, 1),
            _buildDurationOption(provider, 2),
            _buildDurationOption(provider, 3),
            _buildDurationOption(provider, 5),
            _buildDurationOption(provider, 10),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationOption(CameraProvider provider, int minutes) {
    return ListTile(
      title: Center(
        child: Text(
          "$minutes Minute${minutes > 1 ? 's' : ''}",
          style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      onTap: () {
        Navigator.pop(context); // Close sheet
        provider.startRecording(minutes * 60);
      },
    );
  }



  /// Opens the system file manager directly to the saved files folder
  Future<void> _openFileManager() async {
    try {
      final path = await _storageService.getStoragePath();
      await _fileManagerChannel.invokeMethod('openFolder', {'path': path});
    } catch (e) {
      // Fallback: try generic file manager intent
      try {
        final path = await _storageService.getStoragePath();
        await _fileManagerChannel.invokeMethod('openFolder', {'path': path});
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open file manager'), behavior: SnackBarBehavior.floating),
          );
        }
      }
    }
  }


}
