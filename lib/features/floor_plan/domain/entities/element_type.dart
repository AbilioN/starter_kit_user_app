/// A furniture type from the business's catalogue: the palette a client adds
/// from when their space is adaptable (root docs/29 §5.7 `GET /element-types`,
/// docs/28 §5, §15.5).
///
/// The palette is the only thing that reads the catalogue. Readers never do:
/// a placed element carries its own style and icon (§4.2).
class ElementType {
  final String key;

  /// Already in the reader's language.
  final String label;

  /// table, row, seating, shape, structure, zone, service, decor, marker,
  /// annotation.
  final String category;
  final String kind;

  /// Absent from the portal's shape: the portal palette is the furniture layer.
  final String layer;
  final double defaultW;
  final double defaultH;
  final SeatRule? seatRule;
  final String? fill;
  final String? stroke;
  final double? strokeWidth;

  /// SVG path data, 24 × 24 viewbox.
  final String? icon;

  /// Kind-specific starting values: thickness, angle, leaves, zone, text,
  /// font_size, points.
  final Map<String, Object?> defaults;

  const ElementType({
    required this.key,
    required this.label,
    required this.category,
    required this.kind,
    this.layer = 'furniture',
    required this.defaultW,
    required this.defaultH,
    this.seatRule,
    this.fill,
    this.stroke,
    this.strokeWidth,
    this.icon,
    this.defaults = const {},
  });
}

/// Where the editor puts seats (root docs/28 §15.2).
class SeatRule {
  /// around, sides, row or single.
  final String type;

  /// around: how many.
  final int count;

  /// sides and row: centimetres between seats.
  final double spacing;

  /// sides: one more seat at each end.
  final bool ends;

  const SeatRule({required this.type, this.count = 0, this.spacing = 0, this.ends = false});

  static const around = 'around';
  static const sides = 'sides';
  static const row = 'row';
  static const single = 'single';
}
