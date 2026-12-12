import 'dart:math' as math;

import '../entities/plan_document.dart';

/// Geometry of the plan document, in centimetres (root docs/28 §4.2).
///
/// The y axis points down and rotations are clockwise, as on screen. Pure
/// Dart so the hit testing that decides which seat a finger touched is unit
/// tested without a renderer.
class PlanGeometry {
  /// How big a seat is drawn: a chair is about 45 cm across (docs/29 §6).
  static const double seatRadius = 20;

  /// The thinnest a wall is treated when hit testing, so a 4 cm line can
  /// still be picked up.
  static const double minLineHit = 20;

  static double toRadians(double degrees) => degrees * math.pi / 180;

  /// A point relative to an element's centre, rotated clockwise by [degrees].
  static PlanPoint rotate(PlanPoint p, double degrees) {
    if (degrees == 0) return p;
    final a = toRadians(degrees);
    final cos = math.cos(a);
    final sin = math.sin(a);
    return PlanPoint(p.x * cos - p.y * sin, p.x * sin + p.y * cos);
  }

  /// A point relative to [element]'s centre, in document coordinates.
  static PlanPoint toDocument(PlanElement element, PlanPoint local) =>
      rotate(local, element.rotation) + PlanPoint(element.x, element.y);

  /// A document point in [element]'s own unrotated frame.
  static PlanPoint toLocal(PlanElement element, PlanPoint point) =>
      rotate(point - PlanPoint(element.x, element.y), -element.rotation);

  /// Where a seat's centre is in the document: its offset rotated with the
  /// element, then moved to the element's centre.
  static PlanPoint seatCentre(PlanElement element, PlanSeat seat) =>
      toDocument(element, PlanPoint(seat.x, seat.y));

  /// Whether [point] (document coordinates) falls on [element].
  ///
  /// A kind this app does not know answers for its bounding box, the way it
  /// is drawn.
  static bool contains(PlanElement element, PlanPoint point) {
    final p = toLocal(element, point);
    final hw = element.w / 2;
    final hh = element.h / 2;

    switch (element.kind) {
      case PlanKinds.circle:
      case PlanKinds.ellipse:
        if (hw <= 0 || hh <= 0) return false;
        final nx = p.x / hw;
        final ny = p.y / hh;
        return nx * nx + ny * ny <= 1;
      case PlanKinds.polygon:
        final points = element.points;
        if (points == null || points.length < 3) return _inBox(p, hw, hh);
        return pointInPolygon(p, points);
      case PlanKinds.polyline:
        final points = element.points;
        if (points == null || points.length < 2) return _inBox(p, hw, hh);
        final reach = math.max(element.thickness ?? 10, minLineHit) / 2;
        for (var i = 0; i < points.length - 1; i++) {
          if (distanceToSegment(p, points[i], points[i + 1]) <= reach) return true;
        }
        return false;
      default:
        return _inBox(p, hw, hh);
    }
  }

  static bool _inBox(PlanPoint p, double hw, double hh) =>
      p.x >= -hw && p.x <= hw && p.y >= -hh && p.y <= hh;

  /// Ray casting; points on the edge may fall either way.
  static bool pointInPolygon(PlanPoint p, List<PlanPoint> polygon) {
    var inside = false;
    for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final a = polygon[i];
      final b = polygon[j];
      final crosses = (a.y > p.y) != (b.y > p.y) &&
          p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x;
      if (crosses) inside = !inside;
    }
    return inside;
  }

  static double distanceToSegment(PlanPoint p, PlanPoint a, PlanPoint b) {
    final dx = b.x - a.x;
    final dy = b.y - a.y;
    final lengthSquared = dx * dx + dy * dy;
    if (lengthSquared == 0) return _distance(p, a);
    final t = (((p.x - a.x) * dx + (p.y - a.y) * dy) / lengthSquared).clamp(0.0, 1.0);
    return _distance(p, PlanPoint(a.x + t * dx, a.y + t * dy));
  }

  static double _distance(PlanPoint a, PlanPoint b) {
    final dx = a.x - b.x;
    final dy = a.y - b.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  /// The topmost element under [point], among [layers]: the last drawn wins,
  /// which is the later layer and, within a layer, the later element.
  static PlanElement? elementAt(
    PlanDocument document,
    PlanPoint point, {
    List<String> layers = const [PlanLayers.furniture, PlanLayers.annotation],
  }) {
    for (final layer in layers.reversed) {
      for (final element in document.elements.reversed) {
        if (element.layer != layer) continue;
        if (contains(element, point)) return element;
      }
    }
    return null;
  }

  /// The seat under [point]: the nearest whose centre is within [radius]
  /// (at least a seat's own radius). A finger is wider than a chair drawn at
  /// phone scale, so the caller passes a radius that grows as the plan
  /// shrinks on screen.
  static SeatHit? seatAt(PlanDocument document, PlanPoint point, {double radius = seatRadius}) {
    final reach = math.max(radius, seatRadius);
    SeatHit? best;
    var bestDistance = double.infinity;
    for (final element in document.elements) {
      for (final seat in element.seats) {
        final d = _distance(seatCentre(element, seat), point);
        if (d <= reach && d < bestDistance) {
          best = SeatHit(element, seat);
          bestDistance = d;
        }
      }
    }
    return best;
  }

  /// The axis-aligned box an element covers once rotated.
  static PlanBox elementBounds(PlanElement element) {
    final hw = element.w / 2;
    final hh = element.h / 2;
    final corners = [
      PlanPoint(-hw, -hh),
      PlanPoint(hw, -hh),
      PlanPoint(hw, hh),
      PlanPoint(-hw, hh),
    ].map((c) => toDocument(element, c));
    return PlanBox.around(corners);
  }

  /// [degrees] in [0, 360), to one decimal, as the server stores it.
  static double normaliseRotation(double degrees) {
    var value = degrees % 360;
    if (value < 0) value += 360;
    value = round1(value);
    return value >= 360 ? 0 : value;
  }

  /// One decimal, rounding halves up like the server and the panel
  /// (`Math.round`), not away from zero like Dart's `round()`.
  static double round1(double n) => (n * 10 + 0.5).floorToDouble() / 10;
}

class SeatHit {
  final PlanElement element;
  final PlanSeat seat;

  const SeatHit(this.element, this.seat);
}

class PlanBox {
  final double minX;
  final double minY;
  final double maxX;
  final double maxY;

  const PlanBox(this.minX, this.minY, this.maxX, this.maxY);

  factory PlanBox.around(Iterable<PlanPoint> points) {
    var minX = double.infinity, minY = double.infinity;
    var maxX = double.negativeInfinity, maxY = double.negativeInfinity;
    for (final p in points) {
      minX = math.min(minX, p.x);
      minY = math.min(minY, p.y);
      maxX = math.max(maxX, p.x);
      maxY = math.max(maxY, p.y);
    }
    return PlanBox(minX, minY, maxX, maxY);
  }

  double get width => maxX - minX;
  double get height => maxY - minY;
}
