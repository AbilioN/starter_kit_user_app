// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Starter Kit';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSaved => 'Saved.';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonBack => 'Back';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get errorSessionEnded => 'Your session ended. Please sign in again.';

  @override
  String get errorInvalidCredentials => 'Wrong e-mail or password.';

  @override
  String get errorEmailTaken => 'An account with this e-mail already exists.';

  @override
  String get errorInvalidCode => 'That code is not right, or it has expired.';

  @override
  String get errorEmailNotVerified => 'Verify your e-mail first.';

  @override
  String get errorNotAClient =>
      'This business has not opened its portal to you.';

  @override
  String get errorInvitationExpired =>
      'This invitation has expired. Ask the business for a new one.';

  @override
  String get errorInvitationUsed =>
      'This invitation was already accepted by another account.';

  @override
  String get errorContactLinked =>
      'This invitation belongs to someone already linked to another account.';

  @override
  String get errorAccountLinked =>
      'Your account is already linked to another contact at this business.';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorInvitationNotFound =>
      'This invitation does not exist. Check the code and try again.';

  @override
  String get errorBusinessNotFound => 'This business is not in the directory.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get errorReleased =>
      'This event was released: it can be read, not changed.';

  @override
  String get errorNotAdaptable => 'This space cannot be rearranged.';

  @override
  String get errorSeatTaken => 'That seat is already taken.';

  @override
  String errorTooManyGuests(int max) {
    return 'At most $max names at a time.';
  }

  @override
  String get errorInvalidMessage => 'Write a message of up to 2000 characters.';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldEmail => 'E-mail';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldNewPassword => 'New password';

  @override
  String get fieldCode => 'Code';

  @override
  String get validationRequired => 'Required';

  @override
  String get validationEmail => 'Enter a valid e-mail address.';

  @override
  String get validationPasswordMin => 'At least 8 characters.';

  @override
  String get validationCode => 'Enter the 6-digit code.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle => 'One account for every business you work with.';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signInForgot => 'Forgot password?';

  @override
  String get signInCreateAccount => 'No account yet? Create one';

  @override
  String get signInWorkspace => 'Sign in to a workspace';

  @override
  String get signInWorkspaceHint =>
      'If a company gave you a workspace name and a password.';

  @override
  String get signInBrowse => 'Browse businesses';

  @override
  String get signInInvitation => 'I have an invitation';

  @override
  String get createAccountTitle => 'Create an account';

  @override
  String get createAccountButton => 'Create account';

  @override
  String get createAccountHaveOne => 'Already have an account? Sign in';

  @override
  String get verifyTitle => 'Verify your e-mail';

  @override
  String verifyBody(String email) {
    return 'Enter the 6-digit code we sent to $email.';
  }

  @override
  String get verifyButton => 'Verify';

  @override
  String get verifyResend => 'Send a new code';

  @override
  String get verifyResent =>
      'If this address has an account, a new code is on its way.';

  @override
  String get verifyLater => 'Later';

  @override
  String get verifyDone => 'E-mail verified.';

  @override
  String get forgotTitle => 'Forgot password';

  @override
  String get forgotBody =>
      'Enter your e-mail and we will send you a code to choose a new password.';

  @override
  String get forgotSend => 'Send code';

  @override
  String get resetTitle => 'Choose a new password';

  @override
  String resetBody(String email) {
    return 'Enter the code we sent to $email and your new password.';
  }

  @override
  String get resetButton => 'Set password';

  @override
  String get resetDone => 'Password changed. Sign in with the new one.';

  @override
  String get navDirectory => 'Directory';

  @override
  String get navMyBusinesses => 'My businesses';

  @override
  String get navAccount => 'Account';

  @override
  String get directoryTitle => 'Businesses';

  @override
  String get directorySearch => 'Search by name or city';

  @override
  String get directoryAllKinds => 'All';

  @override
  String get directoryEmpty => 'No business matches.';

  @override
  String get kindWeddings => 'Weddings';

  @override
  String get kindCorporateEvents => 'Corporate events';

  @override
  String get kindConcerts => 'Concerts';

  @override
  String get kindVenues => 'Venues';

  @override
  String get kindOther => 'Other';

  @override
  String get businessSendMessage => 'Send a message';

  @override
  String get businessMessageField => 'Message';

  @override
  String get businessMessageHint =>
      'What are you planning? Dates, number of guests…';

  @override
  String get businessPhoneField => 'Phone (optional)';

  @override
  String get businessSend => 'Send';

  @override
  String get businessSent => 'Message sent. The business will get back to you.';

  @override
  String get businessVerifyFirst => 'Verify your e-mail to send a message.';

  @override
  String get businessVerifyNow => 'Verify now';

  @override
  String get businessSignInToMessage =>
      'Sign in to send this business a message.';

  @override
  String get businessOpen => 'Open';

  @override
  String get myBusinessesTitle => 'My businesses';

  @override
  String get myBusinessesEmpty =>
      'You are not linked to any business yet. Find one in the directory, or accept an invitation.';

  @override
  String get levelInterested => 'Request sent';

  @override
  String get levelClient => 'Client';

  @override
  String get levelEnded => 'Access ended';

  @override
  String get levelUnknown => 'Pending';

  @override
  String get invitationTitle => 'I have an invitation';

  @override
  String get invitationPasteHint =>
      'Paste the code from the invitation e-mail.';

  @override
  String get invitationField => 'Invitation code';

  @override
  String get invitationFind => 'Find the invitation';

  @override
  String invitationFrom(String business) {
    return '$business invited you';
  }

  @override
  String invitationSentTo(String email) {
    return 'Sent to $email';
  }

  @override
  String get invitationAccept => 'Accept';

  @override
  String get invitationAccepted => 'Invitation accepted.';

  @override
  String get invitationExpired => 'This invitation has expired.';

  @override
  String get invitationAlreadyAccepted =>
      'This invitation was already accepted.';

  @override
  String get invitationSignInFirst =>
      'Sign in or create an account to accept it.';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountVerified => 'E-mail verified';

  @override
  String get accountNotVerified => 'E-mail not verified';

  @override
  String get accountVerify => 'Verify e-mail';

  @override
  String get accountLanguage => 'Language';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get portalEventsEmpty => 'No events yet.';

  @override
  String get eventsTitle => 'Events';

  @override
  String get eventUntitled => 'Untitled event';

  @override
  String get eventStateHeld => 'Held';

  @override
  String get eventStateConfirmed => 'Confirmed';

  @override
  String get eventStateReleased => 'Released';

  @override
  String eventHeldUntil(String date) {
    return 'Held until $date';
  }

  @override
  String eventSeatedOf(int seated, int guests) {
    return '$seated/$guests seated';
  }

  @override
  String eventCapacity(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats',
      one: '1 seat',
    );
    return '$_temp0';
  }

  @override
  String get eventTabPlan => 'Plan';

  @override
  String get eventTabGuests => 'Guests';

  @override
  String get eventTabSeating => 'Seating';

  @override
  String get eventNoPlan => 'This event has no floor plan.';

  @override
  String get eventReadOnly => 'This event can be read, not changed.';

  @override
  String get planEditHint =>
      'Tap a piece of furniture to select it, then drag it to move it.';

  @override
  String get planAdd => 'Add furniture';

  @override
  String get planRotateLeft => 'Rotate left';

  @override
  String get planRotateRight => 'Rotate right';

  @override
  String get planRemove => 'Remove';

  @override
  String get planSave => 'Save plan';

  @override
  String get planDiscard => 'Discard changes';

  @override
  String get planSaved => 'Plan saved.';

  @override
  String get planUnsaved => 'Unsaved changes';

  @override
  String get planPaletteEmpty => 'This business has no furniture to add.';

  @override
  String planSoldSeat(String seats) {
    return 'This change removes sold seats ($seats). Ask the business to move those sales first.';
  }

  @override
  String get planUnseatTitle => 'Guests lose their seats';

  @override
  String planUnseatBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guests sit on seats this change removes.',
      one: 'One guest sits on a seat this change removes.',
    );
    return '$_temp0';
  }

  @override
  String get planUnseatKeep => 'Keep editing';

  @override
  String get planUnseatConfirm => 'Save and unseat them';

  @override
  String get planUnseatKept => 'Not saved: no guest was unseated.';

  @override
  String get planConflictTitle => 'The plan changed';

  @override
  String get planConflictBody =>
      'Someone saved this plan while you were editing. Reload to see their version; your changes here will be lost.';

  @override
  String planConflictBodyBy(String name) {
    return '$name saved this plan while you were editing. Reload to see their version; your changes here will be lost.';
  }

  @override
  String get planReload => 'Reload';

  @override
  String get categoryTable => 'Tables';

  @override
  String get categoryRow => 'Rows';

  @override
  String get categorySeating => 'Seating';

  @override
  String get categoryShape => 'Shapes';

  @override
  String get categoryStructure => 'Structure';

  @override
  String get categoryZone => 'Zones';

  @override
  String get categoryService => 'Service';

  @override
  String get categoryDecor => 'Decor';

  @override
  String get categoryMarker => 'Markers';

  @override
  String get categoryAnnotation => 'Notes';

  @override
  String get categoryOther => 'Other';

  @override
  String get seatFree => 'Free';

  @override
  String get seatMine => 'My guest';

  @override
  String get seatTaken => 'Taken';

  @override
  String seatLabel(String seat) {
    return 'Seat $seat';
  }

  @override
  String get seatTakenBody => 'This seat is taken.';

  @override
  String get seatChooseGuest => 'Who sits here?';

  @override
  String get seatEmpty => 'Empty the seat';

  @override
  String get seatSeated => 'Guest seated.';

  @override
  String get seatEmptied => 'Seat emptied.';

  @override
  String seatSeatedAt(String name, String seat) {
    return '$name sits at $seat.';
  }

  @override
  String get seatNotSeated => 'Not seated';

  @override
  String get seatAction => 'Seat…';

  @override
  String get seatUnseat => 'Unseat';

  @override
  String seatTitle(String name) {
    return 'Seat $name';
  }

  @override
  String get seatLabelField => 'Seat label';

  @override
  String get seatLabelHint =>
      'As the plan prints it: C12 in a row, 7 · 4 at table 7.';

  @override
  String seatUnknown(String labels) {
    return 'No seat is labelled $labels.';
  }

  @override
  String seatAmbiguous(String labels) {
    return 'Several seats answer to $labels. Ask the business to label them differently.';
  }

  @override
  String seatLabelTaken(String labels) {
    return '$labels is taken.';
  }

  @override
  String get seatOneSeat => 'Type the label of one seat.';

  @override
  String get seatingNoGuests => 'Add guests first, in the Guests tab.';

  @override
  String get seatingHint => 'Tap a seat to choose who sits there.';

  @override
  String guestsCounter(int guests, int seated) {
    return '$guests guests · $seated seated';
  }

  @override
  String get guestsAdd => 'Add guest';

  @override
  String get guestsEdit => 'Edit guest';

  @override
  String get guestsPaste => 'Paste a list';

  @override
  String get guestsSearch => 'Search a guest or a group';

  @override
  String get guestsNone => 'No guests yet.';

  @override
  String get guestsNoMatch => 'No guest matches.';

  @override
  String get guestName => 'Name';

  @override
  String get guestGroup => 'Group';

  @override
  String get guestGroupHint => 'A family or a party, to seat them together.';

  @override
  String get guestTags => 'Needs';

  @override
  String get guestAllergy => 'Allergies and diet';

  @override
  String get guestRsvp => 'Reply';

  @override
  String get guestsPasteTitle => 'Paste a guest list';

  @override
  String get guestsPasteField => 'Names';

  @override
  String get guestsPasteHint => 'One name per line.';

  @override
  String get guestsPasteGroup => 'Group for all of them (optional)';

  @override
  String guestsPasteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count names',
      one: '1 name',
    );
    return '$_temp0';
  }

  @override
  String get guestsPasteAdd => 'Add guests';

  @override
  String guestsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guests added.',
      one: '1 guest added.',
    );
    return '$_temp0';
  }

  @override
  String get guestRemoved => 'Guest removed.';

  @override
  String get guestDeleteTitle => 'Remove this guest?';

  @override
  String guestDeleteBody(String name) {
    return '$name leaves the guest list, and their seat is freed.';
  }

  @override
  String get tagChild => 'Child';

  @override
  String get tagVegetarian => 'Vegetarian';

  @override
  String get tagVegan => 'Vegan';

  @override
  String get tagAccessibleSeat => 'Accessible seat';

  @override
  String get tagHighChair => 'High chair';

  @override
  String get rsvpPending => 'Awaiting reply';

  @override
  String get rsvpYes => 'Attending';

  @override
  String get rsvpNo => 'Not attending';

  @override
  String get homeWelcome => 'Welcome!';

  @override
  String homeWelcomeTo(String workspace) {
    return 'Welcome to $workspace!';
  }

  @override
  String get homeChoose => 'Choose where to start.';

  @override
  String get homeOpenChats => 'Open chats';

  @override
  String get homeGroupChat => 'Group chat';

  @override
  String get homeJoinChat => 'Join a chat';

  @override
  String get homeChatId => 'Chat ID (optional)';

  @override
  String get homeChatIdHint =>
      'e.g. 550e8400-e29b-41d4-a716-446655440000 (leave empty to start a new one)';

  @override
  String get homeOtherUserId => 'Other user\'s ID (when there is no chat ID)';

  @override
  String get homeOtherUserIdHint => 'e.g. 1, 2, 3…';

  @override
  String get homeOtherUserType => 'Other user\'s type';

  @override
  String get homeOtherUserTypeHint => 'e.g. admin, user';

  @override
  String get homeJoin => 'Join';

  @override
  String get homeProfile => 'Profile';

  @override
  String get homeSignOut => 'Sign out';

  @override
  String homeSignOutError(String error) {
    return 'Could not sign out: $error';
  }
}
