import 'package:flutter_test/flutter_test.dart';
import 'package:starter_kit/core/network/api_exception.dart';
import 'package:starter_kit/core/session/session_store.dart';
import 'package:starter_kit/features/account/data/models/account_model.dart';
import 'package:starter_kit/features/businesses/data/models/business_link_model.dart';
import 'package:starter_kit/features/businesses/data/models/invitation_model.dart';
import 'package:starter_kit/features/businesses/domain/entities/business_link.dart';
import 'package:starter_kit/features/businesses/domain/usecases/businesses_usecases.dart';
import 'package:starter_kit/features/directory/data/models/business_model.dart';
import 'package:starter_kit/features/portal/data/portal/portal_token_provider.dart';

/// Every platform answer the app reads, in the shapes `starter_kit_platform`
/// sends (root docs/29 §4.2).
void main() {
  final account = {
    'id': 'acc_0123456789abcdefghijklmn',
    'name': 'Ana Lima',
    'email': 'ana@example.test',
    'email_verified': true,
    'locale': 'pt',
  };

  final business = {
    'tenant': 'acme',
    'name': 'Acme Events',
    'kind': 'weddings',
    'description': 'Weddings by the sea.',
    'city': 'Lisbon',
    'logo_url': 'https://cdn.example.test/acme.png',
    'primary_color': '#0EA5E9',
  };

  group('account', () {
    test('GET /v1/me and register', () {
      final a = AccountModel.fromJson(account);
      expect(a.id, 'acc_0123456789abcdefghijklmn');
      expect(a.name, 'Ana Lima');
      expect(a.email, 'ana@example.test');
      expect(a.emailVerified, isTrue);
      expect(a.locale, 'pt');
      // register answers { account }
      expect(AccountModel.fromJson({'account': account}).email, 'ana@example.test');
    });

    test('an unverified account and an unknown locale', () {
      final a = AccountModel.fromJson({...account, 'email_verified': false, 'locale': 'de'});
      expect(a.emailVerified, isFalse);
      expect(a.locale, 'en');
    });

    test('login / verify / refresh: tokens with an expiry', () {
      final now = DateTime(2027, 1, 1);
      final tokens = SessionTokens.fromJson({
        'access_token': 'eyJ.a.b',
        'refresh_token': 'rt_1',
        'expires_in': 900,
        'account': account,
      }, now);
      expect(tokens.accessToken, 'eyJ.a.b');
      expect(tokens.refreshToken, 'rt_1');
      expect(tokens.accessExpiresAt, now.add(const Duration(minutes: 15)));
      expect(() => SessionTokens.fromJson({'account': account}, now), throwsFormatException);
    });
  });

  group('directory', () {
    test('GET /v1/directory: { data, meta }', () {
      final page = DirectoryPageModel.fromJson({
        'data': [business, {...business, 'tenant': 'globex', 'name': 'Globex', 'logo_url': null, 'kind': null}],
        'meta': {'page': 1, 'per_page': 20, 'total': 41},
      });
      expect(page.items.map((b) => b.tenant), ['acme', 'globex']);
      expect(page.items.first.primaryColor, '#0EA5E9');
      expect(page.items.last.logoUrl, isNull);
      expect(page.total, 41);
      expect(page.hasMore, isTrue);
    });

    test('GET /v1/directory/{tenant}', () {
      final b = BusinessModel.fromJson(business);
      expect(b.name, 'Acme Events');
      expect(b.kind, 'weddings');
      expect(b.city, 'Lisbon');
      expect(b.description, 'Weddings by the sea.');
    });
  });

  group('links', () {
    final clientLink = {
      'tenant': 'acme',
      'level': 'client',
      'business': business,
      'portal': {'api_base_url': 'http://localhost:8006/api/portal/v1', 'tenant': 'acme'},
    };

    test('GET /v1/businesses item, a client', () {
      final link = BusinessLinkModel.fromJson(clientLink);
      expect(link.level, LinkLevel.client);
      expect(link.opens, isTrue);
      expect(link.portal?.apiBaseUrl, 'http://localhost:8006/api/portal/v1');
      expect(link.business.name, 'Acme Events');
    });

    test('interested and ended links have no portal', () {
      final interested = BusinessLinkModel.fromJson({...clientLink, 'level': 'interested', 'portal': null});
      expect(interested.level, LinkLevel.interested);
      expect(interested.opens, isFalse);
      expect(BusinessLinkModel.fromJson({...clientLink, 'level': 'ended', 'portal': null}).level, LinkLevel.ended);
      expect(BusinessLinkModel.fromJson({...clientLink, 'level': 'something-new'}).level, LinkLevel.unknown);
    });

    test('{ link } from an inquiry or an accepted invitation', () {
      final link = BusinessLinkModel.fromJson({'link': clientLink});
      expect(link.tenant, 'acme');
      expect(link.level, LinkLevel.client);
    });

    test('a business the platform has no profile for yet', () {
      final link = BusinessLinkModel.fromJson({
        'tenant': 'newco',
        'level': 'interested',
        'business': {'tenant': 'newco', 'name': 'newco', 'kind': null, 'description': null, 'city': null, 'logo_url': null, 'primary_color': null},
        'portal': null,
      });
      expect(link.business.name, 'newco');
    });
  });

  group('invitations', () {
    test('GET /v1/invitations/{token}', () {
      final invitation = InvitationModel.fromJson({
        'business': {'name': 'Acme Events', 'logo_url': null, 'primary_color': '#0EA5E9'},
        'email': 'ana@example.test',
        'name': 'Ana Lima',
        'expired': false,
        'accepted': false,
      }, 'tok');
      expect(invitation.businessName, 'Acme Events');
      expect(invitation.email, 'ana@example.test');
      expect(invitation.canAccept, isTrue);
    });

    test('an expired or accepted invitation cannot be accepted', () {
      final base = {
        'business': {'name': 'Acme'},
        'email': 'a@b.test',
        'name': 'A',
      };
      expect(InvitationModel.fromJson({...base, 'expired': true, 'accepted': false}, 't').canAccept, isFalse);
      expect(InvitationModel.fromJson({...base, 'expired': false, 'accepted': true}, 't').canAccept, isFalse);
    });

    test('a pasted token is cleaned: spaces, a whole link', () {
      expect(normaliseInvitationToken('  abc_DEF-123  '), 'abc_DEF-123');
      expect(normaliseInvitationToken('https://portal.example.test/invite/abc_DEF-123?x=1#y'), 'abc_DEF-123');
      expect(normaliseInvitationToken('abc\n DEF'), 'abcDEF');
    });
  });

  test('POST /v1/businesses/{tenant}/portal-token', () {
    final now = DateTime(2027, 1, 1);
    final access = PortalAccess.fromJson({
      'token': 'pt_1',
      'expires_in': 900,
      'api_base_url': 'http://localhost:8006/api/portal/v1/',
      'tenant': 'acme',
    }, 'acme', now);
    expect(access.token, 'pt_1');
    expect(access.apiBaseUrl, 'http://localhost:8006/api/portal/v1', reason: 'trailing slash trimmed');
    expect(access.expiresAt, now.add(const Duration(minutes: 15)));
    expect(() => PortalAccess.fromJson({'expires_in': 900}, 'acme', now), throwsFormatException);
  });

  group('errors { message, code }', () {
    test('a plain refusal', () {
      final e = ApiException.fromResponse(401, {'message': 'These credentials do not match our records.', 'code': 'invalid_credentials'});
      expect(e.status, 401);
      expect(e.code, 'invalid_credentials');
      expect(e.message, 'These credentials do not match our records.');
    });

    test('validation_failed with field errors', () {
      final e = ApiException.fromResponse(422, {
        'message': 'An account with this e-mail already exists.',
        'code': 'email_taken',
        'errors': {
          'email': ['An account with this e-mail already exists.'],
        },
      });
      expect(e.code, 'email_taken');
      expect(e.fieldErrors, {'email': 'An account with this e-mail already exists.'});
    });

    test('a body that is not JSON still makes an error', () {
      final e = ApiException.fromResponse(502, '<html>Bad gateway</html>');
      expect(e.status, 502);
      expect(e.code, isNull);
    });
  });
}
