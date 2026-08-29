import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/services/tenant_theme_service.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/services/token_service.dart';
import '../../../../core/di/injection.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // The workspace's own name, like the web panel puts it in the document
        // title. Falls back to the product name for a tenant with no branding.
        title: Text(getIt<TenantThemeService>().theme.value?.name ?? 'Starter Kit'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => AppRouter.navigateToProfile(context),
            tooltip: 'Profile',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _BrandMark(size: 80),
            const SizedBox(height: 16),
            Text(
              'Bem-vindo${_workspaceName() == null ? '' : ' à ' + _workspaceName()!}!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Escolha por onde começar.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openChats(context),
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Abrir Chats'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _openChatWithCustomChannel(context),
                icon: const Icon(Icons.group),
                label: const Text('Chat em Grupo'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openChats(BuildContext context) {
    AppRouter.navigateToChats(context);
  }



  void _openChatWithCustomChannel(BuildContext context) {
    _showChannelDialog(context);
  }

  void _showChannelDialog(BuildContext context) {
    final chatIdController = TextEditingController();
    final otherUserIdController = TextEditingController();
    final otherUserTypeController = TextEditingController(text: 'admin');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Entrar no Chat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: chatIdController,
              decoration: const InputDecoration(
                labelText: 'Chat ID (opcional)',
                hintText: 'ex: 550e8400-e29b-41d4-a716-446655440000 (deixe vazio para criar novo)',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: otherUserIdController,
              decoration: const InputDecoration(
                labelText: 'ID do Outro Usuário (se não tiver Chat ID)',
                hintText: 'ex: 1, 2, 3...',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: otherUserTypeController,
              decoration: const InputDecoration(
                labelText: 'Tipo do Outro Usuário',
                hintText: 'ex: admin, user',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final chatIdText = chatIdController.text.trim();
              final chatId = chatIdText.isNotEmpty ? chatIdText : null;
              final otherUserId = int.tryParse(otherUserIdController.text.trim());
              final otherUserType = otherUserTypeController.text.trim();

              if (chatId != null || (otherUserId != null && otherUserType.isNotEmpty)) {
                Navigator.of(context).pop();
                AppRouter.navigateToChat(
                  context,
                  chatId: chatId,
                  otherUserId: otherUserId,
                  otherUserType: otherUserType,
                );
              }
            },
            child: const Text('Entrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    try {
      final tokenService = getIt<TokenService>();
      await tokenService.clearToken();
      
      if (context.mounted) {
        AppRouter.navigateToLogin(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao fazer logout: $e')),
        );
      }
    }
  }
}

/// The workspace's name, or null when this tenant has no branding yet.
String? _workspaceName() {
  final name = getIt<TenantThemeService>().theme.value?.name;
  return (name == null || name.isEmpty) ? null : name;
}

/// The workspace's icon, falling back to its wide logo and then to a neutral
/// mark. Branding is a progressive enhancement: a tenant that has uploaded
/// nothing still gets a complete screen.
class _BrandMark extends StatelessWidget {
  final double size;

  const _BrandMark({required this.size});

  @override
  Widget build(BuildContext context) {
    final url = getIt<TenantThemeService>().theme.value?.iconUrl('large');

    if (url == null) {
      return Icon(Icons.workspaces_outline, size: size, color: Colors.grey);
    }

    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      // A logo that fails to load must never leave a broken-image glyph on the
      // home screen of a branded product.
      errorBuilder: (_, __, ___) =>
          Icon(Icons.workspaces_outline, size: size, color: Colors.grey),
    );
  }
}

