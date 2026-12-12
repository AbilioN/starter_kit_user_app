import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/menu_entities.dart';
import '../repositories/portal_repository.dart';
import 'portal_usecases.dart';

/// The event's menu (root docs/30 §4): read it, save the draft, send it to
/// the business, and set a guest's dish.

class GetEventMenuUseCase implements UseCase<EventMenu, EventRef> {
  final PortalRepository repository;

  GetEventMenuUseCase(this.repository);

  @override
  Future<Either<Failure, EventMenu>> call(EventRef ref) => repository.eventMenu(ref.tenant, ref.eventId);
}

class SaveEventMenuParams extends Equatable {
  final EventRef event;
  final int baseVersion;
  final MenuSelection selection;

  const SaveEventMenuParams(this.event, this.baseVersion, this.selection);

  @override
  List<Object?> get props => [event, baseVersion, selection];
}

class SaveEventMenuUseCase implements UseCase<EventMenu, SaveEventMenuParams> {
  final PortalRepository repository;

  SaveEventMenuUseCase(this.repository);

  @override
  Future<Either<Failure, EventMenu>> call(SaveEventMenuParams params) => repository.saveEventMenu(
        params.event.tenant,
        params.event.eventId,
        baseVersion: params.baseVersion,
        selection: params.selection,
      );
}

class SubmitEventMenuParams extends Equatable {
  final EventRef event;
  final int baseVersion;

  const SubmitEventMenuParams(this.event, this.baseVersion);

  @override
  List<Object?> get props => [event, baseVersion];
}

class SubmitEventMenuUseCase implements UseCase<EventMenu, SubmitEventMenuParams> {
  final PortalRepository repository;

  SubmitEventMenuUseCase(this.repository);

  @override
  Future<Either<Failure, EventMenu>> call(SubmitEventMenuParams params) =>
      repository.submitEventMenu(params.event.tenant, params.event.eventId, baseVersion: params.baseVersion);
}

class SetGuestDishParams extends Equatable {
  final EventRef event;
  final String guestId;
  final String groupId;

  /// Null goes back to the suggestion.
  final String? optionId;

  const SetGuestDishParams(this.event, this.guestId, this.groupId, this.optionId);

  @override
  List<Object?> get props => [event, guestId, groupId, optionId];
}

class SetGuestDishUseCase implements UseCase<EventMenu, SetGuestDishParams> {
  final PortalRepository repository;

  SetGuestDishUseCase(this.repository);

  @override
  Future<Either<Failure, EventMenu>> call(SetGuestDishParams params) => repository.setGuestDishes(
        params.event.tenant,
        params.event.eventId,
        params.guestId,
        {params.groupId: params.optionId},
      );
}
