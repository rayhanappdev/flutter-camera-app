import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/media_item.dart';
import '../models/photo_filter.dart';
import '../providers/gallery_provider.dart';
import '../utils/formatters.dart';

/// Full-screen media view: pinch-zoom photo (or video placeholder with
/// metadata), favourite toggle and delete with confirmation.
class MediaDetailScreen extends StatelessWidget {
  const MediaDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context) {
    final gallery = context.watch<GalleryProvider>();
    MediaItem? item;
    for (final candidate in gallery.items) {
      if (candidate.id == itemId) item = candidate;
    }
    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Media')),
        body: const Center(child: Text('This item no longer exists.')),
      );
    }
    final media = item;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          media.fileName,
          style: const TextStyle(fontSize: 15, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: Icon(
              media.isFavourite ? Icons.favorite : Icons.favorite_border,
              color: media.isFavourite ? Colors.redAccent : Colors.white,
            ),
            tooltip: media.isFavourite
                ? 'Remove from favourites'
                : 'Add to favourites',
            onPressed: () => gallery.toggleFavourite(media),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            tooltip: 'Delete',
            onPressed: () => _confirmDelete(context, gallery, media),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: media.isPhoto
                ? InteractiveViewer(
                    minScale: 1,
                    maxScale: 5,
                    child: Center(
                      child: Image.file(
                        File(media.path),
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white54,
                          size: 64,
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.play_circle_outline,
                          color: Colors.white,
                          size: 84,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Video · ${Formatters.duration(media.duration ?? Duration.zero)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            'Saved in the LensBD gallery folder. Open it '
                            'with your device video player to watch.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white60),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          _MetadataPanel(item: media),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    GalleryProvider gallery,
    MediaItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this item?'),
        content: Text(
          '${item.fileName} will be permanently deleted from LensBD.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await gallery.deleteItem(item);
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Deleted')));
      }
    }
  }
}

class _MetadataPanel extends StatelessWidget {
  const _MetadataPanel({required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String)>[
      (
        Icons.calendar_today_outlined,
        'Captured',
        Formatters.dateTime(item.capturedAt),
      ),
      (Icons.storage_outlined, 'Size', Formatters.fileSize(item.sizeBytes)),
      if (item.isPhoto)
        (
          Icons.photo_size_select_large_outlined,
          'Dimensions',
          Formatters.dimensions(item.width, item.height),
        ),
      if (item.isPhoto)
        (
          Icons.auto_fix_high_outlined,
          'Filter',
          PhotoFilter.byId(item.filterId).label,
        ),
      if (item.isVideo)
        (
          Icons.timer_outlined,
          'Duration',
          Formatters.duration(item.duration ?? Duration.zero),
        ),
      (Icons.folder_outlined, 'Location', item.path),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
      decoration: const BoxDecoration(
        color: Color(0xFF141414),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (icon, label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 17, color: Colors.white54),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 92,
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
