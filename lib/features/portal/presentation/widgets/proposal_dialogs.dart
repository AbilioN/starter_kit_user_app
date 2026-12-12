import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';

/// "Accept and sign" (root docs/32 §8): the full name, prefilled with the
/// account's, and the box "I have read and accept this proposal and its
/// terms", above the fingerprint of the document being signed. Answers the
/// name typed, or null when cancelled. Signing is possible only with a
/// name and the box ticked.
Future<String?> showAcceptProposal(
  BuildContext context, {
  required String businessName,
  required String documentSha256,
  String? name,
}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _AcceptDialog(name: name ?? '', businessName: businessName, documentSha256: documentSha256),
    );

class _AcceptDialog extends StatefulWidget {
  final String name;
  final String businessName;
  final String documentSha256;

  const _AcceptDialog({required this.name, required this.businessName, required this.documentSha256});

  @override
  State<_AcceptDialog> createState() => _AcceptDialogState();
}

class _AcceptDialogState extends State<_AcceptDialog> {
  late final TextEditingController _name = TextEditingController(text: widget.name);
  bool _agreed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _ready => _agreed && _name.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      key: const Key('accept.dialog'),
      title: Text(l10n.proposalAccept),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.proposalAcceptIntro(widget.businessName)),
            const SizedBox(height: 16),
            TextField(
              key: const Key('accept.name'),
              controller: _name,
              autofocus: widget.name.isEmpty,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              maxLength: 160,
              decoration: InputDecoration(labelText: l10n.proposalSignerName, border: const OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            ),
            CheckboxListTile(
              key: const Key('accept.agree'),
              value: _agreed,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.proposalAgree),
              onChanged: (value) => setState(() => _agreed = value ?? false),
            ),
            const SizedBox(height: 4),
            SelectableText(
              l10n.proposalFingerprint(widget.documentSha256),
              key: const Key('accept.fingerprint'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton.icon(
          key: const Key('accept.confirm'),
          onPressed: _ready ? () => Navigator.of(context).pop(_name.text.trim()) : null,
          icon: const Icon(Icons.draw_outlined),
          label: Text(l10n.proposalAccept),
        ),
      ],
    );
  }
}

/// Declining, with an optional reason. Answers the reason ('' for none), or
/// null when cancelled.
Future<String?> showDeclineProposal(BuildContext context, {required String businessName}) => showDialog<String>(
      context: context,
      builder: (_) => _DeclineDialog(businessName: businessName),
    );

class _DeclineDialog extends StatefulWidget {
  final String businessName;

  const _DeclineDialog({required this.businessName});

  @override
  State<_DeclineDialog> createState() => _DeclineDialogState();
}

class _DeclineDialogState extends State<_DeclineDialog> {
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      key: const Key('decline.dialog'),
      title: Text(l10n.proposalDeclineTitle),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.proposalDeclineIntro(widget.businessName)),
            const SizedBox(height: 16),
            TextField(
              key: const Key('decline.reason'),
              controller: _reason,
              maxLength: 500,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(labelText: l10n.proposalDeclineReason, border: const OutlineInputBorder()),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(
          key: const Key('decline.confirm'),
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.of(context).pop(_reason.text.trim()),
          child: Text(l10n.proposalDeclineConfirm),
        ),
      ],
    );
  }
}
