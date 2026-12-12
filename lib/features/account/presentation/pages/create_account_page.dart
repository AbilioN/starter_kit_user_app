import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/locale/locale_controller.dart';
import '../../../../core/routes/app_router.dart';
import '../bloc/auth_form_cubit.dart';
import '../widgets/account_form_fields.dart';

/// `POST /v1/auth/register`, then the code screen. The account is created
/// in the app's current language, which the platform's e-mails then use.
class CreateAccountPage extends StatefulWidget {
  /// Pre-filled from an invitation, when there is one.
  final String? name;
  final String? email;

  const CreateAccountPage({super.key, this.name, this.email});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name ?? '');
  late final _email = TextEditingController(text: widget.email ?? '');
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<AuthFormCubit>(),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.createAccountTitle)),
        body: BlocConsumer<AuthFormCubit, AuthFormState>(
          listener: (context, state) {
            if (state.status == AuthFormStatus.failure && state.failure != null) {
              showFailure(context, failureText(l10n, state.failure!));
            } else if (state.status == AuthFormStatus.success) {
              AppRouter.openVerifyEmail(context, email: _email.text.trim(), replace: true);
            }
          },
          builder: (context, state) => FormColumn(
            children: [
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.name],
                      decoration: InputDecoration(labelText: l10n.fieldName, border: const OutlineInputBorder()),
                      validator: (v) => AccountValidators.required(l10n, v),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      autofillHints: const [AutofillHints.email],
                      decoration: InputDecoration(labelText: l10n.fieldEmail, border: const OutlineInputBorder()),
                      validator: (v) => AccountValidators.email(l10n, v),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.newPassword],
                      decoration: InputDecoration(
                        labelText: l10n.fieldPassword,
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
                label: l10n.createAccountButton,
                busy: state.submitting,
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  context.read<AuthFormCubit>().register(
                        name: _name.text,
                        email: _email.text,
                        password: _password.text,
                        locale: getIt<LocaleController>().languageTag,
                      );
                },
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.createAccountHaveOne),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
