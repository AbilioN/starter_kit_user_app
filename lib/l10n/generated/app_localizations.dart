import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Starter Kit'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get commonSaved;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Please sign in again.'**
  String get errorSessionEnded;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong e-mail or password.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this e-mail already exists.'**
  String get errorEmailTaken;

  /// No description provided for @errorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not right, or it has expired.'**
  String get errorInvalidCode;

  /// No description provided for @errorEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Verify your e-mail first.'**
  String get errorEmailNotVerified;

  /// No description provided for @errorNotAClient.
  ///
  /// In en, this message translates to:
  /// **'Available once you are a client of this business.'**
  String get errorNotAClient;

  /// No description provided for @errorInvitationExpired.
  ///
  /// In en, this message translates to:
  /// **'This invitation has expired. Ask the business for a new one.'**
  String get errorInvitationExpired;

  /// No description provided for @errorInvitationUsed.
  ///
  /// In en, this message translates to:
  /// **'This invitation was already accepted by another account.'**
  String get errorInvitationUsed;

  /// No description provided for @errorContactLinked.
  ///
  /// In en, this message translates to:
  /// **'This invitation belongs to someone already linked to another account.'**
  String get errorContactLinked;

  /// No description provided for @errorAccountLinked.
  ///
  /// In en, this message translates to:
  /// **'Your account is already linked to another contact at this business.'**
  String get errorAccountLinked;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errorNotFound;

  /// No description provided for @errorInvitationNotFound.
  ///
  /// In en, this message translates to:
  /// **'This invitation does not exist. Check the code and try again.'**
  String get errorInvitationNotFound;

  /// No description provided for @errorBusinessNotFound.
  ///
  /// In en, this message translates to:
  /// **'This business is not in the directory.'**
  String get errorBusinessNotFound;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorReleased.
  ///
  /// In en, this message translates to:
  /// **'This event was released: it can be read, not changed.'**
  String get errorReleased;

  /// No description provided for @errorNotAdaptable.
  ///
  /// In en, this message translates to:
  /// **'This space cannot be rearranged.'**
  String get errorNotAdaptable;

  /// No description provided for @errorSeatTaken.
  ///
  /// In en, this message translates to:
  /// **'That seat is already taken.'**
  String get errorSeatTaken;

  /// No description provided for @errorTooManyGuests.
  ///
  /// In en, this message translates to:
  /// **'At most {max} names at a time.'**
  String errorTooManyGuests(int max);

  /// No description provided for @errorInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message of up to 2000 characters.'**
  String get errorInvalidMessage;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldEmail.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// No description provided for @fieldNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get fieldNewPassword;

  /// No description provided for @fieldCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get fieldCode;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get validationRequired;

  /// No description provided for @validationEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid e-mail address.'**
  String get validationEmail;

  /// No description provided for @validationPasswordMin.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get validationPasswordMin;

  /// No description provided for @validationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get validationCode;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One account for every business you work with.'**
  String get signInSubtitle;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @signInForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get signInForgot;

  /// No description provided for @signInCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Create one'**
  String get signInCreateAccount;

  /// No description provided for @signInWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Sign in to a workspace'**
  String get signInWorkspace;

  /// No description provided for @signInWorkspaceHint.
  ///
  /// In en, this message translates to:
  /// **'If a company gave you a workspace name and a password.'**
  String get signInWorkspaceHint;

  /// No description provided for @signInBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse businesses'**
  String get signInBrowse;

  /// No description provided for @signInInvitation.
  ///
  /// In en, this message translates to:
  /// **'I have an invitation'**
  String get signInInvitation;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccountTitle;

  /// No description provided for @createAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountButton;

  /// No description provided for @createAccountHaveOne.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get createAccountHaveOne;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your e-mail'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {email}.'**
  String verifyBody(String email);

  /// No description provided for @verifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyButton;

  /// No description provided for @verifyResend.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get verifyResend;

  /// No description provided for @verifyResent.
  ///
  /// In en, this message translates to:
  /// **'If this address has an account, a new code is on its way.'**
  String get verifyResent;

  /// No description provided for @verifyLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get verifyLater;

  /// No description provided for @verifyDone.
  ///
  /// In en, this message translates to:
  /// **'E-mail verified.'**
  String get verifyDone;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotTitle;

  /// No description provided for @forgotBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your e-mail and we will send you a code to choose a new password.'**
  String get forgotBody;

  /// No description provided for @forgotSend.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get forgotSend;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get resetTitle;

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent to {email} and your new password.'**
  String resetBody(String email);

  /// No description provided for @resetButton.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get resetButton;

  /// No description provided for @resetDone.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Sign in with the new one.'**
  String get resetDone;

  /// No description provided for @navDirectory.
  ///
  /// In en, this message translates to:
  /// **'Directory'**
  String get navDirectory;

  /// No description provided for @navMyBusinesses.
  ///
  /// In en, this message translates to:
  /// **'My businesses'**
  String get navMyBusinesses;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @directoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Businesses'**
  String get directoryTitle;

  /// No description provided for @directorySearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name or city'**
  String get directorySearch;

  /// No description provided for @directoryAllKinds.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get directoryAllKinds;

  /// No description provided for @directoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No business matches.'**
  String get directoryEmpty;

  /// No description provided for @kindWeddings.
  ///
  /// In en, this message translates to:
  /// **'Weddings'**
  String get kindWeddings;

  /// No description provided for @kindCorporateEvents.
  ///
  /// In en, this message translates to:
  /// **'Corporate events'**
  String get kindCorporateEvents;

  /// No description provided for @kindConcerts.
  ///
  /// In en, this message translates to:
  /// **'Concerts'**
  String get kindConcerts;

  /// No description provided for @kindVenues.
  ///
  /// In en, this message translates to:
  /// **'Venues'**
  String get kindVenues;

  /// No description provided for @kindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get kindOther;

  /// No description provided for @businessSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send a message'**
  String get businessSendMessage;

  /// No description provided for @businessMessageField.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get businessMessageField;

  /// No description provided for @businessMessageHint.
  ///
  /// In en, this message translates to:
  /// **'What are you planning? Dates, number of guests…'**
  String get businessMessageHint;

  /// No description provided for @businessPhoneField.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get businessPhoneField;

  /// No description provided for @businessSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get businessSend;

  /// No description provided for @businessSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent. The business will get back to you.'**
  String get businessSent;

  /// No description provided for @businessVerifyFirst.
  ///
  /// In en, this message translates to:
  /// **'Verify your e-mail to send a message.'**
  String get businessVerifyFirst;

  /// No description provided for @businessVerifyNow.
  ///
  /// In en, this message translates to:
  /// **'Verify now'**
  String get businessVerifyNow;

  /// No description provided for @businessSignInToMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to send this business a message.'**
  String get businessSignInToMessage;

  /// No description provided for @businessOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get businessOpen;

  /// No description provided for @myBusinessesTitle.
  ///
  /// In en, this message translates to:
  /// **'My businesses'**
  String get myBusinessesTitle;

  /// No description provided for @myBusinessesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You are not linked to any business yet. Find one in the directory, or accept an invitation.'**
  String get myBusinessesEmpty;

  /// No description provided for @levelInterested.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get levelInterested;

  /// No description provided for @levelClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get levelClient;

  /// No description provided for @levelEnded.
  ///
  /// In en, this message translates to:
  /// **'Access ended'**
  String get levelEnded;

  /// No description provided for @levelUnknown.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get levelUnknown;

  /// No description provided for @invitationTitle.
  ///
  /// In en, this message translates to:
  /// **'I have an invitation'**
  String get invitationTitle;

  /// No description provided for @invitationPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the code from the invitation e-mail.'**
  String get invitationPasteHint;

  /// No description provided for @invitationField.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get invitationField;

  /// No description provided for @invitationFind.
  ///
  /// In en, this message translates to:
  /// **'Find the invitation'**
  String get invitationFind;

  /// No description provided for @invitationFrom.
  ///
  /// In en, this message translates to:
  /// **'{business} invited you'**
  String invitationFrom(String business);

  /// No description provided for @invitationSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {email}'**
  String invitationSentTo(String email);

  /// No description provided for @invitationAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get invitationAccept;

  /// No description provided for @invitationAccepted.
  ///
  /// In en, this message translates to:
  /// **'Invitation accepted.'**
  String get invitationAccepted;

  /// No description provided for @invitationExpired.
  ///
  /// In en, this message translates to:
  /// **'This invitation has expired.'**
  String get invitationExpired;

  /// No description provided for @invitationAlreadyAccepted.
  ///
  /// In en, this message translates to:
  /// **'This invitation was already accepted.'**
  String get invitationAlreadyAccepted;

  /// No description provided for @invitationSignInFirst.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account to accept it.'**
  String get invitationSignInFirst;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountVerified.
  ///
  /// In en, this message translates to:
  /// **'E-mail verified'**
  String get accountVerified;

  /// No description provided for @accountNotVerified.
  ///
  /// In en, this message translates to:
  /// **'E-mail not verified'**
  String get accountNotVerified;

  /// No description provided for @accountVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify e-mail'**
  String get accountVerify;

  /// No description provided for @accountLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get accountLanguage;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @portalEventsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No events yet.'**
  String get portalEventsEmpty;

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsTitle;

  /// No description provided for @eventUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled event'**
  String get eventUntitled;

  /// No description provided for @eventStateHeld.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get eventStateHeld;

  /// No description provided for @eventStateConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get eventStateConfirmed;

  /// No description provided for @eventStateReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get eventStateReleased;

  /// No description provided for @eventHeldUntil.
  ///
  /// In en, this message translates to:
  /// **'Held until {date}'**
  String eventHeldUntil(String date);

  /// No description provided for @eventSeatedOf.
  ///
  /// In en, this message translates to:
  /// **'{seated}/{guests} seated'**
  String eventSeatedOf(int seated, int guests);

  /// No description provided for @eventCapacity.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat} other{{count} seats}}'**
  String eventCapacity(int count);

  /// No description provided for @eventTabPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get eventTabPlan;

  /// No description provided for @eventTabGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get eventTabGuests;

  /// No description provided for @eventTabSeating.
  ///
  /// In en, this message translates to:
  /// **'Seating'**
  String get eventTabSeating;

  /// No description provided for @eventNoPlan.
  ///
  /// In en, this message translates to:
  /// **'This event has no floor plan.'**
  String get eventNoPlan;

  /// No description provided for @eventReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This event can be read, not changed.'**
  String get eventReadOnly;

  /// No description provided for @planEditHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a piece of furniture to select it, then drag it to move it.'**
  String get planEditHint;

  /// No description provided for @planAdd.
  ///
  /// In en, this message translates to:
  /// **'Add furniture'**
  String get planAdd;

  /// No description provided for @planRotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate left'**
  String get planRotateLeft;

  /// No description provided for @planRotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate right'**
  String get planRotateRight;

  /// No description provided for @planRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get planRemove;

  /// No description provided for @planSave.
  ///
  /// In en, this message translates to:
  /// **'Save plan'**
  String get planSave;

  /// No description provided for @planDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get planDiscard;

  /// No description provided for @planSaved.
  ///
  /// In en, this message translates to:
  /// **'Plan saved.'**
  String get planSaved;

  /// No description provided for @planUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get planUnsaved;

  /// No description provided for @planPaletteEmpty.
  ///
  /// In en, this message translates to:
  /// **'This business has no furniture to add.'**
  String get planPaletteEmpty;

  /// No description provided for @planSoldSeat.
  ///
  /// In en, this message translates to:
  /// **'This change removes sold seats ({seats}). Ask the business to move those sales first.'**
  String planSoldSeat(String seats);

  /// No description provided for @planUnseatTitle.
  ///
  /// In en, this message translates to:
  /// **'Guests lose their seats'**
  String get planUnseatTitle;

  /// No description provided for @planUnseatBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One guest sits on a seat this change removes.} other{{count} guests sit on seats this change removes.}}'**
  String planUnseatBody(int count);

  /// No description provided for @planUnseatKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get planUnseatKeep;

  /// No description provided for @planUnseatConfirm.
  ///
  /// In en, this message translates to:
  /// **'Save and unseat them'**
  String get planUnseatConfirm;

  /// No description provided for @planUnseatKept.
  ///
  /// In en, this message translates to:
  /// **'Not saved: no guest was unseated.'**
  String get planUnseatKept;

  /// No description provided for @planConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'The plan changed'**
  String get planConflictTitle;

  /// No description provided for @planConflictBody.
  ///
  /// In en, this message translates to:
  /// **'Someone saved this plan while you were editing. Reload to see their version; your changes here will be lost.'**
  String get planConflictBody;

  /// No description provided for @planConflictBodyBy.
  ///
  /// In en, this message translates to:
  /// **'{name} saved this plan while you were editing. Reload to see their version; your changes here will be lost.'**
  String planConflictBodyBy(String name);

  /// No description provided for @planReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get planReload;

  /// No description provided for @categoryTable.
  ///
  /// In en, this message translates to:
  /// **'Tables'**
  String get categoryTable;

  /// No description provided for @categoryRow.
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get categoryRow;

  /// No description provided for @categorySeating.
  ///
  /// In en, this message translates to:
  /// **'Seating'**
  String get categorySeating;

  /// No description provided for @categoryShape.
  ///
  /// In en, this message translates to:
  /// **'Shapes'**
  String get categoryShape;

  /// No description provided for @categoryStructure.
  ///
  /// In en, this message translates to:
  /// **'Structure'**
  String get categoryStructure;

  /// No description provided for @categoryZone.
  ///
  /// In en, this message translates to:
  /// **'Zones'**
  String get categoryZone;

  /// No description provided for @categoryService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get categoryService;

  /// No description provided for @categoryDecor.
  ///
  /// In en, this message translates to:
  /// **'Decor'**
  String get categoryDecor;

  /// No description provided for @categoryMarker.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get categoryMarker;

  /// No description provided for @categoryAnnotation.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get categoryAnnotation;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @seatFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get seatFree;

  /// No description provided for @seatMine.
  ///
  /// In en, this message translates to:
  /// **'My guest'**
  String get seatMine;

  /// No description provided for @seatTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get seatTaken;

  /// No description provided for @seatLabel.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat}'**
  String seatLabel(String seat);

  /// No description provided for @seatTakenBody.
  ///
  /// In en, this message translates to:
  /// **'This seat is taken.'**
  String get seatTakenBody;

  /// No description provided for @seatChooseGuest.
  ///
  /// In en, this message translates to:
  /// **'Who sits here?'**
  String get seatChooseGuest;

  /// No description provided for @seatEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty the seat'**
  String get seatEmpty;

  /// No description provided for @seatSeated.
  ///
  /// In en, this message translates to:
  /// **'Guest seated.'**
  String get seatSeated;

  /// No description provided for @seatEmptied.
  ///
  /// In en, this message translates to:
  /// **'Seat emptied.'**
  String get seatEmptied;

  /// No description provided for @seatSeatedAt.
  ///
  /// In en, this message translates to:
  /// **'{name} sits at {seat}.'**
  String seatSeatedAt(String name, String seat);

  /// No description provided for @seatNotSeated.
  ///
  /// In en, this message translates to:
  /// **'Not seated'**
  String get seatNotSeated;

  /// No description provided for @seatAction.
  ///
  /// In en, this message translates to:
  /// **'Seat…'**
  String get seatAction;

  /// No description provided for @seatUnseat.
  ///
  /// In en, this message translates to:
  /// **'Unseat'**
  String get seatUnseat;

  /// No description provided for @seatTitle.
  ///
  /// In en, this message translates to:
  /// **'Seat {name}'**
  String seatTitle(String name);

  /// No description provided for @seatLabelField.
  ///
  /// In en, this message translates to:
  /// **'Seat label'**
  String get seatLabelField;

  /// No description provided for @seatLabelHint.
  ///
  /// In en, this message translates to:
  /// **'As the plan prints it: C12 in a row, 7 · 4 at table 7.'**
  String get seatLabelHint;

  /// No description provided for @seatUnknown.
  ///
  /// In en, this message translates to:
  /// **'No seat is labelled {labels}.'**
  String seatUnknown(String labels);

  /// No description provided for @seatAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Several seats answer to {labels}. Ask the business to label them differently.'**
  String seatAmbiguous(String labels);

  /// No description provided for @seatLabelTaken.
  ///
  /// In en, this message translates to:
  /// **'{labels} is taken.'**
  String seatLabelTaken(String labels);

  /// No description provided for @seatOneSeat.
  ///
  /// In en, this message translates to:
  /// **'Type the label of one seat.'**
  String get seatOneSeat;

  /// No description provided for @seatingNoGuests.
  ///
  /// In en, this message translates to:
  /// **'Add guests first, in the Guests tab.'**
  String get seatingNoGuests;

  /// No description provided for @seatingHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a seat to choose who sits there.'**
  String get seatingHint;

  /// No description provided for @guestsCounter.
  ///
  /// In en, this message translates to:
  /// **'{guests} guests · {seated} seated'**
  String guestsCounter(int guests, int seated);

  /// No description provided for @guestsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add guest'**
  String get guestsAdd;

  /// No description provided for @guestsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit guest'**
  String get guestsEdit;

  /// No description provided for @guestsPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste a list'**
  String get guestsPaste;

  /// No description provided for @guestsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search a guest or a group'**
  String get guestsSearch;

  /// No description provided for @guestsNone.
  ///
  /// In en, this message translates to:
  /// **'No guests yet.'**
  String get guestsNone;

  /// No description provided for @guestsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No guest matches.'**
  String get guestsNoMatch;

  /// No description provided for @guestName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get guestName;

  /// No description provided for @guestGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get guestGroup;

  /// No description provided for @guestGroupHint.
  ///
  /// In en, this message translates to:
  /// **'A family or a party, to seat them together.'**
  String get guestGroupHint;

  /// No description provided for @guestTags.
  ///
  /// In en, this message translates to:
  /// **'Needs'**
  String get guestTags;

  /// No description provided for @guestAllergy.
  ///
  /// In en, this message translates to:
  /// **'Allergies and diet'**
  String get guestAllergy;

  /// No description provided for @guestRsvp.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get guestRsvp;

  /// No description provided for @guestsPasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste a guest list'**
  String get guestsPasteTitle;

  /// No description provided for @guestsPasteField.
  ///
  /// In en, this message translates to:
  /// **'Names'**
  String get guestsPasteField;

  /// No description provided for @guestsPasteHint.
  ///
  /// In en, this message translates to:
  /// **'One name per line.'**
  String get guestsPasteHint;

  /// No description provided for @guestsPasteGroup.
  ///
  /// In en, this message translates to:
  /// **'Group for all of them (optional)'**
  String get guestsPasteGroup;

  /// No description provided for @guestsPasteCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 name} other{{count} names}}'**
  String guestsPasteCount(int count);

  /// No description provided for @guestsPasteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add guests'**
  String get guestsPasteAdd;

  /// No description provided for @guestsAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 guest added.} other{{count} guests added.}}'**
  String guestsAdded(int count);

  /// No description provided for @guestRemoved.
  ///
  /// In en, this message translates to:
  /// **'Guest removed.'**
  String get guestRemoved;

  /// No description provided for @guestDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this guest?'**
  String get guestDeleteTitle;

  /// No description provided for @guestDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{name} leaves the guest list, and their seat is freed.'**
  String guestDeleteBody(String name);

  /// No description provided for @tagChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get tagChild;

  /// No description provided for @tagVegetarian.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get tagVegetarian;

  /// No description provided for @tagVegan.
  ///
  /// In en, this message translates to:
  /// **'Vegan'**
  String get tagVegan;

  /// No description provided for @tagAccessibleSeat.
  ///
  /// In en, this message translates to:
  /// **'Accessible seat'**
  String get tagAccessibleSeat;

  /// No description provided for @tagHighChair.
  ///
  /// In en, this message translates to:
  /// **'High chair'**
  String get tagHighChair;

  /// No description provided for @rsvpPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting reply'**
  String get rsvpPending;

  /// No description provided for @rsvpYes.
  ///
  /// In en, this message translates to:
  /// **'Attending'**
  String get rsvpYes;

  /// No description provided for @rsvpNo.
  ///
  /// In en, this message translates to:
  /// **'Not attending'**
  String get rsvpNo;

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get homeWelcome;

  /// No description provided for @homeWelcomeTo.
  ///
  /// In en, this message translates to:
  /// **'Welcome to {workspace}!'**
  String homeWelcomeTo(String workspace);

  /// No description provided for @homeChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose where to start.'**
  String get homeChoose;

  /// No description provided for @homeOpenChats.
  ///
  /// In en, this message translates to:
  /// **'Open chats'**
  String get homeOpenChats;

  /// No description provided for @homeGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Group chat'**
  String get homeGroupChat;

  /// No description provided for @homeJoinChat.
  ///
  /// In en, this message translates to:
  /// **'Join a chat'**
  String get homeJoinChat;

  /// No description provided for @homeChatId.
  ///
  /// In en, this message translates to:
  /// **'Chat ID (optional)'**
  String get homeChatId;

  /// No description provided for @homeChatIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 550e8400-e29b-41d4-a716-446655440000 (leave empty to start a new one)'**
  String get homeChatIdHint;

  /// No description provided for @homeOtherUserId.
  ///
  /// In en, this message translates to:
  /// **'Other user\'s ID (when there is no chat ID)'**
  String get homeOtherUserId;

  /// No description provided for @homeOtherUserIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1, 2, 3…'**
  String get homeOtherUserIdHint;

  /// No description provided for @homeOtherUserType.
  ///
  /// In en, this message translates to:
  /// **'Other user\'s type'**
  String get homeOtherUserType;

  /// No description provided for @homeOtherUserTypeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. admin, user'**
  String get homeOtherUserTypeHint;

  /// No description provided for @homeJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get homeJoin;

  /// No description provided for @homeProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get homeProfile;

  /// No description provided for @homeSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get homeSignOut;

  /// No description provided for @homeSignOutError.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out: {error}'**
  String homeSignOutError(String error);

  /// No description provided for @eventTabMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get eventTabMenu;

  /// No description provided for @menuStateDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get menuStateDraft;

  /// No description provided for @menuStateSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get menuStateSubmitted;

  /// No description provided for @menuStateApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get menuStateApproved;

  /// No description provided for @menuChangeUntil.
  ///
  /// In en, this message translates to:
  /// **'You can change it until {date}.'**
  String menuChangeUntil(String date);

  /// No description provided for @menuClosedOn.
  ///
  /// In en, this message translates to:
  /// **'Closed on {date}.'**
  String menuClosedOn(String date);

  /// No description provided for @menuIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a menu and its dishes. Save as you go, and send it to {business} when it is ready.'**
  String menuIntro(String business);

  /// No description provided for @menuWaiting.
  ///
  /// In en, this message translates to:
  /// **'Sent to {business}, waiting for approval. If you change it, you will need to send it again.'**
  String menuWaiting(String business);

  /// No description provided for @menuApproved.
  ///
  /// In en, this message translates to:
  /// **'This menu was approved by {business}. To change it, contact them.'**
  String menuApproved(String business);

  /// No description provided for @menuDeadlinePassed.
  ///
  /// In en, this message translates to:
  /// **'The deadline has passed. To change the menu, contact {business}.'**
  String menuDeadlinePassed(String business);

  /// No description provided for @menuReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This event was released: its menu can be read, not changed.'**
  String get menuReadOnly;

  /// No description provided for @menuNoneOffered.
  ///
  /// In en, this message translates to:
  /// **'No menu has been offered for this event yet.'**
  String get menuNoneOffered;

  /// No description provided for @menuChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your menu'**
  String get menuChooseTitle;

  /// No description provided for @menuChildrenTitle.
  ///
  /// In en, this message translates to:
  /// **'Children\'s menu'**
  String get menuChildrenTitle;

  /// No description provided for @menuChildrenHint.
  ///
  /// In en, this message translates to:
  /// **'Guests tagged as children eat the children\'s menu when you choose one.'**
  String get menuChildrenHint;

  /// No description provided for @menuNoChildMenu.
  ///
  /// In en, this message translates to:
  /// **'No children\'s menu'**
  String get menuNoChildMenu;

  /// No description provided for @menuNoChildMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Children eat the adult menu.'**
  String get menuNoChildMenuHint;

  /// No description provided for @menuPricePerPerson.
  ///
  /// In en, this message translates to:
  /// **'{price} per person'**
  String menuPricePerPerson(String price);

  /// No description provided for @menuChosen.
  ///
  /// In en, this message translates to:
  /// **'Chosen'**
  String get menuChosen;

  /// No description provided for @menuChooseExactly.
  ///
  /// In en, this message translates to:
  /// **'Choose {count}'**
  String menuChooseExactly(int count);

  /// No description provided for @menuChooseUpTo.
  ///
  /// In en, this message translates to:
  /// **'Choose up to {max}'**
  String menuChooseUpTo(int max);

  /// No description provided for @menuChooseRange.
  ///
  /// In en, this message translates to:
  /// **'Choose {min} to {max}'**
  String menuChooseRange(int min, int max);

  /// No description provided for @menuPerGuestHint.
  ///
  /// In en, this message translates to:
  /// **'Each guest gets one of the dishes you pick. We suggest one from their needs, and you can change it in the Guests tab.'**
  String get menuPerGuestHint;

  /// No description provided for @menuServedToAll.
  ///
  /// In en, this message translates to:
  /// **'Everything you pick is served to everyone.'**
  String get menuServedToAll;

  /// No description provided for @menuExtraPrice.
  ///
  /// In en, this message translates to:
  /// **'+{price} per person'**
  String menuExtraPrice(String price);

  /// No description provided for @menuContains.
  ///
  /// In en, this message translates to:
  /// **'Contains: {allergens}'**
  String menuContains(String allergens);

  /// No description provided for @menuGroupTooFew.
  ///
  /// In en, this message translates to:
  /// **'Choose at least {min}.'**
  String menuGroupTooFew(int min);

  /// No description provided for @menuGroupTooMany.
  ///
  /// In en, this message translates to:
  /// **'Choose at most {max}.'**
  String menuGroupTooMany(int max);

  /// No description provided for @menuGroupInvalid.
  ///
  /// In en, this message translates to:
  /// **'Something chosen here is no longer offered. Check this course.'**
  String get menuGroupInvalid;

  /// No description provided for @menuMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose a menu first.'**
  String get menuMissing;

  /// No description provided for @menuChildInvalid.
  ///
  /// In en, this message translates to:
  /// **'That children\'s menu is no longer offered. Choose another.'**
  String get menuChildInvalid;

  /// No description provided for @menuSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get menuSaveDraft;

  /// No description provided for @menuSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to {business}'**
  String menuSendTo(String business);

  /// No description provided for @menuUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get menuUnsaved;

  /// No description provided for @menuDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get menuDiscard;

  /// No description provided for @menuSaved.
  ///
  /// In en, this message translates to:
  /// **'Menu saved as a draft.'**
  String get menuSaved;

  /// No description provided for @menuSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Menu sent to {business}.'**
  String menuSubmitted(String business);

  /// No description provided for @menuIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The menu is not complete yet: see what is marked in red.'**
  String get menuIncomplete;

  /// No description provided for @menuConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'The menu changed'**
  String get menuConflictTitle;

  /// No description provided for @menuConflictBody.
  ///
  /// In en, this message translates to:
  /// **'Someone saved this menu while you were changing it. It was reloaded: check it and make your changes again.'**
  String get menuConflictBody;

  /// No description provided for @menuTotalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get menuTotalsTitle;

  /// No description provided for @menuAdultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 adult} other{{count} adults}}'**
  String menuAdultsCount(int count);

  /// No description provided for @menuChildrenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 child} other{{count} children}}'**
  String menuChildrenCount(int count);

  /// No description provided for @menuTotalsWho.
  ///
  /// In en, this message translates to:
  /// **'Counted: guests attending or yet to reply.'**
  String get menuTotalsWho;

  /// No description provided for @menuPlates.
  ///
  /// In en, this message translates to:
  /// **'Plates per dish'**
  String get menuPlates;

  /// No description provided for @menuEstimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total'**
  String get menuEstimatedTotal;

  /// No description provided for @menuEstimateNote.
  ///
  /// In en, this message translates to:
  /// **'An estimate only: not a quote or an invoice.'**
  String get menuEstimateNote;

  /// No description provided for @menuTotalsAfterSave.
  ///
  /// In en, this message translates to:
  /// **'The totals update when you save.'**
  String get menuTotalsAfterSave;

  /// No description provided for @menuDishSaved.
  ///
  /// In en, this message translates to:
  /// **'Dish saved.'**
  String get menuDishSaved;

  /// No description provided for @tagGlutenFree.
  ///
  /// In en, this message translates to:
  /// **'Gluten-free'**
  String get tagGlutenFree;

  /// No description provided for @tagLactoseFree.
  ///
  /// In en, this message translates to:
  /// **'Lactose-free'**
  String get tagLactoseFree;

  /// No description provided for @allergenGluten.
  ///
  /// In en, this message translates to:
  /// **'Gluten'**
  String get allergenGluten;

  /// No description provided for @allergenCrustaceans.
  ///
  /// In en, this message translates to:
  /// **'Crustaceans'**
  String get allergenCrustaceans;

  /// No description provided for @allergenEggs.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get allergenEggs;

  /// No description provided for @allergenFish.
  ///
  /// In en, this message translates to:
  /// **'Fish'**
  String get allergenFish;

  /// No description provided for @allergenPeanuts.
  ///
  /// In en, this message translates to:
  /// **'Peanuts'**
  String get allergenPeanuts;

  /// No description provided for @allergenSoy.
  ///
  /// In en, this message translates to:
  /// **'Soy'**
  String get allergenSoy;

  /// No description provided for @allergenMilk.
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get allergenMilk;

  /// No description provided for @allergenNuts.
  ///
  /// In en, this message translates to:
  /// **'Nuts'**
  String get allergenNuts;

  /// No description provided for @allergenCelery.
  ///
  /// In en, this message translates to:
  /// **'Celery'**
  String get allergenCelery;

  /// No description provided for @allergenMustard.
  ///
  /// In en, this message translates to:
  /// **'Mustard'**
  String get allergenMustard;

  /// No description provided for @allergenSesame.
  ///
  /// In en, this message translates to:
  /// **'Sesame'**
  String get allergenSesame;

  /// No description provided for @allergenSulphites.
  ///
  /// In en, this message translates to:
  /// **'Sulphites'**
  String get allergenSulphites;

  /// No description provided for @allergenLupin.
  ///
  /// In en, this message translates to:
  /// **'Lupin'**
  String get allergenLupin;

  /// No description provided for @allergenMolluscs.
  ///
  /// In en, this message translates to:
  /// **'Molluscs'**
  String get allergenMolluscs;

  /// No description provided for @dishSuggested.
  ///
  /// In en, this message translates to:
  /// **'suggested'**
  String get dishSuggested;

  /// No description provided for @dishLine.
  ///
  /// In en, this message translates to:
  /// **'{course}: {dish}'**
  String dishLine(String course, String dish);

  /// No description provided for @dishChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s dish'**
  String dishChooseTitle(String name);

  /// No description provided for @dishUseSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Use the suggestion'**
  String get dishUseSuggestion;

  /// No description provided for @dishUseSuggestionHint.
  ///
  /// In en, this message translates to:
  /// **'Chosen from the guest\'s needs.'**
  String get dishUseSuggestionHint;

  /// No description provided for @errorMenuLocked.
  ///
  /// In en, this message translates to:
  /// **'The menu can no longer be changed: it was approved, or its deadline passed.'**
  String get errorMenuLocked;

  /// No description provided for @errorModuleOff.
  ///
  /// In en, this message translates to:
  /// **'This is no longer available for this event.'**
  String get errorModuleOff;

  /// No description provided for @errorMenuIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The menu is not complete yet.'**
  String get errorMenuIncomplete;

  /// No description provided for @errorVersionConflict.
  ///
  /// In en, this message translates to:
  /// **'Someone changed this in the meantime. It was reloaded.'**
  String get errorVersionConflict;

  /// No description provided for @eventNothingHere.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to see on this event yet.'**
  String get eventNothingHere;

  /// No description provided for @menuRetired.
  ///
  /// In en, this message translates to:
  /// **'No longer offered'**
  String get menuRetired;

  /// No description provided for @menuChosenRetired.
  ///
  /// In en, this message translates to:
  /// **'The menu chosen is no longer offered. Choose another.'**
  String get menuChosenRetired;

  /// No description provided for @dishPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos of {name}'**
  String dishPhotos(String name);

  /// No description provided for @dishPhotoPosition.
  ///
  /// In en, this message translates to:
  /// **'{index} of {count}'**
  String dishPhotoPosition(int index, int count);

  /// No description provided for @dishPhotoPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous photo'**
  String get dishPhotoPrevious;

  /// No description provided for @dishPhotoNext.
  ///
  /// In en, this message translates to:
  /// **'Next photo'**
  String get dishPhotoNext;

  /// No description provided for @eventTabPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get eventTabPayments;

  /// No description provided for @paymentsSimulatedBanner.
  ///
  /// In en, this message translates to:
  /// **'Payments here are simulated: no money is charged.'**
  String get paymentsSimulatedBanner;

  /// No description provided for @paymentsNone.
  ///
  /// In en, this message translates to:
  /// **'{business} has not added any charge for this event yet.'**
  String paymentsNone(String business);

  /// No description provided for @paymentsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get paymentsTotal;

  /// No description provided for @paymentsPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paymentsPaid;

  /// No description provided for @paymentsOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get paymentsOutstanding;

  /// No description provided for @paymentsOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get paymentsOverdue;

  /// No description provided for @chargeDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String chargeDue(String date);

  /// No description provided for @chargeNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get chargeNoDueDate;

  /// No description provided for @chargeStatePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get chargeStatePending;

  /// No description provided for @chargeStatePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get chargeStatePaid;

  /// No description provided for @chargeStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get chargeStateCancelled;

  /// No description provided for @chargePaidSimulated.
  ///
  /// In en, this message translates to:
  /// **'Paid on {date} (simulated)'**
  String chargePaidSimulated(String date);

  /// No description provided for @chargePaidManual.
  ///
  /// In en, this message translates to:
  /// **'Marked as paid by {business} on {date}'**
  String chargePaidManual(String business, String date);

  /// No description provided for @chargeReference.
  ///
  /// In en, this message translates to:
  /// **'Reference {reference}'**
  String chargeReference(String reference);

  /// No description provided for @chargePay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get chargePay;

  /// No description provided for @payDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay this charge'**
  String get payDialogTitle;

  /// No description provided for @paySimulatedLine.
  ///
  /// In en, this message translates to:
  /// **'Simulated payment: no money moves.'**
  String get paySimulatedLine;

  /// No description provided for @paySimulateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Simulate a successful payment'**
  String get paySimulateSuccess;

  /// No description provided for @paySimulateDecline.
  ///
  /// In en, this message translates to:
  /// **'Simulate a declined payment'**
  String get paySimulateDecline;

  /// No description provided for @payResultSucceeded.
  ///
  /// In en, this message translates to:
  /// **'The simulated payment went through, and the charge is marked as paid.'**
  String get payResultSucceeded;

  /// No description provided for @payDeclined.
  ///
  /// In en, this message translates to:
  /// **'The simulated payment was declined. Nothing was charged and the charge is still pending.'**
  String get payDeclined;

  /// No description provided for @paySucceeded.
  ///
  /// In en, this message translates to:
  /// **'Payment simulated. Reference {reference}.'**
  String paySucceeded(String reference);

  /// No description provided for @errorChargeClosed.
  ///
  /// In en, this message translates to:
  /// **'This charge is no longer open: it was paid or cancelled in the meantime.'**
  String get errorChargeClosed;

  /// No description provided for @errorPaymentsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Payments are not available right now.'**
  String get errorPaymentsUnavailable;

  /// No description provided for @homeNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get homeNothingYet;

  /// No description provided for @prospectIntro.
  ///
  /// In en, this message translates to:
  /// **'Here you can read and answer the proposals {business} sends you. Once you accept one, your event appears here too.'**
  String prospectIntro(String business);

  /// No description provided for @levelProspect.
  ///
  /// In en, this message translates to:
  /// **'Read and answer the proposals {business} sends you.'**
  String levelProspect(String business);

  /// No description provided for @proposalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Proposals'**
  String get proposalsTitle;

  /// No description provided for @proposalsNone.
  ///
  /// In en, this message translates to:
  /// **'{business} has not sent you a proposal yet.'**
  String proposalsNone(String business);

  /// No description provided for @proposalStateSent.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get proposalStateSent;

  /// No description provided for @proposalStateAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get proposalStateAccepted;

  /// No description provided for @proposalStateDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get proposalStateDeclined;

  /// No description provided for @proposalStateExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get proposalStateExpired;

  /// No description provided for @proposalNumber.
  ///
  /// In en, this message translates to:
  /// **'{number} · version {version}'**
  String proposalNumber(String number, int version);

  /// No description provided for @proposalValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String proposalValidUntil(String date);

  /// No description provided for @proposalAcceptedOn.
  ///
  /// In en, this message translates to:
  /// **'Accepted on {date}'**
  String proposalAcceptedOn(String date);

  /// No description provided for @proposalMissing.
  ///
  /// In en, this message translates to:
  /// **'This proposal is no longer available. {business} may have replaced it with a new version.'**
  String proposalMissing(String business);

  /// No description provided for @proposalAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Read the proposal and its terms, then accept and sign it, or decline it.'**
  String get proposalAnswerHint;

  /// No description provided for @proposalEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Your event'**
  String get proposalEventTitle;

  /// No description provided for @proposalGuests.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 guest (estimate)} other{{count} guests (estimate)}}'**
  String proposalGuests(int count);

  /// No description provided for @proposalLinesTitle.
  ///
  /// In en, this message translates to:
  /// **'What is included'**
  String get proposalLinesTitle;

  /// No description provided for @proposalLineQuantity.
  ///
  /// In en, this message translates to:
  /// **'{quantity} × {price}'**
  String proposalLineQuantity(String quantity, String price);

  /// No description provided for @proposalSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get proposalSubtotal;

  /// No description provided for @proposalDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get proposalDiscount;

  /// No description provided for @proposalTax.
  ///
  /// In en, this message translates to:
  /// **'Tax ({rate}%)'**
  String proposalTax(String rate);

  /// No description provided for @proposalTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get proposalTotal;

  /// No description provided for @proposalScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment schedule'**
  String get proposalScheduleTitle;

  /// No description provided for @proposalTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions'**
  String get proposalTermsTitle;

  /// No description provided for @proposalOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'Open the PDF'**
  String get proposalOpenPdf;

  /// No description provided for @proposalOpenSignedPdf.
  ///
  /// In en, this message translates to:
  /// **'Open the signed copy'**
  String get proposalOpenSignedPdf;

  /// No description provided for @proposalPdfNotOpened.
  ///
  /// In en, this message translates to:
  /// **'The PDF was downloaded, but nothing on this device could open it.'**
  String get proposalPdfNotOpened;

  /// No description provided for @proposalAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept and sign'**
  String get proposalAccept;

  /// No description provided for @proposalDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get proposalDecline;

  /// No description provided for @proposalAcceptIntro.
  ///
  /// In en, this message translates to:
  /// **'By signing, you accept this proposal and its terms. {business} keeps a record of your name, the date and time, and the document you were shown.'**
  String proposalAcceptIntro(String business);

  /// No description provided for @proposalSignerName.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get proposalSignerName;

  /// No description provided for @proposalAgree.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept this proposal and its terms'**
  String get proposalAgree;

  /// No description provided for @proposalFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Document fingerprint (SHA-256): {hash}'**
  String proposalFingerprint(String hash);

  /// No description provided for @proposalNoDocument.
  ///
  /// In en, this message translates to:
  /// **'The document is not ready yet. Try again in a moment.'**
  String get proposalNoDocument;

  /// No description provided for @proposalAcceptedToast.
  ///
  /// In en, this message translates to:
  /// **'Proposal accepted and signed.'**
  String get proposalAcceptedToast;

  /// No description provided for @proposalNowClient.
  ///
  /// In en, this message translates to:
  /// **'You are now a client of {business}. Your event is in your portal.'**
  String proposalNowClient(String business);

  /// No description provided for @proposalGoToPortal.
  ///
  /// In en, this message translates to:
  /// **'Go to your portal'**
  String get proposalGoToPortal;

  /// No description provided for @proposalDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline this proposal'**
  String get proposalDeclineTitle;

  /// No description provided for @proposalDeclineIntro.
  ///
  /// In en, this message translates to:
  /// **'{business} is told that you declined. You can tell them why, if you like.'**
  String proposalDeclineIntro(String business);

  /// No description provided for @proposalDeclineReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get proposalDeclineReason;

  /// No description provided for @proposalDeclineConfirm.
  ///
  /// In en, this message translates to:
  /// **'Decline the proposal'**
  String get proposalDeclineConfirm;

  /// No description provided for @proposalDeclinedToast.
  ///
  /// In en, this message translates to:
  /// **'Proposal declined.'**
  String get proposalDeclinedToast;

  /// No description provided for @proposalSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Accepted and signed by {name} on {date}.'**
  String proposalSignedBy(String name, String date);

  /// No description provided for @proposalRecordedBy.
  ///
  /// In en, this message translates to:
  /// **'Accepted on {date}, recorded by {business}.'**
  String proposalRecordedBy(String business, String date);

  /// No description provided for @proposalDeclinedNote.
  ///
  /// In en, this message translates to:
  /// **'You declined this proposal.'**
  String get proposalDeclinedNote;

  /// No description provided for @proposalDeclineReasonNote.
  ///
  /// In en, this message translates to:
  /// **'Your reason: {reason}'**
  String proposalDeclineReasonNote(String reason);

  /// No description provided for @proposalExpiredNote.
  ///
  /// In en, this message translates to:
  /// **'This proposal has expired. Ask {business} for a new one.'**
  String proposalExpiredNote(String business);

  /// No description provided for @errorProposalChanged.
  ///
  /// In en, this message translates to:
  /// **'This proposal changed since you opened it. It was reloaded: read it again before signing.'**
  String get errorProposalChanged;

  /// No description provided for @errorProposalExpired.
  ///
  /// In en, this message translates to:
  /// **'This proposal has expired, so it can no longer be accepted. Ask the business for a new one.'**
  String get errorProposalExpired;

  /// No description provided for @errorProposalClosed.
  ///
  /// In en, this message translates to:
  /// **'This proposal is no longer open: it was withdrawn, accepted or declined in the meantime.'**
  String get errorProposalClosed;

  /// No description provided for @errorDateTaken.
  ///
  /// In en, this message translates to:
  /// **'The date is no longer available; the business has been told. Nothing was signed.'**
  String get errorDateTaken;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
