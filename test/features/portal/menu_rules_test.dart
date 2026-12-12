import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/portal/data/models/menu_models.dart';
import 'package:starter_kit/features/portal/domain/entities/menu_entities.dart';
import 'package:starter_kit/features/portal/domain/services/menu_rules.dart';

import '../../helpers/portal_fixtures.dart';

void main() {
  final view = EventMenuModel.fromJson(menuViewJson());
  final classic = view.menuById('m1')!;
  final starters = classic.groupById('g_st')!;
  final mains = classic.groupById('g_main')!;

  group('check (docs/30 §4.3)', () {
    test('the fixture selection is complete', () {
      expect(MenuRules.check(view, view.selection).isComplete, isTrue);
    });

    test('no adult menu', () {
      final check = MenuRules.check(view, const MenuSelection());
      expect(check.menuMissing, isTrue);
      expect(check.isComplete, isFalse);
    });

    test("a children's menu in the adult slot is not an adult menu", () {
      expect(MenuRules.check(view, const MenuSelection(menuId: 'mk')).menuMissing, isTrue);
    });

    test('too few and too many per course', () {
      final check = MenuRules.check(
        view,
        const MenuSelection(menuId: 'm1', options: {
          'g_st': ['o_soup', 'o_salad', 'o_ham'],
        }),
      );
      expect(check.groups, {'g_st': GroupProblem.tooMany, 'g_main': GroupProblem.tooFew});
    });

    test("the children's menu's courses count too", () {
      final check = MenuRules.check(view, view.selection.copyWithChild('mk'));
      expect(check.groups, {'g_kid': GroupProblem.tooFew});
    });
  });

  group('toggle', () {
    test('a course of two takes two, then refuses a third', () {
      var s = const MenuSelection(menuId: 'm1');
      s = MenuRules.toggle(s, starters, 'o_soup');
      s = MenuRules.toggle(s, starters, 'o_salad');
      expect(s.picked('g_st'), ['o_soup', 'o_salad']);
      expect(MenuRules.canPickMore(s, starters), isFalse);
      expect(MenuRules.toggle(s, starters, 'o_ham').picked('g_st'), ['o_soup', 'o_salad']);
      expect(MenuRules.toggle(s, starters, 'o_soup').picked('g_st'), ['o_salad']);
    });

    test('a course of one acts as a radio', () {
      final kids = view.menuById('mk')!.groups.single;
      final single = MenuGroup(id: kids.id, name: kids.name, minChoices: 1, maxChoices: 1, options: [
        ...kids.options,
        const MenuOption(id: 'o_rice', name: 'Rice'),
      ]);
      var s = MenuRules.toggle(const MenuSelection(), single, 'o_pasta');
      s = MenuRules.toggle(s, single, 'o_rice');
      expect(s.picked(single.id), ['o_rice']);
    });
  });

  test('choosing another menu drops the old menu\'s dishes', () {
    final next = MenuRules.choose(view, view.selection, 'm2');
    expect(next.menuId, 'm2');
    expect(next.options, isEmpty);

    final withChild = MenuRules.toggle(
        MenuRules.choose(view, view.selection, 'mk', child: true), view.menuById('mk')!.groups.single, 'o_pasta');
    expect(withChild.childMenuId, 'mk');
    expect(withChild.picked('g_kid'), ['o_pasta']);
    expect(withChild.picked('g_main'), ['o_veal', 'o_fish'], reason: 'the adult menu is untouched');

    final noChild = MenuRules.choose(view, withChild, null, child: true);
    expect(noChild.childMenuId, isNull);
    expect(noChild.picked('g_kid'), isEmpty);
  });

  test('prune keeps each course in its own order', () {
    final pruned = MenuRules.prune(
      view,
      const MenuSelection(menuId: 'm1', options: {
        'g_main': ['o_fish', 'o_veal'],
        'g2_main': ['o_curry'],
      }),
    );
    expect(pruned.options, {
      'g_main': ['o_veal', 'o_fish'],
    });
    expect(mains.options.first.id, 'o_veal');
  });

  test('sameAs ignores the order options were picked in', () {
    const a = MenuSelection(menuId: 'm1', options: {
      'g_main': ['o_veal', 'o_fish'],
      'g_st': [],
    });
    const b = MenuSelection(menuId: 'm1', options: {
      'g_main': ['o_fish', 'o_veal'],
    });
    expect(a.sameAs(b), isTrue);
    expect(a.sameAs(const MenuSelection(menuId: 'm2')), isFalse);
  });

  group('retired by the business (docs/30 §9)', () {
    // Veal retired after it was picked; a retired course with a pick; the
    // Garden menu retired.
    Map<String, dynamic> retiredJson() {
      final json = menuViewJson();
      final menus = (json['menus'] as List).cast<Map<String, dynamic>>();
      final classicGroups = (menus[0]['groups'] as List).cast<Map<String, dynamic>>();
      ((classicGroups[1]['options'] as List).first as Map<String, dynamic>)['is_active'] = false;
      menus[1]['is_active'] = false;
      return json;
    }

    final retired = EventMenuModel.fromJson(retiredJson());
    final mainsNow = retired.menuById('m1')!.groupById('g_main')!;

    test('reads is_active', () {
      expect(mainsNow.optionById('o_veal')!.active, isFalse);
      expect(mainsNow.optionById('o_fish')!.active, isTrue);
      expect(retired.menuById('m2')!.active, isFalse);
    });

    test('a retired dish still picked makes the course invalid', () {
      expect(MenuRules.check(retired, retired.selection).groups, {'g_main': GroupProblem.invalid});
    });

    test('a retired dish can be unpicked, never picked again', () {
      final without = MenuRules.toggle(retired.selection, mainsNow, 'o_veal');
      expect(without.picked('g_main'), ['o_fish']);
      expect(MenuRules.toggle(without, mainsNow, 'o_veal').picked('g_main'), ['o_fish']);
      expect(MenuRules.check(retired, without).isComplete, isTrue);
    });

    test('a retired menu still chosen is not a menu', () {
      expect(MenuRules.check(retired, const MenuSelection(menuId: 'm2')).menuMissing, isTrue);
    });

    test('a retired course with a pick is invalid; without one it is ignored', () {
      final json = menuViewJson();
      final groups = ((json['menus'] as List).first as Map<String, dynamic>)['groups'] as List;
      (groups.first as Map<String, dynamic>)['is_active'] = false;
      final view = EventMenuModel.fromJson(json);
      expect(MenuRules.check(view, view.selection).groups, {'g_st': GroupProblem.invalid});
      final dropped = MenuSelection(menuId: 'm1', options: {'g_main': view.selection.picked('g_main')});
      expect(MenuRules.check(view, dropped).isComplete, isTrue);
    });
  });

  test("the server's 422 marks the courses it names", () {
    const sent = MenuSelection(menuId: 'm1', options: {
      'g_st': ['o_soup'],
    });
    final check = MenuRules.fromServer(view, sent, {
      'options.g_main': 'Pick between 1 and 2 options.',
      'options.g_st': 'The selected option is invalid.',
    });
    expect(check.groups, {'g_main': GroupProblem.tooFew, 'g_st': GroupProblem.invalid});
    expect(check.menuMissing, isFalse);
    expect(MenuRules.fromServer(view, const MenuSelection(), {'menu_id': 'Required.'}).menuMissing, isTrue);
  });
}

extension on MenuSelection {
  MenuSelection copyWithChild(String id) => MenuSelection(menuId: menuId, childMenuId: id, options: options);
}
