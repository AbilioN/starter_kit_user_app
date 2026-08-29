import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection.dart';
import 'core/routes/app_router.dart';
import 'core/services/pusher_service.dart';
import 'core/services/tenant_theme_service.dart';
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
    return BlocProvider<AuthBloc>(
      create: (_) => getIt<AuthBloc>(),
      // Rebuilds when the workspace's branding arrives or changes. A notifier
      // rather than a bloc because there is no state machine here — just the
      // colours we know so far.
      child: ValueListenableBuilder<TenantTheme?>(
        valueListenable: getIt<TenantThemeService>().theme,
        builder: (context, tenantTheme, _) {
          return MaterialApp(
            title: tenantTheme?.name ?? 'Starter Kit',
            theme: _themeFor(tenantTheme),
            initialRoute: AppRouter.splash,
            onGenerateRoute: AppRouter.generateRoute,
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
