import 'package:flutter/material.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/chat/presentation/pages/chats_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/account/presentation/pages/account_password_pages.dart';
import '../../features/account/presentation/pages/create_account_page.dart';
import '../../features/account/presentation/pages/sign_in_page.dart';
import '../../features/account/presentation/pages/verify_email_page.dart';
import '../../features/businesses/domain/entities/business_link.dart';
import '../../features/businesses/presentation/pages/hub_page.dart';
import '../../features/businesses/presentation/pages/invitation_page.dart';
import '../../features/directory/domain/entities/business.dart' show Business;
import '../../features/directory/presentation/pages/business_page.dart';
import '../../features/directory/presentation/pages/directory_page.dart';
import '../../features/portal/domain/entities/portal_entities.dart';
import '../../features/portal/presentation/pages/business_portal_page.dart';
import '../../features/portal/presentation/pages/event_page.dart';
import '../../features/portal/presentation/pages/proposal_page.dart';
import '../../features/portal/domain/entities/proposal_entities.dart';
import '../../features/account/presentation/bloc/session_bloc.dart';
import '../di/injection.dart';
import '../l10n/l10n.dart';

class AppRouter {
  /// Lets the app react to the session ending from anywhere, without a
  /// BuildContext under the Navigator.
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

  static const String splash = '/';

  /// The platform account's entry: sign in, create an account, or browse.
  static const String welcome = '/welcome';

  /// Signed in to the platform: directory, my businesses, account.
  static const String hub = '/hub';

  /// The legacy workspace + password login ("Sign in to a workspace").
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String chat = '/chat';
  static const String chats = '/chats';
  static const String forgotPassword = '/forgot-password';
  static const String profile = '/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case welcome:
        return MaterialPageRoute(settings: settings, builder: (_) => const SignInPage());
      case hub:
        return MaterialPageRoute(settings: settings, builder: (_) => const HubPage());
      case splash:
        return MaterialPageRoute(
          builder: (_) => const SplashPage(),
        );
      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
        );
      case register:
        return MaterialPageRoute(
          builder: (_) => const RegisterPage(),
        );
      case home:
        return MaterialPageRoute(
          builder: (_) => const HomePage(),
        );
      case chat:
        final args = settings.arguments as Map<String, dynamic>?;
        final chatId = args?['chatId'] != null ? args!['chatId'].toString() : null;
        final otherUserId = args?['otherUserId'] as int?;
        final otherUserType = args?['otherUserType'] as String?;
        final chatName = args?['chatName'] as String?;
        return MaterialPageRoute(
          builder: (_) => ChatPage(
            chatId: chatId,
            otherUserId: otherUserId,
            otherUserType: otherUserType,
            chatName: chatName,
          ),
        );
      case chats:
        return MaterialPageRoute(
          builder: (_) => const ChatsPage(),
        );
      case forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordPage(),
        );
      case profile:
        return MaterialPageRoute(
          builder: (_) => const ProfilePage(),
        );
      default:
        return MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(context.l10n.pageNotFound),
            ),
          ),
        );
    }
  }

  static void navigateToLogin(BuildContext context) {
    Navigator.of(context).pushReplacementNamed(login);
  }

  static void navigateToRegister(BuildContext context) {
    Navigator.of(context).pushNamed(register);
  }

  static void navigateToHome(BuildContext context) {
    Navigator.of(context).pushReplacementNamed(home);
  }

  static void navigateToSplash(BuildContext context) {
    Navigator.of(context).pushReplacementNamed(splash);
  }

  static void navigateToChat(BuildContext context, {
    String? chatId,
    int? otherUserId,
    String? otherUserType,
    String? chatName,
  }) {
    Navigator.of(context).pushNamed(
      chat,
      arguments: {
        'chatId': chatId,
        'otherUserId': otherUserId,
        'otherUserType': otherUserType,
        'chatName': chatName,
      },
    );
  }

  static void navigateToChats(BuildContext context) {
    Navigator.of(context).pushNamed(chats);
  }

  static void navigateToForgotPassword(BuildContext context) {
    Navigator.of(context).pushNamed(forgotPassword);
  }

  static void navigateToProfile(BuildContext context) {
    Navigator.of(context).pushNamed(profile);
  }

  // The platform account and the customer portal (root docs/29 §6).

  /// Back to the entry screen, dropping everything above it.
  static void backToEntry(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(welcome, (_) => false);
  }

  static Future<T?> _push<T>(BuildContext context, Widget page, {bool replace = false}) {
    final route = MaterialPageRoute<T>(builder: (_) => page);
    final nav = Navigator.of(context);
    return replace ? nav.pushReplacement<T, Object?>(route) : nav.push<T>(route);
  }

  static Future<void> openCreateAccount(BuildContext context, {String? name, String? email}) =>
      _push(context, CreateAccountPage(name: name, email: email));

  static Future<void> openAccountForgotPassword(BuildContext context, {String? email}) =>
      _push(context, AccountForgotPasswordPage(email: email));

  static Future<Object?> openVerifyEmail(
    BuildContext context, {
    required String email,
    bool sendOnOpen = false,
    bool replace = false,
  }) =>
      _push(context, VerifyEmailPage(email: email, sendOnOpen: sendOnOpen), replace: replace);

  /// Answers the [BusinessLink] when the invitation was accepted.
  static Future<Object?> openInvitation(BuildContext context, {String? token}) =>
      _push(context, InvitationPage(token: token));

  /// The directory on its own screen, for browsing before signing in.
  static Future<void> openDirectory(BuildContext context) => _push(context, const DirectoryPage(standalone: true));

  static Future<void> openBusiness(BuildContext context, String tenant, {Business? known}) =>
      _push(context, BusinessPage(tenant: tenant, known: known));

  static Future<void> openBusinessPortal(BuildContext context, BusinessLink link) =>
      _push(context, BusinessPortalPage(link: link));

  static Future<void> openEvent(
    BuildContext context, {
    required String tenant,
    required PortalEvent event,
    required String businessName,
    String? primaryColor,
  }) =>
      _push(context, EventPage(tenant: tenant, event: event, businessName: businessName, primaryColor: primaryColor));

  /// A proposal; its signature is prefilled with the account's name.
  static Future<void> openProposal(
    BuildContext context, {
    required String tenant,
    required ProposalSummary proposal,
    required String businessName,
    String? primaryColor,
    bool prospect = false,
    String? fallbackName,
  }) {
    final account = getIt.isRegistered<SessionBloc>() ? getIt<SessionBloc>().state.account : null;
    final name = (account?.name.isNotEmpty ?? false) ? account!.name : fallbackName;
    return _push(
      context,
      ProposalPage(
        tenant: tenant,
        proposal: proposal,
        businessName: businessName,
        primaryColor: primaryColor,
        prospect: prospect,
        signerName: name,
      ),
    );
  }
}
