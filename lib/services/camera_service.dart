import 'dart:ui' show Offset;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import '../models/capture_options.dart';

/// Lifecycle state of the camera hardware.
enum CameraStatus {
  /// Not started yet / released (app paused).
  idle,

  /// Opening the camera.
  initializing,

  /// Preview is live.
  ready,

  /// Device/emulator reported no cameras.
  noCamera,

  /// Permission denied or another camera error (see message).
  error,
}

/// Thin, testable wrapper around the `camera` plugin.
///
/// Owns the [CameraController], remembers the chosen lens/flash/zoom/
/// exposure, and converts plugin errors into friendly messages.
class CameraService {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  CameraDescription? _activeCamera;
  ResolutionSetting _resolution = ResolutionSetting.high;
  FlashSetting _flash = FlashSetting.off;

  CameraController? get controller => _controller;
  List<CameraDescription> get cameras => _cameras;
  CameraDescription? get activeCamera => _activeCamera;
  FlashSetting get flash => _flash;
  ResolutionSetting get resolution => _resolution;

  bool get isReady => _controller != null && _controller!.value.isInitialized;
  bool get isRecording => _controller?.value.isRecordingVideo ?? false;
  bool get isTakingPicture => _controller?.value.isTakingPicture ?? false;
  bool get hasFrontAndBack =>
      _cameras.any((c) => c.lensDirection == CameraLensDirection.front) &&
      _cameras.any((c) => c.lensDirection == CameraLensDirection.back);
  bool get isFrontCamera =>
      _activeCamera?.lensDirection == CameraLensDirection.front;

  /// Discovers cameras and opens the back camera (or the first one).
  /// Returns a status + optional error message instead of throwing.
  Future<({CameraStatus status, String? message})> initialize({
    ResolutionSetting resolution = ResolutionSetting.high,
    CameraLensDirection preferredLens = CameraLensDirection.back,
  }) async {
    _resolution = resolution;
    try {
      _cameras = await availableCameras();
    } on CameraException catch (e) {
      return (status: CameraStatus.error, message: friendlyError(e));
    } catch (_) {
      // Missing plugin / unsupported platform (e.g. widget tests).
      return (status: CameraStatus.noCamera, message: null);
    }
    if (_cameras.isEmpty) {
      return (status: CameraStatus.noCamera, message: null);
    }
    final chosen = _cameras.firstWhere(
      (c) => c.lensDirection == preferredLens,
      orElse: () => _cameras.first,
    );
    return _open(chosen);
  }

  Future<({CameraStatus status, String? message})> _open(
    CameraDescription description,
  ) async {
    await disposeController();
    final controller = CameraController(
      description,
      _resolution.preset,
      enableAudio: true,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    _controller = controller;
    _activeCamera = description;
    try {
      await controller.initialize();
      await _applyFlash();
      return (status: CameraStatus.ready, message: null);
    } on CameraException catch (e) {
      await disposeController();
      return (status: CameraStatus.error, message: friendlyError(e));
    } catch (e) {
      await disposeController();
      return (
        status: CameraStatus.error,
        message: 'Could not open the camera. Please try again.',
      );
    }
  }

  /// Reopens the camera with a new resolution (settings change).
  Future<({CameraStatus status, String? message})> setResolution(
    ResolutionSetting resolution,
  ) async {
    _resolution = resolution;
    final active = _activeCamera;
    if (active == null) return initialize(resolution: resolution);
    return _open(active);
  }

  /// Switches between front and back cameras.
  Future<({CameraStatus status, String? message})> switchCamera() async {
    if (_cameras.length < 2) {
      return (status: CameraStatus.ready, message: null);
    }
    final targetDirection = isFrontCamera
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    final target = _cameras.firstWhere(
      (c) => c.lensDirection == targetDirection,
      orElse: () => _cameras.first,
    );
    return _open(target);
  }

  Future<void> setFlash(FlashSetting flash) async {
    _flash = flash;
    await _applyFlash();
  }

  Future<void> _applyFlash() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.setFlashMode(_flash.pluginMode);
    } on CameraException catch (e) {
      debugPrint('LensBD flash error: ${e.code}');
    }
  }

  Future<({double min, double max})> zoomRange() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return (min: 1.0, max: 1.0);
    }
    try {
      final min = await controller.getMinZoomLevel();
      final max = await controller.getMaxZoomLevel();
      return (min: min, max: max);
    } on CameraException {
      return (min: 1.0, max: 1.0);
    }
  }

  Future<void> setZoom(double value) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.setZoomLevel(value);
    } on CameraException catch (e) {
      debugPrint('LensBD zoom error: ${e.code}');
    }
  }

  Future<({double min, double max, double step})> exposureRange() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return (min: 0.0, max: 0.0, step: 0.1);
    }
    try {
      final min = await controller.getMinExposureOffset();
      final max = await controller.getMaxExposureOffset();
      final step = await controller.getExposureOffsetStepSize();
      return (min: min, max: max, step: step == 0 ? 0.1 : step);
    } on CameraException {
      return (min: 0.0, max: 0.0, step: 0.1);
    }
  }

  Future<void> setExposureOffset(double value) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.setExposureOffset(value);
    } on CameraException catch (e) {
      debugPrint('LensBD exposure error: ${e.code}');
    }
  }

  /// Tap-to-focus + tap-to-expose at a normalized (0..1) preview point.
  Future<void> setFocusAndExposurePoint(Offset point) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.setFocusPoint(point);
      await controller.setExposurePoint(point);
    } on CameraException catch (e) {
      debugPrint('LensBD focus error: ${e.code}');
    }
  }

  /// Takes a photo; returns the temp file path or null on failure.
  Future<String?> takePicture() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isTakingPicture) {
      return null;
    }
    try {
      final file = await controller.takePicture();
      return file.path;
    } on CameraException catch (e) {
      debugPrint('LensBD capture error: ${e.code} ${e.description}');
      return null;
    }
  }

  Future<bool> startVideoRecording() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isRecordingVideo) {
      return false;
    }
    try {
      await controller.prepareForVideoRecording();
      await controller.startVideoRecording();
      return true;
    } on CameraException catch (e) {
      debugPrint('LensBD record error: ${e.code} ${e.description}');
      return false;
    }
  }

  /// Stops recording; returns the temp file path or null on failure.
  Future<String?> stopVideoRecording() async {
    final controller = _controller;
    if (controller == null || !controller.value.isRecordingVideo) {
      return null;
    }
    try {
      final file = await controller.stopVideoRecording();
      return file.path;
    } on CameraException catch (e) {
      debugPrint('LensBD stop error: ${e.code} ${e.description}');
      return null;
    }
  }

  /// Releases the controller (app paused / switching lenses).
  Future<void> disposeController() async {
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      try {
        await controller.dispose();
      } catch (_) {
        // Already disposed by the platform; nothing to do.
      }
    }
  }

  /// Maps plugin error codes to user-friendly text.
  static String friendlyError(CameraException e) {
    switch (e.code) {
      case 'CameraAccessDenied':
      case 'CameraAccessDeniedWithoutPrompt':
      case 'CameraAccessRestricted':
        return 'Camera permission was denied. Allow camera access in '
            'system settings, then tap Retry.';
      case 'AudioAccessDenied':
      case 'AudioAccessDeniedWithoutPrompt':
      case 'AudioAccessRestricted':
        return 'Microphone permission was denied, so video cannot record '
            'sound. Allow microphone access, then tap Retry.';
      case 'cameraNotFound':
      case 'NoCameraAvailable':
        return 'No camera was found on this device.';
      default:
        return e.description?.isNotEmpty == true
            ? e.description!
            : 'Something went wrong with the camera (${e.code}).';
    }
  }
}
