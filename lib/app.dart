import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'models/app_settings.dart';
import 'models/media_item.dart';
import 'providers/camera_provider.dart';
import 'providers/gallery_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_shell.dart';
import 'services/media_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'utils/constants.dart';

/// Root widget: wires services + providers, loads persisted state and
/// starts the camera with the user's saved defaults.
class LensBDApp extends StatefulWidget {
  const LensBDApp({super.key, this.storageService});

  /// Injectable for tests; a real one is created when null.
  final StorageService? storageService;

  @override
  State<LensBDApp> createState() => _LensBDAppState();
}

class _LensBDAppState extends State<LensBDApp> {
  late final StorageService _storage;
  late final MediaService _mediaService;
  late final SettingsProvider _settingsProvider;
  late final GalleryProvider _galleryProvider;
  late final CameraProvider _cameraProvider;

  @override
  void initState() {
    super.initState();
    _storage = widget.storageService ?? StorageService();
    _mediaService = MediaService(storage: _storage);

    _settingsProvider = SettingsProvider(onChanged: (_) => _persist());
    _galleryProvider = GalleryProvider(
      onChanged: (_) => _persist(),
      onDeleteFile: _mediaService.deleteMedia,
    );
    _cameraProvider = CameraProvider(
      onPhotoCaptured: (path, filter) async {
        final item = await _mediaService.savePhoto(
          sourcePath: path,
          filter: filter,
        );
        _galleryProvider.addItem(item);
      },
      onVideoRecorded: (path, duration) async {
        final item = await _mediaService.saveVideo(
          sourcePath: path,
          duration: duration,
        );
        _galleryProvider.addItem(item);
      },
    );

    _bootstrap();
  }

  Future<void> _persist() async {
    try {
      await _storage.saveState(
        settings: _settingsProvider.settings,
        items: _galleryProvider.items,
      );
    } catch (_) {
      // Persistence is best-effort; never crash the UI over a write error.
    }
  }

  Future<void> _bootstrap() async {
    AppSettings settings = const AppSettings();
    List<MediaItem> items = const [];
    try {
      final state = await _storage.loadState();
      settings = state.settings;
      items = state.items;
    } catch (_) {
      // Missing plugin / unreadable storage: run with defaults.
    }
    _settingsProvider.load(settings);
    _galleryProvider.load(items);

    // Drop records whose files were removed outside the app.
    try {
      final existing = <String>{};
      for (final item in items) {
        if (await File(item.path).exists()) existing.add(item.path);
      }
      _galleryProvider.retainExisting(existing);
    } catch (_) {
      // Keep records when existence cannot be verified.
    }

    await _cameraProvider.initialize(
      resolution: settings.resolution,
      gridEnabled: settings.gridEnabled,
      timer: settings.defaultTimer,
      defaultFilterId: settings.defaultFilterId,
    );
  }

  @override
  void dispose() {
    _cameraProvider.dispose();
    _galleryProvider.dispose();
    _settingsProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(
          value: _settingsProvider,
        ),
        ChangeNotifierProvider<GalleryProvider>.value(value: _galleryProvider),
        ChangeNotifierProvider<CameraProvider>.value(value: _cameraProvider),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settingsProvider.themeMode,
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
