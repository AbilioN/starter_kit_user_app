import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/features/portal/data/models/menu_models.dart';
import 'package:starter_kit/features/portal/domain/entities/menu_entities.dart';
import 'package:starter_kit/features/portal/domain/services/menu_rules.dart';
import 'package:starter_kit/features/portal/presentation/bloc/menu_cubit.dart';

import '../../helpers/fake_repositories.dart';
import '../../helpers/portal_blocs.dart';
import '../../helpers/portal_fixtures.dart';

void main() {
  late FakePortalRepository repository;
  late MenuCubit cubit;

  setUp(() async {
    repository = FakePortalRepository();
    cubit = menuCubit(repository);
    await cubit.load();
  });

  tearDown(() => cubit.close());

  MenuGroup group(String id) => cubit.state.view!.menus.expand((m) => m.groups).firstWhere((g) => g.id == id);

  test('loads the view; nothing unsaved', () {
    expect(cubit.state.view!.version, 3);
    expect(cubit.state.dirty, isFalse);
    expect(cubit.state.selection.menuId, 'm1');
  });

  test('a change is a draft over the version it started from; undoing it is no change', () {
    cubit.toggleOption(group('g_st'), 'o_salad');
    expect(cubit.state.dirty, isTrue);
    expect(cubit.state.draftBase, 3);
    expect(cubit.state.selection.picked('g_st'), ['o_soup', 'o_salad']);

    cubit.toggleOption(group('g_st'), 'o_salad');
    expect(cubit.state.dirty, isFalse);
  });

  test('save sends the base version and the pruned selection', () async {
    cubit.chooseMenu('m2');
    cubit.toggleOption(group('g2_main'), 'o_curry');
    await cubit.save();

    final (base, sent) = repository.menuSaves.single;
    expect(base, 3);
    expect(sent.menuId, 'm2');
    expect(sent.options, {
      'g2_main': ['o_curry'],
    });
    expect(cubit.state.dirty, isFalse);
    expect(cubit.state.view!.version, 4);
    expect(cubit.state.effect, isA<MenuSavedEffect>());
  });

  test('after a version conflict it stays busy until the fresh menu is in hand: a quick second tap sends nothing',
      () async {
    repository.menu = repository.menu.copyWith(version: 9); // someone saved meanwhile
    cubit.toggleOption(group('g_st'), 'o_salad');
    repository.readGate = Completer<void>();
    final reads = repository.menuReads;

    final first = cubit.save();
    while (repository.menuReads == reads) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(cubit.state.effect, isA<MenuConflictEffect>());
    expect(cubit.state.busy, isTrue, reason: 'the reload is in flight');
    await cubit.save();
    await cubit.submit();
    expect(repository.menuSaves, hasLength(1), reason: 'the stale version is never sent twice');
    expect(repository.menuSubmits, isEmpty);

    repository.readGate!.complete();
    await first;
    expect(cubit.state.busy, isFalse);
    expect(cubit.state.view!.version, 9);
    expect(cubit.state.dirty, isFalse);

    await cubit.submit();
    expect(repository.menuSubmits, [9], reason: 'the next send carries the fresh version');
  });

  test('a version conflict reloads, drops the draft and says so', () async {
    repository.menu = repository.menu.copyWith(version: 9); // someone saved meanwhile
    cubit.toggleOption(group('g_st'), 'o_salad');
    await cubit.save();

    expect(repository.menuSaves.single.$1, 3);
    expect(cubit.state.effect, isA<MenuConflictEffect>());
    expect(cubit.state.dirty, isFalse);
    expect(cubit.state.view!.version, 9);
  });

  test('submit stops an incomplete menu on the device and marks the course', () async {
    cubit.toggleOption(group('g_main'), 'o_veal');
    cubit.toggleOption(group('g_main'), 'o_fish');
    await cubit.submit();

    expect(repository.menuSaves, isEmpty);
    expect(repository.menuSubmits, isEmpty);
    expect(cubit.state.effect, isA<MenuIncompleteEffect>());
    expect(cubit.state.check.groups, {'g_main': GroupProblem.tooFew});

    // Fixing the course clears its mark as the person goes.
    cubit.toggleOption(group('g_main'), 'o_risotto');
    expect(cubit.state.check.isComplete, isTrue);
  });

  test('submit saves what is unsaved first, then sends the new version', () async {
    cubit.toggleOption(group('g_st'), 'o_salad');
    await cubit.submit();

    expect(repository.menuSaves.single.$1, 3);
    expect(repository.menuSubmits, [4]);
    expect(cubit.state.view!.state, MenuStates.submitted);
    expect(cubit.state.dirty, isFalse);
    expect(cubit.state.effect, isA<MenuSubmittedEffect>());
  });

  test("the server's menu_incomplete marks the courses it names", () async {
    repository.menuRefusals.add(const ApiFailure('Incomplete.', status: 422, code: 'menu_incomplete', fieldErrors: {
      'options.g_st': 'The option is no longer offered.',
    }));
    await cubit.submit();

    expect(cubit.state.effect, isA<MenuIncompleteEffect>());
    expect(cubit.state.check.groups, {'g_st': GroupProblem.invalid});
  });

  test('menu_locked is said and the menu read again', () async {
    final reads = repository.menuReads;
    repository.menuRefusals.add(const ApiFailure('Locked.', status: 409, code: 'menu_locked'));
    repository.menu = repository.menu.copyWith(locked: true, editable: false, state: MenuStates.approved);
    cubit.toggleOption(group('g_st'), 'o_salad');
    await cubit.save();

    expect((cubit.state.effect as MenuFailureEffect).failure, isA<ApiFailure>());
    expect(repository.menuReads, reads + 1);
    expect(cubit.state.view!.editable, isFalse);
    expect(cubit.state.dirty, isFalse);
  });

  test('module_off and released ask for the event to be read again', () async {
    repository.menuRefusals.add(const ApiFailure('Off.', status: 403, code: 'module_off'));
    cubit.toggleOption(group('g_st'), 'o_salad');
    await cubit.save();
    expect(cubit.state.effect, isA<MenuEventStaleEffect>());

    repository.menuRefusals.add(const ApiFailure('Released.', status: 409, code: 'released'));
    await cubit.save();
    expect(cubit.state.effect, isA<MenuEventStaleEffect>());
    expect(cubit.state.effectSeq, 2);
  });

  test("a guest's dish is set, and what is unsaved in the Menu tab is kept", () async {
    cubit.toggleOption(group('g_st'), 'o_salad');
    await cubit.chooseDish('g1', 'g_main', 'o_fish');

    expect(repository.dishes.single.$1, 'g1');
    expect(repository.dishes.single.$2, {'g_main': 'o_fish'});
    expect(cubit.state.view!.guestById('g1')!.dishes['g_main'], const GuestDish(optionId: 'o_fish', suggested: false));
    expect(cubit.state.dirty, isTrue);
    expect(cubit.state.effect, isA<DishSavedEffect>());

    await cubit.chooseDish('g1', 'g_main', null);
    expect(repository.dishes.last.$2, {'g_main': null});
    expect(cubit.state.view!.guestById('g1')!.dishes['g_main']!.suggested, isTrue);
  });

  test('a quiet reload keeps the draft; a read-only view drops it', () async {
    cubit.toggleOption(group('g_st'), 'o_salad');
    await cubit.load(quiet: true);
    expect(cubit.state.dirty, isTrue);

    repository.menu = EventMenuModel.fromJson(menuViewJson(state: 'approved', editable: false, locked: true));
    await cubit.load(quiet: true);
    expect(cubit.state.dirty, isFalse);
  });

  test('nothing changes on a read-only menu', () async {
    repository.menu = EventMenuModel.fromJson(menuViewJson(state: 'approved', editable: false, locked: true));
    await cubit.load();
    cubit.toggleOption(group('g_st'), 'o_salad');
    cubit.chooseMenu('m2');
    expect(cubit.state.dirty, isFalse);
  });
}
