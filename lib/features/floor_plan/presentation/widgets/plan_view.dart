import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/entities/plan_document.dart';
import '../../domain/services/plan_geometry.dart';
import 'plan_painter.dart';

/// A tap on the plan, in document centimetres.
class PlanTap {
  final PlanPoint point;

  /// How far, in centimetres, a fingertip reaches at the current zoom: a seat
  /// drawn 3 px wide on a phone must still be tappable.
  final double touchRadius;

  const PlanTap(this.point, this.touchRadius);
}

/// Lets a parent ask where the plan's visible centre is (to drop a new piece
/// of furniture there) and reset the zoom.
class PlanViewController {
  final TransformationController transform = TransformationController();
  Size _viewport = Size.zero;
  PlanFit? _fit;

  /// The document point at the middle of what is on screen.
  PlanPoint? centreInDocument() {
    final fit = _fit;
    if (fit == null || _viewport.isEmpty) return null;
    final scene = transform.toScene(_viewport.center(Offset.zero));
    return fit.toDocument(scene);
  }

  double get zoom => transform.value.getMaxScaleOnAxis();

  void resetZoom() => transform.value = Matrix4.identity();

  void dispose() => transform.dispose();
}

/// The plan in a pan-and-zoom viewer (root docs/29 §6: "a CustomPainter
/// inside an InteractiveViewer").
///
/// Taps are reported in document coordinates; the parent decides what they
/// hit (a seat on the seating tab, a piece of furniture on the plan tab).
/// When [draggableElementId] is set, a drag that starts on that element moves
/// it instead of panning the view.
class PlanView extends StatefulWidget {
  final PlanDocument? structure;
  final PlanDocument plan;
  final Map<String, SeatVisual> seatStates;
  final bool showSeatLabels;
  final String? selectedElementId;
  final String? draggableElementId;
  final ValueChanged<PlanTap>? onTap;

  /// A drag of the draggable element, in centimetres since the last call.
  final void Function(String elementId, double dx, double dy)? onDrag;
  final VoidCallback? onDragEnd;
  final PlanViewController? controller;

  const PlanView({
    super.key,
    required this.plan,
    this.structure,
    this.seatStates = const {},
    this.showSeatLabels = false,
    this.selectedElementId,
    this.draggableElementId,
    this.onTap,
    this.onDrag,
    this.onDragEnd,
    this.controller,
  });

  @override
  State<PlanView> createState() => _PlanViewState();
}

class _PlanViewState extends State<PlanView> {
  late PlanViewController _controller = widget.controller ?? PlanViewController();
  bool _ownsController = true;
  int? _dragPointer;

  /// About a fingertip, in logical pixels.
  static const double _touchPixels = 22;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
  }

  @override
  void didUpdateWidget(PlanView old) {
    super.didUpdateWidget(old);
    if (widget.controller != null && widget.controller != _controller) {
      if (_ownsController) _controller.dispose();
      _controller = widget.controller!;
      _ownsController = false;
    }
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final fit = PlanFit.of(size, widget.plan.boundsW, widget.plan.boundsH);
        _controller
          .._viewport = size
          .._fit = fit;

        return ClipRect(
          child: InteractiveViewer(
            transformationController: _controller.transform,
            minScale: 0.5,
            maxScale: 40,
            boundaryMargin: EdgeInsets.all(size.longestSide),
            panEnabled: _dragPointer == null,
            child: Listener(
              onPointerDown: (event) => _maybeStartDrag(event, fit),
              onPointerMove: (event) {
                final id = widget.draggableElementId;
                if (event.pointer != _dragPointer || id == null) return;
                widget.onDrag?.call(id, event.localDelta.dx / fit.scale, event.localDelta.dy / fit.scale);
              },
              onPointerUp: (event) => _endDrag(event.pointer),
              onPointerCancel: (event) => _endDrag(event.pointer),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: widget.onTap == null
                    ? null
                    : (details) => widget.onTap!(PlanTap(
                          fit.toDocument(details.localPosition),
                          _touchPixels / (fit.scale * _controller.zoom),
                        )),
                child: CustomPaint(
                  size: size,
                  painter: PlanPainter(
                    structure: widget.structure,
                    plan: widget.plan,
                    fit: fit,
                    seatStates: widget.seatStates,
                    showSeatLabels: widget.showSeatLabels,
                    selectedElementId: widget.selectedElementId,
                    selectionColor: scheme.primary,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _maybeStartDrag(PointerDownEvent event, PlanFit fit) {
    final id = widget.draggableElementId;
    if (id == null || _dragPointer != null || widget.onDrag == null) return;
    final element = widget.plan.elementById(id);
    if (element == null) return;
    final point = fit.toDocument(event.localPosition);
    final reach = _touchPixels / (fit.scale * _controller.zoom);
    final onElement = PlanGeometry.contains(element, point) ||
        element.seats.any((s) => _distance(PlanGeometry.seatCentre(element, s), point) <= reach);
    if (onElement) setState(() => _dragPointer = event.pointer);
  }

  void _endDrag(int pointer) {
    if (pointer != _dragPointer) return;
    setState(() => _dragPointer = null);
    widget.onDragEnd?.call();
  }

  static double _distance(PlanPoint a, PlanPoint b) {
    final dx = a.x - b.x;
    final dy = a.y - b.y;
    return math.sqrt(dx * dx + dy * dy);
  }
}
