import 'package:equatable/equatable.dart';

/// A business's proposals to the person (root docs/32 §5.2). A proposal and
/// its contract are one document: accepting it is signing it.

/// The state the portal shows: the effective one, so a sent proposal past
/// its `valid_until` reads `expired`. Drafts and withdrawn proposals are
/// never listed.
class ProposalStates {
  /// Sent and still open: "Waiting for you".
  static const sent = 'sent';
  static const accepted = 'accepted';
  static const declined = 'declined';
  static const expired = 'expired';
}

/// Where the person stands in a business (`GET /me` `relationship`): a
/// prospect sees only proposals; a client sees everything.
class Relationships {
  static const prospect = 'prospect';
  static const client = 'client';
}

/// A row of `GET /proposals`.
class ProposalSummary extends Equatable {
  final String id;
  final String number;
  final int version;
  final String title;
  final String state;

  /// As the server wrote it ("1250.00").
  final String total;
  final String? currency;

  /// `YYYY-MM-DD`, in the business's calendar.
  final String? validUntil;
  final String? sentAt;
  final String? acceptedAt;

  const ProposalSummary({
    required this.id,
    required this.number,
    this.version = 1,
    required this.title,
    required this.state,
    required this.total,
    this.currency,
    this.validUntil,
    this.sentAt,
    this.acceptedAt,
  });

  bool get waiting => state == ProposalStates.sent;

  @override
  List<Object?> get props => [id, number, version, title, state, total, currency, validUntil, sentAt, acceptedAt];
}

class ProposalLineKinds {
  static const space = 'space';
  static const menu = 'menu';
  static const extra = 'extra';
  static const custom = 'custom';

  /// Its total is negative.
  static const discount = 'discount';
}

class ProposalLine extends Equatable {
  final String kind;
  final String description;
  final String quantity;
  final String unitPrice;
  final String total;

  const ProposalLine({
    required this.kind,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.total,
  });

  @override
  List<Object?> get props => [kind, description, quantity, unitPrice, total];
}

/// The event a proposal is for: a space and days, booked as a hold while it
/// waits.
class ProposalEvent extends Equatable {
  final String? space;
  final String? startsOn;
  final String? endsOn;
  final int? guestsEstimate;

  const ProposalEvent({this.space, this.startsOn, this.endsOn, this.guestsEstimate});

  @override
  List<Object?> get props => [space, startsOn, endsOn, guestsEstimate];
}

/// One payment of the schedule the proposal sets out.
class ScheduleLine extends Equatable {
  final String description;
  final String amount;
  final String? dueOn;

  const ScheduleLine({required this.description, required this.amount, this.dueOn});

  @override
  List<Object?> get props => [description, amount, dueOn];
}

class AcceptanceVia {
  static const portal = 'portal';

  /// Recorded by the business (on paper, by phone).
  static const staff = 'staff';
}

class ProposalAcceptance extends Equatable {
  final String signerName;
  final String via;
  final String? acceptedAt;

  const ProposalAcceptance({required this.signerName, required this.via, this.acceptedAt});

  @override
  List<Object?> get props => [signerName, via, acceptedAt];
}

/// `GET /proposals/{id}`.
class ProposalDetail extends Equatable {
  final ProposalSummary summary;
  final List<ProposalLine> lines;
  final String subtotal;
  final String discountTotal;
  final String? taxRate;
  final String taxTotal;
  final ProposalEvent? event;
  final List<ScheduleLine> schedule;
  final String terms;
  final bool hasPdf;

  /// The hash of the PDF the person is shown: sent back on acceptance, so
  /// they sign exactly the document they read.
  final String? pdfSha256;
  final bool hasSignedPdf;
  final ProposalAcceptance? acceptance;
  final bool canAccept;
  final bool canDecline;
  final String? declineReason;

  const ProposalDetail({
    required this.summary,
    this.lines = const [],
    this.subtotal = '0.00',
    this.discountTotal = '0.00',
    this.taxRate,
    this.taxTotal = '0.00',
    this.event,
    this.schedule = const [],
    this.terms = '',
    this.hasPdf = false,
    this.pdfSha256,
    this.hasSignedPdf = false,
    this.acceptance,
    this.canAccept = false,
    this.canDecline = false,
    this.declineReason,
  });

  String get id => summary.id;

  String get state => summary.state;

  @override
  List<Object?> get props => [
        summary,
        lines,
        subtotal,
        discountTotal,
        taxRate,
        taxTotal,
        event,
        schedule,
        terms,
        hasPdf,
        pdfSha256,
        hasSignedPdf,
        acceptance,
        canAccept,
        canDecline,
        declineReason,
      ];
}

/// What accepting answered: the proposal as it now is, and where the person
/// now stands (`client` when the acceptance made them one).
class ProposalAccepted extends Equatable {
  final ProposalDetail proposal;
  final String? relationship;

  const ProposalAccepted({required this.proposal, this.relationship});

  bool get isClient => relationship == Relationships.client;

  @override
  List<Object?> get props => [proposal, relationship];
}
