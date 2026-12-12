import 'package:equatable/equatable.dart';

/// An event's charges as the portal API describes them (root docs/31 §4.4).
///
/// Payments here are SIMULATED: no provider, no card, no money moves. A
/// client "pays" by choosing the outcome of the simulation, and every screen
/// that shows a payment says so.

class ChargeStates {
  static const pending = 'pending';
  static const paid = 'paid';
  static const cancelled = 'cancelled';
}

/// How a paid charge was paid.
class ChargeVia {
  /// By the client, in the portal (simulated).
  static const portal = 'portal';

  /// Marked paid by staff (a transfer, cash).
  static const manual = 'manual';
}

class Charge extends Equatable {
  final String id;
  final String description;

  /// As the server wrote it ("250.00").
  final String amount;
  final String? currency;

  /// `YYYY-MM-DD`, a day in the business's calendar; null when there is no
  /// due date.
  final String? dueOn;
  final String state;

  /// Pending and past its due date (computed by the server).
  final bool overdue;
  final String? paidAt;
  final String? paidVia;
  final String? reference;

  const Charge({
    required this.id,
    required this.description,
    required this.amount,
    this.currency,
    this.dueOn,
    this.state = ChargeStates.pending,
    this.overdue = false,
    this.paidAt,
    this.paidVia,
    this.reference,
  });

  bool get isPending => state == ChargeStates.pending;

  bool get isPaid => state == ChargeStates.paid;

  @override
  List<Object?> get props => [id, description, amount, currency, dueOn, state, overdue, paidAt, paidVia, reference];
}

/// Amounts as the server wrote them.
class ChargeTotals extends Equatable {
  final String total;
  final String paid;
  final String outstanding;
  final String overdue;

  const ChargeTotals({this.total = '0.00', this.paid = '0.00', this.outstanding = '0.00', this.overdue = '0.00'});

  @override
  List<Object?> get props => [total, paid, outstanding, overdue];
}

/// `GET /events/{id}/charges`. Cancelled charges are never listed.
class EventCharges extends Equatable {
  /// Always true while the only provider is the simulation.
  final bool simulated;
  final String? currency;
  final List<Charge> charges;
  final ChargeTotals totals;

  const EventCharges({
    this.simulated = true,
    this.currency,
    this.charges = const [],
    this.totals = const ChargeTotals(),
  });

  /// The list with [charge] in place of the one with its id, and new totals.
  EventCharges withCharge(Charge charge, ChargeTotals totals) => EventCharges(
        simulated: simulated,
        currency: currency,
        charges: [
          for (final c in charges)
            if (c.id == charge.id) charge else c,
        ],
        totals: totals,
      );

  @override
  List<Object?> get props => [simulated, currency, charges, totals];
}

class PaymentOutcomes {
  static const succeeded = 'succeeded';
  static const declined = 'declined';
}

/// What a simulated payment answered: the outcome, why when declined, and
/// the charge and totals as they now are. A decline is an answer, not an
/// error: the charge simply stays pending.
class PaymentResult extends Equatable {
  final String outcome;
  final String? reason;
  final Charge charge;
  final ChargeTotals totals;

  const PaymentResult({required this.outcome, this.reason, required this.charge, required this.totals});

  bool get succeeded => outcome == PaymentOutcomes.succeeded;

  @override
  List<Object?> get props => [outcome, reason, charge, totals];
}
