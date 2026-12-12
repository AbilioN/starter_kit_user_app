import '../../../../core/network/platform_client.dart';
import '../../../../core/utils/json_read.dart';
import '../models/business_link_model.dart';
import '../models/invitation_model.dart';

class BusinessesRemoteDataSource {
  final PlatformApiClient _client;

  BusinessesRemoteDataSource(this._client);

  Future<List<BusinessLinkModel>> myBusinesses() async {
    final body = await _client.get('/v1/businesses');
    final rows = body is Map ? asList(body['data']) : asList(body);
    return [for (final row in rows) BusinessLinkModel.fromJson(row)];
  }

  Future<InvitationModel> invitation(String token) async {
    final body = await _client.get('/v1/invitations/${Uri.encodeComponent(token)}', auth: false);
    return InvitationModel.fromJson(body, token);
  }

  Future<BusinessLinkModel> accept(String token) async {
    final body = await _client.post('/v1/invitations/${Uri.encodeComponent(token)}/accept');
    return BusinessLinkModel.fromJson(body);
  }
}
