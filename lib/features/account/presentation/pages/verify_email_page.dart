import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../bloc/auth_form_cubit.dart';
import '../bloc/session_bloc.dart';
import '../widgets/account_form_fields.dart';

/// `POST /v1/auth/verify`: the 6-digit code. Verifying signs in, so after a
/// registration the app root takes the person to their businesses; from the
/// account page (already signed in) this page simply closes.
class VerifyEmailPage extends StatefulWidget {
  final String email;

  /// Asks for a fresh code on opening: the one sent at registration may be
  /// long gone when someone verifies later.
  final bool sendOnOpen;

  const VerifyEmailPage({super.key, required this.email, this.sendOnOpen = false});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  late final AuthFormCubit _cubit = getIt<AuthFormCubit>();

  @override
  void initState() {
    super.initState();
    if (widget.sendOnOpen) _cubit.resend(widget.email);
  }

  @override
  void dispose() {
    _code.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.verifyTitle)),
        body: BlocConsumer<AuthFormCubit, AuthFormState>(
          listener: (context, state) {
            if (state.status == AuthFormStatus.failure && state.failure != null) {
              showFailure(context, failureText(l10n, state.failure!));
            } else if (state.status == AuthFormStatus.success) {
              if (state.action == AuthAction.resend) {
                showFailure(context, l10n.verifyResent);
              } else if (state.action == AuthAction.verify && state.account != null) {
                final session = context.read<SessionBloc>();
                final wasSignedIn = session.state.isSignedIn;
                session.add(SessionSignedIn(state.account!));
                if (wasSignedIn) {
                  showFailure(context, l10n.verifyDone);
                  Navigator.of(context).pop(true);
                }
              }
            }
          },
          builder: (context, state) => FormColumn(
            children: [
              Text(l10n.verifyBody(widget.email), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: TextFormField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(letterSpacing: 8),
                  decoration: InputDecoration(labelText: l10n.fieldCode, border: const OutlineInputBorder()),
                  validator: (v) => AccountValidators.code(l10n, v),
                ),
              ),
              const SizedBox(height: 8),
              SubmitButton(
                label: l10n.verifyButton,
                busy: state.submitting && state.action == AuthAction.verify,
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  _cubit.verify(widget.email, _code.text);
                },
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: state.submitting ? null : () => _cubit.resend(widget.email),
                child: Text(l10n.verifyResend),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
