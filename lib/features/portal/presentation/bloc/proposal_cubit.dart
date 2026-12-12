import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/events/client_upgrades.dart';
import '../../domain/entities/proposal_entities.dart';
import '../../domain/usecases/proposal_usecases.dart';

/// Something the screen shows once.
sealed class ProposalEffect {
  const ProposalEffect();
}

/// Accepted and signed. [becameClient]: the person was a prospect and the
/// acceptance made them a client.
class ProposalAcceptedEffect extends ProposalEffect {
  final bool becameClient;

  const ProposalAcceptedEffect({required this.becameClient});
}

class ProposalDeclinedEffect extends ProposalEffect {
  const ProposalDeclinedEffect();
}

/// The proposal changed after the person opened it (409 `proposal_changed`:
/// they would sign a document they were not shown). It has been read again.
class ProposalChangedEffect extends ProposalEffect {
  const ProposalChangedEffect();
}

class ProposalFailureEffect extends ProposalEffect {
  final Failure failure;

  const ProposalFailureEffect(this.failure);
}

class ProposalState extends Equatable {
  final ProposalDetail? proposal;
  final bool loading;
  final Failure? loadFailure;

  /// A write, a download, or the reload after a refusal is under way: every
  /// button waits.
  final bool busy;

  /// This screen's acceptance made a prospect a client: their event is in
  /// the business's portal now.
  final bool becameClient;
  final ProposalEffect? effect;
  final int effectSeq;

  const ProposalState({
    this.proposal,
    this.loading = false,
    this.loadFailure,
    this.busy = false,
    this.becameClient = false,
    this.effect,
    this.effectSeq = 0,
  });

  ProposalState copyWith({
    ProposalDetail? proposal,
    bool? loading,
    Failure? Function()? loadFailure,
    bool? busy,
    bool? becameClient,
    ProposalEffect? effect,
  }) =>
      ProposalState(
        proposal: proposal ?? this.proposal,
        loading: loading ?? this.loading,
        loadFailure: loadFailure != null ? loadFailure() : this.loadFailure,
        busy: busy ?? this.busy,
        becameClient: becameClient ?? this.becameClient,
        effect: effect ?? this.effect,
        effectSeq: effect != null ? effectSeq + 1 : effectSeq,
      );

  @override
  List<Object?> get props => [proposal, loading, loadFailure, busy, becameClient, effectSeq];
}

/// One proposal (root docs/32 §8): read it, open its PDF, accept and sign
/// it, or decline it.
class ProposalCubit extends Cubit<ProposalState> {
  final ProposalRef ref;

  /// The person is a prospect of this business: an acceptance that answers
  /// `client` is the moment they became one.
  final bool prospect;
  final GetProposalUseCase getProposal;
  final AcceptProposalUseCase acceptProposal;
  final DeclineProposalUseCase declineProposal;
  final GetProposalPdfUseCase getPdf;
  final ClientUpgrades? upgrades;

  ProposalCubit({
    required this.ref,
    required this.getProposal,
    required this.acceptProposal,
    required this.declineProposal,
    required this.getPdf,
    this.prospect = false,
    this.upgrades,
  }) : super(const ProposalState());

  Future<void> load({bool quiet = false}) async {
    if (isClosed) return;
    if (!quiet || state.proposal == null) emit(state.copyWith(loading: true, loadFailure: () => null));
    final result = await getProposal(ref);
    if (isClosed) return;
    result.fold(
      (failure) {
        if (quiet && state.proposal != null) return emit(state.copyWith(loading: false));
        emit(state.copyWith(loading: false, loadFailure: () => failure));
      },
      (proposal) => emit(state.copyWith(loading: false, loadFailure: () => null, proposal: proposal)),
    );
  }

  /// Accepts and signs: the name typed, and the hash of the PDF this screen
  /// showed. Ignored while anything is under way.
  Future<void> accept(String signerName) async {
    final proposal = state.proposal;
    if (proposal == null || state.busy || !proposal.canAccept) return;
    emit(state.copyWith(busy: true));
    final result = await acceptProposal(AcceptProposalParams(
      ref,
      signerName: signerName.trim(),
      documentSha256: proposal.pdfSha256,
    ));
    if (isClosed) return;
    await result.fold(
      _refused,
      (accepted) async {
        final becameClient = prospect && accepted.isClient;
        emit(state.copyWith(
          busy: false,
          proposal: accepted.proposal,
          becameClient: becameClient,
          effect: ProposalAcceptedEffect(becameClient: becameClient),
        ));
        if (accepted.isClient) upgrades?.becameClient(ref.tenant);
      },
    );
  }

  Future<void> decline({String? reason}) async {
    final proposal = state.proposal;
    if (proposal == null || state.busy || !proposal.canDecline) return;
    emit(state.copyWith(busy: true));
    final result = await declineProposal(DeclineProposalParams(ref, reason: reason));
    if (isClosed) return;
    await result.fold(
      _refused,
      (declined) async => emit(state.copyWith(busy: false, proposal: declined, effect: const ProposalDeclinedEffect())),
    );
  }

  /// The PDF's bytes ([signed]: the signed copy), or null when it could not
  /// be had (the failure is shown).
  Future<List<int>?> pdf({bool signed = false}) async {
    if (state.proposal == null || state.busy) return null;
    emit(state.copyWith(busy: true));
    final result = await getPdf(ProposalPdfParams(ref, signed: signed));
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state.copyWith(busy: false, effect: ProposalFailureEffect(failure)));
        return null;
      },
      (bytes) {
        emit(state.copyWith(busy: false));
        return bytes;
      },
    );
  }

  /// A refusal. The proposal on screen is out of date for every 409 and a
  /// 404, so it is read again while still busy: a quick second tap must
  /// not send the stale hash again.
  Future<void> _refused(Failure failure) async {
    final api = failure is ApiFailure ? failure : null;
    final code = api?.code;
    final stale = api?.status == 409 || api?.status == 404;
    emit(state.copyWith(
      effect: code == 'proposal_changed' ? const ProposalChangedEffect() : ProposalFailureEffect(failure),
    ));
    if (stale) await load(quiet: api?.status != 404);
    if (!isClosed) emit(state.copyWith(busy: false));
  }
}
