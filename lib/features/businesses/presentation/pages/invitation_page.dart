import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/widgets/brand.dart';
import '../../../account/presentation/bloc/session_bloc.dart';
import '../bloc/invitation_cubit.dart';
import '../bloc/pending_invitation.dart';

/// "I have an invitation" (root docs/29 §6.5). The invitation e-mail prints
/// the token; the person pastes it here, sees which business invited them,
/// and accepts — signing in or creating an account first when needed, after
/// which the app comes back here with the same token.
class InvitationPage extends StatelessWidget {
  final String? token;

  const InvitationPage({super.key, this.token});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<InvitationCubit>();
        if (token != null && token!.isNotEmpty) cubit.lookUp(token!);
        return cubit;
      },
      child: InvitationView(initialToken: token),
    );
  }
}

class InvitationView extends StatefulWidget {
  final String? initialToken;

  const InvitationView({super.key, this.initialToken});

  @override
  State<InvitationView> createState() => _InvitationViewState();
}

class _InvitationViewState extends State<InvitationView> {
  late final _token = TextEditingController(text: widget.initialToken ?? '');

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<InvitationCubit, InvitationState>(
      listener: (context, state) {
        if (state.acceptedLink != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.invitationAccepted)));
          Navigator.of(context).pop(state.acceptedLink);
        } else if (state.failure != null && state.invitation != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureText(l10n, state.failure!))));
        }
      },
      builder: (context, state) {
        final invitation = state.invitation;
        return BrandTheme(
          primaryColor: invitation?.primaryColor,
          child: Scaffold(
            appBar: AppBar(title: Text(l10n.invitationTitle)),
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(l10n.invitationPasteHint),
                const SizedBox(height: 12),
                TextField(
                  controller: _token,
                  autocorrect: false,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.invitationField,
                    border: const OutlineInputBorder(),
                    errorText: state.failure != null && invitation == null ? _lookupError(l10n, state) : null,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: state.loading ? null : () => context.read<InvitationCubit>().lookUp(_token.text),
                  child: state.loading
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.invitationFind),
                ),
                if (invitation != null) ...[
                  const SizedBox(height: 24),
                  _InvitationCard(state: state),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _lookupError(AppLocalizations l10n, InvitationState state) {
    final failure = state.failure!;
    final text = failureText(l10n, failure);
    return text;
  }
}

class _InvitationCard extends StatelessWidget {
  final InvitationState state;

  const _InvitationCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invitation = state.invitation!;
    final signedIn = context.watch<SessionBloc>().state.isSignedIn;

    final List<Widget> actions;
    if (invitation.expired) {
      actions = [Text(l10n.invitationExpired, style: TextStyle(color: Theme.of(context).colorScheme.error))];
    } else if (invitation.accepted) {
      actions = [Text(l10n.invitationAlreadyAccepted)];
    } else if (signedIn) {
      actions = [
        FilledButton(
          onPressed: state.accepting ? null : () => context.read<InvitationCubit>().accept(),
          child: state.accepting
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l10n.invitationAccept),
        ),
      ];
    } else {
      actions = [
        Text(l10n.invitationSignInFirst),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () {
            getIt<PendingInvitation>().hold(invitation.token);
            AppRouter.backToEntry(context);
          },
          child: Text(l10n.signInButton),
        ),
        OutlinedButton(
          onPressed: () {
            getIt<PendingInvitation>().hold(invitation.token);
            AppRouter.openCreateAccount(context, name: invitation.name, email: invitation.email);
          },
          child: Text(l10n.createAccountButton),
        ),
      ];
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                BrandLogo(url: invitation.logoUrl, name: invitation.businessName, size: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.invitationFrom(invitation.businessName), style: Theme.of(context).textTheme.titleMedium),
                      if (invitation.email != null) Text(l10n.invitationSentTo(invitation.email!)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...actions,
          ],
        ),
      ),
    );
  }
}
