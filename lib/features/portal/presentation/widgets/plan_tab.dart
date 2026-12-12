import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../floor_plan/domain/entities/element_type.dart';
import '../../../floor_plan/domain/entities/plan_document.dart';
import '../../../floor_plan/domain/services/plan_geometry.dart';
import '../../../floor_plan/presentation/widgets/plan_view.dart';
import '../../domain/entities/portal_entities.dart';
import '../bloc/event_bloc.dart';
import '../bloc/plan_edit_cubit.dart';
import 'palette_sheet.dart';

/// The Plan tab (root docs/29 §6.4): the room and the event's plan, read-only
/// unless the plan module is editable (the space is adaptable). Then
/// the furniture can be moved, turned, added from the business's palette and
/// removed, and saved with the panel's 409 handling.
class PlanTab extends StatefulWidget {
  const PlanTab({super.key});

  @override
  State<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends State<PlanTab> with AutomaticKeepAliveClientMixin {
  final _view = PlanViewController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    return BlocConsumer<EventBloc, EventState>(
      listenWhen: (a, b) => a.detail?.plan?.version != b.detail?.plan?.version || a.detail == null,
      listener: (context, state) {
        final plan = state.detail?.plan;
        if (plan != null) context.read<PlanEditCubit>().follow(plan);
      },
      builder: (context, eventState) {
        final detail = eventState.detail;
        final plan = detail?.plan;
        if (detail == null) return const SizedBox.shrink();
        if (plan == null) return Center(child: Text(l10n.eventNoPlan));

        if (!detail.canEdit(PortalModuleTypes.plan)) {
          return PlanView(structure: detail.structure?.document, plan: plan.document, controller: _view);
        }

        // The working copy normally starts in the listener above; this covers
        // a tab built after the detail had already arrived.
        final edit = context.read<PlanEditCubit>();
        if (edit.state.document == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) => edit.follow(plan));
        }

        return BlocBuilder<PlanEditCubit, PlanEditState>(
          builder: (context, editState) {
            final doc = editState.document ?? plan.document;
            return Column(
              children: [
                Expanded(
                  child: PlanView(
                    structure: detail.structure?.document,
                    plan: doc,
                    controller: _view,
                    selectedElementId: editState.selectedId,
                    draggableElementId: editState.selectedId,
                    onTap: (tap) => _select(context, doc, tap),
                    onDrag: (id, dx, dy) => context.read<PlanEditCubit>().drag(id, dx, dy),
                  ),
                ),
                _Toolbar(
                  state: editState,
                  busy: eventState.busy,
                  onAdd: () => _openPalette(context),
                  onSave: () => context.read<EventBloc>().add(PlanSaveRequested(
                        document: doc,
                        baseVersion: editState.baseVersion,
                        structureVersion: detail.structure?.version,
                      )),
                  onDiscard: () => context.read<PlanEditCubit>().reset(plan),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Only the event's own furniture and annotations can be picked: the room's
  /// structure is drawn underneath and never edited here.
  void _select(BuildContext context, PlanDocument doc, PlanTap tap) {
    final hit = PlanGeometry.elementAt(doc, tap.point);
    // A chair is part of its table: touching it picks the table.
    final id = hit?.id ?? PlanGeometry.seatAt(doc, tap.point, radius: tap.touchRadius)?.element.id;
    context.read<PlanEditCubit>().select(id);
  }

  Future<void> _openPalette(BuildContext context) async {
    final edit = context.read<PlanEditCubit>();
    edit.loadPalette();
    final type = await showModalBottomSheet<ElementType>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(value: edit, child: const PaletteSheet()),
    );
    if (type == null) return;
    final doc = edit.state.document;
    final centre = _view.centreInDocument() ??
        (doc == null ? const PlanPoint(0, 0) : PlanPoint(doc.boundsW / 2, doc.boundsH / 2));
    edit.add(type, centre);
  }
}

class _Toolbar extends StatelessWidget {
  final PlanEditState state;
  final bool busy;
  final VoidCallback onAdd;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  const _Toolbar({
    required this.state,
    required this.busy,
    required this.onAdd,
    required this.onSave,
    required this.onDiscard,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final edit = context.read<PlanEditCubit>();
    final selected = state.selectedId != null;
    return Material(
      elevation: 3,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!selected && !state.dirty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(l10n.planEditHint, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
                ),
              Row(
                children: [
                  IconButton(
                    key: const Key('plan.add'),
                    tooltip: l10n.planAdd,
                    icon: const Icon(Icons.add_box_outlined),
                    onPressed: busy ? null : onAdd,
                  ),
                  IconButton(
                    tooltip: l10n.planRotateLeft,
                    icon: const Icon(Icons.rotate_left),
                    onPressed: selected ? () => edit.rotateSelected(-PlanEditCubit.rotationStep) : null,
                  ),
                  IconButton(
                    tooltip: l10n.planRotateRight,
                    icon: const Icon(Icons.rotate_right),
                    onPressed: selected ? () => edit.rotateSelected(PlanEditCubit.rotationStep) : null,
                  ),
                  IconButton(
                    tooltip: l10n.planRemove,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: selected ? edit.deleteSelected : null,
                  ),
                  const Spacer(),
                  if (state.dirty) ...[
                    IconButton(
                      tooltip: l10n.planDiscard,
                      icon: const Icon(Icons.undo),
                      onPressed: busy ? null : onDiscard,
                    ),
                    FilledButton.icon(
                      key: const Key('plan.save'),
                      onPressed: busy ? null : onSave,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(l10n.planSave),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
