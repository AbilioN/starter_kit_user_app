import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../floor_plan/domain/entities/element_type.dart';
import '../../../floor_plan/domain/entities/plan_document.dart';
import '../../../floor_plan/domain/services/plan_editing.dart';
import '../../domain/entities/portal_entities.dart';
import '../../domain/usecases/portal_usecases.dart';

class PlanEditState extends Equatable {
  /// The working copy: the saved plan plus this person's unsaved changes.
  final PlanDocument? document;

  /// The version the working copy started from; the save sends it.
  final int baseVersion;
  final String? selectedId;
  final bool dirty;

  /// Bumped on every change, because the document compares by identity.
  final int revision;

  final List<ElementType>? palette;
  final bool paletteLoading;
  final Failure? paletteFailure;

  const PlanEditState({
    this.document,
    this.baseVersion = 0,
    this.selectedId,
    this.dirty = false,
    this.revision = 0,
    this.palette,
    this.paletteLoading = false,
    this.paletteFailure,
  });

  PlanEditState copyWith({
    PlanDocument? document,
    int? baseVersion,
    String? Function()? selectedId,
    bool? dirty,
    List<ElementType>? palette,
    bool? paletteLoading,
    Failure? Function()? paletteFailure,
  }) =>
      PlanEditState(
        document: document ?? this.document,
        baseVersion: baseVersion ?? this.baseVersion,
        selectedId: selectedId != null ? selectedId() : this.selectedId,
        dirty: dirty ?? this.dirty,
        revision: revision + 1,
        palette: palette ?? this.palette,
        paletteLoading: paletteLoading ?? this.paletteLoading,
        paletteFailure: paletteFailure != null ? paletteFailure() : this.paletteFailure,
      );

  @override
  List<Object?> get props => [baseVersion, selectedId, dirty, revision, palette, paletteLoading, paletteFailure];
}

/// Rearranging the furniture of an adaptable space (root docs/29 §1.5, §6.4):
/// move, rotate, add from the business's palette, delete. Only the event's
/// own plan changes; the room's structure is never editable here.
class PlanEditCubit extends Cubit<PlanEditState> {
  final GetElementTypesUseCase getElementTypes;
  final String tenant;

  /// Rotation buttons turn by this much.
  static const double rotationStep = 15;

  PlanEditCubit({required this.getElementTypes, required this.tenant}) : super(const PlanEditState());

  /// Starts over from a saved plan, dropping unsaved changes.
  void reset(EventPlan plan) => emit(PlanEditState(
        document: plan.document,
        baseVersion: plan.version,
        revision: state.revision + 1,
        palette: state.palette,
      ));

  /// Follows the saved plan while nothing is being edited. With unsaved
  /// changes it waits: the save will say whether someone else saved meanwhile.
  void follow(EventPlan plan) {
    if (state.document == null || (!state.dirty && plan.version != state.baseVersion)) {
      reset(plan);
    }
  }

  void select(String? id) {
    if (id == state.selectedId) return;
    emit(state.copyWith(selectedId: () => id));
  }

  void drag(String id, double dx, double dy) => _edit((doc) => PlanEditing.move(doc, id, dx, dy));

  void rotateSelected(double degrees) {
    final id = state.selectedId;
    if (id != null) _edit((doc) => PlanEditing.rotate(doc, id, degrees));
  }

  void deleteSelected() {
    final id = state.selectedId;
    if (id == null) return;
    final doc = state.document;
    if (doc == null) return;
    emit(state.copyWith(document: PlanEditing.delete(doc, id), dirty: true, selectedId: () => null));
  }

  void add(ElementType type, PlanPoint at) {
    final doc = state.document;
    if (doc == null) return;
    final types = {for (final t in state.palette ?? const <ElementType>[]) t.key: t};
    final (next, id) = PlanEditing.add(doc, type, at, typesByKey: types);
    emit(state.copyWith(document: next, dirty: true, selectedId: () => id));
  }

  /// Drops the palette, so it is read again (in the new language) the next
  /// time it is opened.
  void forgetPalette() {
    if (state.paletteLoading) return;
    emit(PlanEditState(
      document: state.document,
      baseVersion: state.baseVersion,
      selectedId: state.selectedId,
      dirty: state.dirty,
      revision: state.revision,
    ));
  }

  Future<void> loadPalette() async {
    if (state.palette != null || state.paletteLoading) return;
    emit(state.copyWith(paletteLoading: true, paletteFailure: () => null));
    final result = await getElementTypes(tenant);
    result.fold(
      (failure) => emit(state.copyWith(paletteLoading: false, paletteFailure: () => failure)),
      (types) => emit(state.copyWith(paletteLoading: false, palette: types)),
    );
  }

  void _edit(PlanDocument Function(PlanDocument) change) {
    final doc = state.document;
    if (doc == null) return;
    emit(state.copyWith(document: change(doc), dirty: true));
  }
}
