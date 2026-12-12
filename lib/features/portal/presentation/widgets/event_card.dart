import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/portal_entities.dart';
import 'portal_labels.dart';

class EventCard extends StatelessWidget {
  final PortalEvent event;
  final VoidCallback? onTap;

  const EventCard({super.key, required this.event, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final held = event.state == EventStates.held;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(eventTitle(l10n, event), style: theme.textTheme.titleMedium)),
                  Chip(
                    label: Text(eventStateLabel(context, event)),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: held ? theme.colorScheme.tertiaryContainer : theme.colorScheme.primaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(eventDates(context, event), style: theme.textTheme.bodyMedium),
              if (event.resourceName != null && event.title != null)
                Text(event.resourceName!, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                children: [
                  _Fact(icon: Icons.people_outline, text: l10n.eventSeatedOf(event.seatedCount, event.guestCount)),
                  if (event.capacitySeated > 0)
                    _Fact(icon: Icons.event_seat_outlined, text: l10n.eventCapacity(event.capacitySeated)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Fact({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [Icon(icon, size: 16), const SizedBox(width: 4), Text(text)],
    );
  }
}
