import 'package:equatable/equatable.dart';

/// The functions a client has on an event (root docs/30 §3). The product
/// knows the types; the business decides, per pipeline and per event, which
/// are on.
class PortalModuleTypes {
  static const plan = 'plan';
  static const guests = 'guests';
  static const seating = 'seating';
  static const menu = 'menu';

  /// Simulated payments of the event's charges (root docs/31 §4.3).
  static const payments = 'payments';

  /// The types this app can draw. A type it does not know is skipped, so a
  /// newer server never breaks an older app.
  static const known = [plan, guests, seating, menu, payments];
}

/// One entry of the event's `modules`: on, in the server's order.
class PortalModule extends Equatable {
  final String type;
  final bool editable;

  /// `menu` only: `draft`, `submitted` or `approved`.
  final String? state;

  /// `menu` only: when the client stops being able to change it, as the
  /// server wrote it (the venue's wall clock).
  final String? closesAt;

  const PortalModule({required this.type, this.editable = false, this.state, this.closesAt});

  @override
  List<Object?> get props => [type, editable, state, closesAt];
}
