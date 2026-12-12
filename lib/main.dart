import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection.dart';
import 'core/l10n/l10n.dart';
import 'core/locale/locale_controller.dart';
import 'core/routes/app_router.dart';
import 'core/services/pusher_service.dart';
import 'core/services/tenant_theme_service.dart';
import 'features/account/presentation/bloc/session_bloc.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

/// Used until a workspace's own colours are known, and as the base every
/// tenant palette is layered onto.
const Color _fallbackSeed = Colors.deepPurple;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  // Inicializar PusherService (personal channel subscribed after login in AuthBloc)
  try {
    await PusherService.initialize();
    print('🟢 Main - PusherService inicializado com sucesso');
  } catch (e) {
    print('🔴 Main - Erro ao inicializar PusherService: $e');
  }

  // Branding for the workspace this device already belongs to, so a returning
  // person never sees the default palette flash before their own. Deliberately
  // NOT awaited: the first frame must not wait on a network call.
  getIt<TenantThemeService>().load();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => getIt<AuthBloc>()),
        // The platform account's session, one for the whole app.
        BlocProvider<SessionBloc>.value(value: getIt<SessionBloc>()),
      ],
      // Rebuilds when the workspace's branding arrives or changes. A notifier
      // rather than a bloc because there is no state machine here — just the
      // colours we know so far.
      child: ValueListenableBuilder<TenantTheme?>(
        valueListenable: getIt<TenantThemeService>().theme,
        builder: (context, tenantTheme, _) {
          return ValueListenableBuilder<Locale?>(
            // The language the person picked; null follows the device.
            valueListenable: getIt<LocaleController>().locale,
            builder: (context, locale, _) => MaterialApp(
              onGenerateTitle: (context) => tenantTheme?.name ?? context.l10n.appTitle,
              theme: _themeFor(tenantTheme),
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              navigatorKey: AppRouter.navigatorKey,
              scaffoldMessengerKey: AppRouter.messengerKey,
              initialRoute: AppRouter.splash,
              onGenerateRoute: AppRouter.generateRoute,
              builder: (context, child) => _SessionNavigator(child: child ?? const SizedBox.shrink()),
            ),
          );
        },
      ),
    );
  }

  /// The tenant's primary colour seeds a full Material 3 scheme, then its
  /// secondary and tertiary are laid over the generated ones.
  ///
  /// Seeding rather than assigning all three keeps every colour Material
  /// derives — surfaces, containers, the "on" colours that text is drawn in —
  /// consistent with the brand, which three raw overrides alone would not do.
  /// It also means a tenant that has set only a primary colour still gets a
  /// coherent palette instead of a half-branded one.
  ///
  /// This mirrors the web panel, which overrides primary/secondary/tertiary on
  /// the active Vuetify theme.
  static ThemeData _themeFor(TenantTheme? tenantTheme) {
    final scheme = ColorScheme.fromSeed(
      seedColor: tenantTheme?.primary ?? _fallbackSeed,
    );

    return ThemeData(
      colorScheme: scheme.copyWith(
        secondary: tenantTheme?.secondary,
        tertiary: tenantTheme?.tertiary,
      ),
      useMaterial3: true,
    );
  }
}

/// Follows the platform session from anywhere in the app: signing in opens
/// the hub, the session ending (signed out, or refused by the platform)
/// returns to the entry screen, and the account's language becomes the app's.
///
/// The splash decides where a launch lands; this only reacts to changes
/// after that, so the move from "unknown" is deliberately ignored.
class _SessionNavigator extends StatelessWidget {
  final Widget child;

  const _SessionNavigator({required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionBloc, SessionState>(
      listener: (context, state) {
        final account = state.account;
        if (account != null && LocaleController.supported.contains(account.locale)) {
          getIt<LocaleController>().set(account.locale);
        }
      },
      child: BlocListener<SessionBloc, SessionState>(
        listenWhen: (previous, current) =>
            previous.status != SessionStatus.unknown && previous.status != current.status,
        listener: (context, state) {
          final navigator = AppRouter.navigatorKey.currentState;
          if (navigator == null) return;
          if (state.isSignedIn) {
            navigator.pushNamedAndRemoveUntil(AppRouter.hub, (_) => false);
          } else if (state.status == SessionStatus.signedOut) {
            navigator.pushNamedAndRemoveUntil(AppRouter.welcome, (_) => false);
            if (state.expired) {
              AppRouter.messengerKey.currentState?.showSnackBar(
                SnackBar(content: Text(context.l10n.errorSessionEnded)),
              );
            }
          }
        },
        child: child,
      ),
    );
  }
}
