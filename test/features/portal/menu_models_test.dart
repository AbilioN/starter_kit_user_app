import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/portal/data/models/menu_models.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/domain/entities/menu_entities.dart';
import 'package:starter_kit/features/portal/domain/entities/portal_entities.dart';

import '../../helpers/portal_fixtures.dart';

void main() {
  group('modules (docs/30 §3.3)', () {
    test('one tab per known type, in the server order; unknown types skipped', () {
      final detail = EventDetailModel.fromJson(eventDetailJson(modules: [
        {'type': 'menu', 'editable': false, 'state': 'approved', 'closes_at': '2027-05-14T00:00:00+01:00'},
        {'type': 'gift_list', 'editable': true},
        {'type': 'guests', 'editable': true},
        {'type': 'plan', 'editable': false},
      ]));

      expect(detail.tabs.map((t) => t.type), ['menu', 'guests', 'plan']);
      final menu = detail.module(PortalModuleTypes.menu)!;
      expect(menu.state, 'approved');
      expect(menu.closesAt, '2027-05-14T00:00:00+01:00');
      expect(detail.canEdit(PortalModuleTypes.guests), isTrue);
      expect(detail.canEdit(PortalModuleTypes.plan), isFalse);
      expect(detail.canEdit(PortalModuleTypes.seating), isFalse, reason: 'seating is off');
    });

    test('without modules (an older server): the three tabs from `can`', () {
      final json = eventDetailJson()..['can'] = {'guests': true, 'seat': false, 'rearrange': false};
      final detail = EventDetailModel.fromJson(json);

      expect(detail.modules, isNull);
      expect(detail.tabs.map((t) => t.type), ['plan', 'guests', 'seating']);
      expect(detail.canEdit(PortalModuleTypes.guests), isTrue);
      expect(detail.canEdit(PortalModuleTypes.seating), isFalse);
      expect(detail.canEdit(PortalModuleTypes.plan), isFalse);
      expect(detail.module(PortalModuleTypes.menu), isNull);
    });

    test('an empty list means every module is off', () {
      final detail = EventDetailModel.fromJson(eventDetailJson(modules: []));
      expect(detail.tabs, isEmpty);
    });
  });

  group('the menu view (docs/30 §4.8)', () {
    test('reads menus, courses, dishes, the selection, guests and totals', () {
      final view = EventMenuModel.fromJson(menuViewJson());

      expect(view.state, MenuStates.draft);
      expect(view.version, 3);
      expect(view.editable, isTrue);
      expect(view.locked, isFalse);
      expect(view.closesAt, '2027-05-14T16:00:00+01:00');
      expect(view.currency, 'EUR');
      expect(view.adultMenus.map((m) => m.id), ['m1', 'm2']);
      expect(view.childMenus.map((m) => m.id), ['mk']);

      final classic = view.menuById('m1')!;
      expect(classic.pricePerPerson, '85.00');
      expect(classic.photoUrl, isNotNull);
      final main = classic.groupById('g_main')!;
      expect(main.perGuest, isTrue);
      expect([main.minChoices, main.maxChoices], [1, 2]);
      final risotto = main.optionById('o_risotto')!;
      expect(risotto.tags, [DishTags.vegetarian, DishTags.glutenFree]);
      expect(risotto.allergens, ['milk']);
      expect(risotto.extraPrice, '5.00');

      expect(view.selection.menuId, 'm1');
      expect(view.selection.childMenuId, isNull);
      expect(view.selection.picked('g_main'), ['o_veal', 'o_fish']);

      final ana = view.guestById('g1')!;
      expect(ana.dishes['g_main'], const GuestDish(optionId: 'o_veal', suggested: true));
      expect(view.guestById('g2')!.dishes['g_main']!.suggested, isFalse);

      expect(view.summary.adults, 2);
      expect(view.summary.plates.map((p) => '${p.name}:${p.count}'), ['Soup:2', 'Veal:1', 'Sea bass:1']);
      expect(view.summary.estimatedTotal, '170.00');
    });

    test('dish groups: per-guest courses with more than one dish picked', () {
      final view = EventMenuModel.fromJson(menuViewJson());
      expect(view.dishGroups('m1').map((g) => g.id), ['g_main'], reason: 'starters are served to everyone');
      expect(view.hasGuestDishes, isTrue);

      final one = EventMenuModel.fromJson(menuViewJson()
        ..['selection'] = {
          'menu_id': 'm1',
          'child_menu_id': null,
          'options': {
            'g_main': ['o_veal'],
          },
        });
      expect(one.dishGroups('m1'), isEmpty, reason: 'one dish picked leaves nothing to choose');
      expect(one.hasGuestDishes, isFalse);
    });

    test("PHP's empty array for an empty selection reads as no options", () {
      final view = EventMenuModel.fromJson(
          menuViewJson()..['selection'] = {'menu_id': null, 'child_menu_id': null, 'options': []});
      expect(view.selection.options, isEmpty);
      expect(view.selection.menuId, isNull);
    });

    test('the save body names the base version, both menus and the options', () {
      const selection = MenuSelection(menuId: 'm1', options: {
        'g_st': ['o_soup', 'o_salad'],
        'g_main': [],
      });
      expect(EventMenuModel.saveBody(3, selection), {
        'base_version': 3,
        'menu_id': 'm1',
        'child_menu_id': null,
        'options': {
          'g_st': ['o_soup', 'o_salad'],
        },
      });
    });
  });
}
