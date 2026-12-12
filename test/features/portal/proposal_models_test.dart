import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/features/businesses/data/models/business_link_model.dart';
import 'package:starter_kit/features/businesses/domain/entities/business_link.dart';
import 'package:starter_kit/features/portal/data/models/portal_models.dart';
import 'package:starter_kit/features/portal/data/models/proposal_models.dart';
import 'package:starter_kit/features/portal/domain/entities/proposal_entities.dart';

import '../../helpers/portal_fixtures.dart';

void main() {
  group('proposals (root docs/32 §5.2)', () {
    test('reads the list, newest first as the server sends it, amounts as written', () {
      final list = ProposalModels.listFromJson([
        proposalRow(id: 'pr2', version: 2),
        proposalRow(id: 'pr1', state: 'expired'),
      ]);
      expect(list.map((p) => p.id), ['pr2', 'pr1']);
      final first = list.first;
      expect(first.number, 'P-2026-0007');
      expect(first.version, 2);
      expect(first.title, 'Wedding of Ana & Rui');
      expect(first.total, '4305.00');
      expect(first.currency, 'EUR');
      expect(first.validUntil, '2027-01-15');
      expect(first.waiting, isTrue);
      expect(list.last.state, ProposalStates.expired);
      expect(list.last.waiting, isFalse);
    });

    test('also reads a { data } envelope, and skips what is not a row', () {
      expect(
          ProposalModels.listFromJson({
            'data': [proposalRow(), 'nonsense']
          }),
          hasLength(1));
      expect(ProposalModels.listFromJson(null), isEmpty);
    });

    test('reads the detail: lines, totals, event, schedule, terms, PDF and what the person may do', () {
      final detail = ProposalModels.detailFromJson(proposalJson());
      expect(detail.id, 'pr1');
      expect(detail.lines.map((l) => l.kind), ['space', 'menu', 'extra', 'discount']);
      expect(detail.lines[1].quantity, '20.00');
      expect(detail.lines[1].unitPrice, '85.00');
      expect(detail.lines.last.total, '-250.00');
      expect(detail.subtotal, '3250.00');
      expect(detail.discountTotal, '250.00');
      expect(detail.taxRate, '23.00');
      expect(detail.taxTotal, '690.00');
      expect(detail.event!.space, 'Grand hall');
      expect(detail.event!.startsOn, '2027-05-14');
      expect(detail.event!.guestsEstimate, 20);
      expect(detail.schedule.map((s) => s.amount), ['1291.50', '3013.50']);
      expect(detail.terms, startsWith('The booking is confirmed'));
      expect(detail.hasPdf, isTrue);
      expect(detail.pdfSha256, 'a3f1c2');
      expect(detail.hasSignedPdf, isFalse);
      expect(detail.acceptance, isNull);
      expect(detail.canAccept, isTrue);
      expect(detail.canDecline, isTrue);
    });

    test('an accepted proposal carries its signature and the signed copy, and can no longer be answered', () {
      final detail = ProposalModels.detailFromJson(proposalJson(state: 'accepted'));
      expect(detail.state, ProposalStates.accepted);
      expect(detail.acceptance!.signerName, 'Ana Lima');
      expect(detail.acceptance!.via, AcceptanceVia.portal);
      expect(detail.hasSignedPdf, isTrue);
      expect(detail.canAccept, isFalse);
      expect(detail.canDecline, isFalse);
    });

    test('a proposal with no event and no schedule reads as such', () {
      final detail = ProposalModels.detailFromJson({...proposalJson(), 'event': null, 'schedule': null});
      expect(detail.event, isNull);
      expect(detail.schedule, isEmpty);
    });

    test('accepting answers the detail plus the relationship', () {
      final accepted = ProposalModels.acceptedFromJson({...proposalJson(state: 'accepted'), 'relationship': 'client'});
      expect(accepted.proposal.state, ProposalStates.accepted);
      expect(accepted.isClient, isTrue);
      expect(ProposalModels.acceptedFromJson(proposalJson(state: 'accepted')).isClient, isFalse);
    });

    test('accepting sends the name typed, agree and the hash of the PDF shown', () {
      expect(ProposalModels.acceptBody(signerName: '  Ana Lima ', documentSha256: 'a3f1c2'), {
        'signer_name': 'Ana Lima',
        'agree': true,
        'document_sha256': 'a3f1c2',
      });
    });

    test('declining sends a reason only when there is one', () {
      expect(ProposalModels.declineBody(null), isEmpty);
      expect(ProposalModels.declineBody('   '), isEmpty);
      expect(ProposalModels.declineBody(' Another date '), {'reason': 'Another date'});
    });
  });

  group('prospect mode (root docs/32 §5.1)', () {
    test('/me says what the person is to the business', () {
      final prospect = PortalMeModel.fromJson({...meJson(), 'relationship': 'prospect'});
      expect(prospect.relationship, 'prospect');
      expect(prospect.isProspect, isTrue);
      expect(PortalMeModel.fromJson({...meJson(), 'relationship': 'client'}).isProspect, isFalse);
      expect(PortalMeModel.fromJson(meJson()).isProspect, isFalse, reason: 'a CRM older than docs/32');
    });

    BusinessLink link(String level, {bool portal = true}) => BusinessLinkModel.fromJson({
          'tenant': 'acme',
          'level': level,
          'business': {'tenant': 'acme', 'name': 'Acme Events'},
          if (portal) 'portal': {'api_base_url': 'http://crm.test/api/portal/v1', 'tenant': 'acme'},
        });

    test('a business opens for a client, and for an interested person the platform gives a portal', () {
      expect(link('client').opens, isTrue);
      expect(link('interested').opens, isTrue);
      expect(link('interested', portal: false).opens, isFalse, reason: 'a request sent and nothing to show');
      expect(link('ended').opens, isFalse);
    });
  });
}
