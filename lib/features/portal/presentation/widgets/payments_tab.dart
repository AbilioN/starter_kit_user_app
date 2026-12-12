import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/payment_entities.dart';
import '../bloc/payments_cubit.dart';
import 'menu_labels.dart';

/// The Payments tab (root docs/31 §6): what the business charges for this
/// event, the totals, and Pay on each pending charge.
///
/// Payments are SIMULATED: no money moves and no card or bank data exists
/// in this app. The tab says so in a banner, the pay dialog says so again,
/// and the dialog's only inputs are two buttons choosing which outcome to
/// simulate.
class PaymentsTab extends StatelessWidget {
  /// False on a released event: the charges are read, not paid.
  final bool editable;
  final String businessName;

  const PaymentsTab({super.key, required this.editable, required this.businessName});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PaymentsCubit, PaymentsState>(
      builder: (context, state) {
        final charges = state.charges;
        final Widget content;
        if (charges == null) {
          content = state.loadFailure == null
              ? const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
              : Column(
                  key: const Key('payments.error'),
                  children: [
                    Padding(padding: const EdgeInsets.all(16), child: Text(failureText(l10n, state.loadFailure!))),
                    TextButton(onPressed: () => context.read<PaymentsCubit>().load(), child: Text(l10n.commonRetry)),
                  ],
                );
        } else {
          content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Totals(charges: charges),
              const SizedBox(height: 12),
              if (charges.charges.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(l10n.paymentsNone(businessName), key: const Key('payments.none')),
                ),
              for (final charge in charges.charges)
                _ChargeCard(
                  charge: charge,
                  businessName: businessName,
                  onPay:
                      editable && charge.isPending && !state.busy ? () => showSimulatedPayment(context, charge) : null,
                ),
            ],
          );
        }

        return RefreshIndicator(
          onRefresh: () => context.read<PaymentsCubit>().load(quiet: true),
          child: ListView(
            key: const Key('payments.list'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [const _SimulatedBanner(), const SizedBox(height: 12), content],
          ),
        );
      },
    );
  }
}

class _SimulatedBanner extends StatelessWidget {
  const _SimulatedBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: const Key('payments.simulated'),
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.science_outlined, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(context.l10n.paymentsSimulatedBanner, style: TextStyle(color: scheme.onSecondaryContainer)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  final EventCharges charges;

  const _Totals({required this.charges});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final totals = charges.totals;

    Widget figure(String label, String amount, Key key, {Color? color}) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatMoney(context, amount, charges.currency) ?? amount,
              key: key,
              style: theme.textTheme.titleLarge?.copyWith(color: color),
            ),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        );

    return Card(
      key: const Key('payments.totals'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            figure(l10n.paymentsTotal, totals.total, const Key('payments.total')),
            figure(l10n.paymentsPaid, totals.paid, const Key('payments.paid'), color: Colors.green.shade700),
            figure(l10n.paymentsOutstanding, totals.outstanding, const Key('payments.outstanding')),
            if (hasPrice(totals.overdue))
              figure(l10n.paymentsOverdue, totals.overdue, const Key('payments.overdue'),
                  color: theme.colorScheme.error),
          ],
        ),
      ),
    );
  }
}

/// What a charge reads as: a pending charge past its due date is overdue.
String chargeStatus(Charge charge) {
  if (charge.isPaid) return ChargeStates.paid;
  if (charge.state == ChargeStates.cancelled) return ChargeStates.cancelled;
  return charge.overdue ? 'overdue' : ChargeStates.pending;
}

class _ChargeCard extends StatelessWidget {
  final Charge charge;
  final String businessName;
  final VoidCallback? onPay;

  const _ChargeCard({required this.charge, required this.businessName, this.onPay});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final amount = formatMoney(context, charge.amount, charge.currency) ?? charge.amount;
    final paidAt = charge.paidAt == null ? '' : momentLabel(context, charge.paidAt!);
    final details = <String>[
      charge.dueOn == null ? l10n.chargeNoDueDate : l10n.chargeDue(ymdLabel(context, charge.dueOn!)),
      if (charge.isPaid)
        charge.paidVia == ChargeVia.manual
            ? l10n.chargePaidManual(businessName, paidAt)
            : l10n.chargePaidSimulated(paidAt),
      if (charge.isPaid && (charge.reference ?? '').isNotEmpty) l10n.chargeReference(charge.reference!),
    ];

    return Card(
      key: Key('charge.${charge.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(charge.description, style: theme.textTheme.titleMedium)),
                const SizedBox(width: 8),
                Text(amount, key: Key('charge.amount.${charge.id}'), style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 6),
            _StatusChip(charge: charge),
            const SizedBox(height: 6),
            Text(details.join(' · '), key: Key('charge.details.${charge.id}'), style: theme.textTheme.bodySmall),
            if (onPay != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  key: Key('charge.pay.${charge.id}'),
                  onPressed: onPay,
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(l10n.chargePay),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final Charge charge;

  const _StatusChip({required this.charge});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final status = chargeStatus(charge);
    final (label, icon, color) = switch (status) {
      ChargeStates.paid => (l10n.chargeStatePaid, Icons.check_circle_outline, Colors.green.shade700),
      ChargeStates.cancelled => (l10n.chargeStateCancelled, Icons.block, null),
      'overdue' => (l10n.paymentsOverdue, Icons.error_outline, scheme.error),
      _ => (l10n.chargeStatePending, Icons.schedule, null),
    };
    return Chip(
      key: Key('charge.state.${charge.id}.$status'),
      avatar: Icon(icon, size: 18, color: color),
      label: Text(label, style: TextStyle(color: color)),
      side: color == null ? null : BorderSide(color: color),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

/// Opens the pay dialog for [charge] over the tab.
Future<void> showSimulatedPayment(BuildContext context, Charge charge) {
  final cubit = context.read<PaymentsCubit>();
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider.value(value: cubit, child: SimulatedPaymentDialog(charge: charge)),
  );
}

/// The pay dialog: what is paid, how much, that it is a simulation, and the
/// outcome to simulate. The answer is told here: a success with its
/// reference, a decline (try again, or close), or a refusal in the app's
/// words. There is deliberately no input of any kind.
class SimulatedPaymentDialog extends StatefulWidget {
  final Charge charge;

  const SimulatedPaymentDialog({super.key, required this.charge});

  @override
  State<SimulatedPaymentDialog> createState() => _SimulatedPaymentDialogState();
}

class _SimulatedPaymentDialogState extends State<SimulatedPaymentDialog> {
  late Charge _charge = widget.charge;
  PaymentAttempt? _attempt;

  Future<void> _simulate(bool succeed) async {
    final attempt = await context.read<PaymentsCubit>().pay(_charge.id, succeed: succeed);
    if (!mounted || attempt == null) return;
    // The event itself changed: the tab is read again behind the dialog,
    // which has nothing left to offer.
    if (attempt.stale) return Navigator.of(context).pop();
    setState(() {
      _attempt = attempt;
      if (attempt.result != null) _charge = attempt.result!.charge;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final paying = context.select<PaymentsCubit, bool>((cubit) => cubit.state.busy);
    final attempt = _attempt;
    final failure = attempt?.failure;
    // Once paid, or refused, there is nothing left to simulate.
    final canSimulate = !(attempt?.succeeded ?? false) && failure == null;

    return AlertDialog(
      key: const Key('pay.dialog'),
      title: Text(l10n.payDialogTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(_charge.description, key: const Key('pay.description'))),
                const SizedBox(width: 12),
                Text(
                  formatMoney(context, _charge.amount, _charge.currency) ?? _charge.amount,
                  key: const Key('pay.amount'),
                  style: theme.textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Note(
              key: const Key('pay.simulated'),
              icon: Icons.science_outlined,
              text: l10n.paySimulatedLine,
              color: theme.colorScheme.tertiary,
            ),
            if (attempt?.succeeded ?? false) ...[
              const SizedBox(height: 12),
              _Note(
                key: const Key('pay.result.succeeded'),
                icon: Icons.check_circle_outline,
                color: Colors.green.shade700,
                text: [
                  l10n.payResultSucceeded,
                  if ((_charge.reference ?? '').isNotEmpty) l10n.chargeReference(_charge.reference!),
                ].join('\n'),
              ),
            ],
            if (attempt?.declined ?? false) ...[
              const SizedBox(height: 12),
              _Note(
                key: const Key('pay.result.declined'),
                icon: Icons.cancel_outlined,
                color: theme.colorScheme.error,
                text: l10n.payDeclined,
              ),
            ],
            if (failure != null) ...[
              const SizedBox(height: 12),
              _Note(
                key: const Key('pay.error'),
                icon: Icons.error_outline,
                color: theme.colorScheme.error,
                text: failureText(l10n, failure),
              ),
            ],
          ],
        ),
      ),
      actionsOverflowDirection: VerticalDirection.down,
      actionsOverflowButtonSpacing: 8,
      actions: [
        if (canSimulate) ...[
          OutlinedButton(
            key: const Key('pay.decline'),
            onPressed: paying ? null : () => _simulate(false),
            child: Text(l10n.paySimulateDecline),
          ),
          FilledButton(
            key: const Key('pay.succeed'),
            onPressed: paying ? null : () => _simulate(true),
            child: Text(l10n.paySimulateSuccess),
          ),
        ],
        TextButton(
          key: const Key('pay.close'),
          onPressed: paying ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _Note({super.key, required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}
