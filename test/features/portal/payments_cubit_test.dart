import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/error/failures.dart';
import 'package:starter_kit/features/portal/domain/entities/payment_entities.dart';
import 'package:starter_kit/features/portal/presentation/bloc/payments_cubit.dart';

import '../../helpers/fake_repositories.dart';
import '../../helpers/portal_blocs.dart';

void main() {
  late FakePortalRepository repository;
  late PaymentsCubit cubit;

  setUp(() async {
    repository = FakePortalRepository();
    cubit = paymentsCubit(repository);
    await cubit.load();
  });

  tearDown(() => cubit.close());

  test('loads the charges', () {
    expect(cubit.state.charges!.charges, hasLength(3));
    expect(cubit.state.loading, isFalse);
    expect(repository.chargeReads, 1);
  });

  test('a simulated success marks the charge paid with its reference, and the totals move', () async {
    final attempt = await cubit.pay('c2', succeed: true);
    expect(attempt!.succeeded, isTrue);
    expect(repository.payments, [('c2', true)]);

    final balance = cubit.state.charges!.charges.firstWhere((c) => c.id == 'c2');
    expect(balance.isPaid, isTrue);
    expect(balance.reference, 'SIM-AB12CD34EF56');
    expect(cubit.state.charges!.totals.paid, '1600.00');
    expect(cubit.state.charges!.totals.outstanding, '500.00');
    expect(cubit.state.effect, isA<PaymentSucceededEffect>());
    expect((cubit.state.effect! as PaymentSucceededEffect).reference, 'SIM-AB12CD34EF56');
    expect(cubit.state.busy, isFalse);
  });

  test('a simulated decline is an answer, not an error: the charge stays pending', () async {
    final seq = cubit.state.effectSeq;
    final attempt = await cubit.pay('c2', succeed: false);
    expect(attempt!.declined, isTrue);
    expect(attempt.failure, isNull);
    expect(cubit.state.charges!.charges.firstWhere((c) => c.id == 'c2').isPending, isTrue);
    expect(cubit.state.charges!.totals.paid, '100.00');
    expect(cubit.state.effectSeq, seq, reason: 'the dialog tells a decline, nothing else');
  });

  test('charge_closed is told to the dialog, and the charges are read again', () async {
    repository.paymentRefusals.add(const ApiFailure('Closed.', status: 409, code: 'charge_closed'));
    final attempt = await cubit.pay('c2', succeed: true);
    expect((attempt!.failure! as ApiFailure).code, 'charge_closed');
    expect(attempt.stale, isFalse);
    expect(repository.chargeReads, 2);
  });

  for (final refusal in const [
    ApiFailure('Closed.', status: 409, code: 'charge_closed'),
    ApiFailure('Released.', status: 409, code: 'released'),
  ]) {
    test('after ${refusal.code}, Pay stays held until the fresh charges are in hand', () async {
      repository.paymentRefusals.add(refusal);
      repository.readGate = Completer<void>();
      final reads = repository.chargeReads;

      final first = cubit.pay('c2', succeed: true);
      while (repository.chargeReads == reads) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(cubit.state.busy, isTrue, reason: 'the reload is in flight');
      expect(await cubit.pay('c2', succeed: true), isNull, reason: 'a quick second tap is ignored');
      expect(repository.payments, hasLength(1));

      repository.readGate!.complete();
      final attempt = await first;
      expect((attempt!.failure! as ApiFailure).code, refusal.code);
      expect(cubit.state.busy, isFalse);
    });
  }

  test('payments_unavailable is told to the dialog; nothing else changes', () async {
    repository.paymentRefusals.add(const ApiFailure('No.', status: 409, code: 'payments_unavailable'));
    final attempt = await cubit.pay('c2', succeed: true);
    expect((attempt!.failure! as ApiFailure).code, 'payments_unavailable');
    expect(attempt.stale, isFalse);
    expect(repository.chargeReads, 1);
    expect(cubit.state.busy, isFalse);
  });

  for (final refusal in const [
    ApiFailure('Off.', status: 403, code: 'module_off'),
    ApiFailure('Released.', status: 409, code: 'released'),
    ApiFailure('Not found.', status: 404),
  ]) {
    test('${refusal.code ?? refusal.status} means the event must be read again', () async {
      repository.paymentRefusals.add(refusal);
      final attempt = await cubit.pay('c2', succeed: true);
      expect(attempt!.stale, isTrue);
      expect(cubit.state.effect, isA<PaymentsEventStaleEffect>());
    });
  }

  test('one payment at a time', () async {
    final first = cubit.pay('c1', succeed: true);
    expect(await cubit.pay('c2', succeed: true), isNull);
    await first;
    expect(repository.payments, [('c1', true)]);
  });

  test('a quiet reload that fails keeps what is shown; a first load that fails says so', () async {
    final failing = _FailingCharges();
    final fresh = paymentsCubit(failing);
    await fresh.load();
    expect(fresh.state.loadFailure, isNotNull);
    expect(fresh.state.charges, isNull);
    await fresh.close();

    failing.fail = false;
    final shown = paymentsCubit(failing);
    await shown.load();
    failing.fail = true;
    await shown.load(quiet: true);
    expect(shown.state.charges, isNotNull);
    expect(shown.state.loadFailure, isNull);
    await shown.close();
  });
}

class _FailingCharges extends FakePortalRepository {
  bool fail = true;

  @override
  Future<Either<Failure, EventCharges>> eventCharges(String tenant, String eventId) async =>
      fail ? const Left(NetworkFailure('offline')) : super.eventCharges(tenant, eventId);
}
