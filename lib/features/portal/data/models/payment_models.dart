import '../../../../core/utils/json_read.dart';
import '../../domain/entities/payment_entities.dart';

/// JSON readers for the portal's charges (root docs/31 §4.4).
class PaymentModels {
  /// `{ simulated, currency, charges: [...], totals: {...} }`.
  static EventCharges chargesFromJson(dynamic raw) {
    final json = asMap(raw, 'charges');
    final currency = readStringOrNull(json, 'currency');
    return EventCharges(
      simulated: readBool(json, 'simulated', true),
      currency: currency,
      charges: [
        for (final c in asList(json['charges']))
          if (asMapOrNull(c) case final Map<String, dynamic> charge) chargeFromJson(charge, currency),
      ],
      totals: totalsFromJson(json['totals']),
    );
  }

  /// `{ id, description, amount, currency, due_on, state, overdue, paid_at,
  /// paid_via, reference }`.
  static Charge chargeFromJson(dynamic raw, [String? currency]) {
    final json = asMap(raw, 'charge');
    return Charge(
      id: readString(json, 'id'),
      description: readString(json, 'description'),
      amount: readString(json, 'amount', '0.00'),
      currency: readStringOrNull(json, 'currency') ?? currency,
      dueOn: readStringOrNull(json, 'due_on'),
      state: readString(json, 'state', ChargeStates.pending),
      overdue: readBool(json, 'overdue'),
      paidAt: readStringOrNull(json, 'paid_at'),
      paidVia: readStringOrNull(json, 'paid_via'),
      reference: readStringOrNull(json, 'reference'),
    );
  }

  static ChargeTotals totalsFromJson(dynamic raw) {
    final json = asMapOrNull(raw) ?? const {};
    return ChargeTotals(
      total: readString(json, 'total', '0.00'),
      paid: readString(json, 'paid', '0.00'),
      outstanding: readString(json, 'outstanding', '0.00'),
      overdue: readString(json, 'overdue', '0.00'),
    );
  }

  /// `{ outcome, reason?, charge, totals }`.
  static PaymentResult resultFromJson(dynamic raw) {
    final json = asMap(raw, 'payment result');
    return PaymentResult(
      outcome: readString(json, 'outcome'),
      reason: readStringOrNull(json, 'reason'),
      charge: chargeFromJson(json['charge']),
      totals: totalsFromJson(json['totals']),
    );
  }
}
