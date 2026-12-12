import 'package:flutter/material.dart';

import '../utils/hex_color.dart';

/// A business's logo, degrading to a neutral mark: a business that uploaded
/// nothing, or a logo that fails to load, still gets a complete screen and
/// never a broken-image glyph.
class BrandLogo extends StatelessWidget {
  final String? url;
  final double size;
  final String? name;

  const BrandLogo({super.key, this.url, this.size = 40, this.name});

  @override
  Widget build(BuildContext context) {
    final fallback = _Initial(name: name, size: size);
    final link = url;
    if (link == null || link.isEmpty) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 5),
      child: Image.network(
        link,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  final String? name;
  final double size;

  const _Initial({this.name, required this.size});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final trimmed = name?.trim() ?? '';
    final letter = trimmed.isEmpty ? null : trimmed.substring(0, 1).toUpperCase();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(size / 5),
      ),
      alignment: Alignment.center,
      child: letter == null
          ? Icon(Icons.storefront_outlined, size: size * 0.6, color: scheme.onPrimaryContainer)
          : Text(
              letter,
              style: TextStyle(fontSize: size * 0.45, fontWeight: FontWeight.bold, color: scheme.onPrimaryContainer),
            ),
    );
  }
}

/// Paints a subtree in a business's colour: its primary seeds a Material 3
/// scheme, the way the app brands itself from a workspace's palette. A
/// business without a colour keeps the app's own.
class BrandTheme extends StatelessWidget {
  final String? primaryColor;
  final Widget child;

  const BrandTheme({super.key, required this.primaryColor, required this.child});

  @override
  Widget build(BuildContext context) {
    final seed = parseHexColor(primaryColor);
    if (seed == null) return child;
    final base = Theme.of(context);
    return Theme(
      data: base.copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: base.brightness),
      ),
      child: child,
    );
  }
}
