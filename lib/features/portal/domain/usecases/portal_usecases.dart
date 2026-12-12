import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../floor_plan/domain/entities/element_type.dart';
import '../../../floor_plan/domain/entities/plan_document.dart';
import '../entities/portal_entities.dart';
import '../entities/proposal_entities.dart';
import '../repositories/portal_repository.dart';

/// The business's home: who the client is, the sections the server describes
/// and, because the only section type so far is `events`, the events.
class PortalHome extends Equatable {
  final PortalMe me;
  final List<HomeSection> sections;
  final List<PortalEvent> events;

  /// Read only when the server lists a proposals section.
  final List<ProposalSummary> proposals;

  const PortalHome({required this.me, required this.sections, required this.events, this.proposals = const []});

  @override
  List<Object?> get props => [me, sections, events, proposals];
}

/// `GET /me`, `/home`, and what the sections need: `/events` for a client,
/// `/proposals` when the server lists them. A prospect (root docs/32 §5.1)
/// is never asked for events: the CRM would refuse them (`not_a_client`).
class GetPortalHomeUseCase implements UseCase<PortalHome, String> {
  final PortalRepository repository;

  GetPortalHomeUseCase(this.repository);

  @override
  Future<Either<Failure, PortalHome>> call(String tenant) async {
    // The first call mints the portal token; the others reuse it.
    final meResult = await repository.me(tenant);
    return meResult.fold<Future<Either<Failure, PortalHome>>>((failure) async => Left(failure), (me) async {
      final homeFuture = repository.home(tenant);
      final eventsFuture = me.isProspect ? null : repository.events(tenant);
      final home = await homeFuture;
      return home.fold<Future<Either<Failure, PortalHome>>>((failure) async => Left(failure), (sections) async {
        final proposals = sections.any((s) => s.type == HomeSection.proposals)
            ? await repository.proposals(tenant)
            : const Right<Failure, List<ProposalSummary>>([]);
        final events = eventsFuture == null ? const Right<Failure, List<PortalEvent>>([]) : await eventsFuture;
        return events.fold(
          (failure) => Left(failure),
          (rows) => proposals.fold(
            (failure) => Left(failure),
            (offers) => Right(PortalHome(me: me, sections: sections, events: rows, proposals: offers)),
          ),
        );
      });
    });
  }
}

class EventRef extends Equatable {
  final String tenant;
  final String eventId;

  const EventRef(this.tenant, this.eventId);

  @override
  List<Object?> get props => [tenant, eventId];
}

class GetEventUseCase implements UseCase<EventDetail, EventRef> {
  final PortalRepository repository;

  GetEventUseCase(this.repository);

  @override
  Future<Either<Failure, EventDetail>> call(EventRef ref) => repository.event(ref.tenant, ref.eventId);
}

class AddGuestsParams extends Equatable {
  final EventRef event;
  final List<GuestDraft> guests;

  const AddGuestsParams(this.event, this.guests);

  @override
  List<Object?> get props => [event, guests];
}

class AddGuestsUseCase implements UseCase<EventDetail, AddGuestsParams> {
  /// The panel's limit for one paste.
  static const maxAtOnce = 500;

  final PortalRepository repository;

  AddGuestsUseCase(this.repository);

  @override
  Future<Either<Failure, EventDetail>> call(AddGuestsParams params) async {
    final guests = [
      for (final g in params.guests)
        if (g.name.trim().isNotEmpty)
          GuestDraft(
            name: _clip(g.name.trim(), 120),
            groupLabel: _blankToNull(g.groupLabel),
            tags: g.tags,
            allergyNote: _blankToNull(g.allergyNote),
            rsvp: g.rsvp,
          ),
    ];
    if (guests.isEmpty) return const Left(ApiFailure('', code: 'no_guests'));
    if (guests.length > maxAtOnce) return const Left(ApiFailure('', code: 'too_many_guests'));
    return repository.addGuests(params.event.tenant, params.event.eventId, guests);
  }
}

/// Names from a pasted list: one per line, blank lines skipped.
List<String> namesFromPaste(String text) =>
    text.split(RegExp(r'\r?\n')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

class UpdateGuestParams extends Equatable {
  final EventRef event;
  final String guestId;
  final GuestDraft guest;

  const UpdateGuestParams(this.event, this.guestId, this.guest);

  @override
  List<Object?> get props => [event, guestId, guest];
}

class UpdateGuestUseCase implements UseCase<EventDetail, UpdateGuestParams> {
  final PortalRepository repository;

  UpdateGuestUseCase(this.repository);

  @override
  Future<Either<Failure, EventDetail>> call(UpdateGuestParams params) {
    final g = params.guest;
    return repository.updateGuest(
      params.event.tenant,
      params.event.eventId,
      params.guestId,
      GuestDraft(
        name: _clip(g.name.trim(), 120),
        groupLabel: _blankToNull(g.groupLabel),
        tags: g.tags,
        allergyNote: _blankToNull(g.allergyNote),
        rsvp: g.rsvp,
      ),
    );
  }
}

class DeleteGuestParams extends Equatable {
  final EventRef event;
  final String guestId;

  const DeleteGuestParams(this.event, this.guestId);

  @override
  List<Object?> get props => [event, guestId];
}

class DeleteGuestUseCase implements UseCase<EventDetail, DeleteGuestParams> {
  final PortalRepository repository;

  DeleteGuestUseCase(this.repository);

  @override
  Future<Either<Failure, EventDetail>> call(DeleteGuestParams params) =>
      repository.deleteGuest(params.event.tenant, params.event.eventId, params.guestId);
}

class SetSeatParams extends Equatable {
  final EventRef event;
  final String seatId;

  /// Null empties the seat.
  final String? guestId;

  const SetSeatParams(this.event, this.seatId, this.guestId);

  @override
  List<Object?> get props => [event, seatId, guestId];
}

class SetSeatUseCase implements UseCase<EventDetail, SetSeatParams> {
  final PortalRepository repository;

  SetSeatUseCase(this.repository);

  @override
  Future<Either<Failure, EventDetail>> call(SetSeatParams params) =>
      repository.setSeat(params.event.tenant, params.event.eventId, params.seatId, params.guestId);
}

class GetElementTypesUseCase implements UseCase<List<ElementType>, String> {
  final PortalRepository repository;

  GetElementTypesUseCase(this.repository);

  @override
  Future<Either<Failure, List<ElementType>>> call(String tenant) => repository.elementTypes(tenant);
}

class SavePlanParams extends Equatable {
  final EventRef event;
  final int baseVersion;
  final PlanDocument document;
  final int? structureVersion;
  final bool unseatConfirmed;

  const SavePlanParams({
    required this.event,
    required this.baseVersion,
    required this.document,
    this.structureVersion,
    this.unseatConfirmed = false,
  });

  @override
  List<Object?> get props => [event, baseVersion, identityHashCode(document), structureVersion, unseatConfirmed];
}

class SavePlanUseCase implements UseCase<EventDetail, SavePlanParams> {
  final PortalRepository repository;

  SavePlanUseCase(this.repository);

  @override
  Future<Either<Failure, EventDetail>> call(SavePlanParams params) => repository.savePlan(
        params.event.tenant,
        params.event.eventId,
        baseVersion: params.baseVersion,
        document: params.document,
        structureVersion: params.structureVersion,
        unseatConfirmed: params.unseatConfirmed,
      );
}

String? _blankToNull(String? value) {
  final text = value?.trim();
  return (text == null || text.isEmpty) ? null : text;
}

String _clip(String value, int max) => value.length > max ? value.substring(0, max) : value;
