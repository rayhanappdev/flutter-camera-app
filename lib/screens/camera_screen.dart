import 'dart:io';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/capture_options.dart';
import '../providers/camera_provider.dart';
import '../providers/gallery_provider.dart';
import '../providers/settings_provider.dart';
import '../services/camera_service.dart';
import '../theme/app_colors.dart';
import '../widgets/aspect_guide_overlay.dart';
import '../widgets/camera_top_bar.dart';
import '../widgets/countdown_overlay.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_strip.dart';
import '../widgets/focus_indicator.dart';
import '../widgets/grid_overlay.dart';
import '../widgets/mode_switch.dart';
import '../widgets/recording_indicator.dart';
import '../widgets/shutter_button.dart';
import '../widgets/zoom_control.dart';

/// Full-screen camera: live preview with filters, grid, aspect guides,
/// tap-to-focus, pinch/slider zoom, exposure, self-timer, photo + video.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, required this.onOpenGallery});

  final VoidCallback onOpenGallery;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  double _pinchStartZoom = 1.0;
  bool _showAdjustments = false;
  int _lastFlashCount = 0;
  bool _flashVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final camera = context.read<CameraProvider>();
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      camera.handlePaused();
    } else if (state == AppLifecycleState.resumed) {
      camera.handleResumed();
    }
  }

  Future<void> _pressShutter() async {
    final camera = context.read<CameraProvider>();
    final feedback = context.read<SettingsProvider>().settings.shutterFeedback;
    final error = await camera.pressShutter(shutterFeedback: feedback);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    } else if (camera.mode == CaptureMode.photo) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo saved to gallery'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  void _maybeFlash(CameraProvider camera) {
    if (camera.shutterFlashCount != _lastFlashCount) {
      _lastFlashCount = camera.shutterFlashCount;
      _flashVisible = true;
      Future<void>.delayed(const Duration(milliseconds: 140), () {
        if (mounted) setState(() => _flashVisible = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final camera = context.watch<CameraProvider>();
    _maybeFlash(camera);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: switch (camera.status) {
          CameraStatus.idle ||
          CameraStatus.initializing => const _CameraLoading(),
          CameraStatus.noCamera => EmptyState(
            icon: Icons.no_photography_outlined,
            title: 'No camera available',
            message:
                'LensBD could not find a camera on this device. '
                'Your gallery and settings still work below.',
            actionLabel: 'Retry',
            onAction: camera.retry,
          ),
          CameraStatus.error => EmptyState(
            icon: Icons.camera_alt_outlined,
            title: 'Camera unavailable',
            message: camera.errorMessage ?? 'Something went wrong.',
            actionLabel: 'Retry',
            onAction: camera.retry,
          ),
          CameraStatus.ready => _buildCamera(context, camera),
        },
      ),
    );
  }

  Widget _buildCamera(BuildContext context, CameraProvider camera) {
    final controller = camera.controller;
    if (controller == null || !controller.value.isInitialized) {
      return const _CameraLoading();
    }
    final latest = context.watch<GalleryProvider>().latest;
    final previewSize = controller.value.previewSize;

    return Column(
      children: [
        const SizedBox(height: 8),
        CameraTopBar(
          flash: camera.flash,
          timer: camera.timer,
          gridEnabled: camera.gridEnabled,
          aspectGuide: camera.aspectGuide,
          enabled: !camera.isRecording,
          onFlashTap: camera.cycleFlash,
          onTimerTap: camera.cycleTimer,
          onGridTap: camera.toggleGrid,
          onAspectTap: camera.cycleAspectGuide,
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onTapDown: (details) {
                    final box = context.findRenderObject() as RenderBox?;
                    if (box == null) return;
                    final local = box.globalToLocal(details.globalPosition);
                    camera.tapToFocus(
                      Offset(
                        (local.dx / constraints.maxWidth).clamp(0.0, 1.0),
                        (local.dy / constraints.maxHeight).clamp(0.0, 1.0),
                      ),
                    );
                  },
                  onScaleStart: (_) => _pinchStartZoom = camera.zoom,
                  onScaleUpdate: (details) {
                    if (details.scale != 1.0) {
                      camera.setZoom(_pinchStartZoom * details.scale);
                    }
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Live preview, cover-fitted and filter-tinted.
                      FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: previewSize?.height ?? constraints.maxWidth,
                          height: previewSize?.width ?? constraints.maxHeight,
                          child: ColorFiltered(
                            colorFilter: ColorFilter.matrix(
                              camera.filter.matrix,
                            ),
                            child: CameraPreview(controller),
                          ),
                        ),
                      ),
                      if (camera.gridEnabled) const GridOverlay(),
                      AspectGuideOverlay(guide: camera.aspectGuide),
                      if (camera.focusPoint != null)
                        FocusIndicator(normalized: camera.focusPoint!),
                      if (camera.isRecording)
                        Positioned(
                          top: 14,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: RecordingIndicator(
                              duration: camera.recordingDuration,
                            ),
                          ),
                        ),
                      if (_flashVisible) const ColoredBox(color: Colors.white),
                      if (camera.isCountingDown)
                        CountdownOverlay(
                          remaining: camera.countdownRemaining,
                          onCancel: camera.cancelCountdown,
                        ),
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: _AdjustmentsToggle(
                          active: _showAdjustments,
                          onTap: () => setState(
                            () => _showAdjustments = !_showAdjustments,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        if (_showAdjustments) ...[
          const SizedBox(height: 10),
          ZoomExposureControl(
            zoom: camera.zoom,
            minZoom: camera.minZoom,
            maxZoom: camera.maxZoom,
            exposure: camera.exposure,
            minExposure: camera.minExposure,
            maxExposure: camera.maxExposure,
            showExposure: camera.hasExposureControl,
            onZoomChanged: camera.setZoom,
            onExposureChanged: camera.setExposure,
          ),
        ],
        const SizedBox(height: 10),
        if (camera.mode == CaptureMode.photo)
          FilterStrip(
            selected: camera.filter,
            enabled: !camera.isCapturing,
            onSelected: camera.setFilter,
          ),
        const SizedBox(height: 6),
        ModeSwitch(
          mode: camera.mode,
          enabled: !camera.isRecording,
          onChanged: camera.setMode,
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _LastCaptureThumbnail(
                path: latest?.isPhoto == true ? latest!.path : null,
                isVideo: latest?.isVideo ?? false,
                onTap: widget.onOpenGallery,
              ),
              ShutterButton(
                mode: camera.mode,
                isRecording: camera.isRecording,
                enabled: !camera.isCapturing && !camera.isCountingDown,
                onPressed: _pressShutter,
              ),
              _SwitchCameraButton(
                enabled: camera.canSwitchCamera && !camera.isRecording,
                isFront: camera.isFrontCamera,
                onTap: camera.switchCamera,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _CameraLoading extends StatelessWidget {
  const _CameraLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: AppColors.accent),
          SizedBox(height: 16),
          Text('Opening camera…', style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _AdjustmentsToggle extends StatelessWidget {
  const _AdjustmentsToggle({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.accent : AppColors.overlayScrim,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(
            Icons.tune,
            color: active ? Colors.black87 : Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _LastCaptureThumbnail extends StatelessWidget {
  const _LastCaptureThumbnail({
    required this.path,
    required this.isVideo,
    required this.onTap,
  });

  final String? path;
  final bool isVideo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white, width: 2),
          color: Colors.white12,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: path != null
              ? Image.file(
                  File(path!),
                  fit: BoxFit.cover,
                  cacheWidth: 160,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.photo_library, color: Colors.white),
                )
              : Icon(
                  isVideo ? Icons.videocam : Icons.photo_library_outlined,
                  color: Colors.white,
                ),
        ),
      ),
    );
  }
}

class _SwitchCameraButton extends StatelessWidget {
  const _SwitchCameraButton({
    required this.enabled,
    required this.isFront,
    required this.onTap,
  });

  final bool enabled;
  final bool isFront;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.4,
      child: Material(
        color: AppColors.overlayScrim,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Icon(
              isFront ? Icons.camera_front : Icons.cameraswitch_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
