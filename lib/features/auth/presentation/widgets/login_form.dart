import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/services/http_service.dart';
import '../../../../core/services/tenant_service.dart';
import '../../../../core/di/injection.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _tenantController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _prefillTenant();
  }

  /// People belong to one workspace and return to it. Making them retype it at
  /// every login would be friction with nothing behind it — and a typo there
  /// reads as "wrong password" rather than "wrong workspace", which is the
  /// worst kind of error to hand someone.
  Future<void> _prefillTenant() async {
    final saved = await getIt<TenantService>().getTenant();
    if (saved != null && mounted) {
      _tenantController.text = saved;
    }
  }

  @override
  void dispose() {
    _tenantController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        } else if (state is AuthAuthenticated) {
          // Navegar para a home após login bem-sucedido
          AppRouter.navigateToHome(context);
        }
      },
      // Scrollable, and not only because a field was added: with the keyboard
      // open the viewport loses roughly half its height, so any form this long
      // overflows. A fixed Column here shows the yellow overflow stripes and,
      // worse, puts the submit button somewhere a tap cannot reach.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _tenantController,
                decoration: const InputDecoration(
                  labelText: 'Workspace',
                  hintText: 'ex.: tenant-a',
                  helperText: 'O nome do espaço de trabalho da sua empresa',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.apartment_outlined),
                ),
                autocorrect: false,
                textCapitalization: TextCapitalization.none,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe o workspace da sua empresa';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => AppRouter.navigateToForgotPassword(context),
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: 8),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: state is AuthLoading
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                context.read<AuthBloc>().add(
                                      LoginRequested(
                                        tenant: _tenantController.text,
                                        email: _emailController.text,
                                        password: _passwordController.text,
                                      ),
                                    );
                              }
                            },
                      child: state is AuthLoading
                          ? const CircularProgressIndicator()
                          : const Text('Login'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushNamed('/register');
                },
                child: const Text('Não tem uma conta? Registre-se'),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () async {
                  // Teste de conectividade
                  try {
                    final httpService = getIt<HttpService>();
                    
                    // Teste simples de GET
                    final response = await httpService.get('/');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('API OK: $response'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Erro na API: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: const Text('Testar Conectividade API'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () async {
                  // Teste específico do endpoint de login
                  try {
                    final httpService = getIt<HttpService>();
                    
                    // Teste POST para login com dados inválidos
                    final response = await httpService.post('/login', {
                      'email': 'test@test.com',
                      'password': 'wrongpassword',
                    });
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Login endpoint OK: $response'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Erro no login endpoint: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: const Text('Testar Endpoint Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 