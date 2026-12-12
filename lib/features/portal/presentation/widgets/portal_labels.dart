import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/event_days.dart';
import '../../domain/entities/portal_entities.dart';

/// Words and icons the portal screens share.

String eventTitle(AppLocalizations l10n, PortalEvent event) {
  final title = event.title?.trim() ?? '';
  if (title.isNotEmpty) return title;
  return event.resourceName ?? l10n.eventUntitled;
}

/// "Sat, 12 Jun 2027", or a range for a booking of several days, in the
/// venue's own days (never shifted by the phone's time zone).
String eventDates(BuildContext context, PortalEvent event) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final days = eventDays(event.startsAt, event.endsAt);
  final format = DateFormat.yMMMEd(locale);
  if (days.first == days.last) return format.format(days.first);
  return '${format.format(days.first)} – ${format.format(days.last)}';
}

String eventStateLabel(BuildContext context, PortalEvent event) {
  final l10n = context.l10n;
  switch (event.state) {
    case EventStates.held:
      final until = DateTime.tryParse(event.holdExpiresAt ?? '');
      if (until == null) return l10n.eventStateHeld;
      final locale = Localizations.localeOf(context).toLanguageTag();
      return l10n.eventHeldUntil(DateFormat.yMMMd(locale).format(until.toLocal()));
    case EventStates.released:
      return l10n.eventStateReleased;
    default:
      return l10n.eventStateConfirmed;
  }
}

String tagLabel(AppLocalizations l10n, String tag) => switch (tag) {
      GuestTags.child => l10n.tagChild,
      GuestTags.vegetarian => l10n.tagVegetarian,
      GuestTags.vegan => l10n.tagVegan,
      GuestTags.accessibleSeat => l10n.tagAccessibleSeat,
      GuestTags.highChair => l10n.tagHighChair,
      _ => tag,
    };

IconData tagIcon(String tag) => switch (tag) {
      GuestTags.child => Icons.child_care,
      GuestTags.vegetarian => Icons.eco_outlined,
      GuestTags.vegan => Icons.spa_outlined,
      GuestTags.accessibleSeat => Icons.accessible,
      GuestTags.highChair => Icons.baby_changing_station_outlined,
      _ => Icons.label_outline,
    };

String rsvpLabel(AppLocalizations l10n, String rsvp) => switch (rsvp) {
      GuestRsvp.yes => l10n.rsvpYes,
      GuestRsvp.no => l10n.rsvpNo,
      _ => l10n.rsvpPending,
    };

String categoryLabel(AppLocalizations l10n, String category) => switch (category) {
      'table' => l10n.categoryTable,
      'row' => l10n.categoryRow,
      'seating' => l10n.categorySeating,
      'shape' => l10n.categoryShape,
      'structure' => l10n.categoryStructure,
      'zone' => l10n.categoryZone,
      'service' => l10n.categoryService,
      'decor' => l10n.categoryDecor,
      'marker' => l10n.categoryMarker,
      'annotation' => l10n.categoryAnnotation,
      _ => l10n.categoryOther,
    };

/// The server's category order (PlanElementType::CATEGORIES); the palette
/// groups by it.
const categoryOrder = ['table', 'row', 'seating', 'shape', 'structure', 'zone', 'service', 'decor', 'marker', 'annotation'];

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
