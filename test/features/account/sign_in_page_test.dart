import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/account/domain/usecases/account_usecases.dart';
import 'package:starter_kit/features/account/presentation/bloc/auth_form_cubit.dart';
import 'package:starter_kit/features/account/presentation/bloc/session_bloc.dart';
import 'package:starter_kit/features/account/presentation/pages/sign_in_page.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_repositories.dart';

void main() {
  late FakeAccountRepository repository;
  late SessionBloc session;

  setUp(() {
    repository = FakeAccountRepository();
    session = SessionBloc(
      restoreSession: RestoreSessionUseCase(repository),
      getAccount: GetAccountUseCase(repository),
      updateAccount: UpdateAccountUseCase(repository),
      signOut: SignOutUseCase(repository),
      watchExpiry: WatchSessionExpiryUseCase(repository),
    );
  });

  tearDown(() => session.close());

  Widget page({Locale locale = const Locale('en')}) => testApp(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: session),
            BlocProvider(
              create: (_) => AuthFormCubit(
                signInUseCase: SignInUseCase(repository),
                createAccountUseCase: CreateAccountUseCase(repository),
                verifyUseCase: VerifyEmailCodeUseCase(repository),
                resendUseCase: ResendCodeUseCase(repository),
                forgotUseCase: RequestPasswordResetUseCase(repository),
                resetUseCase: ResetPasswordUseCase(repository),
              ),
            ),
          ],
          child: const SignInView(),
        ),
        locale: locale,
      );

  testWidgets('offers the platform account first and the workspace login second', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('signIn.email')), findsOneWidget);
    expect(find.byKey(const Key('signIn.password')), findsOneWidget);
    expect(find.byKey(const Key('signIn.workspace')), findsOneWidget);
    expect(find.text('Sign in to a workspace'), findsOneWidget);
  });

  testWidgets('validates before calling the platform', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('signIn.submit')));
    await tester.tap(find.byKey(const Key('signIn.submit')));
    await tester.pumpAndSettle();

    expect(repository.signIns, isEmpty);
  });

  testWidgets('wrong credentials show the message and keep the person here', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('signIn.email')), 'ana@example.test');
    await tester.enterText(find.byKey(const Key('signIn.password')), 'wrong-password');
    await tester.ensureVisible(find.byKey(const Key('signIn.submit')));
    await tester.tap(find.byKey(const Key('signIn.submit')));
    await tester.pumpAndSettle();

    expect(repository.signIns, [('ana@example.test', 'wrong-password')]);
    expect(find.text('Wrong e-mail or password.'), findsOneWidget);
    expect(session.state.isSignedIn, isFalse);
  });

  testWidgets('a successful sign-in starts the session', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('signIn.email')), ' ana@example.test ');
    await tester.enterText(find.byKey(const Key('signIn.password')), 'right-password');
    await tester.ensureVisible(find.byKey(const Key('signIn.submit')));
    await tester.tap(find.byKey(const Key('signIn.submit')));
    await tester.pumpAndSettle();

    expect(repository.signIns.single.$1, 'ana@example.test');
    expect(session.state.isSignedIn, isTrue);
    expect(session.state.account?.email, 'ana@example.test');
  });

  testWidgets('speaks Portuguese', (tester) async {
    await tester.pumpWidget(page(locale: const Locale('pt')));
    await tester.pumpAndSettle();
    expect(find.text('Entrar num espaço de trabalho'), findsOneWidget);
  });
}
