import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/services/token_service.dart';
import '../../../../core/services/tenant_service.dart';
import '../../../../core/services/tenant_theme_service.dart';
import '../../../../core/routes/app_router.dart';
import '../../../account/presentation/bloc/session_bloc.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  /// Where a launch lands: the platform account when it has a session, else
  /// a legacy workspace session, else the entry screen.
  Future<void> _checkAuthStatus() async {
    final session = context.read<SessionBloc>();
    // The splash stays up a moment either way, as it always has.
    final minimum = Future<void>.delayed(const Duration(seconds: 2));

    if (session.state.status == SessionStatus.unknown) {
      session.add(const SessionStarted());
    }
    final settled = session.state.status != SessionStatus.unknown
        ? session.state
        : await session.stream.firstWhere((s) => s.status != SessionStatus.unknown);
    await minimum;
    if (!mounted) return;

    if (settled.isSignedIn) {
      Navigator.of(context).pushReplacementNamed(AppRouter.hub);
      return;
    }

    try {
      final tokenService = getIt<TokenService>();
      final tenantService = getIt<TenantService>();

      final hasToken = await tokenService.hasToken();
      // A token without a workspace reaches no database: the backend routes by
      // tenant before it authenticates. Restoring a session needs both, so
      // half a session is treated as none rather than sending the person into
      // a home screen where every request 404s.
      final hasTenant = await tenantService.hasTenant();

      if (!mounted) return;

      if (hasToken && hasTenant) {
        AppRouter.navigateToHome(context);
      } else {
        Navigator.of(context).pushReplacementNamed(AppRouter.welcome);
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRouter.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // The workspace's own logo when it has one. It may not have
            // arrived yet — the splash is often the first frame — so this
            // degrades to a neutral mark rather than an empty space.
            _SplashMark(),
            const SizedBox(height: 24),
            Text(
              getIt<TenantThemeService>().theme.value?.name ?? context.l10n.appTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

/// Splash version of the brand mark: drawn on the tenant's primary colour, so
/// the neutral fallback is white rather than grey.
class _SplashMark extends StatelessWidget {
  const _SplashMark();

  @override
  Widget build(BuildContext context) {
    final url = getIt<TenantThemeService>().theme.value?.iconUrl('large');

    if (url == null) {
      return const Icon(Icons.workspaces_outline, size: 100, color: Colors.white);
    }

    return Image.network(
      url,
      width: 100,
      height: 100,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.workspaces_outline, size: 100, color: Colors.white),
    );
  }
}

