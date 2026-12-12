import 'package:equatable/equatable.dart';

/// The event's menu as the portal API describes it (root docs/30 §4.8).
///
/// Underneath it is a choice catalogue: menus hold groups ("courses"), groups
/// hold options ("dishes") and a rule for how many to pick. The names are the
/// business's own words; only the diet tags and allergens are fixed keys the
/// app translates.

class MenuStates {
  static const draft = 'draft';
  static const submitted = 'submitted';
  static const approved = 'approved';
}

/// Diet tags on a dish (fixed keys, translated by the app).
class DishTags {
  static const vegetarian = 'vegetarian';
  static const vegan = 'vegan';
  static const glutenFree = 'gluten_free';
  static const lactoseFree = 'lactose_free';

  static const all = [vegetarian, vegan, glutenFree, lactoseFree];
}

/// The 14 allergens of EU Regulation 1169/2011 (fixed keys).
class Allergens {
  static const all = [
    'gluten',
    'crustaceans',
    'eggs',
    'fish',
    'peanuts',
    'soy',
    'milk',
    'nuts',
    'celery',
    'mustard',
    'sesame',
    'sulphites',
    'lupin',
    'molluscs',
  ];
}

/// One photo of a dish (root docs/31 §3).
class DishPhoto extends Equatable {
  final String id;
  final String url;

  const DishPhoto({required this.id, required this.url});

  @override
  List<Object?> get props => [id, url];
}

class MenuOption extends Equatable {
  final String id;
  final String name;
  final String? description;
  final List<String> tags;
  final List<String> allergens;

  /// Per person, as the server wrote it ("5.00"); null when there is none.
  final String? extraPrice;

  /// False once the business retired it: it is listed only while it is
  /// still picked, and cannot be picked again.
  final bool active;

  /// In the business's order; the first is the dish's thumbnail.
  final List<DishPhoto> photos;

  const MenuOption({
    required this.id,
    required this.name,
    this.description,
    this.tags = const [],
    this.allergens = const [],
    this.extraPrice,
    this.active = true,
    this.photos = const [],
  });

  @override
  List<Object?> get props => [id, name, description, tags, allergens, extraPrice, active, photos];
}

/// A course. [perGuest]: when more than one option is picked, each guest
/// gets ONE of them (meat or fish); otherwise everything picked is served to
/// everyone.
class MenuGroup extends Equatable {
  final String id;
  final String name;
  final int minChoices;
  final int maxChoices;
  final bool perGuest;
  final List<MenuOption> options;

  /// False once retired: listed only while something in it is still picked.
  final bool active;

  const MenuGroup({
    required this.id,
    required this.name,
    this.minChoices = 0,
    this.maxChoices = 1,
    this.perGuest = false,
    this.options = const [],
    this.active = true,
  });

  MenuOption? optionById(String? id) {
    for (final option in options) {
      if (option.id == id) return option;
    }
    return null;
  }

  @override
  List<Object?> get props => [id, name, minChoices, maxChoices, perGuest, options, active];
}

class PortalMenu extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? photoUrl;

  /// As the server wrote it ("85.00"); null when the business set none.
  final String? pricePerPerson;
  final bool forChildren;
  final List<MenuGroup> groups;

  /// False once retired: listed only while it is still the one chosen.
  final bool active;

  const PortalMenu({
    required this.id,
    required this.name,
    this.description,
    this.photoUrl,
    this.pricePerPerson,
    this.forChildren = false,
    this.groups = const [],
    this.active = true,
  });

  MenuGroup? groupById(String? id) {
    for (final group in groups) {
      if (group.id == id) return group;
    }
    return null;
  }

  @override
  List<Object?> get props => [id, name, description, photoUrl, pricePerPerson, forChildren, groups, active];
}

/// The client's choice: one adult menu, at most one children's menu, and
/// the options picked per group.
class MenuSelection extends Equatable {
  final String? menuId;
  final String? childMenuId;

  /// Group id → the option ids picked in it.
  final Map<String, List<String>> options;

  const MenuSelection({this.menuId, this.childMenuId, this.options = const {}});

  List<String> picked(String groupId) => options[groupId] ?? const [];

  /// The same choice, whatever order the options were picked in.
  bool sameAs(MenuSelection other) {
    if (menuId != other.menuId || childMenuId != other.childMenuId) return false;
    final keys = {...options.keys, ...other.options.keys};
    for (final key in keys) {
      final a = picked(key).toSet();
      final b = other.picked(key).toSet();
      if (a.length != b.length || !a.containsAll(b)) return false;
    }
    return true;
  }

  @override
  List<Object?> get props => [menuId, childMenuId, options];
}

/// A guest's dish in a per-guest group, and whether a person chose it or the
/// server suggested it from the guest's tags.
class GuestDish extends Equatable {
  final String optionId;
  final bool suggested;

  const GuestDish({required this.optionId, this.suggested = true});

  @override
  List<Object?> get props => [optionId, suggested];
}

/// A guest who eats (their reply is not "no"), with the menu they eat and
/// their dish per per-guest group.
class MenuGuest extends Equatable {
  final String guestId;
  final String name;
  final bool child;
  final String? menuId;
  final Map<String, GuestDish> dishes;

  const MenuGuest({
    required this.guestId,
    required this.name,
    this.child = false,
    this.menuId,
    this.dishes = const {},
  });

  @override
  List<Object?> get props => [guestId, name, child, menuId, dishes];
}

class MenuPlate extends Equatable {
  final String? menuId;
  final String? groupId;
  final String optionId;
  final String name;
  final int count;

  const MenuPlate({this.menuId, this.groupId, required this.optionId, required this.name, this.count = 0});

  @override
  List<Object?> get props => [menuId, groupId, optionId, name, count];
}

class MenuSummary extends Equatable {
  final int adults;
  final int children;
  final List<MenuPlate> plates;

  /// An estimate, never an invoice; null when no menu has a price.
  final String? estimatedTotal;

  const MenuSummary({this.adults = 0, this.children = 0, this.plates = const [], this.estimatedTotal});

  @override
  List<Object?> get props => [adults, children, plates, estimatedTotal];
}

/// `GET /events/{id}/menu`.
class EventMenu extends Equatable {
  final String state;
  final int version;

  /// False once the event is released or the menu is locked.
  final bool editable;

  /// As the server wrote it, in the venue's zone; null when there is none.
  final String? closesAt;

  /// Approved, or the deadline passed: only the business changes it now.
  final bool locked;
  final String? submittedAt;
  final String? approvedAt;
  final String? currency;

  /// The menus offered to this event (plus a retired one still chosen).
  final List<PortalMenu> menus;

  /// What the server holds, the base of every change.
  final MenuSelection selection;
  final List<MenuGuest> guests;
  final MenuSummary summary;

  const EventMenu({
    this.state = MenuStates.draft,
    this.version = 0,
    this.editable = false,
    this.closesAt,
    this.locked = false,
    this.submittedAt,
    this.approvedAt,
    this.currency,
    this.menus = const [],
    this.selection = const MenuSelection(),
    this.guests = const [],
    this.summary = const MenuSummary(),
  });

  EventMenu copyWith({
    String? state,
    int? version,
    bool? editable,
    bool? locked,
    MenuSelection? selection,
    List<MenuGuest>? guests,
    MenuSummary? summary,
  }) =>
      EventMenu(
        state: state ?? this.state,
        version: version ?? this.version,
        editable: editable ?? this.editable,
        closesAt: closesAt,
        locked: locked ?? this.locked,
        submittedAt: submittedAt,
        approvedAt: approvedAt,
        currency: currency,
        menus: menus,
        selection: selection ?? this.selection,
        guests: guests ?? this.guests,
        summary: summary ?? this.summary,
      );

  PortalMenu? menuById(String? id) {
    if (id == null) return null;
    for (final menu in menus) {
      if (menu.id == id) return menu;
    }
    return null;
  }

  List<PortalMenu> get adultMenus => menus.where((m) => !m.forChildren).toList();

  List<PortalMenu> get childMenus => menus.where((m) => m.forChildren).toList();

  MenuGuest? guestById(String id) {
    for (final guest in guests) {
      if (guest.guestId == id) return guest;
    }
    return null;
  }

  /// The groups of [menuId] where each guest has their own dish: active,
  /// per-guest, with more than one option picked in the SAVED selection. A
  /// single picked option leaves nothing to choose.
  List<MenuGroup> dishGroups(String? menuId) => [
        for (final group in menuById(menuId)?.groups ?? const <MenuGroup>[])
          if (group.active && group.perGuest && selection.picked(group.id).length > 1) group,
      ];

  /// Whether any guest has a dish to choose (the Guests tab's dish column).
  bool get hasGuestDishes => dishGroups(selection.menuId).isNotEmpty || dishGroups(selection.childMenuId).isNotEmpty;

  @override
  List<Object?> get props => [
        state,
        version,
        editable,
        closesAt,
        locked,
        submittedAt,
        approvedAt,
        currency,
        menus,
        selection,
        guests,
        summary,
      ];
}
