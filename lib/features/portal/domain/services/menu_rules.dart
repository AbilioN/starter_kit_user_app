import 'package:equatable/equatable.dart';

import '../entities/menu_entities.dart';

/// The rules of a menu selection (root docs/30 §4.3), applied on the device
/// so the screen can stop a choice before the server would refuse it. The
/// server checks them again; these never replace that.

/// What is wrong with one course.
enum GroupProblem {
  /// Fewer options than `min_choices`.
  tooFew,

  /// More options than `max_choices`.
  tooMany,

  /// The server refused the course for a reason the device cannot see (a
  /// dish retired meanwhile).
  invalid,
}

/// What stops a selection from being sent.
class MenuCheck extends Equatable {
  /// No adult menu chosen.
  final bool menuMissing;

  /// The children's menu chosen is not offered any more.
  final bool childMenuInvalid;

  /// Group id → what is wrong with it.
  final Map<String, GroupProblem> groups;

  const MenuCheck({this.menuMissing = false, this.childMenuInvalid = false, this.groups = const {}});

  static const ok = MenuCheck();

  bool get isComplete => !menuMissing && !childMenuInvalid && groups.isEmpty;

  /// The check without [groupId]'s problem: the person just changed it.
  MenuCheck without(String groupId) => MenuCheck(
        menuMissing: menuMissing,
        childMenuInvalid: childMenuInvalid,
        groups: {...groups}..remove(groupId),
      );

  @override
  List<Object?> get props => [menuMissing, childMenuInvalid, groups];
}

class MenuRules {
  /// Whether [selection] can be submitted: an active adult menu, every
  /// active course of each chosen menu between its minimum and maximum, and
  /// nothing picked that the business has retired since.
  static MenuCheck check(EventMenu view, MenuSelection selection) {
    final adult = view.menuById(selection.menuId);
    final child = view.menuById(selection.childMenuId);
    final groups = <String, GroupProblem>{};
    for (final menu in [adult, child]) {
      if (menu == null) continue;
      for (final group in menu.groups) {
        final picked = selection.picked(group.id);
        if (!group.active) {
          if (picked.isNotEmpty) groups[group.id] = GroupProblem.invalid;
        } else if (picked.any((id) => !(group.optionById(id)?.active ?? false))) {
          groups[group.id] = GroupProblem.invalid;
        } else if (picked.length < group.minChoices) {
          groups[group.id] = GroupProblem.tooFew;
        } else if (picked.length > group.maxChoices) {
          groups[group.id] = GroupProblem.tooMany;
        }
      }
    }
    return MenuCheck(
      menuMissing: adult == null || adult.forChildren || !adult.active,
      childMenuInvalid: selection.childMenuId != null && (child == null || !child.forChildren || !child.active),
      groups: groups,
    );
  }

  /// Reads a 422's `errors` (keyed `options.<group_id>`, `menu_id`,
  /// `child_menu_id`) into a check, so the screen marks the courses itself
  /// and says it in its own words.
  static MenuCheck fromServer(EventMenu view, MenuSelection selection, Map<String, String> errors) {
    final local = check(view, selection);
    final groups = <String, GroupProblem>{};
    for (final key in errors.keys) {
      if (!key.startsWith('options.')) continue;
      final groupId = key.substring('options.'.length).split('.').first;
      groups[groupId] = local.groups[groupId] ?? GroupProblem.invalid;
    }
    return MenuCheck(
      menuMissing: errors.containsKey('menu_id') || local.menuMissing,
      childMenuInvalid: errors.containsKey('child_menu_id'),
      groups: groups.isEmpty ? local.groups : groups,
    );
  }

  /// Picks or unpicks [optionId]. A course of one acts as a radio; a full
  /// course refuses another option (the screen disables it) rather than
  /// dropping one the person chose. A retired dish can only be unpicked.
  static MenuSelection toggle(MenuSelection selection, MenuGroup group, String optionId) {
    final picked = [...selection.picked(group.id)];
    if (picked.contains(optionId)) {
      picked.remove(optionId);
    } else if (!group.active || !(group.optionById(optionId)?.active ?? false)) {
      return selection;
    } else if (group.maxChoices <= 1) {
      picked
        ..clear()
        ..add(optionId);
    } else if (picked.length < group.maxChoices) {
      picked.add(optionId);
    } else {
      return selection;
    }
    return MenuSelection(
      menuId: selection.menuId,
      childMenuId: selection.childMenuId,
      options: {...selection.options, group.id: picked},
    );
  }

  /// Whether one more option fits in [group].
  static bool canPickMore(MenuSelection selection, MenuGroup group) =>
      group.maxChoices <= 1 || selection.picked(group.id).length < group.maxChoices;

  /// Chooses the adult menu ([child] false) or the children's menu, and
  /// drops what was picked in the menu it replaces.
  static MenuSelection choose(EventMenu view, MenuSelection selection, String? menuId, {bool child = false}) {
    final next = MenuSelection(
      menuId: child ? selection.menuId : menuId,
      childMenuId: child ? menuId : selection.childMenuId,
      options: selection.options,
    );
    return prune(view, next);
  }

  /// Keeps only the options of the chosen menus' courses, in each course's
  /// own order, so what is sent never names a course of a menu not chosen.
  static MenuSelection prune(EventMenu view, MenuSelection selection) {
    final options = <String, List<String>>{};
    for (final menu in [view.menuById(selection.menuId), view.menuById(selection.childMenuId)]) {
      if (menu == null) continue;
      for (final group in menu.groups) {
        final picked = selection.picked(group.id);
        if (picked.isEmpty) continue;
        options[group.id] = [
          for (final option in group.options)
            if (picked.contains(option.id)) option.id,
          // An option the view no longer lists is kept, so the server, not
          // the device, decides it is gone.
          for (final id in picked)
            if (group.optionById(id) == null) id,
        ];
      }
    }
    return MenuSelection(menuId: selection.menuId, childMenuId: selection.childMenuId, options: options);
  }
}
