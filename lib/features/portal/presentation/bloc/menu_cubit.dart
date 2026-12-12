import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/menu_entities.dart';
import '../../domain/services/menu_rules.dart';
import '../../domain/usecases/menu_usecases.dart';
import '../../domain/usecases/portal_usecases.dart';

/// Something the screen shows once.
sealed class MenuEffect {
  const MenuEffect();
}

class MenuSavedEffect extends MenuEffect {
  const MenuSavedEffect();
}

class MenuSubmittedEffect extends MenuEffect {
  const MenuSubmittedEffect();
}

class DishSavedEffect extends MenuEffect {
  const DishSavedEffect();
}

class MenuFailureEffect extends MenuEffect {
  final Failure failure;

  const MenuFailureEffect(this.failure);
}

/// The selection cannot be sent yet; the courses at fault are in
/// [MenuState.check].
class MenuIncompleteEffect extends MenuEffect {
  const MenuIncompleteEffect();
}

/// Someone saved the menu in between: what the person had not saved was
/// dropped and the screen now shows the menu as it is.
class MenuConflictEffect extends MenuEffect {
  const MenuConflictEffect();
}

/// The event changed under the person (the menu switched off, the event
/// released): it has to be read again.
class MenuEventStaleEffect extends MenuEffect {
  final Failure failure;

  const MenuEventStaleEffect(this.failure);
}

class MenuState extends Equatable {
  /// The menu as the server holds it.
  final EventMenu? view;

  /// The person's unsaved choice; null when there is nothing unsaved.
  final MenuSelection? draft;

  /// The version [draft] was started from: what a save sends as
  /// `base_version`, so a change saved by someone else in between is a
  /// conflict, never silently overwritten.
  final int? draftBase;
  final bool loading;
  final Failure? loadFailure;
  final bool busy;

  /// The courses to mark, after a refused send.
  final MenuCheck check;
  final MenuEffect? effect;
  final int effectSeq;

  const MenuState({
    this.view,
    this.draft,
    this.draftBase,
    this.loading = false,
    this.loadFailure,
    this.busy = false,
    this.check = MenuCheck.ok,
    this.effect,
    this.effectSeq = 0,
  });

  /// What the screen shows: the unsaved choice, or the saved one.
  MenuSelection get selection => draft ?? view?.selection ?? const MenuSelection();

  bool get dirty => draft != null;

  bool get editable => view?.editable ?? false;

  MenuState copyWith({
    EventMenu? view,
    MenuSelection? Function()? draft,
    int? Function()? draftBase,
    bool? loading,
    Failure? Function()? loadFailure,
    bool? busy,
    MenuCheck? check,
    MenuEffect? effect,
  }) =>
      MenuState(
        view: view ?? this.view,
        draft: draft != null ? draft() : this.draft,
        draftBase: draftBase != null ? draftBase() : this.draftBase,
        loading: loading ?? this.loading,
        loadFailure: loadFailure != null ? loadFailure() : this.loadFailure,
        busy: busy ?? this.busy,
        check: check ?? this.check,
        effect: effect ?? this.effect,
        effectSeq: effect != null ? effectSeq + 1 : effectSeq,
      );

  @override
  List<Object?> get props => [view, draft, draftBase, loading, loadFailure, busy, check, effectSeq];
}

/// The event's menu (root docs/30 §4, §6): the Menu tab and the dishes in
/// the Guests tab read the same state, so a dish changed in one shows in
/// the other.
class MenuCubit extends Cubit<MenuState> {
  final EventRef ref;
  final GetEventMenuUseCase getMenu;
  final SaveEventMenuUseCase saveMenu;
  final SubmitEventMenuUseCase submitMenu;
  final SetGuestDishUseCase setDish;

  MenuCubit({
    required this.ref,
    required this.getMenu,
    required this.saveMenu,
    required this.submitMenu,
    required this.setDish,
  }) : super(const MenuState());

  /// Reads the menu. A [quiet] reload (the guest list changed, so did the
  /// dishes and totals) keeps what the person has not saved yet, and a
  /// failure leaves the screen as it was.
  Future<void> load({bool quiet = false}) async {
    if (isClosed) return;
    if (!quiet || state.view == null) emit(state.copyWith(loading: true, loadFailure: () => null));
    final result = await getMenu(ref);
    if (isClosed) return;
    result.fold(
      (failure) {
        if (quiet && state.view != null) return emit(state.copyWith(loading: false));
        emit(state.copyWith(loading: false, loadFailure: () => failure));
      },
      (view) => emit(_showing(state.copyWith(loading: false, loadFailure: () => null), view, keepDraft: quiet)),
    );
  }

  /// Chooses the adult menu, or with [child] the children's menu (null: no
  /// children's menu).
  void chooseMenu(String? menuId, {bool child = false}) {
    final view = state.view;
    if (view == null || !view.editable || state.busy) return;
    // A retired menu stays readable while chosen; it is never chosen again.
    if (menuId != null && !(view.menuById(menuId)?.active ?? false)) return;
    _edit(MenuRules.choose(view, state.selection, menuId, child: child));
  }

  void toggleOption(MenuGroup group, String optionId) {
    final view = state.view;
    if (view == null || !view.editable || state.busy) return;
    _edit(MenuRules.toggle(state.selection, group, optionId), touched: group.id);
  }

  /// Drops what was not saved.
  void discard() => emit(state.copyWith(draft: () => null, draftBase: () => null, check: MenuCheck.ok));

  Future<void> save() async {
    final view = state.view;
    final draft = state.draft;
    if (view == null || draft == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final sent = MenuRules.prune(view, draft);
    final result = await saveMenu(SaveEventMenuParams(ref, state.draftBase ?? view.version, sent));
    if (isClosed) return;
    await result.fold(
      (failure) => _refused(failure, sent),
      (saved) async => emit(_showing(
        state.copyWith(busy: false, check: MenuCheck.ok, effect: const MenuSavedEffect()),
        saved,
        keepDraft: false,
      )),
    );
  }

  /// Sends the menu to the business: what is unsaved is saved first, then
  /// the saved selection is submitted. An incomplete one is stopped here,
  /// with the courses at fault marked.
  Future<void> submit() async {
    var view = state.view;
    if (view == null || state.busy) return;
    final selection = MenuRules.prune(view, state.selection);
    final check = MenuRules.check(view, selection);
    if (!check.isComplete) {
      emit(state.copyWith(check: check, effect: const MenuIncompleteEffect()));
      return;
    }
    emit(state.copyWith(busy: true, check: MenuCheck.ok));

    if (state.dirty) {
      final saved = await saveMenu(SaveEventMenuParams(ref, state.draftBase ?? view.version, selection));
      if (isClosed) return;
      final failure = saved.fold((f) => f, (_) => null);
      if (failure != null) return _refused(failure, selection);
      view = saved.getOrElse(() => view!);
      emit(_showing(state, view, keepDraft: false));
    }

    final result = await submitMenu(SubmitEventMenuParams(ref, view.version));
    if (isClosed) return;
    await result.fold(
      (failure) => _refused(failure, selection),
      (submitted) async => emit(_showing(
        state.copyWith(busy: false, effect: const MenuSubmittedEffect()),
        submitted,
        keepDraft: false,
      )),
    );
  }

  /// Sets [guestId]'s dish in [groupId]; a null option goes back to the
  /// suggestion. What the person has not saved in the Menu tab is kept.
  Future<void> chooseDish(String guestId, String groupId, String? optionId) async {
    if (state.view == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final result = await setDish(SetGuestDishParams(ref, guestId, groupId, optionId));
    if (isClosed) return;
    await result.fold(
      (failure) => _refused(failure, null),
      (view) async =>
          emit(_showing(state.copyWith(busy: false, effect: const DishSavedEffect()), view, keepDraft: true)),
    );
  }

  void _edit(MenuSelection next, {String? touched}) {
    final view = state.view!;
    final unchanged = next.sameAs(view.selection);
    emit(state.copyWith(
      draft: () => unchanged ? null : next,
      draftBase: () => unchanged ? null : (state.draftBase ?? view.version),
      check: _recheck(view, next, touched),
    ));
  }

  /// Once a send was refused, the marks follow the person's changes, so a
  /// course they fixed stops being red. A course the server refused for a
  /// reason the device cannot see stays marked until it is touched.
  MenuCheck _recheck(EventMenu view, MenuSelection next, String? touched) {
    final shown = state.check;
    if (shown.isComplete) return shown;
    final local = MenuRules.check(view, next);
    return MenuCheck(
      menuMissing: local.menuMissing,
      childMenuInvalid: local.childMenuInvalid,
      groups: {
        for (final entry in shown.groups.entries)
          if (entry.value == GroupProblem.invalid && entry.key != touched) entry.key: entry.value,
        ...local.groups,
      },
    );
  }

  MenuState _showing(MenuState base, EventMenu view, {required bool keepDraft}) {
    final draft = base.draft;
    final keep = keepDraft && view.editable && draft != null && !MenuRules.prune(view, draft).sameAs(view.selection);
    return MenuState(
      view: view,
      draft: keep ? draft : null,
      draftBase: keep ? base.draftBase : null,
      loading: base.loading,
      loadFailure: base.loadFailure,
      busy: base.busy,
      check: keep ? base.check : MenuCheck.ok,
      effect: base.effect,
      effectSeq: base.effectSeq,
    );
  }

  /// A refusal, read into what the screen does about it.
  ///
  /// When the refusal means the menu on screen is out of date, the cubit
  /// stays busy until the fresh one is in hand: otherwise a quick second
  /// tap on Save or Send would resend the stale version and be refused
  /// again.
  Future<void> _refused(Failure failure, MenuSelection? sent) async {
    final api = failure is ApiFailure ? failure : null;
    final code = api?.code;
    final view = state.view;

    if (code == 'version_conflict' || (api?.status == 409 && code == null)) {
      emit(state.copyWith(effect: const MenuConflictEffect()));
      return _reloadThenFree();
    }
    if (code == 'menu_locked') {
      emit(state.copyWith(effect: MenuFailureEffect(failure)));
      return _reloadThenFree();
    }
    if (code == 'module_off' || code == 'released' || api?.status == 404) {
      // The event is read again by the page; the menu too, here, so a
      // released menu is shown read-only before anything can be tapped.
      emit(state.copyWith(effect: MenuEventStaleEffect(failure)));
      return _reloadThenFree(quiet: true);
    }
    if (api?.status == 422 && sent != null && view != null) {
      final check = MenuRules.fromServer(view, sent, api!.fieldErrors);
      if (code == 'menu_incomplete' || !check.isComplete) {
        emit(state.copyWith(busy: false, check: check, effect: const MenuIncompleteEffect()));
        return;
      }
    }
    // A dish refused (422: no longer one of the picked options) means the
    // menu changed under the person: show it as it is.
    if (sent == null && api?.status == 422) {
      emit(state.copyWith(effect: MenuFailureEffect(failure)));
      return _reloadThenFree(quiet: true);
    }
    emit(state.copyWith(busy: false, effect: MenuFailureEffect(failure)));
  }

  /// Reads the menu again while still busy, then lets the screen act.
  Future<void> _reloadThenFree({bool quiet = false}) async {
    await load(quiet: quiet);
    if (!isClosed) emit(state.copyWith(busy: false));
  }
}
