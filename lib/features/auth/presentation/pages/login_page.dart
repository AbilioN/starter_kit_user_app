import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n.dart';
import '../widgets/login_form.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.signInWorkspace),
      ),
      body: const LoginForm(),
    );
  }
} 