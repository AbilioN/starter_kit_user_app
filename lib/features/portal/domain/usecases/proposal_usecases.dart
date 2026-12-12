import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/proposal_entities.dart';
import '../repositories/portal_repository.dart';

/// A business's proposals, read, accepted (signed) or declined (root
/// docs/32 §5.2).

class ProposalRef extends Equatable {
  final String tenant;
  final String proposalId;

  const ProposalRef(this.tenant, this.proposalId);

  @override
  List<Object?> get props => [tenant, proposalId];
}

class GetProposalUseCase implements UseCase<ProposalDetail, ProposalRef> {
  final PortalRepository repository;

  GetProposalUseCase(this.repository);

  @override
  Future<Either<Failure, ProposalDetail>> call(ProposalRef ref) => repository.proposal(ref.tenant, ref.proposalId);
}

class AcceptProposalParams extends Equatable {
  final ProposalRef proposal;
  final String signerName;

  /// The hash of the PDF the person was shown.
  final String? documentSha256;

  const AcceptProposalParams(this.proposal, {required this.signerName, required this.documentSha256});

  @override
  List<Object?> get props => [proposal, signerName, documentSha256];
}

class AcceptProposalUseCase implements UseCase<ProposalAccepted, AcceptProposalParams> {
  final PortalRepository repository;

  AcceptProposalUseCase(this.repository);

  @override
  Future<Either<Failure, ProposalAccepted>> call(AcceptProposalParams params) => repository.acceptProposal(
        params.proposal.tenant,
        params.proposal.proposalId,
        signerName: params.signerName,
        documentSha256: params.documentSha256,
      );
}

class DeclineProposalParams extends Equatable {
  final ProposalRef proposal;
  final String? reason;

  const DeclineProposalParams(this.proposal, {this.reason});

  @override
  List<Object?> get props => [proposal, reason];
}

class DeclineProposalUseCase implements UseCase<ProposalDetail, DeclineProposalParams> {
  final PortalRepository repository;

  DeclineProposalUseCase(this.repository);

  @override
  Future<Either<Failure, ProposalDetail>> call(DeclineProposalParams params) =>
      repository.declineProposal(params.proposal.tenant, params.proposal.proposalId, reason: params.reason);
}

class ProposalPdfParams extends Equatable {
  final ProposalRef proposal;
  final bool signed;

  const ProposalPdfParams(this.proposal, {this.signed = false});

  @override
  List<Object?> get props => [proposal, signed];
}

class GetProposalPdfUseCase implements UseCase<List<int>, ProposalPdfParams> {
  final PortalRepository repository;

  GetProposalPdfUseCase(this.repository);

  @override
  Future<Either<Failure, List<int>>> call(ProposalPdfParams params) =>
      repository.proposalPdf(params.proposal.tenant, params.proposal.proposalId, signed: params.signed);
}
