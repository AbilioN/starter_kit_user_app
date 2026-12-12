/// The days of a booking as the venue reads them (the panel's `eventDays`,
/// `starter_kit_nuxt_admin/utils/events.ts`).
///
/// A day is the wall-clock date at the venue, and the server writes moments
/// in the venue's zone: the date part of the ISO string IS the day.
/// Converting to the phone's zone would move a Saturday to Friday for anyone
/// west of the venue. `ends_at` is the midnight after the last day.
({DateTime first, DateTime last}) eventDays(String startsAt, String endsAt) {
  final first = _ymd(startsAt);
  final end = _ymd(endsAt);
  final atMidnight = endsAt.length >= 19 && endsAt.substring(11, 19) == '00:00:00';
  final last = atMidnight && end.isAfter(first) ? DateTime(end.year, end.month, end.day - 1) : end;
  return (first: first, last: last);
}

DateTime _ymd(String iso) {
  final parts = (iso.length >= 10 ? iso.substring(0, 10) : iso).split('-');
  int at(int i, int fallback) => i < parts.length ? int.tryParse(parts[i]) ?? fallback : fallback;
  return DateTime(at(0, 1970), at(1, 1), at(2, 1));
}
