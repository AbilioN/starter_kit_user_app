import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/account/data/datasources/account_remote_data_source.dart';
import '../../features/account/data/repositories/account_repository_impl.dart';
import '../../features/account/domain/repositories/account_repository.dart';
import '../../features/account/domain/usecases/account_usecases.dart';
import '../../features/account/presentation/bloc/auth_form_cubit.dart';
import '../../features/account/presentation/bloc/session_bloc.dart';
import '../../features/businesses/data/datasources/businesses_remote_data_source.dart';
import '../../features/businesses/data/repositories/businesses_repository_impl.dart';
import '../../features/businesses/domain/repositories/businesses_repository.dart';
import '../../features/businesses/domain/usecases/businesses_usecases.dart';
import '../../features/businesses/presentation/bloc/invitation_cubit.dart';
import '../../features/businesses/presentation/bloc/my_businesses_cubit.dart';
import '../../features/businesses/presentation/bloc/pending_invitation.dart';
import '../../features/directory/data/datasources/directory_remote_data_source.dart';
import '../../features/directory/data/repositories/directory_repository_impl.dart';
import '../../features/directory/domain/repositories/directory_repository.dart';
import '../../features/directory/domain/usecases/directory_usecases.dart';
import '../../features/directory/presentation/bloc/business_cubit.dart';
import '../../features/directory/presentation/bloc/directory_bloc.dart';
import '../../features/portal/data/datasources/portal_remote_data_source.dart';
import '../../features/portal/data/portal/portal_client.dart';
import '../../features/portal/data/portal/portal_token_provider.dart';
import '../../features/portal/data/repositories/portal_repository_impl.dart';
import '../../features/portal/domain/repositories/portal_repository.dart';
import '../../features/portal/domain/usecases/menu_usecases.dart';
import '../../features/portal/domain/usecases/payment_usecases.dart';
import '../../features/portal/domain/usecases/portal_usecases.dart';
import '../../features/portal/domain/usecases/proposal_usecases.dart';
import '../../features/portal/presentation/bloc/business_home_cubit.dart';
import '../../features/portal/presentation/bloc/event_bloc.dart';
import '../../features/portal/presentation/bloc/menu_cubit.dart';
import '../../features/portal/presentation/bloc/payments_cubit.dart';
import '../../features/portal/presentation/bloc/plan_edit_cubit.dart';
import '../../features/portal/presentation/bloc/proposal_cubit.dart';
import '../config/platform_config.dart';
import '../events/client_upgrades.dart';
import '../files/document_opener.dart';
import '../locale/locale_controller.dart';
import '../network/platform_client.dart';
import '../session/session_manager.dart';
import '../session/session_store.dart';

/// The platform account and the customer portal (root docs/29 §6).
///
/// Two backends: the platform (accounts, directory, links, portal tokens) at
/// [PlatformConfig.platformUrl], and each business's CRM at the
/// `api_base_url` its portal token names. Neither shares a Dio with the
/// legacy workspace login: different hosts, different tokens, different
/// 401 handling.
void configurePortalDependencies(GetIt getIt) {
  Dio platformDio() => Dio(BaseOptions(
        baseUrl: PlatformConfig.platformUrl,
        connectTimeout: PlatformConfig.connectTimeout,
        receiveTimeout: PlatformConfig.receiveTimeout,
      ));

  // Core
  getIt.registerLazySingleton<LocaleController>(() => LocaleController(getIt<SharedPreferences>()));
  getIt.registerLazySingleton<SessionStore>(() => SecureSessionStore());
  getIt.registerLazySingleton<SessionManager>(
    // A Dio of its own, with no interceptor: refreshing must never refresh.
    () => SessionManager(store: getIt<SessionStore>(), refreshDio: platformDio()),
  );
  getIt.registerLazySingleton<PlatformApiClient>(() => PlatformApiClient(
        dio: platformDio(),
        session: getIt<SessionManager>(),
        localeTag: () => getIt<LocaleController>().languageTag,
      ));
  getIt.registerLazySingleton<PortalTokenProvider>(() => PortalTokenProvider.platform(getIt<PlatformApiClient>()));
  getIt.registerLazySingleton<PortalClient>(() => PortalClient(
        dio: Dio(BaseOptions(
          connectTimeout: PlatformConfig.connectTimeout,
          receiveTimeout: PlatformConfig.receiveTimeout,
        )),
        tokens: getIt<PortalTokenProvider>(),
        tenantInQuery: PlatformConfig.portalTenantInQuery,
        localeTag: () => getIt<LocaleController>().languageTag,
      ));
  getIt.registerLazySingleton<PendingInvitation>(() => PendingInvitation());
  getIt.registerLazySingleton<ClientUpgrades>(() => ClientUpgrades());
  getIt.registerLazySingleton<DocumentOpener>(() => DocumentOpener());

  // Data sources
  getIt.registerLazySingleton(() => AccountRemoteDataSource(getIt<PlatformApiClient>(), getIt<SessionManager>()));
  getIt.registerLazySingleton(() => DirectoryRemoteDataSource(getIt<PlatformApiClient>()));
  getIt.registerLazySingleton(() => BusinessesRemoteDataSource(getIt<PlatformApiClient>()));
  getIt.registerLazySingleton(() => PortalRemoteDataSource(getIt<PortalClient>()));

  // Repositories
  getIt.registerLazySingleton<AccountRepository>(() => AccountRepositoryImpl(
        getIt<AccountRemoteDataSource>(),
        getIt<SessionManager>(),
        // Portal tokens are minted by the account: they go with it.
        onSignedOut: () => getIt<PortalTokenProvider>().clear(),
      ));
  getIt.registerLazySingleton<DirectoryRepository>(() => DirectoryRepositoryImpl(getIt<DirectoryRemoteDataSource>()));
  getIt.registerLazySingleton<BusinessesRepository>(
    () => BusinessesRepositoryImpl(getIt<BusinessesRemoteDataSource>()),
  );
  getIt.registerLazySingleton<PortalRepository>(
    () => PortalRepositoryImpl(getIt<PortalRemoteDataSource>(), getIt<PortalTokenProvider>()),
  );

  // Use cases
  getIt
    ..registerLazySingleton(() => SignInUseCase(getIt()))
    ..registerLazySingleton(() => CreateAccountUseCase(getIt()))
    ..registerLazySingleton(() => VerifyEmailCodeUseCase(getIt()))
    ..registerLazySingleton(() => ResendCodeUseCase(getIt()))
    ..registerLazySingleton(() => RequestPasswordResetUseCase(getIt()))
    ..registerLazySingleton(() => ResetPasswordUseCase(getIt()))
    ..registerLazySingleton(() => RestoreSessionUseCase(getIt()))
    ..registerLazySingleton(() => GetAccountUseCase(getIt()))
    ..registerLazySingleton(() => UpdateAccountUseCase(getIt()))
    ..registerLazySingleton(() => SignOutUseCase(getIt()))
    ..registerLazySingleton(() => WatchSessionExpiryUseCase(getIt()))
    ..registerLazySingleton(() => SearchDirectoryUseCase(getIt()))
    ..registerLazySingleton(() => GetBusinessUseCase(getIt()))
    ..registerLazySingleton(() => SendInquiryUseCase(getIt()))
    ..registerLazySingleton(() => GetMyBusinessesUseCase(getIt()))
    ..registerLazySingleton(() => GetInvitationUseCase(getIt()))
    ..registerLazySingleton(() => AcceptInvitationUseCase(getIt()))
    ..registerLazySingleton(() => GetPortalHomeUseCase(getIt()))
    ..registerLazySingleton(() => GetEventUseCase(getIt()))
    ..registerLazySingleton(() => AddGuestsUseCase(getIt()))
    ..registerLazySingleton(() => UpdateGuestUseCase(getIt()))
    ..registerLazySingleton(() => DeleteGuestUseCase(getIt()))
    ..registerLazySingleton(() => SetSeatUseCase(getIt()))
    ..registerLazySingleton(() => GetElementTypesUseCase(getIt()))
    ..registerLazySingleton(() => SavePlanUseCase(getIt()))
    ..registerLazySingleton(() => GetEventMenuUseCase(getIt()))
    ..registerLazySingleton(() => SaveEventMenuUseCase(getIt()))
    ..registerLazySingleton(() => SubmitEventMenuUseCase(getIt()))
    ..registerLazySingleton(() => SetGuestDishUseCase(getIt()))
    ..registerLazySingleton(() => GetEventChargesUseCase(getIt()))
    ..registerLazySingleton(() => SimulatePaymentUseCase(getIt()))
    ..registerLazySingleton(() => GetProposalUseCase(getIt()))
    ..registerLazySingleton(() => AcceptProposalUseCase(getIt()))
    ..registerLazySingleton(() => DeclineProposalUseCase(getIt()))
    ..registerLazySingleton(() => GetProposalPdfUseCase(getIt()));

  // Blocs. The session is one for the whole app; every screen's own state
  // is a factory, so it starts fresh each time the screen opens.
  getIt.registerLazySingleton<SessionBloc>(() => SessionBloc(
        restoreSession: getIt(),
        getAccount: getIt(),
        updateAccount: getIt(),
        signOut: getIt(),
        watchExpiry: getIt(),
      ));
  getIt.registerFactory(() => AuthFormCubit(
        signInUseCase: getIt(),
        createAccountUseCase: getIt(),
        verifyUseCase: getIt(),
        resendUseCase: getIt(),
        forgotUseCase: getIt(),
        resetUseCase: getIt(),
      ));
  getIt.registerFactory(() => DirectoryBloc(getIt()));
  getIt.registerFactory(() => BusinessCubit(getBusiness: getIt(), sendInquiry: getIt()));
  getIt.registerFactory(() => MyBusinessesCubit(getIt(), upgrades: getIt<ClientUpgrades>().stream));
  getIt.registerFactory(() => InvitationCubit(getInvitation: getIt(), acceptInvitation: getIt()));
  getIt.registerFactoryParam<BusinessHomeCubit, String, void>(
    (tenant, _) => BusinessHomeCubit(getHome: getIt(), tenant: tenant, upgrades: getIt<ClientUpgrades>().stream),
  );
  getIt.registerFactoryParam<EventBloc, EventRef, void>((ref, _) => EventBloc(
        ref: ref,
        getEvent: getIt(),
        addGuests: getIt(),
        updateGuest: getIt(),
        deleteGuest: getIt(),
        setSeat: getIt(),
        savePlan: getIt(),
      ));
  getIt.registerFactoryParam<MenuCubit, EventRef, void>((ref, _) => MenuCubit(
        ref: ref,
        getMenu: getIt(),
        saveMenu: getIt(),
        submitMenu: getIt(),
        setDish: getIt(),
      ));
  getIt.registerFactoryParam<PaymentsCubit, EventRef, void>(
    (ref, _) => PaymentsCubit(ref: ref, getCharges: getIt(), simulatePayment: getIt()),
  );
  // param2: the person is a prospect of the business.
  getIt.registerFactoryParam<ProposalCubit, ProposalRef, bool>((ref, prospect) => ProposalCubit(
        ref: ref,
        prospect: prospect,
        getProposal: getIt(),
        acceptProposal: getIt(),
        declineProposal: getIt(),
        getPdf: getIt(),
        upgrades: getIt<ClientUpgrades>(),
      ));
  getIt.registerFactoryParam<PlanEditCubit, String, void>(
    (tenant, _) => PlanEditCubit(getElementTypes: getIt(), tenant: tenant),
  );
}
