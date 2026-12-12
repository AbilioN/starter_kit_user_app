/// The floor-plan document: the contract every client renders
/// (root docs/28 §4, §15.1).
///
/// One JSON document in centimetres. The panel draws it with Konva, the web
/// portal the same way, and this app with a CustomPainter; they share the
/// format, not code. Every element carries its centre, size and clockwise
/// rotation whatever its kind; points and seats are relative to that centre
/// and rotate with it.
///
/// These classes are plain immutable values with identity equality: a plan
/// may hold 3 000 elements, and deep equality on every bloc emit would cost
/// more than it buys. Fields this app does not model are kept in `extra` and
/// written back unchanged on save, so an older app never strips what a newer
/// editor added.
library;

class PlanKinds {
  static const rect = 'rect';
  static const circle = 'circle';
  static const ellipse = 'ellipse';
  static const polyline = 'polyline';
  static const polygon = 'polygon';
  static const arc = 'arc';
  static const text = 'text';
  static const icon = 'icon';

  static const all = [rect, circle, ellipse, polyline, polygon, arc, text, icon];

  static bool isKnown(String kind) => all.contains(kind);
}

class PlanLayers {
  static const structure = 'structure';
  static const furniture = 'furniture';
  static const annotation = 'annotation';

  /// Drawing order; seats come after all three.
  static const order = [structure, furniture, annotation];
}

/// A point in centimetres. Absolute (document) or relative to an element's
/// centre, depending on where it is used.
class PlanPoint {
  final double x;
  final double y;

  const PlanPoint(this.x, this.y);

  PlanPoint operator +(PlanPoint other) => PlanPoint(x + other.x, y + other.y);
  PlanPoint operator -(PlanPoint other) => PlanPoint(x - other.x, y - other.y);

  @override
  bool operator ==(Object other) => other is PlanPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'PlanPoint($x, $y)';
}

/// A seat: `<element>.s<n>`, relative to its element's centre.
class PlanSeat {
  final String id;
  final double x;
  final double y;
  final double rotation;

  /// "4" at a table, "C12" in a row.
  final String? label;

  /// The price-list key; empty means the default price.
  final String? section;

  /// The chair model's catalogue key. Readers ignore it.
  final String? chair;

  final Map<String, Object?> extra;

  const PlanSeat({
    required this.id,
    required this.x,
    required this.y,
    this.rotation = 0,
    this.label,
    this.section,
    this.chair,
    this.extra = const {},
  });
}

class PlanStyle {
  final String? fill;
  final String? stroke;
  final double? strokeWidth;

  /// A key of the document's `icons` dictionary.
  final String? icon;

  final Map<String, Object?> extra;

  const PlanStyle({this.fill, this.stroke, this.strokeWidth, this.icon, this.extra = const {}});
}

class PlanElement {
  final String id;

  /// A [PlanKinds] value; anything else is drawn as its bounding box.
  final String kind;
  final String layer;

  /// The catalogue key it was placed from.
  final String? type;
  final String? label;

  /// Centre, size and rotation (degrees clockwise), in centimetres.
  final double x;
  final double y;
  final double w;
  final double h;
  final double rotation;

  final PlanStyle? style;
  final Map<String, Object?> props;
  final List<PlanSeat> seats;

  /// polyline / polygon: relative to the centre, unrotated.
  final List<PlanPoint>? points;

  /// polyline: the wall's thickness.
  final double? thickness;

  /// text
  final String? text;
  final double? fontSize;

  /// arc (a door): how far it opens (default 90) and its leaves (1 or 2).
  final double? angle;
  final int? leaves;

  /// Everything else the document carried (`zone`, future fields).
  final Map<String, Object?> extra;

  const PlanElement({
    required this.id,
    required this.kind,
    required this.layer,
    this.type,
    this.label,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    this.rotation = 0,
    this.style,
    this.props = const {},
    this.seats = const [],
    this.points,
    this.thickness,
    this.text,
    this.fontSize,
    this.angle,
    this.leaves,
    this.extra = const {},
  });

  bool get isKnownKind => PlanKinds.isKnown(kind);

  /// A row's letter ("C"), when the element is a row of seats.
  String? get rowLabel {
    final value = props['row_label'];
    return value is String && value.isNotEmpty ? value : null;
  }

  PlanElement copyWith({
    double? x,
    double? y,
    double? rotation,
    String? label,
    List<PlanSeat>? seats,
  }) =>
      PlanElement(
        id: id,
        kind: kind,
        layer: layer,
        type: type,
        label: label ?? this.label,
        x: x ?? this.x,
        y: y ?? this.y,
        w: w,
        h: h,
        rotation: rotation ?? this.rotation,
        style: style,
        props: props,
        seats: seats ?? this.seats,
        points: points,
        thickness: thickness,
        text: text,
        fontSize: fontSize,
        angle: angle,
        leaves: leaves,
        extra: extra,
      );
}

class PlanDocument {
  final int schema;
  final String unit;
  final double boundsW;
  final double boundsH;

  /// SVG path data on a 24 × 24 viewbox, by catalogue key.
  final Map<String, String> icons;
  final List<PlanElement> elements;
  final Map<String, Object?> extra;

  const PlanDocument({
    this.schema = 1,
    this.unit = 'cm',
    required this.boundsW,
    required this.boundsH,
    this.icons = const {},
    this.elements = const [],
    this.extra = const {},
  });

  /// What version 0 of a structure is: an empty 20 × 15 m room.
  static const empty = PlanDocument(boundsW: 2000, boundsH: 1500);

  PlanElement? elementById(String id) {
    for (final element in elements) {
      if (element.id == id) return element;
    }
    return null;
  }

  int get seatCount => elements.fold(0, (sum, e) => sum + e.seats.length);

  PlanDocument copyWith({
    double? boundsW,
    double? boundsH,
    Map<String, String>? icons,
    List<PlanElement>? elements,
  }) =>
      PlanDocument(
        schema: schema,
        unit: unit,
        boundsW: boundsW ?? this.boundsW,
        boundsH: boundsH ?? this.boundsH,
        icons: icons ?? this.icons,
        elements: elements ?? this.elements,
        extra: extra,
      );
}
