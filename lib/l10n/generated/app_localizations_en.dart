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
      'Available once you are a client of this business.';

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

  @override
  String get eventTabMenu => 'Menu';

  @override
  String get menuStateDraft => 'Draft';

  @override
  String get menuStateSubmitted => 'Sent';

  @override
  String get menuStateApproved => 'Approved';

  @override
  String menuChangeUntil(String date) {
    return 'You can change it until $date.';
  }

  @override
  String menuClosedOn(String date) {
    return 'Closed on $date.';
  }

  @override
  String menuIntro(String business) {
    return 'Choose a menu and its dishes. Save as you go, and send it to $business when it is ready.';
  }

  @override
  String menuWaiting(String business) {
    return 'Sent to $business, waiting for approval. If you change it, you will need to send it again.';
  }

  @override
  String menuApproved(String business) {
    return 'This menu was approved by $business. To change it, contact them.';
  }

  @override
  String menuDeadlinePassed(String business) {
    return 'The deadline has passed. To change the menu, contact $business.';
  }

  @override
  String get menuReadOnly =>
      'This event was released: its menu can be read, not changed.';

  @override
  String get menuNoneOffered => 'No menu has been offered for this event yet.';

  @override
  String get menuChooseTitle => 'Choose your menu';

  @override
  String get menuChildrenTitle => 'Children\'s menu';

  @override
  String get menuChildrenHint =>
      'Guests tagged as children eat the children\'s menu when you choose one.';

  @override
  String get menuNoChildMenu => 'No children\'s menu';

  @override
  String get menuNoChildMenuHint => 'Children eat the adult menu.';

  @override
  String menuPricePerPerson(String price) {
    return '$price per person';
  }

  @override
  String get menuChosen => 'Chosen';

  @override
  String menuChooseExactly(int count) {
    return 'Choose $count';
  }

  @override
  String menuChooseUpTo(int max) {
    return 'Choose up to $max';
  }

  @override
  String menuChooseRange(int min, int max) {
    return 'Choose $min to $max';
  }

  @override
  String get menuPerGuestHint =>
      'Each guest gets one of the dishes you pick. We suggest one from their needs, and you can change it in the Guests tab.';

  @override
  String get menuServedToAll => 'Everything you pick is served to everyone.';

  @override
  String menuExtraPrice(String price) {
    return '+$price per person';
  }

  @override
  String menuContains(String allergens) {
    return 'Contains: $allergens';
  }

  @override
  String menuGroupTooFew(int min) {
    return 'Choose at least $min.';
  }

  @override
  String menuGroupTooMany(int max) {
    return 'Choose at most $max.';
  }

  @override
  String get menuGroupInvalid =>
      'Something chosen here is no longer offered. Check this course.';

  @override
  String get menuMissing => 'Choose a menu first.';

  @override
  String get menuChildInvalid =>
      'That children\'s menu is no longer offered. Choose another.';

  @override
  String get menuSaveDraft => 'Save draft';

  @override
  String menuSendTo(String business) {
    return 'Send to $business';
  }

  @override
  String get menuUnsaved => 'Unsaved changes';

  @override
  String get menuDiscard => 'Discard';

  @override
  String get menuSaved => 'Menu saved as a draft.';

  @override
  String menuSubmitted(String business) {
    return 'Menu sent to $business.';
  }

  @override
  String get menuIncomplete =>
      'The menu is not complete yet: see what is marked in red.';

  @override
  String get menuConflictTitle => 'The menu changed';

  @override
  String get menuConflictBody =>
      'Someone saved this menu while you were changing it. It was reloaded: check it and make your changes again.';

  @override
  String get menuTotalsTitle => 'Totals';

  @override
  String menuAdultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adults',
      one: '1 adult',
    );
    return '$_temp0';
  }

  @override
  String menuChildrenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count children',
      one: '1 child',
    );
    return '$_temp0';
  }

  @override
  String get menuTotalsWho => 'Counted: guests attending or yet to reply.';

  @override
  String get menuPlates => 'Plates per dish';

  @override
  String get menuEstimatedTotal => 'Estimated total';

  @override
  String get menuEstimateNote => 'An estimate only: not a quote or an invoice.';

  @override
  String get menuTotalsAfterSave => 'The totals update when you save.';

  @override
  String get menuDishSaved => 'Dish saved.';

  @override
  String get tagGlutenFree => 'Gluten-free';

  @override
  String get tagLactoseFree => 'Lactose-free';

  @override
  String get allergenGluten => 'Gluten';

  @override
  String get allergenCrustaceans => 'Crustaceans';

  @override
  String get allergenEggs => 'Eggs';

  @override
  String get allergenFish => 'Fish';

  @override
  String get allergenPeanuts => 'Peanuts';

  @override
  String get allergenSoy => 'Soy';

  @override
  String get allergenMilk => 'Milk';

  @override
  String get allergenNuts => 'Nuts';

  @override
  String get allergenCelery => 'Celery';

  @override
  String get allergenMustard => 'Mustard';

  @override
  String get allergenSesame => 'Sesame';

  @override
  String get allergenSulphites => 'Sulphites';

  @override
  String get allergenLupin => 'Lupin';

  @override
  String get allergenMolluscs => 'Molluscs';

  @override
  String get dishSuggested => 'suggested';

  @override
  String dishLine(String course, String dish) {
    return '$course: $dish';
  }

  @override
  String dishChooseTitle(String name) {
    return '$name\'s dish';
  }

  @override
  String get dishUseSuggestion => 'Use the suggestion';

  @override
  String get dishUseSuggestionHint => 'Chosen from the guest\'s needs.';

  @override
  String get errorMenuLocked =>
      'The menu can no longer be changed: it was approved, or its deadline passed.';

  @override
  String get errorModuleOff => 'This is no longer available for this event.';

  @override
  String get errorMenuIncomplete => 'The menu is not complete yet.';

  @override
  String get errorVersionConflict =>
      'Someone changed this in the meantime. It was reloaded.';

  @override
  String get eventNothingHere => 'There is nothing to see on this event yet.';

  @override
  String get menuRetired => 'No longer offered';

  @override
  String get menuChosenRetired =>
      'The menu chosen is no longer offered. Choose another.';

  @override
  String dishPhotos(String name) {
    return 'Photos of $name';
  }

  @override
  String dishPhotoPosition(int index, int count) {
    return '$index of $count';
  }

  @override
  String get dishPhotoPrevious => 'Previous photo';

  @override
  String get dishPhotoNext => 'Next photo';

  @override
  String get eventTabPayments => 'Payments';

  @override
  String get paymentsSimulatedBanner =>
      'Payments here are simulated: no money is charged.';

  @override
  String paymentsNone(String business) {
    return '$business has not added any charge for this event yet.';
  }

  @override
  String get paymentsTotal => 'Total';

  @override
  String get paymentsPaid => 'Paid';

  @override
  String get paymentsOutstanding => 'Outstanding';

  @override
  String get paymentsOverdue => 'Overdue';

  @override
  String chargeDue(String date) {
    return 'Due $date';
  }

  @override
  String get chargeNoDueDate => 'No due date';

  @override
  String get chargeStatePending => 'Pending';

  @override
  String get chargeStatePaid => 'Paid';

  @override
  String get chargeStateCancelled => 'Cancelled';

  @override
  String chargePaidSimulated(String date) {
    return 'Paid on $date (simulated)';
  }

  @override
  String chargePaidManual(String business, String date) {
    return 'Marked as paid by $business on $date';
  }

  @override
  String chargeReference(String reference) {
    return 'Reference $reference';
  }

  @override
  String get chargePay => 'Pay';

  @override
  String get payDialogTitle => 'Pay this charge';

  @override
  String get paySimulatedLine => 'Simulated payment: no money moves.';

  @override
  String get paySimulateSuccess => 'Simulate a successful payment';

  @override
  String get paySimulateDecline => 'Simulate a declined payment';

  @override
  String get payResultSucceeded =>
      'The simulated payment went through, and the charge is marked as paid.';

  @override
  String get payDeclined =>
      'The simulated payment was declined. Nothing was charged and the charge is still pending.';

  @override
  String paySucceeded(String reference) {
    return 'Payment simulated. Reference $reference.';
  }

  @override
  String get errorChargeClosed =>
      'This charge is no longer open: it was paid or cancelled in the meantime.';

  @override
  String get errorPaymentsUnavailable =>
      'Payments are not available right now.';

  @override
  String get homeNothingYet => 'Nothing here yet.';

  @override
  String prospectIntro(String business) {
    return 'Here you can read and answer the proposals $business sends you. Once you accept one, your event appears here too.';
  }

  @override
  String levelProspect(String business) {
    return 'Read and answer the proposals $business sends you.';
  }

  @override
  String get proposalsTitle => 'Proposals';

  @override
  String proposalsNone(String business) {
    return '$business has not sent you a proposal yet.';
  }

  @override
  String get proposalStateSent => 'Waiting for you';

  @override
  String get proposalStateAccepted => 'Accepted';

  @override
  String get proposalStateDeclined => 'Declined';

  @override
  String get proposalStateExpired => 'Expired';

  @override
  String proposalNumber(String number, int version) {
    return '$number · version $version';
  }

  @override
  String proposalValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String proposalAcceptedOn(String date) {
    return 'Accepted on $date';
  }

  @override
  String proposalMissing(String business) {
    return 'This proposal is no longer available. $business may have replaced it with a new version.';
  }

  @override
  String get proposalAnswerHint =>
      'Read the proposal and its terms, then accept and sign it, or decline it.';

  @override
  String get proposalEventTitle => 'Your event';

  @override
  String proposalGuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guests (estimate)',
      one: '1 guest (estimate)',
    );
    return '$_temp0';
  }

  @override
  String get proposalLinesTitle => 'What is included';

  @override
  String proposalLineQuantity(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String get proposalSubtotal => 'Subtotal';

  @override
  String get proposalDiscount => 'Discount';

  @override
  String proposalTax(String rate) {
    return 'Tax ($rate%)';
  }

  @override
  String get proposalTotal => 'Total';

  @override
  String get proposalScheduleTitle => 'Payment schedule';

  @override
  String get proposalTermsTitle => 'Terms and conditions';

  @override
  String get proposalOpenPdf => 'Open the PDF';

  @override
  String get proposalOpenSignedPdf => 'Open the signed copy';

  @override
  String get proposalPdfNotOpened =>
      'The PDF was downloaded, but nothing on this device could open it.';

  @override
  String get proposalAccept => 'Accept and sign';

  @override
  String get proposalDecline => 'Decline';

  @override
  String proposalAcceptIntro(String business) {
    return 'By signing, you accept this proposal and its terms. $business keeps a record of your name, the date and time, and the document you were shown.';
  }

  @override
  String get proposalSignerName => 'Your full name';

  @override
  String get proposalAgree =>
      'I have read and accept this proposal and its terms';

  @override
  String proposalFingerprint(String hash) {
    return 'Document fingerprint (SHA-256): $hash';
  }

  @override
  String get proposalNoDocument =>
      'The document is not ready yet. Try again in a moment.';

  @override
  String get proposalAcceptedToast => 'Proposal accepted and signed.';

  @override
  String proposalNowClient(String business) {
    return 'You are now a client of $business. Your event is in your portal.';
  }

  @override
  String get proposalGoToPortal => 'Go to your portal';

  @override
  String get proposalDeclineTitle => 'Decline this proposal';

  @override
  String proposalDeclineIntro(String business) {
    return '$business is told that you declined. You can tell them why, if you like.';
  }

  @override
  String get proposalDeclineReason => 'Reason (optional)';

  @override
  String get proposalDeclineConfirm => 'Decline the proposal';

  @override
  String get proposalDeclinedToast => 'Proposal declined.';

  @override
  String proposalSignedBy(String name, String date) {
    return 'Accepted and signed by $name on $date.';
  }

  @override
  String proposalRecordedBy(String business, String date) {
    return 'Accepted on $date, recorded by $business.';
  }

  @override
  String get proposalDeclinedNote => 'You declined this proposal.';

  @override
  String proposalDeclineReasonNote(String reason) {
    return 'Your reason: $reason';
  }

  @override
  String proposalExpiredNote(String business) {
    return 'This proposal has expired. Ask $business for a new one.';
  }

  @override
  String get errorProposalChanged =>
      'This proposal changed since you opened it. It was reloaded: read it again before signing.';

  @override
  String get errorProposalExpired =>
      'This proposal has expired, so it can no longer be accepted. Ask the business for a new one.';

  @override
  String get errorProposalClosed =>
      'This proposal is no longer open: it was withdrawn, accepted or declined in the meantime.';

  @override
  String get errorDateTaken =>
      'The date is no longer available; the business has been told. Nothing was signed.';
}
