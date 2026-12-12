import '../../../../core/utils/json_read.dart';
import '../../domain/entities/proposal_entities.dart';

/// JSON readers for the portal's proposals (root docs/32 §5.2).
class ProposalModels {
  /// `[{ id, number, version, title, state, total, currency, valid_until,
  /// sent_at, accepted_at }]`, newest first.
  static List<ProposalSummary> listFromJson(dynamic raw) {
    final rows = raw is Map ? asList(raw['data'] ?? raw['proposals']) : asList(raw);
    return [
      for (final row in rows)
        if (asMapOrNull(row) case final Map<String, dynamic> json) summaryFromJson(json),
    ];
  }

  static ProposalSummary summaryFromJson(Map<String, dynamic> json) => ProposalSummary(
        id: readString(json, 'id'),
        number: readString(json, 'number'),
        version: readInt(json, 'version', 1),
        title: readString(json, 'title'),
        state: readString(json, 'state', ProposalStates.sent),
        total: readString(json, 'total', '0.00'),
        currency: readStringOrNull(json, 'currency'),
        validUntil: readStringOrNull(json, 'valid_until'),
        sentAt: readStringOrNull(json, 'sent_at'),
        acceptedAt: readStringOrNull(json, 'accepted_at'),
      );

  /// The row above plus lines, totals, event, schedule, terms, the PDFs,
  /// the acceptance and what the person may do.
  static ProposalDetail detailFromJson(dynamic raw) {
    final json = asMap(raw, 'proposal');
    final event = asMapOrNull(json['event']);
    final acceptance = asMapOrNull(json['acceptance']);
    final can = asMapOrNull(json['can']) ?? const {};
    return ProposalDetail(
      summary: summaryFromJson(json),
      lines: [
        for (final row in asList(json['lines']))
          if (asMapOrNull(row) case final Map<String, dynamic> line)
            ProposalLine(
              kind: readString(line, 'kind', ProposalLineKinds.custom),
              description: readString(line, 'description'),
              quantity: readString(line, 'quantity', '1'),
              unitPrice: readString(line, 'unit_price', '0.00'),
              total: readString(line, 'total', '0.00'),
            ),
      ],
      subtotal: readString(json, 'subtotal', '0.00'),
      discountTotal: readString(json, 'discount_total', '0.00'),
      taxRate: readStringOrNull(json, 'tax_rate'),
      taxTotal: readString(json, 'tax_total', '0.00'),
      event: event == null
          ? null
          : ProposalEvent(
              space: readStringOrNull(event, 'space'),
              startsOn: readStringOrNull(event, 'starts_on'),
              endsOn: readStringOrNull(event, 'ends_on'),
              guestsEstimate: readIntOrNull(event, 'guests_estimate'),
            ),
      schedule: [
        for (final row in asList(json['schedule']))
          if (asMapOrNull(row) case final Map<String, dynamic> line)
            ScheduleLine(
              description: readString(line, 'description'),
              amount: readString(line, 'amount', '0.00'),
              dueOn: readStringOrNull(line, 'due_on'),
            ),
      ],
      terms: readString(json, 'terms'),
      hasPdf: readStringOrNull(json, 'pdf_url') != null,
      pdfSha256: readStringOrNull(json, 'pdf_sha256'),
      hasSignedPdf: readStringOrNull(json, 'signed_pdf_url') != null,
      acceptance: acceptance == null
          ? null
          : ProposalAcceptance(
              signerName: readString(acceptance, 'signer_name'),
              via: readString(acceptance, 'via', AcceptanceVia.portal),
              acceptedAt: readStringOrNull(acceptance, 'accepted_at'),
            ),
      canAccept: readBool(can, 'accept'),
      canDecline: readBool(can, 'decline'),
      declineReason: readStringOrNull(json, 'decline_reason'),
    );
  }

  /// `POST /proposals/{id}/accept` answers the detail plus `relationship`.
  static ProposalAccepted acceptedFromJson(dynamic raw) => ProposalAccepted(
        proposal: detailFromJson(raw),
        relationship: readStringOrNull(asMap(raw, 'acceptance'), 'relationship'),
      );

  /// What accepting sends: the name typed, the box ticked, and the hash of
  /// the PDF the person was shown.
  static Map<String, dynamic> acceptBody({required String signerName, required String? documentSha256}) => {
        'signer_name': signerName.trim(),
        'agree': true,
        'document_sha256': documentSha256,
      };

  /// `{ reason? }`: an empty reason is not sent.
  static Map<String, dynamic> declineBody(String? reason) {
    final text = reason?.trim() ?? '';
    return text.isEmpty ? const {} : {'reason': text};
  }
}
