import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/widgets/brand.dart';
import '../../../account/presentation/bloc/session_bloc.dart';
import '../../domain/entities/business.dart';
import '../bloc/business_cubit.dart';
import '../widgets/business_tile.dart';

/// A business's page in the directory, with "Send a message" (root docs/29
/// §6.2). The message becomes a contact and a deal in the business's CRM, so
/// the platform asks for a verified e-mail first.
class BusinessPage extends StatelessWidget {
  final String tenant;
  final Business? known;

  const BusinessPage({super.key, required this.tenant, this.known});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BusinessCubit>()..load(tenant, known: known),
      child: BlocBuilder<BusinessCubit, BusinessState>(
        builder: (context, state) {
          final business = state.business;
          return BrandTheme(
            primaryColor: business?.primaryColor,
            child: Scaffold(
              appBar: AppBar(title: Text(business?.name ?? '')),
              body: business == null
                  ? Center(
                      child: state.loading
                          ? const CircularProgressIndicator()
                          : Text(state.loadFailure == null ? '' : failureText(context.l10n, state.loadFailure!)),
                    )
                  : _BusinessBody(business: business),
            ),
          );
        },
      ),
    );
  }
}

class _BusinessBody extends StatelessWidget {
  final Business business;

  const _BusinessBody({required this.business});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final meta = [kindLabel(l10n, business.kind), business.city ?? ''].where((s) => s.isNotEmpty).join(' · ');
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            BrandLogo(url: business.logoUrl, name: business.name, size: 72),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(business.name, style: theme.textTheme.headlineSmall),
                  if (meta.isNotEmpty) Text(meta, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
        if ((business.description ?? '').isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(business.description!, style: theme.textTheme.bodyLarge),
        ],
        const SizedBox(height: 24),
        Text(l10n.businessSendMessage, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        const _InquirySection(),
      ],
    );
  }
}

class _InquirySection extends StatelessWidget {
  const _InquirySection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.watch<SessionBloc>().state;
    final account = session.account;

    if (!session.isSignedIn || account == null) {
      return Card(
        child: ListTile(
          title: Text(l10n.businessSignInToMessage),
          trailing: FilledButton(
            onPressed: () => AppRouter.backToEntry(context),
            child: Text(l10n.signInButton),
          ),
        ),
      );
    }

    if (!account.emailVerified) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.mark_email_unread_outlined),
          title: Text(l10n.businessVerifyFirst),
          trailing: TextButton(
            onPressed: () => AppRouter.openVerifyEmail(context, email: account.email, sendOnOpen: true),
            child: Text(l10n.businessVerifyNow),
          ),
        ),
      );
    }

    return const _InquiryForm();
  }
}

class _InquiryForm extends StatefulWidget {
  const _InquiryForm();

  @override
  State<_InquiryForm> createState() => _InquiryFormState();
}

class _InquiryFormState extends State<_InquiryForm> {
  final _formKey = GlobalKey<FormState>();
  final _message = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<BusinessCubit, BusinessState>(
      listenWhen: (a, b) => a.sendFailure != b.sendFailure || a.sentLink != b.sentLink,
      listener: (context, state) {
        final failure = state.sendFailure;
        if (failure != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
          // The platform knows better than this device: someone verified on
          // another device, or not at all. Ask again.
          context.read<SessionBloc>().add(const SessionAccountRefreshRequested());
        }
      },
      builder: (context, state) {
        if (state.sentLink != null) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.check_circle_outline, color: Colors.green),
              title: Text(l10n.businessSent),
              subtitle: Text(l10n.levelInterested),
            ),
          );
        }
        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _message,
                minLines: 4,
                maxLines: 8,
                maxLength: 2000,
                decoration: InputDecoration(
                  labelText: l10n.businessMessageField,
                  hintText: l10n.businessMessageHint,
                  border: const OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? l10n.validationRequired : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: l10n.businessPhoneField, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: state.sending
                    ? null
                    : () {
                        if (!_formKey.currentState!.validate()) return;
                        context.read<BusinessCubit>().send(_message.text, phone: _phone.text);
                      },
                icon: state.sending
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send),
                label: Text(l10n.businessSend),
              ),
            ],
          ),
        );
      },
    );
  }
}
