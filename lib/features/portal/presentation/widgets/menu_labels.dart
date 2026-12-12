import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/menu_entities.dart';
import '../../domain/services/menu_rules.dart';

/// Words for the menu's fixed keys and amounts. The menus, courses and
/// dishes themselves are the business's own words and are shown as written.

String menuStateLabel(AppLocalizations l10n, String state) => switch (state) {
      MenuStates.submitted => l10n.menuStateSubmitted,
      MenuStates.approved => l10n.menuStateApproved,
      _ => l10n.menuStateDraft,
    };

IconData menuStateIcon(String state) => switch (state) {
      MenuStates.submitted => Icons.hourglass_top,
      MenuStates.approved => Icons.verified_outlined,
      _ => Icons.edit_note,
    };

String dishTagLabel(AppLocalizations l10n, String tag) => switch (tag) {
      DishTags.vegetarian => l10n.tagVegetarian,
      DishTags.vegan => l10n.tagVegan,
      DishTags.glutenFree => l10n.tagGlutenFree,
      DishTags.lactoseFree => l10n.tagLactoseFree,
      _ => tag,
    };

IconData dishTagIcon(String tag) => switch (tag) {
      DishTags.vegetarian => Icons.eco_outlined,
      DishTags.vegan => Icons.spa_outlined,
      DishTags.glutenFree => Icons.grain,
      DishTags.lactoseFree => Icons.no_drinks_outlined,
      _ => Icons.label_outline,
    };

String allergenLabel(AppLocalizations l10n, String key) => switch (key) {
      'gluten' => l10n.allergenGluten,
      'crustaceans' => l10n.allergenCrustaceans,
      'eggs' => l10n.allergenEggs,
      'fish' => l10n.allergenFish,
      'peanuts' => l10n.allergenPeanuts,
      'soy' => l10n.allergenSoy,
      'milk' => l10n.allergenMilk,
      'nuts' => l10n.allergenNuts,
      'celery' => l10n.allergenCelery,
      'mustard' => l10n.allergenMustard,
      'sesame' => l10n.allergenSesame,
      'sulphites' => l10n.allergenSulphites,
      'lupin' => l10n.allergenLupin,
      'molluscs' => l10n.allergenMolluscs,
      _ => key,
    };

/// "Choose 2", "Choose up to 2", "Choose 1 to 3".
String chooseRule(AppLocalizations l10n, MenuGroup group) {
  if (group.minChoices == group.maxChoices) return l10n.menuChooseExactly(group.maxChoices);
  if (group.minChoices <= 0) return l10n.menuChooseUpTo(group.maxChoices);
  return l10n.menuChooseRange(group.minChoices, group.maxChoices);
}

/// What is wrong with a course, in the app's words: the server's own
/// sentence is not shown, the rule is.
String groupProblemText(AppLocalizations l10n, MenuGroup group, GroupProblem problem) => switch (problem) {
      GroupProblem.tooFew => l10n.menuGroupTooFew(group.minChoices),
      GroupProblem.tooMany => l10n.menuGroupTooMany(group.maxChoices),
      GroupProblem.invalid => l10n.menuGroupInvalid,
    };

/// A price worth showing: a positive amount. A menu or a supplement at
/// zero says nothing.
bool hasPrice(String? amount) => (double.tryParse(amount ?? '') ?? 0) > 0;

/// An amount the server wrote as a string ("85.00"), in the business's
/// currency and the reader's number format; null when there is none.
String? formatMoney(BuildContext context, String? amount, String? currency) {
  if (amount == null) return null;
  final value = double.tryParse(amount);
  if (value == null) return amount;
  final locale = Localizations.localeOf(context).toLanguageTag();
  if (currency == null || currency.isEmpty) {
    return NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: 2).format(value);
  }
  return NumberFormat.simpleCurrency(locale: locale, name: currency).format(value);
}

/// When the menu closes, in the venue's wall clock as the server wrote it
/// (never shifted to the phone's zone, as the event's days are not). A
/// deadline at midnight is the end of the day before, so it is named by
/// that day alone; any other is a date and a time. The year is shown only
/// when it is not the current one (the web portal's `formatDeadline`).
String closesAtLabel(BuildContext context, String closesAt, {DateTime? now}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final wall = DateTime.tryParse(closesAt.length >= 19 ? closesAt.substring(0, 19) : closesAt);
  if (wall == null) return closesAt;
  if (wall.hour == 0 && wall.minute == 0 && wall.second == 0) {
    return wallDayLabel(locale, DateTime(wall.year, wall.month, wall.day - 1), now: now);
  }
  return '${wallDayLabel(locale, wall, now: now)} ${DateFormat.jm(locale).format(wall)}';
}

/// A day such as "14 May", with the year only when it is not the current
/// one ("14 May 2027").
String wallDayLabel(String locale, DateTime day, {DateTime? now}) {
  final thisYear = (now ?? DateTime.now()).year;
  return (day.year == thisYear ? DateFormat.MMMMd(locale) : DateFormat.yMMMMd(locale)).format(day);
}

/// A `YYYY-MM-DD` day (a charge's due date), a day in the business's
/// calendar, never shifted to the phone's zone: "May 14, 2027".
String ymdLabel(BuildContext context, String ymd) {
  final day = DateTime.tryParse(ymd.length >= 10 ? ymd.substring(0, 10) : ymd);
  if (day == null) return ymd;
  return DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(day);
}

/// A moment (when a charge was paid), in the phone's own zone.
String momentLabel(BuildContext context, String iso) {
  final at = DateTime.tryParse(iso);
  if (at == null) return iso;
  return DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).add_jm().format(at.toLocal());
}
