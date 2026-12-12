import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/files/document_opener.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/brand.dart';
import '../../../../core/widgets/locale_reload.dart';
import '../../../account/presentation/widgets/language_menu_button.dart';
import '../../domain/entities/proposal_entities.dart';
import '../../domain/usecases/proposal_usecases.dart';
import '../bloc/proposal_cubit.dart';
import '../widgets/menu_labels.dart';
import '../widgets/portal_labels.dart';
import '../widgets/proposal_dialogs.dart';
import '../widgets/proposal_widgets.dart';

/// One proposal (root docs/32 §8): what it includes, its totals, the event,
/// the payment schedule and the terms; its PDF; and "Accept and sign" or
/// "Decline" while it waits for the person.
class ProposalPage extends StatelessWidget {
  final String tenant;
  final ProposalSummary proposal;
  final String businessName;
  final String? primaryColor;

  /// The person is a prospect of this business (proposals only).
  final bool prospect;

  /// The account's name, to prefill the signature.
  final String? signerName;

  const ProposalPage({
    super.key,
    required this.tenant,
    required this.proposal,
    required this.businessName,
    this.primaryColor,
    this.prospect = false,
    this.signerName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProposalCubit>(param1: ProposalRef(tenant, proposal.id), param2: prospect)..load(),
      child: BrandTheme(
        primaryColor: primaryColor,
        child: ProposalView(
          summary: proposal,
          businessName: businessName,
          signerName: signerName,
          opener: getIt<DocumentOpener>(),
        ),
      ),
    );
  }
}

class ProposalView extends StatelessWidget {
  /// What the list showed, for the title while the proposal loads.
  final ProposalSummary summary;
  final String businessName;
  final String? signerName;
  final DocumentOpener opener;

  const ProposalView({
    super.key,
    required this.summary,
    required this.businessName,
    required this.opener,
    this.signerName,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ProposalCubit, ProposalState>(
      listenWhen: (a, b) => a.effectSeq != b.effectSeq,
      listener: _onEffect,
      builder: (context, state) {
        final proposal = state.proposal;
        return Scaffold(
          appBar: AppBar(
            title: Text(proposal?.summary.title ?? summary.title),
            actions: const [LanguageMenuButton()],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: SizedBox(
                height: 4,
                child: (state.busy || state.loading) ? const LinearProgressIndicator() : null,
              ),
            ),
          ),
          bottomNavigationBar:
              proposal == null || state.loadFailure != null ? null : _actions(context, state, proposal),
          body: ReloadOnLocaleChange(
            onChanged: () => context.read<ProposalCubit>().load(quiet: true),
            child: _body(context, state, l10n),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, ProposalState state, AppLocalizations l10n) {
    final proposal = state.proposal;
    if (proposal == null || state.loadFailure != null) {
      if (state.loadFailure == null) return const Center(child: CircularProgressIndicator());
      return Center(
        child: Column(
          key: const Key('proposal.error'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                // A withdrawn proposal is a 404 (docs/32 §5.2): it was most
                // likely replaced by a new version.
                _missing(state.loadFailure!)
                    ? l10n.proposalMissing(businessName)
                    : failureText(l10n, state.loadFailure!),
                textAlign: TextAlign.center,
              ),
            ),
            TextButton(onPressed: () => context.read<ProposalCubit>().load(), child: Text(l10n.commonRetry)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<ProposalCubit>().load(quiet: true),
      child: ListView(
        key: const Key('proposal.body'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _Header(proposal: proposal, businessName: businessName),
          if (proposal.event != null) _EventCard(event: proposal.event!),
          _Lines(proposal: proposal),
          if (proposal.schedule.isNotEmpty) _Schedule(proposal: proposal),
          if (proposal.terms.trim().isNotEmpty)
            _Section(
              title: l10n.proposalTermsTitle,
              child: SelectableText(proposal.terms, key: const Key('proposal.terms')),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (proposal.hasPdf)
                OutlinedButton.icon(
                  key: const Key('proposal.pdf'),
                  onPressed: state.busy ? null : () => _openPdf(context, proposal, signed: false),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(l10n.proposalOpenPdf),
                ),
              if (proposal.hasSignedPdf)
                OutlinedButton.icon(
                  key: const Key('proposal.signedPdf'),
                  onPressed: state.busy ? null : () => _openPdf(context, proposal, signed: true),
                  icon: const Icon(Icons.verified_outlined),
                  label: Text(l10n.proposalOpenSignedPdf),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Decline / Accept and sign, while the proposal waits for the person.
  Widget? _actions(BuildContext context, ProposalState state, ProposalDetail proposal) {
    final l10n = context.l10n;
    if (state.becameClient) {
      return SafeArea(
        child: Material(
          key: const Key('proposal.nowClient'),
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.proposalNowClient(businessName)),
                const SizedBox(height: 8),
                FilledButton(
                  key: const Key('proposal.goToPortal'),
                  // Back to the business's home, which has read itself
                  // again: the person's event is there now.
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(l10n.proposalGoToPortal),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (!proposal.canAccept && !proposal.canDecline) return null;
    final cubit = context.read<ProposalCubit>();
    // The signature names the document shown; without its hash there is
    // nothing to sign yet.
    final hash = proposal.pdfSha256;
    final hint = proposal.canAccept && hash == null ? l10n.proposalNoDocument : l10n.proposalAnswerHint;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(hint, key: const Key('proposal.hint'), style: Theme.of(context).textTheme.bodySmall),
            ),
            Row(
              children: [
                if (proposal.canDecline)
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('proposal.decline'),
                      onPressed: state.busy
                          ? null
                          : () async {
                              final reason = await showDeclineProposal(context, businessName: businessName);
                              if (reason != null) await cubit.decline(reason: reason);
                            },
                      child: Text(l10n.proposalDecline),
                    ),
                  ),
                if (proposal.canDecline && proposal.canAccept) const SizedBox(width: 12),
                if (proposal.canAccept)
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('proposal.accept'),
                      onPressed: state.busy || hash == null
                          ? null
                          : () async {
                              final name = await showAcceptProposal(
                                context,
                                businessName: businessName,
                                documentSha256: hash,
                                name: signerName,
                              );
                              if (name != null) await cubit.accept(name);
                            },
                      icon: const Icon(Icons.draw_outlined),
                      label: Text(l10n.proposalAccept),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static bool _missing(Failure failure) => failure is ApiFailure && failure.status == 404;

  Future<void> _openPdf(BuildContext context, ProposalDetail proposal, {required bool signed}) async {
    final l10n = context.l10n;
    final bytes = await context.read<ProposalCubit>().pdf(signed: signed);
    if (bytes == null) return;
    final name = '${proposal.summary.number}-v${proposal.summary.version}${signed ? '-signed' : ''}.pdf';
    var opened = false;
    try {
      opened = await opener.openPdf(bytes, name);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) showSnack(context, l10n.proposalPdfNotOpened);
  }

  void _onEffect(BuildContext context, ProposalState state) {
    final l10n = context.l10n;
    switch (state.effect) {
      case ProposalAcceptedEffect():
        // A prospect who became a client also gets the bar at the bottom.
        showSnack(context, l10n.proposalAcceptedToast);
      case ProposalDeclinedEffect():
        showSnack(context, l10n.proposalDeclinedToast);
      case ProposalChangedEffect():
        showSnack(context, l10n.errorProposalChanged);
      case ProposalFailureEffect(:final failure):
        showSnack(context, failureText(l10n, failure));
      case null:
        break;
    }
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final ProposalDetail proposal;
  final String businessName;

  const _Header({required this.proposal, required this.businessName});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final summary = proposal.summary;
    final acceptance = proposal.acceptance;
    final notes = <(Key, IconData, String)>[
      if (acceptance != null)
        (
          const Key('proposal.signed'),
          Icons.verified_outlined,
          acceptance.via == AcceptanceVia.staff
              ? l10n.proposalRecordedBy(businessName, _when(context, acceptance.acceptedAt))
              : l10n.proposalSignedBy(acceptance.signerName, _when(context, acceptance.acceptedAt)),
        ),
      if (summary.state == ProposalStates.declined)
        (
          const Key('proposal.declined'),
          Icons.block,
          [
            l10n.proposalDeclinedNote,
            if ((proposal.declineReason ?? '').isNotEmpty) l10n.proposalDeclineReasonNote(proposal.declineReason!),
          ].join('\n'),
        ),
      if (summary.state == ProposalStates.expired)
        (const Key('proposal.expired'), Icons.timer_off_outlined, l10n.proposalExpiredNote(businessName)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(summary.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(l10n.proposalNumber(summary.number, summary.version), style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ProposalStateChip(proposal: summary),
            if (summary.validUntil != null && summary.state == ProposalStates.sent)
              Text(
                l10n.proposalValidUntil(ymdLabel(context, summary.validUntil!)),
                key: const Key('proposal.validUntil'),
              ),
          ],
        ),
        for (final (key, icon, text) in notes)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Card(
              key: key,
              margin: EdgeInsets.zero,
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Icon(icon, size: 20), const SizedBox(width: 8), Expanded(child: Text(text))],
                ),
              ),
            ),
          ),
      ],
    );
  }

  static String _when(BuildContext context, String? at) => at == null ? '' : momentLabel(context, at);
}

class _EventCard extends StatelessWidget {
  final ProposalEvent event;

  const _EventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = event.startsOn == null ? null : ymdLabel(context, event.startsOn!);
    final last = event.endsOn == null ? null : ymdLabel(context, event.endsOn!);
    final days = first == null ? last : (last == null || last == first ? first : '$first – $last');
    return _Section(
      title: l10n.proposalEventTitle,
      child: Card(
        key: const Key('proposal.event'),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (event.space != null)
                Row(children: [
                  const Icon(Icons.meeting_room_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(event.space!))
                ]),
              if (days != null) ...[
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.event_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(days))
                ]),
              ],
              if (event.guestsEstimate != null) ...[
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.people_outline, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.proposalGuests(event.guestsEstimate!))),
                ]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Lines extends StatelessWidget {
  final ProposalDetail proposal;

  const _Lines({required this.proposal});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final currency = proposal.summary.currency;
    String money(String amount) => proposalMoney(context, amount, currency);

    Widget total(String label, String amount, Key key, {bool strong = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Expanded(child: Text(label, style: strong ? theme.textTheme.titleMedium : null)),
              Text(amount, key: key, style: strong ? theme.textTheme.titleMedium : null),
            ],
          ),
        );

    final discount = double.tryParse(proposal.discountTotal) ?? 0;
    final rate = proposal.taxRate == null ? 0 : (double.tryParse(proposal.taxRate!) ?? 0);
    return _Section(
      title: l10n.proposalLinesTitle,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, line) in proposal.lines.indexed)
                Padding(
                  key: Key('proposal.line.$i'),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(line.description),
                            if (line.kind != ProposalLineKinds.discount)
                              Text(
                                l10n.proposalLineQuantity(plainNumber(context, line.quantity), money(line.unitPrice)),
                                style: theme.textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(money(line.total)),
                    ],
                  ),
                ),
              const Divider(),
              total(l10n.proposalSubtotal, money(proposal.subtotal), const Key('proposal.subtotal')),
              if (discount > 0)
                total(l10n.proposalDiscount, '−${money(proposal.discountTotal)}', const Key('proposal.discount')),
              if (rate > 0)
                total(
                  l10n.proposalTax(plainNumber(context, proposal.taxRate!)),
                  money(proposal.taxTotal),
                  const Key('proposal.tax'),
                ),
              total(l10n.proposalTotal, money(proposal.summary.total), const Key('proposal.total'), strong: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _Schedule extends StatelessWidget {
  final ProposalDetail proposal;

  const _Schedule({required this.proposal});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return _Section(
      title: l10n.proposalScheduleTitle,
      child: Card(
        key: const Key('proposal.schedule'),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              for (final line in proposal.schedule)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(line.description),
                            Text(
                              line.dueOn == null
                                  ? l10n.chargeNoDueDate
                                  : l10n.chargeDue(ymdLabel(context, line.dueOn!)),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(proposalMoney(context, line.amount, proposal.summary.currency)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
