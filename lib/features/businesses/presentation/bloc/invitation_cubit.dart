import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/business_link.dart';
import '../../domain/entities/invitation.dart';
import '../../domain/usecases/businesses_usecases.dart';

class InvitationState extends Equatable {
  final Invitation? invitation;
  final bool loading;
  final bool accepting;
  final Failure? failure;
  final BusinessLink? acceptedLink;

  const InvitationState({
    this.invitation,
    this.loading = false,
    this.accepting = false,
    this.failure,
    this.acceptedLink,
  });

  @override
  List<Object?> get props => [invitation, loading, accepting, failure, acceptedLink];
}

/// "I have an invitation" (root docs/29 §6.5): look the pasted token up,
/// show whose it is, accept it once signed in.
class InvitationCubit extends Cubit<InvitationState> {
  final GetInvitationUseCase getInvitation;
  final AcceptInvitationUseCase acceptInvitation;

  InvitationCubit({required this.getInvitation, required this.acceptInvitation}) : super(const InvitationState());

  Future<void> lookUp(String token) async {
    emit(const InvitationState(loading: true));
    final result = await getInvitation(token);
    result.fold(
      (failure) => emit(InvitationState(failure: failure)),
      (invitation) => emit(InvitationState(invitation: invitation)),
    );
  }

  Future<void> accept() async {
    final invitation = state.invitation;
    if (invitation == null || state.accepting) return;
    emit(InvitationState(invitation: invitation, accepting: true));
    final result = await acceptInvitation(invitation.token);
    result.fold(
      (failure) => emit(InvitationState(invitation: invitation, failure: failure)),
      (link) => emit(InvitationState(invitation: invitation, acceptedLink: link)),
    );
  }
}
