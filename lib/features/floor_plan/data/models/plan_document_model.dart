import '../../../../core/utils/json_read.dart';
import '../../domain/entities/element_type.dart';
import '../../domain/entities/plan_document.dart';

/// Reads and writes the plan document JSON (root docs/28 §4.1, §15.1).
///
/// Lenient on the way in — a reader never fails on a document (§4.2): an
/// element without an id or a kind is skipped, a field of the wrong type is
/// treated as absent. On the way out every key the app does not model is
/// written back as it came, so saving a plan never strips what a newer editor
/// put in it.
class PlanDocumentModel {
  static const _documentKeys = {'schema', 'unit', 'bounds', 'icons', 'elements'};
  static const _elementKeys = {
    'id', 'kind', 'layer', 'type', 'label', 'x', 'y', 'w', 'h', 'rotation', 'style', 'props', //
    'seats', 'points', 'thickness', 'text', 'font_size', 'angle', 'leaves',
  };
  static const _seatKeys = {'id', 'x', 'y', 'rotation', 'label', 'section', 'chair'};
  static const _styleKeys = {'fill', 'stroke', 'stroke_width', 'icon'};

  static PlanDocument? fromJsonOrNull(dynamic raw) {
    final json = asMapOrNull(raw);
    return json == null ? null : fromJson(json);
  }

  static PlanDocument fromJson(dynamic raw) {
    final json = asMap(raw, 'plan document');
    final bounds = asMapOrNull(json['bounds']) ?? const {};
    final icons = <String, String>{};
    final rawIcons = asMapOrNull(json['icons']);
    rawIcons?.forEach((key, value) {
      if (value is String) icons[key] = value;
    });

    final elements = <PlanElement>[];
    for (final item in asList(json['elements'])) {
      final element = _element(item);
      if (element != null) elements.add(element);
    }

    return PlanDocument(
      schema: readInt(json, 'schema', 1),
      unit: readString(json, 'unit', 'cm'),
      boundsW: readDouble(bounds, 'w', 2000),
      boundsH: readDouble(bounds, 'h', 1500),
      icons: icons,
      elements: elements,
      extra: _rest(json, _documentKeys),
    );
  }

  static Map<String, dynamic> toJson(PlanDocument doc) => {
        ...doc.extra,
        'schema': doc.schema,
        'unit': doc.unit,
        'bounds': {'w': doc.boundsW, 'h': doc.boundsH},
        'icons': doc.icons,
        'elements': [for (final e in doc.elements) _elementJson(e)],
      };

  static PlanElement? _element(dynamic raw) {
    final json = asMapOrNull(raw);
    if (json == null) return null;
    final id = readStringOrNull(json, 'id');
    final kind = readStringOrNull(json, 'kind');
    if (id == null || kind == null) return null;

    final style = asMapOrNull(json['style']);
    final props = asMapOrNull(json['props']);

    return PlanElement(
      id: id,
      kind: kind,
      layer: readString(json, 'layer', PlanLayers.furniture),
      type: readStringOrNull(json, 'type'),
      label: readStringOrNull(json, 'label'),
      x: readDouble(json, 'x'),
      y: readDouble(json, 'y'),
      w: readDouble(json, 'w', 1),
      h: readDouble(json, 'h', 1),
      rotation: readDouble(json, 'rotation'),
      style: style == null
          ? null
          : PlanStyle(
              fill: style['fill'] is String ? style['fill'] as String : null,
              stroke: style['stroke'] is String ? style['stroke'] as String : null,
              strokeWidth: toDouble(style['stroke_width']),
              icon: style['icon'] is String ? style['icon'] as String : null,
              extra: _rest(style, _styleKeys),
            ),
      props: props == null ? const {} : Map<String, Object?>.from(props),
      seats: [
        for (final seat in asList(json['seats']))
          if (_seat(seat) case final PlanSeat s) s,
      ],
      points: _points(json['points']),
      thickness: toDouble(json['thickness']),
      text: json['text'] is String ? json['text'] as String : null,
      fontSize: toDouble(json['font_size']),
      angle: toDouble(json['angle']),
      leaves: toDouble(json['leaves'])?.round(),
      extra: _rest(json, _elementKeys),
    );
  }

  static PlanSeat? _seat(dynamic raw) {
    final json = asMapOrNull(raw);
    if (json == null) return null;
    final id = readStringOrNull(json, 'id');
    if (id == null) return null;
    return PlanSeat(
      id: id,
      x: readDouble(json, 'x'),
      y: readDouble(json, 'y'),
      rotation: readDouble(json, 'rotation'),
      label: readStringOrNull(json, 'label'),
      section: readStringOrNull(json, 'section'),
      chair: readStringOrNull(json, 'chair'),
      extra: _rest(json, _seatKeys),
    );
  }

  static List<PlanPoint>? _points(dynamic raw) {
    if (raw is! List) return null;
    final points = <PlanPoint>[];
    for (final p in raw) {
      if (p is List && p.length >= 2) {
        final x = toDouble(p[0]);
        final y = toDouble(p[1]);
        if (x != null && y != null) points.add(PlanPoint(x, y));
      }
    }
    return points;
  }

  static Map<String, dynamic> _elementJson(PlanElement e) {
    final style = e.style;
    return {
      ...e.extra,
      'id': e.id,
      'kind': e.kind,
      'layer': e.layer,
      if (e.type != null) 'type': e.type,
      if (e.label != null && e.label!.isNotEmpty) 'label': e.label,
      'x': e.x,
      'y': e.y,
      'w': e.w,
      'h': e.h,
      'rotation': e.rotation,
      if (style != null)
        'style': {
          ...style.extra,
          'fill': style.fill,
          'stroke': style.stroke,
          'stroke_width': style.strokeWidth,
          'icon': style.icon,
        },
      if (e.props.isNotEmpty) 'props': e.props,
      if (e.seats.isNotEmpty)
        'seats': [
          for (final s in e.seats)
            {
              ...s.extra,
              'id': s.id,
              'x': s.x,
              'y': s.y,
              'rotation': s.rotation,
              if (s.label != null) 'label': s.label,
              if (s.section != null) 'section': s.section,
              if (s.chair != null) 'chair': s.chair,
            },
        ],
      if (e.points != null) 'points': [for (final p in e.points!) [p.x, p.y]],
      if (e.thickness != null) 'thickness': e.thickness,
      if (e.text != null) 'text': e.text,
      if (e.fontSize != null) 'font_size': e.fontSize,
      if (e.angle != null) 'angle': e.angle,
      if (e.leaves != null) 'leaves': e.leaves,
    };
  }

  static Map<String, Object?> _rest(Map<String, dynamic> json, Set<String> known) => {
        for (final entry in json.entries)
          if (!known.contains(entry.key)) entry.key: entry.value,
      };
}

/// `GET /element-types` rows (root docs/29 §5.7; docs/28 §15.5):
/// `{ key, label, category, kind, default_w, default_h, seat_rule, style,
/// icon, defaults }`.
class ElementTypeModel {
  static ElementType fromJson(dynamic raw) {
    final json = asMap(raw, 'element type');
    final style = asMapOrNull(json['style']) ?? const {};
    final key = readString(json, 'key');
    final category = readString(json, 'category', 'decor');
    return ElementType(
      key: key,
      label: readStringOrNull(json, 'label') ?? key,
      category: category,
      kind: readString(json, 'kind', PlanKinds.rect),
      // The portal's shape has no `layer`; its catalogue is the furniture
      // layer. An annotation type, if one ever comes through, keeps its own.
      layer: readStringOrNull(json, 'layer') ?? (category == 'annotation' ? PlanLayers.annotation : PlanLayers.furniture),
      defaultW: readDouble(json, 'default_w', 100),
      defaultH: readDouble(json, 'default_h', 100),
      seatRule: seatRuleFromJson(json['seat_rule']),
      fill: style['fill'] is String ? style['fill'] as String : null,
      stroke: style['stroke'] is String ? style['stroke'] as String : null,
      strokeWidth: toDouble(style['stroke_width']),
      icon: readStringOrNull(json, 'icon'),
      defaults: asMapOrNull(json['defaults']) ?? const {},
    );
  }

  static SeatRule? seatRuleFromJson(dynamic raw) {
    final json = asMapOrNull(raw);
    if (json == null) return null;
    final type = readStringOrNull(json, 'type');
    if (type == null) return null;
    return SeatRule(
      type: type,
      count: readInt(json, 'count'),
      spacing: readDouble(json, 'spacing'),
      ends: readBool(json, 'ends'),
    );
  }
}
