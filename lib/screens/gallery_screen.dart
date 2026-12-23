import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/capture_options.dart';
import '../providers/gallery_provider.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/media_tile.dart';
import 'media_detail_screen.dart';

/// Gallery grid with filter chips and storage statistics.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key, required this.onOpenCamera});

  final VoidCallback onOpenCamera;

  @override
  Widget build(BuildContext context) {
    final gallery = context.watch<GalleryProvider>();
    final stats = gallery.stats;
    final visible = gallery.visibleItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gallery'),
        actions: [
          if (!gallery.isLoading && stats.totalCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${Formatters.compactCount(stats.totalCount)} items · '
                  '${Formatters.fileSize(stats.totalBytes)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
        ],
      ),
      body: gallery.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _StatsRow(gallery: gallery),
                _FilterChips(gallery: gallery),
                Expanded(
                  child: visible.isEmpty
                      ? EmptyState(
                          icon: gallery.filter == GalleryFilter.favourites
                              ? Icons.favorite_border
                              : Icons.photo_library_outlined,
                          title: switch (gallery.filter) {
                            GalleryFilter.all => 'No captures yet',
                            GalleryFilter.photos => 'No photos yet',
                            GalleryFilter.videos => 'No videos yet',
                            GalleryFilter.favourites => 'No favourites yet',
                          },
                          message: gallery.filter == GalleryFilter.favourites
                              ? 'Tap the heart on any photo or video to '
                                    'keep it here.'
                              : 'Take your first photo or video with '
                                    'LensBD and it will appear here.',
                          actionLabel: 'Open camera',
                          onAction: onOpenCamera,
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                              ),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final item = visible[index];
                            return MediaTile(
                              item: item,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      MediaDetailScreen(itemId: item.id),
                                ),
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

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.gallery});

  final GalleryProvider gallery;

  @override
  Widget build(BuildContext context) {
    final stats = gallery.stats;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          _StatCard(
            icon: Icons.photo_outlined,
            label: 'Photos',
            value: '${stats.photoCount}',
          ),
          const SizedBox(width: 10),
          _StatCard(
            icon: Icons.videocam_outlined,
            label: 'Videos',
            value: '${stats.videoCount}',
          ),
          const SizedBox(width: 10),
          _StatCard(
            icon: Icons.favorite_outline,
            label: 'Favourites',
            value: '${stats.favouriteCount}',
          ),
          const SizedBox(width: 10),
          _StatCard(
            icon: Icons.storage_outlined,
            label: 'Storage',
            value: Formatters.fileSize(stats.totalBytes),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, size: 18, color: scheme.primary),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              Text(
                label,
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.gallery});

  final GalleryProvider gallery;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          for (final filter in GalleryFilter.values) ...[
            ChoiceChip(
              label: Text(filter.label),
              selected: gallery.filter == filter,
              onSelected: (_) => gallery.setFilter(filter),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
