import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/locale/locale_controller.dart';
import '../../../../core/routes/app_router.dart';
import '../bloc/auth_form_cubit.dart';
import '../bloc/session_bloc.dart';
import '../widgets/account_form_fields.dart';

/// The app's entry: the platform account (root docs/29 §6.1).
///
/// The workspace login of the first version stays one tap away ("Sign in to a
/// workspace"), so people who were given a workspace and a password — and the
/// chat that lives there — keep working.
class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthFormCubit>(),
      child: const SignInView(),
    );
  }
}

class SignInView extends StatefulWidget {
  const SignInView({super.key});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthFormCubit>().signIn(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.signInTitle),
        actions: const [LanguageMenuButton()],
      ),
      body: BlocListener<AuthFormCubit, AuthFormState>(
        listener: (context, state) {
          if (state.status == AuthFormStatus.failure && state.failure != null) {
            showFailure(context, failureText(l10n, state.failure!));
          } else if (state.status == AuthFormStatus.success && state.account != null) {
            // The app root navigates once the session says "signed in".
            context.read<SessionBloc>().add(SessionSignedIn(state.account!));
          }
        },
        child: FormColumn(
          children: [
            Icon(Icons.event_seat_outlined, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(l10n.signInSubtitle, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    key: const Key('signIn.email'),
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.fieldEmail,
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    validator: (v) => AccountValidators.email(l10n, v),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('signIn.password'),
                    controller: _password,
                    obscureText: true,
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: l10n.fieldPassword,
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    validator: (v) => AccountValidators.required(l10n, v),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => AppRouter.openAccountForgotPassword(context, email: _email.text.trim()),
                child: Text(l10n.signInForgot),
              ),
            ),
            BlocBuilder<AuthFormCubit, AuthFormState>(
              builder: (context, state) => SubmitButton(
                key: const Key('signIn.submit'),
                label: l10n.signInButton,
                busy: state.submitting,
                onPressed: _submit,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => AppRouter.openCreateAccount(context),
              child: Text(l10n.signInCreateAccount),
            ),
            const Divider(height: 32),
            OutlinedButton.icon(
              onPressed: () => AppRouter.openInvitation(context),
              icon: const Icon(Icons.mark_email_read_outlined),
              label: Text(l10n.signInInvitation),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => AppRouter.openDirectory(context),
              icon: const Icon(Icons.storefront_outlined),
              label: Text(l10n.signInBrowse),
            ),
            const SizedBox(height: 24),
            TextButton.icon(
              key: const Key('signIn.workspace'),
              onPressed: () => Navigator.of(context).pushNamed(AppRouter.login),
              icon: const Icon(Icons.apartment_outlined),
              label: Text(l10n.signInWorkspace),
            ),
            Text(
              l10n.signInWorkspaceHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Picks the app's language while signed out. Signed in, the account page
/// changes the account's own `locale`, which the app then follows.
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.translate),
      tooltip: context.l10n.accountLanguage,
      onSelected: (code) => getIt<LocaleController>().set(code),
      itemBuilder: (_) => [
        for (final entry in languageNames.entries) PopupMenuItem(value: entry.key, child: Text(entry.value)),
      ],
    );
  }
}
