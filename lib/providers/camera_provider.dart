import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/capture_options.dart';
import '../models/photo_filter.dart';
import '../services/camera_service.dart';

/// UI state for the camera screen, backed by [CameraService].
class CameraProvider extends ChangeNotifier {
  CameraProvider({
    CameraService? service,
    this._onPhotoCaptured,
    this._onVideoRecorded,
  }) : _service = service ?? CameraService();

  final CameraService _service;
  final Future<void> Function(String path, PhotoFilter filter)?
  _onPhotoCaptured;
  final Future<void> Function(String path, Duration duration)? _onVideoRecorded;

  CameraStatus _status = CameraStatus.idle;
  String? _errorMessage;
  CaptureMode _mode = CaptureMode.photo;
  TimerSetting _timer = TimerSetting.off;
  bool _gridEnabled = true;
  AspectGuide _aspectGuide = AspectGuide.full;
  PhotoFilter _filter = PhotoFilter.none;

  double _zoom = 1.0;
  double _minZoom = 1.0;
  double _maxZoom = 1.0;
  double _exposure = 0.0;
  double _minExposure = 0.0;
  double _maxExposure = 0.0;

  bool _isCapturing = false;
  bool _isRecording = false;
  Duration _recordingDuration = Duration.zero;
  Timer? _recordingTimer;
  int _countdownRemaining = 0;
  bool _countdownCancelled = false;
  Offset? _focusPoint;
  int _shutterFlashCount = 0;
  ResolutionSetting _resolution = ResolutionSetting.high;
  bool _disposed = false;

  CameraService get service => _service;
  CameraController? get controller => _service.controller;
  CameraStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isReady => _status == CameraStatus.ready && _service.isReady;
  CaptureMode get mode => _mode;
  FlashSetting get flash => _service.flash;
  TimerSetting get timer => _timer;
  bool get gridEnabled => _gridEnabled;
  AspectGuide get aspectGuide => _aspectGuide;
  PhotoFilter get filter => _filter;
  double get zoom => _zoom;
  double get minZoom => _minZoom;
  double get maxZoom => _maxZoom;
  double get exposure => _exposure;
  double get minExposure => _minExposure;
  double get maxExposure => _maxExposure;
  bool get hasExposureControl => _maxExposure > _minExposure;
  bool get isCapturing => _isCapturing;
  bool get isRecording => _isRecording;
  Duration get recordingDuration => _recordingDuration;
  int get countdownRemaining => _countdownRemaining;
  bool get isCountingDown => _countdownRemaining > 0;
  Offset? get focusPoint => _focusPoint;
  int get shutterFlashCount => _shutterFlashCount;
  bool get canSwitchCamera => _service.hasFrontAndBack;
  bool get isFrontCamera => _service.isFrontCamera;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Opens the camera, applying the user's saved defaults.
  Future<void> initialize({
    required ResolutionSetting resolution,
    required bool gridEnabled,
    required TimerSetting timer,
    required String defaultFilterId,
  }) async {
    _resolution = resolution;
    _gridEnabled = gridEnabled;
    _timer = timer;
    _filter = PhotoFilter.byId(defaultFilterId);
    _status = CameraStatus.initializing;
    _errorMessage = null;
    _notify();
    final result = await _service.initialize(resolution: resolution);
    await _afterOpen(result);
  }

  Future<void> retry() => initialize(
    resolution: _resolution,
    gridEnabled: _gridEnabled,
    timer: _timer,
    defaultFilterId: _filter.id,
  );

  Future<void> _afterOpen(
    ({CameraStatus status, String? message}) result,
  ) async {
    _status = result.status;
    _errorMessage = result.message;
    if (_status == CameraStatus.ready) {
      final zoomRange = await _service.zoomRange();
      _minZoom = zoomRange.min;
      _maxZoom = zoomRange.max;
      _zoom = _zoom.clamp(_minZoom, _maxZoom);
      if (_zoom != 1.0) await _service.setZoom(_zoom);
      final exposureRange = await _service.exposureRange();
      _minExposure = exposureRange.min;
      _maxExposure = exposureRange.max;
      _exposure = _exposure.clamp(_minExposure, _maxExposure);
    }
    _notify();
  }

  /// App went to background: release the camera hardware.
  Future<void> handlePaused() async {
    if (_isRecording) {
      await stopRecording();
    }
    _cancelCountdown();
    await _service.disposeController();
    if (_status == CameraStatus.ready) {
      _status = CameraStatus.idle;
      _notify();
    }
  }

  /// App returned to foreground: reopen the camera if it was released.
  Future<void> handleResumed() async {
    if (_status == CameraStatus.idle) {
      await retry();
    }
  }

  Future<void> applyResolution(ResolutionSetting resolution) async {
    if (resolution == _resolution && isReady) return;
    _resolution = resolution;
    if (_status == CameraStatus.noCamera) return;
    _status = CameraStatus.initializing;
    _notify();
    final result = await _service.setResolution(resolution);
    await _afterOpen(result);
  }

  Future<void> switchCamera() async {
    if (!isReady || _isRecording) return;
    _status = CameraStatus.initializing;
    _notify();
    final result = await _service.switchCamera();
    _zoom = 1.0;
    _exposure = 0.0;
    _focusPoint = null;
    await _afterOpen(result);
  }

  void setMode(CaptureMode mode) {
    if (_isRecording || mode == _mode) return;
    _mode = mode;
    _notify();
  }

  Future<void> cycleFlash() async {
    await _service.setFlash(flash.next);
    _notify();
  }

  void cycleTimer() {
    _timer = _timer.next;
    _notify();
  }

  void toggleGrid() {
    _gridEnabled = !_gridEnabled;
    _notify();
  }

  void cycleAspectGuide() {
    _aspectGuide = _aspectGuide.next;
    _notify();
  }

  void setFilter(PhotoFilter filter) {
    _filter = filter;
    _notify();
  }

  Future<void> setZoom(double value) async {
    _zoom = value.clamp(_minZoom, _maxZoom);
    _notify();
    await _service.setZoom(_zoom);
  }

  Future<void> setExposure(double value) async {
    _exposure = value.clamp(_minExposure, _maxExposure);
    _notify();
    await _service.setExposureOffset(_exposure);
  }

  /// Tap-to-focus: [normalized] is 0..1 across the preview.
  Future<void> tapToFocus(Offset normalized) async {
    _focusPoint = normalized;
    _notify();
    await _service.setFocusAndExposurePoint(normalized);
    // Fade the focus ring out after a moment.
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (_focusPoint == normalized) {
        _focusPoint = null;
        _notify();
      }
    });
  }

  void _cancelCountdown() {
    _countdownCancelled = true;
    _countdownRemaining = 0;
  }

  void cancelCountdown() {
    _cancelCountdown();
    _notify();
  }

  /// Shutter press: photo (with optional self-timer) or video start/stop.
  /// Returns an error message to show, or null on success.
  Future<String?> pressShutter({required bool shutterFeedback}) async {
    if (!isReady || _isCapturing || isCountingDown) return null;
    if (_mode == CaptureMode.video) {
      return _isRecording
          ? stopRecording()
          : startRecording(shutterFeedback: shutterFeedback);
    }
    if (_timer.seconds > 0) {
      final completed = await _runCountdown();
      if (!completed) return null;
    }
    return _capturePhoto(shutterFeedback: shutterFeedback);
  }

  Future<bool> _runCountdown() async {
    _countdownCancelled = false;
    for (var remaining = _timer.seconds; remaining > 0; remaining--) {
      if (_countdownCancelled) {
        _countdownRemaining = 0;
        _notify();
        return false;
      }
      _countdownRemaining = remaining;
      _notify();
      HapticFeedback.selectionClick();
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    _countdownRemaining = 0;
    _notify();
    return !_countdownCancelled;
  }

  Future<String?> _capturePhoto({required bool shutterFeedback}) async {
    _isCapturing = true;
    _notify();
    try {
      final path = await _service.takePicture();
      if (path == null) return 'Could not take the photo. Try again.';
      if (shutterFeedback) {
        HapticFeedback.mediumImpact();
        _shutterFlashCount++;
        _notify();
      }
      await _onPhotoCaptured?.call(path, _filter);
      return null;
    } finally {
      _isCapturing = false;
      _notify();
    }
  }

  Future<String?> startRecording({required bool shutterFeedback}) async {
    final started = await _service.startVideoRecording();
    if (!started) return 'Could not start recording. Try again.';
    _isRecording = true;
    _recordingDuration = Duration.zero;
    if (shutterFeedback) HapticFeedback.mediumImpact();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _recordingDuration += const Duration(seconds: 1);
      _notify();
    });
    _notify();
    return null;
  }

  Future<String?> stopRecording() async {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    final duration = _recordingDuration;
    final path = await _service.stopVideoRecording();
    _isRecording = false;
    _recordingDuration = Duration.zero;
    _notify();
    if (path == null) return 'Recording could not be saved.';
    await _onVideoRecorded?.call(path, duration);
    return null;
  }

  @override
  void dispose() {
    _disposed = true;
    _recordingTimer?.cancel();
    _service.disposeController();
    super.dispose();
  }
}
