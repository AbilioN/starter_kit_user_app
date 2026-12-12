import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

import '../../../../core/utils/hex_color.dart';
import '../../domain/entities/plan_document.dart';
import '../../domain/services/plan_geometry.dart';

/// How a seat is coloured on the seating tab (root docs/29 §6.4).
enum SeatVisual { free, mine, taken, highlighted }

/// Maps document centimetres onto the widget: one uniform scale and an
/// offset that centres the room (docs/28 §4.2, "one scale factor").
class PlanFit {
  final double scale;
  final Offset origin;

  const PlanFit(this.scale, this.origin);

  factory PlanFit.of(Size viewport, double boundsW, double boundsH, {double padding = 12}) {
    final w = math.max(1.0, viewport.width - 2 * padding);
    final h = math.max(1.0, viewport.height - 2 * padding);
    final scale = math.max(1e-6, math.min(w / math.max(boundsW, 1), h / math.max(boundsH, 1)));
    final origin = Offset(
      (viewport.width - boundsW * scale) / 2,
      (viewport.height - boundsH * scale) / 2,
    );
    return PlanFit(scale, origin);
  }

  PlanPoint toDocument(Offset local) =>
      PlanPoint((local.dx - origin.dx) / scale, (local.dy - origin.dy) / scale);

  Offset toLocal(PlanPoint p) => Offset(p.x * scale + origin.dx, p.y * scale + origin.dy);

  @override
  bool operator ==(Object other) => other is PlanFit && other.scale == scale && other.origin == origin;

  @override
  int get hashCode => Object.hash(scale, origin);
}

/// Draws a plan document the way the panel's Konva components do
/// (`starter_kit_nuxt_admin/components/plans/PlanElementNode.vue`,
/// `PlanSeatsNode.vue`): the room's structure underneath, then the event's
/// furniture and annotations, then seats on top.
///
/// The canvas is scaled once to centimetres, so every size below is in the
/// document's units. A kind this app does not know is drawn as its dashed
/// bounding box with its label — never an error.
class PlanPainter extends CustomPainter {
  final PlanDocument? structure;
  final PlanDocument plan;
  final PlanFit fit;
  final Map<String, SeatVisual> seatStates;
  final bool showSeatLabels;
  final String? selectedElementId;
  final Color selectionColor;

  PlanPainter({
    required this.structure,
    required this.plan,
    required this.fit,
    this.seatStates = const {},
    this.showSeatLabels = false,
    this.selectedElementId,
    this.selectionColor = const Color(0xFF2563EB),
  });

  static const _seatStroke = Color(0xFF64748B);
  static const _seatFill = {
    SeatVisual.free: Color(0xFFFFFFFF),
    SeatVisual.mine: Color(0xFF16A34A),
    // Grey, as the web portal draws it: someone else's, not an error.
    SeatVisual.taken: Color(0xFF94A3B8),
    SeatVisual.highlighted: Color(0xFF2563EB),
  };

  /// Parsed icon paths, by their SVG data: a plan repeats the same few icons
  /// on many elements, and parsing is the expensive part.
  static final Map<String, Path> _pathCache = {};

  static Path? iconPath(String? data) {
    if (data == null || data.isEmpty) return null;
    final cached = _pathCache[data];
    if (cached != null) return cached;
    try {
      final path = parseSvgPathData(data);
      if (_pathCache.length > 256) _pathCache.clear();
      _pathCache[data] = path;
      return path;
    } catch (_) {
      return null;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(fit.origin.dx, fit.origin.dy);
    canvas.scale(fit.scale);

    final room = Rect.fromLTWH(0, 0, plan.boundsW, plan.boundsH);
    canvas.drawRect(room, Paint()..color = Colors.white);
    canvas.drawRect(
      room,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFCBD5E1)
        ..strokeWidth = 1.5 / fit.scale,
    );

    for (final layer in PlanLayers.order) {
      for (final doc in [structure, plan]) {
        if (doc == null) continue;
        for (final element in doc.elements) {
          if (element.layer == layer) _drawElement(canvas, element, doc.icons);
        }
      }
    }
    // Elements in a layer this app does not know still get drawn, above.
    for (final doc in [structure, plan]) {
      if (doc == null) continue;
      for (final element in doc.elements) {
        if (!PlanLayers.order.contains(element.layer)) _drawElement(canvas, element, doc.icons);
      }
    }

    for (final element in plan.elements) {
      if (element.seats.isNotEmpty) _drawSeats(canvas, element);
    }

    final selected = selectedElementId == null ? null : plan.elementById(selectedElementId!);
    if (selected != null) _drawSelection(canvas, selected);

    canvas.restore();
  }

  void _inFrame(Canvas canvas, PlanElement e, void Function() draw) {
    canvas.save();
    canvas.translate(e.x, e.y);
    if (e.rotation != 0) canvas.rotate(PlanGeometry.toRadians(e.rotation));
    draw();
    canvas.restore();
  }

  void _drawElement(Canvas canvas, PlanElement e, Map<String, String> icons) {
    _inFrame(canvas, e, () {
      final style = e.style;
      final box = Rect.fromCenter(center: Offset.zero, width: e.w, height: e.h);
      final iconData = style?.icon == null ? null : icons[style!.icon];
      final icon = iconPath(iconData);
      final fill = parseHexColor(style?.fill);
      final stroke = parseHexColor(style?.stroke);
      final strokeWidth = style?.strokeWidth ?? 2;

      switch (e.kind) {
        case PlanKinds.rect:
          canvas.drawRect(box, _fill(fill ?? Colors.white));
          canvas.drawRect(box, _stroke(stroke ?? const Color(0xFF334155), strokeWidth));
        case PlanKinds.circle:
        case PlanKinds.ellipse:
          canvas.drawOval(box, _fill(fill ?? Colors.white));
          canvas.drawOval(box, _stroke(stroke ?? const Color(0xFF334155), strokeWidth));
        case PlanKinds.polyline:
          final points = e.points ?? const [];
          if (points.length >= 2) {
            final path = Path()..moveTo(points.first.x, points.first.y);
            for (final p in points.skip(1)) {
              path.lineTo(p.x, p.y);
            }
            canvas.drawPath(
              path,
              _stroke(stroke ?? fill ?? const Color(0xFF1F2937), e.thickness ?? 10)
                ..strokeCap = StrokeCap.butt
                ..strokeJoin = StrokeJoin.miter,
            );
          }
        case PlanKinds.polygon:
          final points = e.points ?? const [];
          if (points.length >= 3) {
            final path = Path()..addPolygon([for (final p in points) Offset(p.x, p.y)], true);
            canvas.drawPath(path, _fill(fill ?? const Color(0x2694A3B8)));
            canvas.drawPath(path, _stroke(stroke ?? const Color(0xFF64748B), strokeWidth));
          } else {
            _unknownBox(canvas, box);
          }
        case PlanKinds.arc:
          _drawDoor(canvas, e, stroke ?? const Color(0xFF334155), style?.strokeWidth ?? 3);
        case PlanKinds.text:
          _text(
            canvas,
            e.text ?? e.label ?? '',
            e.fontSize ?? 30,
            fill ?? const Color(0xFF111827),
            e.w,
          );
        case PlanKinds.icon:
          if (icon != null) {
            _icon(canvas, icon, math.min(e.w, e.h), fill ?? const Color(0xFF334155));
          } else {
            _unknownBox(canvas, box);
          }
        default:
          _unknownBox(canvas, box);
      }

      final known = e.isKnownKind;
      if (icon != null && (e.kind == PlanKinds.rect || e.kind == PlanKinds.circle || e.kind == PlanKinds.ellipse)) {
        _icon(canvas, icon, math.min(e.w, e.h) * 0.6, stroke ?? const Color(0xFF334155));
      }
      final label = e.label ?? '';
      final showLabel = label.isNotEmpty && e.kind != PlanKinds.text && !(icon != null && known);
      if (showLabel || (!known && label.isNotEmpty)) {
        final size = (math.min(e.w, e.h) * 0.3).clamp(10.0, 60.0);
        _text(canvas, label, size, const Color(0xFF1F2937), e.w);
      }
    });
  }

  /// A door: the hinge at the box's bottom-left corner, radius w, opening
  /// `angle` degrees upwards; with two leaves, hinges at both bottom corners,
  /// radius w/2 each, meeting in the middle.
  void _drawDoor(Canvas canvas, PlanElement e, Color color, double width) {
    final a = PlanGeometry.toRadians(e.angle ?? 90);
    final w = e.w;
    final hy = e.h / 2;
    final path = Path();
    if (e.leaves == 2) {
      final r = w / 2;
      final lx = -w / 2;
      final rx = w / 2;
      path
        ..moveTo(lx, hy)
        ..lineTo(lx + r * math.cos(-a), hy + r * math.sin(-a))
        ..arcTo(Rect.fromCircle(center: Offset(lx, hy), radius: r), -a, a, false)
        ..moveTo(rx, hy)
        ..lineTo(rx + r * math.cos(math.pi + a), hy + r * math.sin(math.pi + a))
        ..arcTo(Rect.fromCircle(center: Offset(rx, hy), radius: r), math.pi + a, -a, false);
    } else {
      final hx = -w / 2;
      path
        ..moveTo(hx, hy)
        ..lineTo(hx + w * math.cos(-a), hy + w * math.sin(-a))
        ..arcTo(Rect.fromCircle(center: Offset(hx, hy), radius: w), -a, a, false);
    }
    canvas.drawPath(path, _stroke(color, width));
  }

  void _drawSeats(Canvas canvas, PlanElement e) {
    _inFrame(canvas, e, () {
      for (final seat in e.seats) {
        final state = seatStates[seat.id] ?? SeatVisual.free;
        final centre = Offset(seat.x, seat.y);
        canvas.drawCircle(centre, PlanGeometry.seatRadius, _fill(_seatFill[state]!));
        canvas.drawCircle(centre, PlanGeometry.seatRadius, _stroke(_seatStroke, 2));
        final label = seat.label ?? '';
        if (showSeatLabels && label.isNotEmpty) {
          canvas.save();
          canvas.translate(centre.dx, centre.dy);
          // Upright on a rotated table, as the panel draws it.
          if (e.rotation != 0) canvas.rotate(-PlanGeometry.toRadians(e.rotation));
          _text(
            canvas,
            label,
            13,
            state == SeatVisual.free ? const Color(0xFF334155) : Colors.white,
            PlanGeometry.seatRadius * 2,
          );
          canvas.restore();
        }
      }
    });
  }

  void _drawSelection(Canvas canvas, PlanElement e) {
    _inFrame(canvas, e, () {
      final margin = 8.0;
      var box = Rect.fromCenter(center: Offset.zero, width: e.w + 2 * margin, height: e.h + 2 * margin);
      if (e.seats.isNotEmpty) {
        // Around the chairs too: they move with the table.
        final r = PlanGeometry.seatRadius;
        for (final s in e.seats) {
          box = box.expandToInclude(Rect.fromCircle(center: Offset(s.x, s.y), radius: r + margin));
        }
      }
      canvas.drawRect(box, _stroke(selectionColor, math.max(3, 2 / fit.scale)));
    });
  }

  void _unknownBox(Canvas canvas, Rect box) {
    canvas.drawRect(box, _fill(const Color(0x1494A3B8)));
    final dashed = dashPath(Path()..addRect(box), dashArray: CircularIntervalList<double>([10, 6]));
    canvas.drawPath(dashed, _stroke(const Color(0xFF94A3B8), 2));
  }

  void _icon(Canvas canvas, Path path, double size, Color color) {
    final s = size / 24;
    canvas.save();
    canvas.translate(-12 * s, -12 * s);
    canvas.scale(s);
    canvas.drawPath(path, _fill(color));
    canvas.restore();
  }

  void _text(Canvas canvas, String text, double fontSize, Color color, double maxWidth) {
    if (text.isEmpty || fontSize <= 0) return;
    final painter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontSize: fontSize, color: color, height: 1.1)),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 3,
      ellipsis: '…',
    )..layout(maxWidth: math.max(maxWidth, fontSize));
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
  }

  Paint _fill(Color color) => Paint()
    ..style = PaintingStyle.fill
    ..color = color;

  Paint _stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..color = color
    ..strokeWidth = width;

  @override
  bool shouldRepaint(PlanPainter old) =>
      !identical(old.plan, plan) ||
      !identical(old.structure, structure) ||
      old.fit != fit ||
      !identical(old.seatStates, seatStates) ||
      old.showSeatLabels != showSeatLabels ||
      old.selectedElementId != selectedElementId ||
      old.selectionColor != selectionColor;
}
