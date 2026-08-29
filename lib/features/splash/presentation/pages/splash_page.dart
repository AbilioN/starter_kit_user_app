import 'package:flutter/material.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/token_service.dart';
import '../../../../core/services/tenant_service.dart';
import '../../../../core/services/tenant_theme_service.dart';
import '../../../../core/routes/app_router.dart';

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

  Future<void> _checkAuthStatus() async {
    // Aguarda um pouco para mostrar a splash
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;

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
        AppRouter.navigateToLogin(context);
      }
    } catch (e) {
      // Em caso de erro, vai para login
      if (!mounted) return;
      AppRouter.navigateToLogin(context);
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
              getIt<TenantThemeService>().theme.value?.name ?? 'Starter Kit',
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

