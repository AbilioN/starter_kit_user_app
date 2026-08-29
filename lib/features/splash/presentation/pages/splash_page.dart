import 'package:flutter/material.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/token_service.dart';
import '../../../../core/services/tenant_service.dart';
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
            // Logo ou ícone do app
            const Icon(
              Icons.music_note,
              size: 100,
              color: Colors.white,
            ),
            const SizedBox(height: 24),
            const Text(
              'Let\'s Jam',
              style: TextStyle(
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