import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/proposal_entities.dart';
import 'menu_labels.dart';

/// What a proposal's state reads as (root docs/32 §8).
String proposalStateLabel(AppLocalizations l10n, String state) => switch (state) {
      ProposalStates.accepted => l10n.proposalStateAccepted,
      ProposalStates.declined => l10n.proposalStateDeclined,
      ProposalStates.expired => l10n.proposalStateExpired,
      _ => l10n.proposalStateSent,
    };

/// A number as people write it in the app's language, without the zeros
/// the server pads it with: "10.00" → "10", "2.50" → "2.5".
String plainNumber(BuildContext context, String value) {
  final number = double.tryParse(value);
  if (number == null) return value;
  return NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag()).format(number);
}

/// Money as the server wrote it, in the proposal's currency.
String proposalMoney(BuildContext context, String amount, String? currency) =>
    formatMoney(context, amount, currency) ?? amount;

class ProposalStateChip extends StatelessWidget {
  final ProposalSummary proposal;

  const ProposalStateChip({super.key, required this.proposal});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (proposal.state) {
      ProposalStates.accepted => (Icons.verified_outlined, Colors.green.shade700),
      ProposalStates.declined => (Icons.block, scheme.outline),
      ProposalStates.expired => (Icons.timer_off_outlined, scheme.outline),
      _ => (Icons.pending_actions, scheme.primary),
    };
    return Chip(
      key: Key('proposal.state.${proposal.id}.${proposal.state}'),
      avatar: Icon(icon, size: 18, color: color),
      label: Text(proposalStateLabel(context.l10n, proposal.state), style: TextStyle(color: color)),
      side: BorderSide(color: color),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

/// A proposal in the business's home: what it is, its total, its state.
class ProposalCard extends StatelessWidget {
  final ProposalSummary proposal;
  final VoidCallback onTap;

  const ProposalCard({super.key, required this.proposal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final when = proposal.state == ProposalStates.accepted && proposal.acceptedAt != null
        ? l10n.proposalAcceptedOn(momentLabel(context, proposal.acceptedAt!))
        : proposal.validUntil == null
            ? null
            : l10n.proposalValidUntil(ymdLabel(context, proposal.validUntil!));
    return Card(
      key: Key('proposal.card.${proposal.id}'),
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(proposal.title, style: theme.textTheme.titleMedium)),
                  const SizedBox(width: 8),
                  Text(proposalMoney(context, proposal.total, proposal.currency), style: theme.textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 2),
              Text(l10n.proposalNumber(proposal.number, proposal.version), style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ProposalStateChip(proposal: proposal),
                  if (when != null) Text(when, style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
