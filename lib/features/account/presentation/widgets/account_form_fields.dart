import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';

/// Field checks shared by the account forms. The platform checks the same
/// things (password min 8, a 6-digit code); checking here only saves a
/// round trip and says it in the person's language.
class AccountValidators {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(AppLocalizations l10n, String? value) =>
      (value == null || value.trim().isEmpty) ? l10n.validationRequired : null;

  static String? email(AppLocalizations l10n, String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.validationRequired;
    return _email.hasMatch(text) ? null : l10n.validationEmail;
  }

  static String? newPassword(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) return l10n.validationRequired;
    return value.length < 8 ? l10n.validationPasswordMin : null;
  }

  static String? code(AppLocalizations l10n, String? value) {
    final text = value?.trim() ?? '';
    return RegExp(r'^\d{6}$').hasMatch(text) ? null : l10n.validationCode;
  }
}

/// A full-width submit button that shows progress instead of its label.
class SubmitButton extends StatelessWidget {
  final String label;
  final bool busy;
  final VoidCallback? onPressed;

  const SubmitButton({super.key, required this.label, required this.busy, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
        child: busy
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(label),
      ),
    );
  }
}

/// Keeps forms readable on a tablet or the web: a column no wider than a phone.
class FormColumn extends StatelessWidget {
  final List<Widget> children;

  const FormColumn({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// The four languages by their own names, never translated.
const languageNames = {
  'en': 'English',
  'pt': 'Português',
  'es': 'Español',
  'fr': 'Français',
};

void showFailure(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
