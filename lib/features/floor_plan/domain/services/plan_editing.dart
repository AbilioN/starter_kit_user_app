import 'dart:math' as math;

import '../entities/element_type.dart';
import '../entities/plan_document.dart';
import 'plan_geometry.dart';

/// What a client may do to their event's furniture when the space is
/// adaptable (root docs/29 §1.5, §6): move, rotate, add from the palette,
/// delete. Every operation returns a new document; nothing is mutated.
///
/// Adding a table places its seats from the type's rule, as the panel's
/// editor does (`starter_kit_nuxt_admin/utils/plans/factory.ts`, `seats.ts`).
/// The server never recomputes seats, so a table added here must arrive with
/// them; the formulas are the panel's, to the decimal.
class PlanEditing {
  /// Distance from a table's edge to the centre of its chairs (§15.2).
  static const double seatOffset = 35;

  /// Moves an element by a delta, keeping its centre inside the room: the
  /// server refuses a centre outside the bounds.
  static PlanDocument move(PlanDocument doc, String id, double dx, double dy) =>
      _update(doc, id, (e) => e.copyWith(
            x: PlanGeometry.round1(_clamp(e.x + dx, 0, doc.boundsW)),
            y: PlanGeometry.round1(_clamp(e.y + dy, 0, doc.boundsH)),
          ));

  /// Puts an element's centre at a point, inside the room.
  static PlanDocument moveTo(PlanDocument doc, String id, PlanPoint centre) =>
      _update(doc, id, (e) => e.copyWith(
            x: PlanGeometry.round1(_clamp(centre.x, 0, doc.boundsW)),
            y: PlanGeometry.round1(_clamp(centre.y, 0, doc.boundsH)),
          ));

  /// Turns an element clockwise by [degrees] (negative turns it back). Its
  /// seats, being relative to its centre, turn with it.
  static PlanDocument rotate(PlanDocument doc, String id, double degrees) =>
      _update(doc, id, (e) => e.copyWith(rotation: PlanGeometry.normaliseRotation(e.rotation + degrees)));

  static PlanDocument delete(PlanDocument doc, String id) =>
      doc.copyWith(elements: doc.elements.where((e) => e.id != id).toList());

  /// A new element of [type] centred on [at], added on top. Returns the new
  /// document and the element's id.
  ///
  /// [typesByKey] tells which of the document's elements are rows, for the
  /// next row letter.
  static (PlanDocument, String) add(
    PlanDocument doc,
    ElementType type,
    PlanPoint at, {
    Map<String, ElementType> typesByKey = const {},
    math.Random? random,
  }) {
    final taken = doc.elements.map((e) => e.id).toSet();
    final id = newElementId(taken, random);
    final w = type.defaultW;
    final h = type.defaultH;
    final d = type.defaults;

    final extra = <String, Object?>{};
    if (d['zone'] is Map) {
      final zone = d['zone'] as Map;
      extra['zone'] = {'standing_per_m2': zone['standing_per_m2']};
    }

    var thickness = _num(d['thickness']);
    List<PlanPoint>? points;
    var height = h;
    if (type.kind == PlanKinds.polyline) {
      thickness ??= 20;
      points = [PlanPoint(PlanGeometry.round1(-w / 2), 0), PlanPoint(PlanGeometry.round1(w / 2), 0)];
      height = thickness;
    } else if (type.kind == PlanKinds.polygon) {
      points = _defaultPoints(d['points']) ??
          [
            PlanPoint(-w / 2, -h / 2),
            PlanPoint(w / 2, -h / 2),
            PlanPoint(w / 2, h / 2),
            PlanPoint(-w / 2, h / 2),
          ].map((p) => PlanPoint(PlanGeometry.round1(p.x), PlanGeometry.round1(p.y))).toList();
    }

    final icons = Map<String, String>.from(doc.icons);
    String? iconKey;
    if (type.icon != null && type.icon!.isNotEmpty) {
      icons[type.key] = type.icon!;
      iconKey = type.key;
    }

    String? label;
    final props = <String, Object?>{};
    if (type.category == 'table' && type.seatRule != null) {
      final n = nextTableNumber(doc);
      label = '$n';
      props['table_number'] = n;
    }
    if (type.category == 'row') {
      props['row_label'] = nextRowLabel(doc, typesByKey);
    }

    var element = PlanElement(
      id: id,
      kind: type.kind,
      layer: type.layer,
      type: type.key,
      label: label,
      x: PlanGeometry.round1(_clamp(at.x, 0, doc.boundsW)),
      y: PlanGeometry.round1(_clamp(at.y, 0, doc.boundsH)),
      w: w,
      h: height,
      rotation: 0,
      style: PlanStyle(
        fill: type.fill,
        stroke: type.stroke,
        strokeWidth: type.strokeWidth,
        icon: iconKey,
      ),
      props: props,
      points: points,
      thickness: thickness,
      text: d['text'] is String ? d['text'] as String : null,
      fontSize: _num(d['font_size']),
      angle: _num(d['angle']),
      leaves: _num(d['leaves'])?.round(),
      extra: extra,
    );

    final rule = type.seatRule;
    if (rule != null) {
      element = element.copyWith(seats: seatsFor(element, rule));
    }

    return (doc.copyWith(icons: icons, elements: [...doc.elements, element]), id);
  }

  /// `e` + 8 random base36 characters: inside the server's `^[A-Za-z0-9_-]{1,40}$`.
  static String newElementId(Set<String> taken, [math.Random? random]) {
    final rng = random ?? math.Random.secure();
    const alphabet = '0123456789abcdefghijklmnopqrstuvwxyz';
    while (true) {
      final buffer = StringBuffer('e');
      for (var i = 0; i < 8; i++) {
        buffer.write(alphabet[rng.nextInt(alphabet.length)]);
      }
      final id = buffer.toString();
      if (!taken.contains(id)) return id;
    }
  }

  /// One more than the highest table number in the document.
  static int nextTableNumber(PlanDocument doc) {
    var max = 0;
    for (final element in doc.elements) {
      final value = element.props['table_number'];
      final n = value is num ? value.toInt() : int.tryParse('${value ?? ''}');
      if (n != null && n > max) max = n;
    }
    return max + 1;
  }

  /// A for the first row in the document, then B, …
  static String nextRowLabel(PlanDocument doc, Map<String, ElementType> typesByKey) {
    final rows = doc.elements
        .where((e) => e.rowLabel != null || (e.type != null && typesByKey[e.type]?.category == 'row'))
        .length;
    return rowLetter(rows);
  }

  /// "A", "B", … "Z", "AA", "AB", … for the n-th row (0-based).
  static String rowLetter(int n) {
    var s = '';
    var i = n;
    do {
      s = String.fromCharCode(65 + (i % 26)) + s;
      i = (i ~/ 26) - 1;
    } while (i >= 0);
    return s;
  }

  /// The seats a rule gives an element: ids `<element>.s<n>`, labels "1"… at
  /// a table and `"<row><n>"` in a row.
  static List<PlanSeat> seatsFor(PlanElement element, SeatRule rule) {
    final spots = seatSpots(rule, element.w, element.h);
    return [
      for (var i = 0; i < spots.length; i++)
        PlanSeat(
          id: '${element.id}.s${i + 1}',
          x: spots[i].x,
          y: spots[i].y,
          rotation: spots[i].rotation,
          label: rule.type == SeatRule.row ? '${element.rowLabel ?? ''}${i + 1}' : '${i + 1}',
        ),
    ];
  }

  /// Seat positions relative to the centre, unrotated (§15.2):
  /// around N from the top clockwise; sides clockwise from the top-left; row
  /// left to right; single at the centre.
  static List<({double x, double y, double rotation})> seatSpots(SeatRule rule, double w, double h) {
    final r1 = PlanGeometry.round1;
    switch (rule.type) {
      case SeatRule.around:
        final n = math.max(0, rule.count);
        final r = math.max(w, h) / 2 + seatOffset;
        return [
          for (var i = 0; i < n; i++)
            (
              x: r1(r * math.sin(i * 2 * math.pi / n)),
              y: r1(-r * math.cos(i * 2 * math.pi / n)),
              rotation: r1(i * 360 / n),
            ),
        ];
      case SeatRule.sides:
        final along = _alongX(w, rule.spacing);
        final top = r1(-(h / 2 + seatOffset));
        final bottom = r1(h / 2 + seatOffset);
        final end = r1(w / 2 + seatOffset);
        return [
          for (final x in along) (x: x, y: top, rotation: 0.0),
          if (rule.ends) (x: end, y: 0.0, rotation: 90.0),
          for (final x in along.reversed) (x: x, y: bottom, rotation: 180.0),
          if (rule.ends) (x: r1(-(w / 2 + seatOffset)), y: 0.0, rotation: 270.0),
        ];
      case SeatRule.row:
        return [for (final x in _alongX(w, rule.spacing)) (x: x, y: 0.0, rotation: 0.0)];
      case SeatRule.single:
        return [(x: 0.0, y: 0.0, rotation: 0.0)];
      default:
        return const [];
    }
  }

  /// floor(w/S) positions centred along the width.
  static List<double> _alongX(double w, double spacing) {
    if (!(spacing > 0)) return const [];
    final n = math.max(0, (w / spacing).floor());
    final offset = (w - n * spacing) / 2;
    return [for (var i = 0; i < n; i++) PlanGeometry.round1(-w / 2 + offset + spacing / 2 + i * spacing)];
  }

  static List<PlanPoint>? _defaultPoints(Object? raw) {
    if (raw is! List || raw.length < 3) return null;
    final points = <PlanPoint>[];
    for (final p in raw) {
      if (p is! List || p.length < 2) return null;
      final x = _num(p[0]);
      final y = _num(p[1]);
      if (x == null || y == null) return null;
      points.add(PlanPoint(PlanGeometry.round1(x), PlanGeometry.round1(y)));
    }
    return points;
  }

  static PlanDocument _update(PlanDocument doc, String id, PlanElement Function(PlanElement) change) =>
      doc.copyWith(elements: [for (final e in doc.elements) e.id == id ? change(e) : e]);

  static double _clamp(double v, double min, double max) => v < min ? min : (v > max ? max : v);

  static double? _num(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
