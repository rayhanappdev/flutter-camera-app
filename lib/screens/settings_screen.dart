import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/capture_options.dart';
import '../models/photo_filter.dart';
import '../providers/camera_provider.dart';
import '../providers/gallery_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/section_header.dart';

/// Theme, camera defaults, storage summary and about section.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final settings = settingsProvider.settings;
    final stats = context.watch<GalleryProvider>().stats;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const SectionHeader(title: 'Appearance'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Dark'),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selection) =>
                  settingsProvider.setThemeMode(selection.first),
            ),
          ),
          const SectionHeader(title: 'Camera defaults'),
          SwitchListTile(
            secondary: const Icon(Icons.grid_3x3),
            title: const Text('Rule-of-thirds grid'),
            subtitle: const Text('Show the grid when the camera opens'),
            value: settings.gridEnabled,
            onChanged: settingsProvider.setGridEnabled,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.vibration),
            title: const Text('Shutter feedback'),
            subtitle: const Text('Haptic tap + flash animation on capture'),
            value: settings.shutterFeedback,
            onChanged: settingsProvider.setShutterFeedback,
          ),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: const Text('Default self-timer'),
            subtitle: Text(settings.defaultTimer.label),
            trailing: _ChoiceChips<TimerSetting>(
              values: TimerSetting.values,
              selected: settings.defaultTimer,
              labelOf: (t) => t.label,
              onSelected: settingsProvider.setDefaultTimer,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.high_quality_outlined),
            title: const Text('Resolution preset'),
            subtitle: Text(
              '${settings.resolution.label} — applies to photo & video',
            ),
            trailing: DropdownButton<ResolutionSetting>(
              value: settings.resolution,
              underline: const SizedBox.shrink(),
              items: [
                for (final value in ResolutionSetting.values)
                  DropdownMenuItem(value: value, child: Text(value.label)),
              ],
              onChanged: (value) {
                if (value == null) return;
                settingsProvider.setResolution(value);
                context.read<CameraProvider>().applyResolution(value);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.auto_fix_high_outlined),
            title: const Text('Default filter'),
            subtitle: Text(PhotoFilter.byId(settings.defaultFilterId).label),
            trailing: DropdownButton<String>(
              value: settings.defaultFilterId,
              underline: const SizedBox.shrink(),
              items: [
                for (final filter in PhotoFilter.all)
                  DropdownMenuItem(value: filter.id, child: Text(filter.label)),
              ],
              onChanged: (value) {
                if (value == null) return;
                settingsProvider.setDefaultFilter(value);
                context.read<CameraProvider>().setFilter(
                  PhotoFilter.byId(value),
                );
              },
            ),
          ),
          const SectionHeader(title: 'Storage'),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Captured media'),
            subtitle: Text(
              '${stats.photoCount} photos · ${stats.videoCount} videos · '
              '${stats.favouriteCount} favourites',
            ),
            trailing: Text(
              Formatters.fileSize(stats.totalBytes),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SectionHeader(title: 'About'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(
                          Icons.camera_alt,
                          color: scheme.onPrimaryContainer,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${AppConstants.appName} — ${AppConstants.appTagline}',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Version ${AppConstants.version}',
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'A full-featured Flutter camera: live filters baked '
                    'into saved photos, video recording, zoom & exposure '
                    'control, self-timer, composition guides and a built-in '
                    'gallery — all stored privately on your device.',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Built by ${AppConstants.author}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceChips<T> extends StatelessWidget {
  const _ChoiceChips({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final value in values) ...[
          ChoiceChip(
            label: Text(labelOf(value)),
            selected: value == selected,
            visualDensity: VisualDensity.compact,
            onSelected: (_) => onSelected(value),
          ),
          const SizedBox(width: 6),
        ],
      ],
    );
  }
}
