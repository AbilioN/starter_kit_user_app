import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/routes/app_router.dart';
import '../bloc/auth_form_cubit.dart';
import '../widgets/account_form_fields.dart';

/// `POST /v1/auth/forgot`: always answers 204, whether or not the address
/// has an account, so the next screen never says which.
class AccountForgotPasswordPage extends StatefulWidget {
  final String? email;

  const AccountForgotPasswordPage({super.key, this.email});

  @override
  State<AccountForgotPasswordPage> createState() => _AccountForgotPasswordPageState();
}

class _AccountForgotPasswordPageState extends State<AccountForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email ?? '');

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<AuthFormCubit>(),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.forgotTitle)),
        body: BlocConsumer<AuthFormCubit, AuthFormState>(
          listener: (context, state) {
            if (state.status == AuthFormStatus.failure && state.failure != null) {
              showFailure(context, failureText(l10n, state.failure!));
            } else if (state.status == AuthFormStatus.success) {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (_) => ResetPasswordPage(email: _email.text.trim()),
              ));
            }
          },
          builder: (context, state) => FormColumn(
            children: [
              Text(l10n.forgotBody, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: InputDecoration(labelText: l10n.fieldEmail, border: const OutlineInputBorder()),
                  validator: (v) => AccountValidators.email(l10n, v),
                ),
              ),
              const SizedBox(height: 16),
              SubmitButton(
                label: l10n.forgotSend,
                busy: state.submitting,
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  context.read<AuthFormCubit>().forgot(_email.text);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `POST /v1/auth/reset`: the code and a new password. The platform revokes
/// every session, so the person signs in again with the new one.
class ResetPasswordPage extends StatefulWidget {
  final String email;

  const ResetPasswordPage({super.key, required this.email});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<AuthFormCubit>(),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.resetTitle)),
        body: BlocConsumer<AuthFormCubit, AuthFormState>(
          listener: (context, state) {
            if (state.status == AuthFormStatus.failure && state.failure != null) {
              showFailure(context, failureText(l10n, state.failure!));
            } else if (state.status == AuthFormStatus.success && state.action == AuthAction.reset) {
              showFailure(context, l10n.resetDone);
              Navigator.of(context).popUntil((route) => route.isFirst);
            } else if (state.status == AuthFormStatus.success && state.action == AuthAction.forgot) {
              showFailure(context, l10n.verifyResent);
            }
          },
          builder: (context, state) => FormColumn(
            children: [
              Text(l10n.resetBody(widget.email), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _code,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      decoration: InputDecoration(labelText: l10n.fieldCode, border: const OutlineInputBorder()),
                      validator: (v) => AccountValidators.code(l10n, v),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.newPassword],
                      decoration: InputDecoration(
                        labelText: l10n.fieldNewPassword,
                        helperText: l10n.validationPasswordMin,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (v) => AccountValidators.newPassword(l10n, v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SubmitButton(
                label: l10n.resetButton,
                busy: state.submitting,
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  context.read<AuthFormCubit>().reset(email: widget.email, code: _code.text, password: _password.text);
                },
              ),
              TextButton(
                onPressed: state.submitting ? null : () => context.read<AuthFormCubit>().forgot(widget.email),
                child: Text(l10n.verifyResend),
              ),
              TextButton(
                onPressed: () => AppRouter.backToEntry(context),
                child: Text(l10n.signInTitle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
