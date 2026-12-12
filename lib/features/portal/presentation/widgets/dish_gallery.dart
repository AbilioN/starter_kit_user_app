import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/menu_entities.dart';

/// A dish's first photo, small; tapping it opens all of them (root docs/31
/// §3, §6). Nothing when the dish has no photo.
class DishThumbnail extends StatelessWidget {
  final MenuOption dish;
  final double size;

  const DishThumbnail({super.key, required this.dish, this.size = 56});

  @override
  Widget build(BuildContext context) {
    if (dish.photos.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: context.l10n.dishPhotos(dish.name),
      child: InkWell(
        key: Key('dish.photo.${dish.id}'),
        borderRadius: BorderRadius.circular(8),
        onTap: () => showDishGallery(context, dish),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  dish.photos.first.url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.restaurant),
                  ),
                ),
                if (dish.photos.length > 1)
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        child: Text('${dish.photos.length}', style: const TextStyle(color: Colors.white, fontSize: 11)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// All of a dish's photos, full screen, swiped through, with its name.
Future<void> showDishGallery(BuildContext context, MenuOption dish, {int initial = 0}) {
  return showDialog<void>(
    context: context,
    useSafeArea: false,
    builder: (_) => DishGallery(dish: dish, initial: initial),
  );
}

class DishGallery extends StatefulWidget {
  final MenuOption dish;
  final int initial;

  const DishGallery({super.key, required this.dish, this.initial = 0});

  @override
  State<DishGallery> createState() => _DishGalleryState();
}

class _DishGalleryState extends State<DishGallery> {
  late final PageController _pages = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photos = widget.dish.photos;
    return Dialog.fullscreen(
      key: const Key('dish.gallery'),
      backgroundColor: Colors.black,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          leading: IconButton(
            key: const Key('dish.gallery.close'),
            icon: const Icon(Icons.close),
            tooltip: l10n.commonClose,
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(widget.dish.name, key: const Key('dish.gallery.name')),
        ),
        body: Stack(
          children: [
            PageView.builder(
              key: const Key('dish.gallery.pages'),
              controller: _pages,
              itemCount: photos.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => InteractiveViewer(
                child: Center(
                  child: Image.network(
                    photos[i].url,
                    key: Key('dish.gallery.photo.${photos[i].id}'),
                    fit: BoxFit.contain,
                    semanticLabel: widget.dish.name,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 64),
                  ),
                ),
              ),
            ),
            if (photos.length > 1) ...[
              if (_index > 0)
                _Arrow(
                  button: const Key('dish.gallery.previous'),
                  alignment: Alignment.centerLeft,
                  icon: Icons.chevron_left,
                  tooltip: l10n.dishPhotoPrevious,
                  onPressed: () => _go(_index - 1),
                ),
              if (_index < photos.length - 1)
                _Arrow(
                  button: const Key('dish.gallery.next'),
                  alignment: Alignment.centerRight,
                  icon: Icons.chevron_right,
                  tooltip: l10n.dishPhotoNext,
                  onPressed: () => _go(_index + 1),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 24,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      child: Text(
                        l10n.dishPhotoPosition(_index + 1, photos.length),
                        key: const Key('dish.gallery.position'),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _go(int page) => _pages.animateToPage(page, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
}

/// Previous / next, for a mouse or a screen reader; a finger swipes.
class _Arrow extends StatelessWidget {
  final Alignment alignment;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Key button;

  const _Arrow({
    required this.button,
    required this.alignment,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: IconButton.filledTonal(key: button, icon: Icon(icon), tooltip: tooltip, onPressed: onPressed),
      ),
    );
  }
}
