import '../../../../core/config/platform_config.dart';
import '../../../../core/utils/json_read.dart';
import '../../domain/entities/menu_entities.dart';

/// JSON readers and writers for the menu view (root docs/30 §4.8) and the
/// bodies the portal API takes (§4.6).
class EventMenuModel {
  static EventMenu fromJson(dynamic raw) {
    final json = asMap(raw, 'event menu');
    final selection = asMapOrNull(json['selection']) ?? const {};
    final summary = asMapOrNull(json['summary']) ?? const {};
    return EventMenu(
      state: readString(json, 'state', MenuStates.draft),
      version: readInt(json, 'version'),
      editable: readBool(json, 'editable'),
      closesAt: readStringOrNull(json, 'closes_at'),
      locked: readBool(json, 'locked'),
      submittedAt: readStringOrNull(json, 'submitted_at'),
      approvedAt: readStringOrNull(json, 'approved_at'),
      currency: readStringOrNull(json, 'currency'),
      menus: [for (final m in asList(json['menus'])) _menu(asMap(m, 'menu'))],
      selection: MenuSelection(
        menuId: readStringOrNull(selection, 'menu_id'),
        childMenuId: readStringOrNull(selection, 'child_menu_id'),
        options: _options(selection['options']),
      ),
      guests: [for (final g in asList(json['guests'])) _guest(asMap(g, 'menu guest'))],
      summary: MenuSummary(
        adults: readInt(summary, 'adults'),
        children: readInt(summary, 'children'),
        plates: [
          for (final p in asList(summary['plates']))
            if (asMapOrNull(p) case final Map<String, dynamic> plate)
              MenuPlate(
                menuId: readStringOrNull(plate, 'menu_id'),
                groupId: readStringOrNull(plate, 'group_id'),
                optionId: readString(plate, 'option_id'),
                name: readString(plate, 'name'),
                count: readInt(plate, 'count'),
              ),
        ],
        estimatedTotal: readStringOrNull(summary, 'estimated_total'),
      ),
    );
  }

  /// `PUT /events/{id}/menu`: `{ base_version, menu_id, child_menu_id,
  /// options }`. `child_menu_id` is always sent, so null clears it.
  static Map<String, dynamic> saveBody(int baseVersion, MenuSelection selection) => {
        'base_version': baseVersion,
        'menu_id': selection.menuId,
        'child_menu_id': selection.childMenuId,
        'options': {
          for (final entry in selection.options.entries)
            if (entry.value.isNotEmpty) entry.key: entry.value,
        },
      };

  static PortalMenu _menu(Map<String, dynamic> json) {
    final photo = readStringOrNull(json, 'photo_url');
    return PortalMenu(
      id: readString(json, 'id'),
      name: readString(json, 'name'),
      description: readStringOrNull(json, 'description'),
      photoUrl: photo == null ? null : PlatformConfig.rewriteLoopback(photo),
      pricePerPerson: readStringOrNull(json, 'price_per_person'),
      forChildren: readBool(json, 'for_children'),
      active: readBool(json, 'is_active', true),
      groups: [
        for (final g in asList(json['groups']))
          if (asMapOrNull(g) case final Map<String, dynamic> group) _group(group),
      ],
    );
  }

  static MenuGroup _group(Map<String, dynamic> json) => MenuGroup(
        id: readString(json, 'id'),
        name: readString(json, 'name'),
        minChoices: readInt(json, 'min_choices'),
        maxChoices: readInt(json, 'max_choices', 1),
        perGuest: readBool(json, 'per_guest'),
        active: readBool(json, 'is_active', true),
        options: [
          for (final o in asList(json['options']))
            if (asMapOrNull(o) case final Map<String, dynamic> option)
              MenuOption(
                id: readString(option, 'id'),
                name: readString(option, 'name'),
                description: readStringOrNull(option, 'description'),
                tags: [for (final t in asList(option['tags'])) '$t'],
                allergens: [for (final a in asList(option['allergens'])) '$a'],
                extraPrice: readStringOrNull(option, 'extra_price'),
                active: readBool(option, 'is_active', true),
                photos: _photos(option['photos']),
              ),
        ],
      );

  static MenuGuest _guest(Map<String, dynamic> json) {
    final dishes = <String, GuestDish>{};
    asMapOrNull(json['dishes'])?.forEach((groupId, value) {
      final dish = asMapOrNull(value);
      final optionId = dish == null ? null : readStringOrNull(dish, 'option_id');
      if (optionId == null) return;
      dishes[groupId] = GuestDish(optionId: optionId, suggested: readBool(dish!, 'suggested', true));
    });
    return MenuGuest(
      guestId: readString(json, 'guest_id'),
      name: readString(json, 'name'),
      child: readBool(json, 'child'),
      menuId: readStringOrNull(json, 'menu_id'),
      dishes: dishes,
    );
  }

  /// `[{ id, url }]`, in order; a photo without a url is skipped.
  static List<DishPhoto> _photos(dynamic raw) => [
        for (final p in asList(raw))
          if (asMapOrNull(p) case final Map<String, dynamic> photo)
            if (readStringOrNull(photo, 'url') case final String url)
              DishPhoto(id: readString(photo, 'id'), url: PlatformConfig.rewriteLoopback(url)),
      ];

  /// `{ "<group_id>": ["<option_id>", …] }`; an empty list (PHP's `[]` for an
  /// empty map) reads as no options.
  static Map<String, List<String>> _options(dynamic raw) {
    final map = asMapOrNull(raw);
    if (map == null) return const {};
    return {
      for (final entry in map.entries)
        if (entry.value is List) entry.key: [for (final id in entry.value as List) '$id'],
    };
  }
}
