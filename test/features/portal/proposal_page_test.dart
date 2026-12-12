import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/core/files/document_opener.dart';
import 'package:starter_kit/features/portal/data/models/proposal_models.dart';
import 'package:starter_kit/features/portal/presentation/pages/proposal_page.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/portal_blocs.dart';
import '../../helpers/portal_fixtures.dart';

class _Opener implements DocumentOpener {
  final List<(List<int>, String)> opened = [];
  bool works = true;

  @override
  Future<bool> openPdf(List<int> bytes, String fileName) async {
    opened.add((bytes, fileName));
    return works;
  }
}

void main() {
  late FakePortalRepository repository;
  late _Opener opener;

  setUp(() {
    repository = FakePortalRepository()..relationship = 'prospect';
    opener = _Opener();
  });

  Widget page({bool prospect = true, String? signerName = 'Ana Lima'}) => testApp(BlocProvider(
        create: (_) => proposalCubit(repository, prospect: prospect)..load(),
        child: ProposalView(
          summary: ProposalModels.summaryFromJson(proposalRow()),
          businessName: 'Acme Events',
          signerName: signerName,
          opener: opener,
        ),
      ));

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
  }

  testWidgets('shows what is included, the totals, the event, the schedule and the terms', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    expect(find.text('P-2026-0007 · version 1'), findsOneWidget);
    expect(find.text('Waiting for you'), findsOneWidget);
    expect(find.byKey(const Key('proposal.validUntil')), findsOneWidget);
    expect(find.byKey(const Key('proposal.event')), findsOneWidget);
    expect(find.text('20 guests (estimate)'), findsOneWidget);

    await scrollTo(tester, find.byKey(const Key('proposal.total')));
    expect(find.text('Classic menu'), findsOneWidget);
    expect(find.text('20 × €85.00'), findsOneWidget);
    expect(find.text('Winter discount'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('proposal.subtotal'))).data, '€3,250.00');
    expect(tester.widget<Text>(find.byKey(const Key('proposal.discount'))).data, '−€250.00');
    expect(tester.widget<Text>(find.byKey(const Key('proposal.tax'))).data, '€690.00');
    expect(find.text('Tax (23%)'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('proposal.total'))).data, '€4,305.00');

    await scrollTo(tester, find.byKey(const Key('proposal.pdf')));
    expect(find.text('Deposit'), findsOneWidget);
    expect(find.text('€1,291.50'), findsOneWidget);
    expect(find.textContaining('Cancellations within 30 days'), findsOneWidget);
    expect(find.byKey(const Key('proposal.signedPdf')), findsNothing);

    expect(find.byKey(const Key('proposal.hint')), findsOneWidget);
    expect(find.byKey(const Key('proposal.accept')), findsOneWidget);
    expect(find.byKey(const Key('proposal.decline')), findsOneWidget);
  });

  testWidgets('accept and sign: the name prefilled, the box required, the hash shown and sent', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('proposal.accept')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('accept.dialog')), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('accept.name'))).controller!.text, 'Ana Lima');
    expect(find.text('Document fingerprint (SHA-256): a3f1c2'), findsOneWidget);
    expect(find.text('I have read and accept this proposal and its terms'), findsOneWidget);

    ButtonStyleButton confirm() => tester.widget<ButtonStyleButton>(find.byKey(const Key('accept.confirm')));
    expect(confirm().onPressed, isNull, reason: 'the box is not ticked');

    await tester.tap(find.byKey(const Key('accept.agree')));
    await tester.pump();
    expect(confirm().onPressed, isNotNull);

    await tester.enterText(find.byKey(const Key('accept.name')), '   ');
    await tester.pump();
    expect(confirm().onPressed, isNull, reason: 'no name, no signature');

    await tester.enterText(find.byKey(const Key('accept.name')), 'Ana Maria Lima');
    await tester.pump();
    await tester.tap(find.byKey(const Key('accept.confirm')));
    await tester.pumpAndSettle();

    expect(repository.accepts, [('Ana Maria Lima', 'a3f1c2')]);
    expect(find.text('Proposal accepted and signed.'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.byKey(const Key('proposal.signed')), findsOneWidget);
    expect(find.text('You are now a client of Acme Events. Your event is in your portal.'), findsOneWidget);
    expect(find.byKey(const Key('proposal.goToPortal')), findsOneWidget);
    expect(find.byKey(const Key('proposal.accept')), findsNothing);
  });

  testWidgets('with no account name the signature starts empty', (tester) async {
    await tester.pumpWidget(page(signerName: null));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('proposal.accept')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(const Key('accept.name'))).controller!.text, isEmpty);
  });

  testWidgets('cancelling the dialog sends nothing', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('proposal.accept')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.accepts, isEmpty);
  });

  testWidgets('decline with a reason', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('proposal.decline')));
    await tester.pumpAndSettle();
    expect(find.text('Acme Events is told that you declined. You can tell them why, if you like.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('decline.reason')), 'We chose another date.');
    await tester.tap(find.byKey(const Key('decline.confirm')));
    await tester.pumpAndSettle();

    expect(repository.declines, ['We chose another date.']);
    expect(find.text('Proposal declined.'), findsOneWidget);
    expect(find.text('Declined'), findsOneWidget);
    expect(find.textContaining('Your reason: We chose another date.'), findsOneWidget);
    expect(find.byKey(const Key('proposal.decline')), findsNothing);
  });

  testWidgets('a refusal is said in the app\'s words', (tester) async {
    repository.proposalRefusals.add(const ApiFailure('Date taken.', status: 409, code: 'date_taken'));
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('proposal.accept')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('accept.agree')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('accept.confirm')));
    await tester.pumpAndSettle();

    expect(
      find.text('The date is no longer available; the business has been told. Nothing was signed.'),
      findsOneWidget,
    );
    expect(repository.proposalReads, 2, reason: 'read again after the refusal');
  });

  testWidgets('a proposal changed meanwhile is read again and says so', (tester) async {
    repository.proposalRefusals.add(const ApiFailure('Changed.', status: 409, code: 'proposal_changed'));
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('proposal.accept')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('accept.agree')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('accept.confirm')));
    await tester.pumpAndSettle();

    expect(find.textContaining('This proposal changed since you opened it.'), findsOneWidget);
    expect(find.byKey(const Key('proposal.accept')), findsOneWidget, reason: 'it can be read and signed again');
  });

  testWidgets('opens the PDF with the platform, and says so when nothing could', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('proposal.pdf')));

    await tester.tap(find.byKey(const Key('proposal.pdf')));
    await tester.pumpAndSettle();
    expect(repository.pdfReads, [false]);
    expect(opener.opened.single.$1, [37, 80, 68, 70]);
    expect(opener.opened.single.$2, 'P-2026-0007-v1.pdf');

    opener.works = false;
    await tester.tap(find.byKey(const Key('proposal.pdf')));
    await tester.pumpAndSettle();
    expect(find.text('The PDF was downloaded, but nothing on this device could open it.'), findsOneWidget);
  });

  testWidgets('an accepted proposal shows its signature and the signed copy, and asks nothing', (tester) async {
    repository.proposalDetail = ProposalModels.detailFromJson(proposalJson(state: 'accepted'));
    await tester.pumpWidget(page(prospect: false));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('proposal.signed')), findsOneWidget);
    expect(find.textContaining('Accepted and signed by Ana Lima'), findsOneWidget);
    expect(find.byKey(const Key('proposal.accept')), findsNothing);
    expect(find.byKey(const Key('proposal.hint')), findsNothing);

    await scrollTo(tester, find.byKey(const Key('proposal.signedPdf')));
    await tester.tap(find.byKey(const Key('proposal.signedPdf')));
    await tester.pumpAndSettle();
    expect(repository.pdfReads, [true]);
    expect(opener.opened.single.$2, 'P-2026-0007-v1-signed.pdf');
  });

  testWidgets('an acceptance recorded by the business says so', (tester) async {
    repository.proposalDetail = ProposalModels.detailFromJson({
      ...proposalJson(state: 'accepted'),
      'acceptance': {'signer_name': 'Ana Lima', 'via': 'staff', 'accepted_at': '2026-12-13T09:30:00Z'},
    });
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(find.textContaining('recorded by Acme Events'), findsOneWidget);
  });

  testWidgets('an expired proposal says to ask for a new one', (tester) async {
    repository.proposalDetail = ProposalModels.detailFromJson(proposalJson(state: 'expired'));
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('This proposal has expired. Ask Acme Events for a new one.'), findsOneWidget);
    expect(find.byKey(const Key('proposal.accept')), findsNothing);
  });

  testWidgets('without the document\'s hash there is nothing to sign yet', (tester) async {
    repository.proposalDetail = ProposalModels.detailFromJson({...proposalJson(), 'pdf_sha256': null});
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(find.text('The document is not ready yet. Try again in a moment.'), findsOneWidget);
    final accept = tester.widget<ButtonStyleButton>(find.byKey(const Key('proposal.accept')));
    expect(accept.onPressed, isNull);
  });

  testWidgets('a proposal that is gone says it may have been replaced', (tester) async {
    repository.proposalReadFailure = const ApiFailure('Not found.', status: 404);
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(
      find.text('This proposal is no longer available. Acme Events may have replaced it with a new version.'),
      findsOneWidget,
    );
  });

  testWidgets('a proposal withdrawn while open says so, and offers nothing to sign', (tester) async {
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    repository.proposalRefusals.add(const ApiFailure('Not found.', status: 404));
    repository.proposalReadFailure = const ApiFailure('Not found.', status: 404);

    await tester.tap(find.byKey(const Key('proposal.decline')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('decline.confirm')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Acme Events may have replaced it with a new version.'), findsOneWidget);
    expect(find.byKey(const Key('proposal.accept')), findsNothing);
    expect(find.byKey(const Key('proposal.decline')), findsNothing);
  });
}
