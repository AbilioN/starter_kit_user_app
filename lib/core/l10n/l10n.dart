import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';
import '../error/failures.dart';

export '../../l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// What to tell a person about a [Failure].
///
/// A known `code` gets the app's own sentence in the app's language; anything
/// else gets the server's message (the platform and the CRM answer in the
/// language the request asked for), and failing that a generic sentence.
/// Never a stack trace, never "Exception: …".
String failureText(AppLocalizations l10n, Failure failure) {
  if (failure is ApiFailure) {
    if (failure.isNetwork) return l10n.errorNetwork;
    switch (failure.code) {
      case 'validation_failed':
        // The field's own sentence says more than "the data was invalid".
        if (failure.fieldErrors.isNotEmpty) return failure.fieldErrors.values.first;
      case 'too_many_requests':
        return l10n.errorTooManyRequests;
      case 'invitation_not_found':
        return l10n.errorInvitationNotFound;
      case 'business_not_found':
        return l10n.errorBusinessNotFound;
      case 'invalid_credentials':
        return l10n.errorInvalidCredentials;
      case 'email_taken':
        return l10n.errorEmailTaken;
      case 'invalid_code':
        return l10n.errorInvalidCode;
      case 'email_not_verified':
        return l10n.errorEmailNotVerified;
      case 'not_a_client':
        return l10n.errorNotAClient;
      case 'invitation_expired':
        return l10n.errorInvitationExpired;
      case 'invitation_used':
        return l10n.errorInvitationUsed;
      case 'contact_linked':
        return l10n.errorContactLinked;
      case 'account_linked':
        return l10n.errorAccountLinked;
      case 'released':
        return l10n.errorReleased;
      case 'not_adaptable':
        return l10n.errorNotAdaptable;
      case 'seat_taken':
        return l10n.errorSeatTaken;
      case 'too_many_guests':
        return l10n.errorTooManyGuests(500);
      case 'invalid_message':
        return l10n.errorInvalidMessage;
      case 'menu_locked':
        return l10n.errorMenuLocked;
      case 'module_off':
        return l10n.errorModuleOff;
      case 'menu_incomplete':
        return l10n.errorMenuIncomplete;
      case 'version_conflict':
        return l10n.errorVersionConflict;
      case 'charge_closed':
        return l10n.errorChargeClosed;
      case 'payments_unavailable':
        return l10n.errorPaymentsUnavailable;
      case 'proposal_changed':
        return l10n.errorProposalChanged;
      case 'proposal_expired':
        return l10n.errorProposalExpired;
      case 'proposal_closed':
        return l10n.errorProposalClosed;
      case 'date_taken':
        return l10n.errorDateTaken;
    }
    if (failure.message.isNotEmpty) return failure.message;
    if (failure.fieldErrors.isNotEmpty) return failure.fieldErrors.values.first;
    if (failure.status == 404) return l10n.errorNotFound;
    if (failure.status == 401) return l10n.errorSessionEnded;
    return l10n.errorGeneric;
  }
  return l10n.errorGeneric;
}
