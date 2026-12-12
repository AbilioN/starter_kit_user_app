import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/services/tenant_theme_service.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/services/token_service.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final workspace = _workspaceName();
    return Scaffold(
      appBar: AppBar(
        // The workspace's own name, like the web panel puts it in the document
        // title. Falls back to the product name for a tenant with no branding.
        title: Text(getIt<TenantThemeService>().theme.value?.name ?? l10n.appTitle),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => AppRouter.navigateToProfile(context),
            tooltip: l10n.homeProfile,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
            tooltip: l10n.homeSignOut,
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
              workspace == null ? l10n.homeWelcome : l10n.homeWelcomeTo(workspace),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.homeChoose,
              style: const TextStyle(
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
                label: Text(l10n.homeOpenChats),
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
                label: Text(l10n.homeGroupChat),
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

    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.homeJoinChat),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: chatIdController,
              decoration: InputDecoration(
                labelText: l10n.homeChatId,
                hintText: l10n.homeChatIdHint,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: otherUserIdController,
              decoration: InputDecoration(
                labelText: l10n.homeOtherUserId,
                hintText: l10n.homeOtherUserIdHint,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: otherUserTypeController,
              decoration: InputDecoration(
                labelText: l10n.homeOtherUserType,
                hintText: l10n.homeOtherUserTypeHint,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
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
            child: Text(l10n.homeJoin),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    try {
      final tokenService = getIt<TokenService>();
      await tokenService.clearToken();
      
      // Back to the entry screen, where the platform account and the
      // workspace login both start.
      if (context.mounted) {
        AppRouter.backToEntry(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.homeSignOutError('$e'))),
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

