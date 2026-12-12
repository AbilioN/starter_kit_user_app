import 'package:starter_kit/features/portal/domain/usecases/menu_usecases.dart';
import 'package:starter_kit/features/portal/domain/usecases/payment_usecases.dart';
import 'package:starter_kit/features/portal/domain/usecases/proposal_usecases.dart';
import 'package:starter_kit/features/portal/domain/usecases/portal_usecases.dart';
import 'package:starter_kit/features/portal/presentation/bloc/event_bloc.dart';
import 'package:starter_kit/features/portal/presentation/bloc/menu_cubit.dart';
import 'package:starter_kit/features/portal/presentation/bloc/payments_cubit.dart';
import 'package:starter_kit/features/portal/presentation/bloc/proposal_cubit.dart';
import 'package:starter_kit/core/events/client_upgrades.dart';

import 'fake_repositories.dart';

const testEventRef = EventRef('acme', 'ev1');

EventBloc eventBloc(FakePortalRepository repository) => EventBloc(
      ref: testEventRef,
      getEvent: GetEventUseCase(repository),
      addGuests: AddGuestsUseCase(repository),
      updateGuest: UpdateGuestUseCase(repository),
      deleteGuest: DeleteGuestUseCase(repository),
      setSeat: SetSeatUseCase(repository),
      savePlan: SavePlanUseCase(repository),
    );

MenuCubit menuCubit(FakePortalRepository repository) => MenuCubit(
      ref: testEventRef,
      getMenu: GetEventMenuUseCase(repository),
      saveMenu: SaveEventMenuUseCase(repository),
      submitMenu: SubmitEventMenuUseCase(repository),
      setDish: SetGuestDishUseCase(repository),
    );

PaymentsCubit paymentsCubit(FakePortalRepository repository) => PaymentsCubit(
      ref: testEventRef,
      getCharges: GetEventChargesUseCase(repository),
      simulatePayment: SimulatePaymentUseCase(repository),
    );

const testProposalRef = ProposalRef('acme', 'pr1');

ProposalCubit proposalCubit(FakePortalRepository repository, {bool prospect = false, ClientUpgrades? upgrades}) =>
    ProposalCubit(
      ref: testProposalRef,
      prospect: prospect,
      getProposal: GetProposalUseCase(repository),
      acceptProposal: AcceptProposalUseCase(repository),
      declineProposal: DeclineProposalUseCase(repository),
      getPdf: GetProposalPdfUseCase(repository),
      upgrades: upgrades,
    );
