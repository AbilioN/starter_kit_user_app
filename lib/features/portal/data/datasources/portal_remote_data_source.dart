import '../../../../core/utils/json_read.dart';
import '../../../floor_plan/data/models/plan_document_model.dart';
import '../../../floor_plan/domain/entities/element_type.dart';
import '../../../floor_plan/domain/entities/plan_document.dart';
import '../../domain/entities/menu_entities.dart';
import '../../domain/entities/payment_entities.dart';
import '../../domain/entities/portal_entities.dart';
import '../../domain/entities/proposal_entities.dart';
import '../models/menu_models.dart';
import '../models/payment_models.dart';
import '../models/portal_models.dart';
import '../models/proposal_models.dart';
import '../portal/portal_client.dart';

/// The portal API's endpoints (root docs/29 §5.7). A change answers with the
/// event as it now is: the server's own detail when it sends one, otherwise
/// the detail read right after.
class PortalRemoteDataSource {
  final PortalClient _client;

  PortalRemoteDataSource(this._client);

  Future<PortalMe> me(String tenant) async => PortalMeModel.fromJson(await _client.get(tenant, '/me'));

  Future<List<HomeSection>> home(String tenant) async => HomeModel.fromJson(await _client.get(tenant, '/home'));

  Future<List<PortalEvent>> events(String tenant) async =>
      PortalEventModel.listFromJson(await _client.get(tenant, '/events'));

  Future<EventDetail> event(String tenant, String eventId) async =>
      EventDetailModel.fromJson(await _client.get(tenant, '/events/${_seg(eventId)}'));

  Future<EventDetail> addGuests(String tenant, String eventId, List<GuestDraft> guests) async {
    final body = await _client.post(tenant, '/events/${_seg(eventId)}/guests', {
      'guests': [for (final g in guests) GuestModel.draftToJson(g)],
    });
    return _detailOrReload(tenant, eventId, body);
  }

  Future<EventDetail> updateGuest(String tenant, String eventId, String guestId, GuestDraft guest) async {
    final body = await _client.patch(tenant, '/guests/${_seg(guestId)}', GuestModel.draftToJson(guest));
    return _detailOrReload(tenant, eventId, body);
  }

  Future<EventDetail> deleteGuest(String tenant, String eventId, String guestId) async {
    final body = await _client.delete(tenant, '/guests/${_seg(guestId)}');
    return _detailOrReload(tenant, eventId, body);
  }

  Future<EventDetail> setSeat(String tenant, String eventId, String seatId, String? guestId) async {
    final body = await _client.put(tenant, '/events/${_seg(eventId)}/seats/${_seg(seatId)}', {'guest_id': guestId});
    return _detailOrReload(tenant, eventId, body);
  }

  Future<List<ElementType>> elementTypes(String tenant) async {
    final body = await _client.get(tenant, '/element-types');
    final rows = body is Map ? asList(body['data'] ?? body['types']) : asList(body);
    return [
      for (final row in rows)
        if (asMapOrNull(row) != null) ElementTypeModel.fromJson(row),
    ];
  }

  Future<EventDetail> savePlan(
    String tenant,
    String eventId, {
    required int baseVersion,
    required PlanDocument document,
    int? structureVersion,
    bool unseatConfirmed = false,
  }) async {
    final body = await _client.put(tenant, '/events/${_seg(eventId)}/plan', {
      'base_version': baseVersion,
      'document': PlanDocumentModel.toJson(document),
      if (structureVersion != null) 'structure_version': structureVersion,
      if (unseatConfirmed) 'unseat_confirmed': true,
    });
    return _detailOrReload(tenant, eventId, body);
  }

  Future<EventMenu> eventMenu(String tenant, String eventId) async =>
      EventMenuModel.fromJson(await _client.get(tenant, '/events/${_seg(eventId)}/menu'));

  Future<EventMenu> saveEventMenu(String tenant, String eventId, int baseVersion, MenuSelection selection) async =>
      EventMenuModel.fromJson(
          await _client.put(tenant, '/events/${_seg(eventId)}/menu', EventMenuModel.saveBody(baseVersion, selection)));

  Future<EventMenu> submitEventMenu(String tenant, String eventId, int baseVersion) async => EventMenuModel.fromJson(
      await _client.post(tenant, '/events/${_seg(eventId)}/menu/submit', {'base_version': baseVersion}));

  Future<EventMenu> setGuestDishes(String tenant, String eventId, String guestId, Map<String, String?> dishes) async =>
      EventMenuModel.fromJson(
          await _client.put(tenant, '/events/${_seg(eventId)}/guests/${_seg(guestId)}/dishes', dishes));

  Future<EventCharges> eventCharges(String tenant, String eventId) async =>
      PaymentModels.chargesFromJson(await _client.get(tenant, '/events/${_seg(eventId)}/charges'));

  /// `{ simulate: "succeed" | "decline" }`: the only thing a payment sends.
  /// No card or bank data exists anywhere in this app.
  Future<PaymentResult> simulatePayment(String tenant, String eventId, String chargeId, bool succeed) async =>
      PaymentModels.resultFromJson(await _client.post(
        tenant,
        '/events/${_seg(eventId)}/charges/${_seg(chargeId)}/pay',
        {'simulate': succeed ? 'succeed' : 'decline'},
      ));

  Future<List<ProposalSummary>> proposals(String tenant) async =>
      ProposalModels.listFromJson(await _client.get(tenant, '/proposals'));

  Future<ProposalDetail> proposal(String tenant, String proposalId) async =>
      ProposalModels.detailFromJson(await _client.get(tenant, '/proposals/${_seg(proposalId)}'));

  Future<ProposalAccepted> acceptProposal(String tenant, String proposalId, String signerName, String? sha) async =>
      ProposalModels.acceptedFromJson(await _client.post(
        tenant,
        '/proposals/${_seg(proposalId)}/accept',
        ProposalModels.acceptBody(signerName: signerName, documentSha256: sha),
      ));

  Future<ProposalDetail> declineProposal(String tenant, String proposalId, String? reason) async =>
      ProposalModels.detailFromJson(
          await _client.post(tenant, '/proposals/${_seg(proposalId)}/decline', ProposalModels.declineBody(reason)));

  Future<List<int>> proposalPdf(String tenant, String proposalId, bool signed) =>
      _client.getBytes(tenant, '/proposals/${_seg(proposalId)}/${signed ? 'signed-pdf' : 'pdf'}');

  Future<EventDetail> _detailOrReload(String tenant, String eventId, dynamic body) async {
    if (EventDetailModel.looksLikeDetail(body)) return EventDetailModel.fromJson(body);
    return event(tenant, eventId);
  }

  static String _seg(String value) => Uri.encodeComponent(value);
}
