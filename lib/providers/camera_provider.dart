import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import '../services/camera_service.dart';
import '../services/storage_service.dart';

enum CameraState { initial, ready, recording, gameOver, error }

class CameraProvider extends ChangeNotifier {
  final CameraService _cameraService = CameraService();
  final StorageService _storageService = StorageService();

  CameraState _state = CameraState.initial;
  String? _errorMessage;
  int _recordingSeconds = 0;
  int _targetDurationSeconds = 30; // Default for photo mode, overridden in video
  int _score = 0;
  Timer? _timer;
  double _progress = 0.0;

  CameraState get state => _state;
  String? get errorMessage => _errorMessage;
  int get recordingSeconds => _recordingSeconds;
  int get targetDurationSeconds => _targetDurationSeconds;
  int get score => _score;
  double get progress => _progress;
  CameraController? get controller => _cameraService.controller;

  void addScore(int points) {
    _score += points;
    notifyListeners();
  }

  void resetScore() {
    _score = 0;
    notifyListeners();
  }

  void resetToReady() {
    _state = CameraState.ready;
    resetScore();
  }

  Future<void> initialize() async {
    try {
      await _cameraService.initialize();
      _state = CameraState.ready;
      notifyListeners();
    } catch (e) {
      _state = CameraState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> takePhoto() async {
    try {
      XFile? file = await _cameraService.takePhoto();
      if (file != null) {
        await _storageService.saveFile(File(file.path), 'jpg');
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> startRecording(int durationSeconds) async {
    if (_state != CameraState.ready) return;
    
    try {
      await _cameraService.startVideoRecording();
      _state = CameraState.recording;
      _recordingSeconds = 0;
      _targetDurationSeconds = durationSeconds;
      _progress = 0.0;
      _startTimer();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> stopRecording() async {
    if (_state != CameraState.recording) return;

    try {
      _stopTimer();
      XFile? file = await _cameraService.stopVideoRecording();
      if (file != null) {
        await _storageService.saveFile(File(file.path), 'mp4');
      }
      _state = CameraState.gameOver;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _recordingSeconds++;
      _progress = _recordingSeconds / _targetDurationSeconds;
      
      if (_recordingSeconds >= _targetDurationSeconds) {
        stopRecording();
      } else {
        notifyListeners();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void releaseCamera() {
    _stopTimer();
    _cameraService.dispose();
  }

  @override
  void dispose() {
    _stopTimer();
    _cameraService.dispose();
    super.dispose();
  }
}
