import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/portal_entities.dart';
import '../../domain/usecases/portal_usecases.dart';
import 'portal_labels.dart';

/// Add or edit one guest: name, group, needs, allergy note, reply. Answers
/// the draft, or null when cancelled.
Future<GuestDraft?> showGuestForm(BuildContext context, {Guest? guest}) {
  return showDialog<GuestDraft>(
    context: context,
    builder: (_) => _GuestFormDialog(guest: guest),
  );
}

class _GuestFormDialog extends StatefulWidget {
  final Guest? guest;

  const _GuestFormDialog({this.guest});

  @override
  State<_GuestFormDialog> createState() => _GuestFormDialogState();
}

class _GuestFormDialogState extends State<_GuestFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.guest?.name ?? '');
  late final _group = TextEditingController(text: widget.guest?.groupLabel ?? '');
  late final _allergy = TextEditingController(text: widget.guest?.allergyNote ?? '');
  late final Set<String> _tags = {...?widget.guest?.tags};
  late String _rsvp = widget.guest?.rsvp ?? GuestRsvp.pending;

  @override
  void dispose() {
    _name.dispose();
    _group.dispose();
    _allergy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.guest == null ? l10n.guestsAdd : l10n.guestsEdit),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  key: const Key('guest.name'),
                  controller: _name,
                  autofocus: widget.guest == null,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l10n.guestName),
                  validator: (v) => (v == null || v.trim().isEmpty) ? l10n.validationRequired : null,
                ),
                TextFormField(
                  key: const Key('guest.group'),
                  controller: _group,
                  maxLength: 80,
                  decoration: InputDecoration(labelText: l10n.guestGroup, helperText: l10n.guestGroupHint),
                ),
                const SizedBox(height: 12),
                Text(l10n.guestTags, style: Theme.of(context).textTheme.labelLarge),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final tag in GuestTags.all)
                      FilterChip(
                        avatar: Icon(tagIcon(tag), size: 18),
                        label: Text(tagLabel(l10n, tag)),
                        selected: _tags.contains(tag),
                        onSelected: (on) => setState(() => on ? _tags.add(tag) : _tags.remove(tag)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('guest.allergy'),
                  controller: _allergy,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 500,
                  decoration: InputDecoration(labelText: l10n.guestAllergy),
                ),
                const SizedBox(height: 8),
                Text(l10n.guestRsvp, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 4),
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    for (final value in GuestRsvp.all)
                      ButtonSegment(value: value, label: Text(rsvpLabel(l10n, value))),
                  ],
                  selected: {_rsvp},
                  onSelectionChanged: (s) => setState(() => _rsvp = s.first),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(
          key: const Key('guest.save'),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(GuestDraft(
              name: _name.text.trim(),
              groupLabel: _group.text.trim(),
              tags: GuestTags.all.where(_tags.contains).toList(),
              allergyNote: _allergy.text.trim(),
              rsvp: _rsvp,
            ));
          },
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}

/// "Paste a list": one name per line, an optional group for all of them.
Future<List<GuestDraft>?> showPasteGuests(BuildContext context) {
  return showDialog<List<GuestDraft>>(context: context, builder: (_) => const _PasteDialog());
}

class _PasteDialog extends StatefulWidget {
  const _PasteDialog();

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _names = TextEditingController();
  final _group = TextEditingController();

  @override
  void dispose() {
    _names.dispose();
    _group.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = namesFromPaste(_names.text);
    final tooMany = names.length > AddGuestsUseCase.maxAtOnce;
    return AlertDialog(
      title: Text(l10n.guestsPasteTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('paste.names'),
                controller: _names,
                minLines: 6,
                maxLines: 12,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.guestsPasteField,
                  helperText: l10n.guestsPasteHint,
                  border: const OutlineInputBorder(),
                  alignLabelWithHint: true,
                  errorText: tooMany ? l10n.errorTooManyGuests(AddGuestsUseCase.maxAtOnce) : null,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _group,
                decoration: InputDecoration(labelText: l10n.guestsPasteGroup),
              ),
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerRight, child: Text(l10n.guestsPasteCount(names.length))),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(
          key: const Key('paste.add'),
          onPressed: names.isEmpty || tooMany
              ? null
              : () {
                  final group = _group.text.trim();
                  Navigator.of(context).pop([
                    for (final name in names) GuestDraft(name: name, groupLabel: group.isEmpty ? null : group),
                  ]);
                },
          child: Text(l10n.guestsPasteAdd),
        ),
      ],
    );
  }
}

Future<bool> confirmRemoveGuest(BuildContext context, Guest guest) async {
  final l10n = context.l10n;
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.guestDeleteTitle),
      content: Text(l10n.guestDeleteBody(guest.name)),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
        FilledButton(
          key: const Key('guest.confirmDelete'),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.planRemove),
        ),
      ],
    ),
  );
  return answer == true;
}
