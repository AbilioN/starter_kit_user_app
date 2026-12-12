import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter_kit/core/di/injection.dart';
import 'package:starter_kit/core/locale/locale_controller.dart';
import 'package:starter_kit/features/account/domain/usecases/account_usecases.dart';
import 'package:starter_kit/features/account/presentation/bloc/session_bloc.dart';
import 'package:starter_kit/features/account/presentation/widgets/language_menu_button.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_repositories.dart';

void main() {
  late FakeAccountRepository repository;
  late SessionBloc session;
  late LocaleController locale;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    locale = LocaleController(await SharedPreferences.getInstance());
    if (getIt.isRegistered<LocaleController>()) await getIt.unregister<LocaleController>();
    getIt.registerSingleton<LocaleController>(locale);
    repository = FakeAccountRepository();
    session = SessionBloc(
      restoreSession: RestoreSessionUseCase(repository),
      getAccount: GetAccountUseCase(repository),
      updateAccount: UpdateAccountUseCase(repository),
      signOut: SignOutUseCase(repository),
      watchExpiry: WatchSessionExpiryUseCase(repository),
    );
  });

  tearDown(() async {
    await session.close();
    await getIt.unregister<LocaleController>();
  });

  Future<void> choose(WidgetTester tester, String code) async {
    await tester.pumpWidget(testApp(BlocProvider.value(
      value: session,
      child: const Scaffold(body: Center(child: LanguageMenuButton())),
    )));
    await tester.tap(find.byKey(const Key('language.menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('language.$code')));
    await tester.pumpAndSettle();
  }

  testWidgets('signed out: the app switches at once, and only on this device', (tester) async {
    await choose(tester, 'pt');
    expect(locale.languageTag, 'pt');
    expect(repository.localeUpdates, isEmpty);
  });

  testWidgets('signed in: the app switches at once and the account keeps the choice', (tester) async {
    session.add(const SessionSignedIn(testAccount));
    await tester.pump();
    await choose(tester, 'fr');
    expect(locale.languageTag, 'fr', reason: 'what the portal calls send in Accept-Language');
    expect(repository.localeUpdates, ['fr']);
    if (session.state.account?.locale != 'fr') {
      await tester.runAsync(() => session.stream.firstWhere((s) => s.account?.locale == 'fr'));
    }
    expect(session.state.account!.locale, 'fr');
  });
}
