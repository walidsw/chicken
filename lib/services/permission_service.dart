import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  Future<bool> requestCameraAndMicrophonePermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.microphone,
    ].request();

    return statuses[Permission.camera]!.isGranted &&
        statuses[Permission.microphone]!.isGranted;
  }

  Future<bool> hasPermissions() async {
    bool cameraGranted = await Permission.camera.isGranted;
    bool microphoneGranted = await Permission.microphone.isGranted;
    return cameraGranted && microphoneGranted;
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }
}
