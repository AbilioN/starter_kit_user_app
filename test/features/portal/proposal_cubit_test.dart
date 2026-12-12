import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/core/events/client_upgrades.dart';
import 'package:starter_kit/features/portal/data/models/proposal_models.dart';
import 'package:starter_kit/features/portal/domain/entities/proposal_entities.dart';
import 'package:starter_kit/features/portal/presentation/bloc/proposal_cubit.dart';

import '../../helpers/fake_repositories.dart';
import '../../helpers/portal_blocs.dart';
import '../../helpers/portal_fixtures.dart';

void main() {
  late FakePortalRepository repository;
  late ClientUpgrades upgrades;
  late List<String> upgraded;
  late StreamSubscription<String> watching;
  late ProposalCubit cubit;

  Future<void> start({bool prospect = true}) async {
    cubit = proposalCubit(repository, prospect: prospect, upgrades: upgrades);
    await cubit.load();
  }

  setUp(() {
    repository = FakePortalRepository()..relationship = 'prospect';
    upgrades = ClientUpgrades();
    upgraded = [];
    watching = upgrades.stream.listen(upgraded.add);
  });

  tearDown(() async {
    await watching.cancel();
    await cubit.close();
  });

  test('loads the proposal', () async {
    await start();
    expect(cubit.state.proposal!.id, 'pr1');
    expect(cubit.state.loading, isFalse);
    expect(cubit.state.busy, isFalse);
  });

  test('accepting sends the name typed and the hash shown; a prospect becomes a client', () async {
    await start();
    await cubit.accept('  Ana Lima ');
    await pumpEventQueue();

    expect(repository.accepts, [('Ana Lima', 'a3f1c2')]);
    expect(cubit.state.proposal!.state, ProposalStates.accepted);
    expect(cubit.state.proposal!.acceptance!.signerName, 'Ana Lima');
    expect(cubit.state.becameClient, isTrue);
    expect((cubit.state.effect! as ProposalAcceptedEffect).becameClient, isTrue);
    expect(cubit.state.busy, isFalse);
    expect(upgraded, ['acme'], reason: 'the business home and the list read themselves again');
  });

  test('a client accepting another proposal did not just become one', () async {
    repository.relationship = 'client';
    await start(prospect: false);
    await cubit.accept('Ana Lima');
    expect(cubit.state.becameClient, isFalse);
    expect((cubit.state.effect! as ProposalAcceptedEffect).becameClient, isFalse);
  });

  test('declining sends the reason and shows the proposal declined', () async {
    await start();
    await cubit.decline(reason: 'We chose another date.');
    expect(repository.declines, ['We chose another date.']);
    expect(cubit.state.proposal!.state, ProposalStates.declined);
    expect(cubit.state.proposal!.declineReason, 'We chose another date.');
    expect(cubit.state.effect, isA<ProposalDeclinedEffect>());
    expect(upgraded, isEmpty);
  });

  test('nothing is sent when the proposal cannot be answered', () async {
    repository.proposalDetail = ProposalModels.detailFromJson(proposalJson(state: 'expired'));
    await start();
    await cubit.accept('Ana Lima');
    await cubit.decline();
    expect(repository.accepts, isEmpty);
    expect(repository.declines, isEmpty);
  });

  for (final (code, effect) in [
    ('proposal_changed', isA<ProposalChangedEffect>()),
    ('proposal_expired', isA<ProposalFailureEffect>()),
    ('proposal_closed', isA<ProposalFailureEffect>()),
    ('date_taken', isA<ProposalFailureEffect>()),
  ]) {
    test('a 409 $code is said, and the proposal is read again', () async {
      await start();
      repository.proposalRefusals.add(ApiFailure('Refused.', status: 409, code: code));
      final reads = repository.proposalReads;
      await cubit.accept('Ana Lima');

      expect(cubit.state.effect, effect);
      if (cubit.state.effect case ProposalFailureEffect(:final failure)) {
        expect((failure as ApiFailure).code, code);
      }
      expect(repository.proposalReads, reads + 1);
      expect(cubit.state.becameClient, isFalse);
      expect(cubit.state.busy, isFalse);
      expect(upgraded, isEmpty);
    });
  }

  test('after a refusal it stays busy until the fresh proposal is in: a second tap sends nothing', () async {
    await start();
    repository.proposalRefusals.add(const ApiFailure('Changed.', status: 409, code: 'proposal_changed'));
    final gate = Completer<void>();
    repository.readGate = gate;

    final first = cubit.accept('Ana Lima');
    await pumpEventQueue();
    expect(cubit.state.effect, isA<ProposalChangedEffect>());
    expect(cubit.state.busy, isTrue, reason: 'the old hash is still on screen');

    await cubit.accept('Ana Lima'); // the impatient second tap
    expect(repository.accepts, hasLength(1));

    // The new version arrives.
    repository.proposalDetail =
        ProposalModels.detailFromJson({...proposalJson(), 'version': 2, 'pdf_sha256': 'b7e9d4'});
    gate.complete();
    await first;
    expect(cubit.state.busy, isFalse);
    expect(cubit.state.proposal!.summary.version, 2);

    repository.readGate = null;
    await cubit.accept('Ana Lima');
    expect(repository.accepts.last, ('Ana Lima', 'b7e9d4'), reason: 'the document now shown');
  });

  test('a proposal withdrawn meanwhile (404) is read again, and says it is gone', () async {
    await start();
    repository.proposalRefusals.add(const ApiFailure('Not found.', status: 404));
    await cubit.decline();
    expect(cubit.state.effect, isA<ProposalFailureEffect>());
    expect(repository.proposalReads, 2);
    expect(cubit.state.busy, isFalse);
  });

  test('a 422 is said and nothing is read again', () async {
    await start();
    repository.proposalRefusals.add(const ApiFailure('The signer name is required.', status: 422));
    await cubit.accept('A');
    expect(cubit.state.effect, isA<ProposalFailureEffect>());
    expect(repository.proposalReads, 1);
    expect(cubit.state.busy, isFalse);
  });

  test('the PDF is fetched, the signed copy on request', () async {
    await start();
    expect(await cubit.pdf(), [37, 80, 68, 70]);
    expect(await cubit.pdf(signed: true), isNotNull);
    expect(repository.pdfReads, [false, true]);
    expect(cubit.state.busy, isFalse);
  });
}
