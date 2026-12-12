import '../entities/plan_document.dart';

/// Seat labels as a person reads and types them (root docs/28 §15.6).
///
/// A port of the admin panel's `seatIndex` / `parseSeatInput`
/// (`starter_kit_nuxt_admin/utils/events.ts`) and of the server's EventSeats:
/// all three must name a seat the same way, because the label is what a guest
/// list, a ticket and a typed "Seat…" all refer to.
///
/// - a row (an element with a non-empty `props.row_label`): the seat's own
///   label, "C12";
/// - any other element with a label: `"<element> · <seat>"`, so table 1's seat
///   10 is "1 · 10" and never "10", which is table 10's name;
/// - otherwise the seat's own label.
///
/// Decided by what the element is, never by comparing strings. A label two
/// seats share is refused, not guessed.
class SeatInfo {
  final String id;

  /// "C12" in a row, "7 · 4" at table 7; the seat id when it has no label.
  final String label;
  final String section;
  final String elementId;

  const SeatInfo({
    required this.id,
    required this.label,
    required this.section,
    required this.elementId,
  });
}

class SeatIndex {
  /// Every seat, by id, in document order.
  final Map<String, SeatInfo> seats;

  /// Normalised label → seat id; a null value when two seats answer to it.
  final Map<String, String?> byLabel;

  const SeatIndex(this.seats, this.byLabel);

  /// The label to show for a seat id; the id itself when the plan no longer
  /// has that seat.
  String labelOf(String? seatId) {
    if (seatId == null) return '';
    return seats[seatId]?.label ?? seatId;
  }

  factory SeatIndex.of(PlanDocument? document) {
    final seats = <String, SeatInfo>{};
    final byLabel = <String, String?>{};

    for (final element in document?.elements ?? const <PlanElement>[]) {
      final elementLabel = element.label ?? '';
      final isRow = element.rowLabel != null;

      for (final seat in element.seats) {
        final own = seat.label ?? '';
        var label = (!isRow && elementLabel.isNotEmpty) ? '$elementLabel · $own' : own;
        if (label.length > 60) label = label.substring(0, 60);

        seats[seat.id] = SeatInfo(
          id: seat.id,
          label: label.isEmpty ? seat.id : label,
          section: seat.section ?? '',
          elementId: element.id,
        );

        final key = normaliseSeatLabel(label);
        if (key.isEmpty) continue;
        if (!byLabel.containsKey(key)) {
          byLabel[key] = seat.id;
        } else if (byLabel[key] != seat.id) {
          byLabel[key] = null;
        }
      }
    }

    return SeatIndex(seats, byLabel);
  }
}

/// Case, spacing and the separator do not matter when a person types a label:
/// "7·4", "7 • 4" and " 7  ·  4 " are all "7 · 4".
String normaliseSeatLabel(String text) => text
    .trim()
    .toUpperCase()
    .replaceAll(RegExp(r'\s*[·•]\s*'), ' · ')
    .replaceAll(RegExp(r'\s+'), ' ');

class ParsedSeats {
  final List<String> ids;

  /// Tokens no seat answers to.
  final List<String> unknown;

  /// Tokens two seats answer to.
  final List<String> ambiguous;

  const ParsedSeats(this.ids, this.unknown, this.ambiguous);

  bool get isSingleSeat => ids.length == 1 && unknown.isEmpty && ambiguous.isEmpty;
}

final RegExp _separators = RegExp(r'[,;\n]+');
final RegExp _range = RegExp(r'^(.*?)(\d+)\s*-\s*(.*?)(\d+)$');

/// Seats from what a person typed: labels and ranges, separated by commas —
/// "A1-A4, B7", "C1-12", "7 · 1-7 · 4".
ParsedSeats parseSeatInput(String text, SeatIndex index) {
  final ids = <String>[];
  final unknown = <String>[];
  final ambiguous = <String>[];
  void push(String id) {
    if (!ids.contains(id)) ids.add(id);
  }

  final tokens = text.split(_separators).map((s) => s.trim()).where((s) => s.isNotEmpty);
  for (final token in tokens) {
    final key = normaliseSeatLabel(token);
    if (index.byLabel.containsKey(key)) {
      final hit = index.byLabel[key];
      if (hit != null) {
        push(hit);
      } else {
        ambiguous.add(token);
      }
      continue;
    }

    final range = _range.firstMatch(key);
    final prefix = range?.group(1) ?? '';
    if (range == null || (range.group(3)! != '' && range.group(3) != prefix)) {
      unknown.add(token);
      continue;
    }

    var from = int.parse(range.group(2)!);
    var to = int.parse(range.group(4)!);
    if (from > to) {
      final swap = from;
      from = to;
      to = swap;
    }
    if (to - from > 500) {
      unknown.add(token);
      continue;
    }

    for (var n = from; n <= to; n++) {
      final label = '$prefix$n';
      final normalised = normaliseSeatLabel(label);
      if (!index.byLabel.containsKey(normalised)) {
        unknown.add(label);
      } else if (index.byLabel[normalised] == null) {
        ambiguous.add(label);
      } else {
        push(index.byLabel[normalised]!);
      }
    }
  }

  return ParsedSeats(ids, unknown, ambiguous);
}
