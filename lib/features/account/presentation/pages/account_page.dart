import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/routes/app_router.dart';
import '../bloc/session_bloc.dart';
import '../widgets/account_form_fields.dart';

/// The account tab: who is signed in, the e-mail's state, the language the
/// account (and so the app and the platform's e-mails) speaks, and the ways
/// out.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<SessionBloc, SessionState>(
      listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
      listener: (context, state) => showFailure(context, failureText(l10n, state.failure!)),
      builder: (context, state) {
        final account = state.account;
        if (account == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            ListTile(
              leading: CircleAvatar(child: Text(account.name.isEmpty ? '?' : account.name.substring(0, 1).toUpperCase())),
              title: Text(account.name),
              subtitle: Text(account.email),
            ),
            ListTile(
              leading: Icon(
                account.emailVerified ? Icons.verified_outlined : Icons.error_outline,
                color: account.emailVerified ? Colors.green : theme.colorScheme.error,
              ),
              title: Text(account.emailVerified ? l10n.accountVerified : l10n.accountNotVerified),
              trailing: account.emailVerified
                  ? null
                  : TextButton(
                      onPressed: () => AppRouter.openVerifyEmail(context, email: account.email, sendOnOpen: true),
                      child: Text(l10n.accountVerify),
                    ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.translate),
              title: Text(l10n.accountLanguage),
              trailing: DropdownButton<String>(
                value: languageNames.containsKey(account.locale) ? account.locale : 'en',
                underline: const SizedBox.shrink(),
                onChanged: (code) {
                  if (code != null) context.read<SessionBloc>().add(SessionLocaleChangeRequested(code));
                },
                items: [
                  for (final entry in languageNames.entries)
                    DropdownMenuItem(value: entry.key, child: Text(entry.value)),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.mark_email_read_outlined),
              title: Text(l10n.signInInvitation),
              onTap: () => AppRouter.openInvitation(context),
            ),
            ListTile(
              leading: const Icon(Icons.apartment_outlined),
              title: Text(l10n.signInWorkspace),
              subtitle: Text(l10n.signInWorkspaceHint),
              onTap: () => Navigator.of(context).pushNamed(AppRouter.login),
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.logout, color: theme.colorScheme.error),
              title: Text(l10n.accountSignOut, style: TextStyle(color: theme.colorScheme.error)),
              onTap: () => context.read<SessionBloc>().add(const SessionSignOutRequested()),
            ),
          ],
        );
      },
    );
  }
}
