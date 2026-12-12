// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Starter Kit';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonSaved => 'Enregistré.';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonBack => 'Retour';

  @override
  String get pageNotFound => 'Page introuvable';

  @override
  String get errorGeneric => 'Une erreur s\'est produite. Réessayez.';

  @override
  String get errorNetwork =>
      'Impossible de joindre le serveur. Vérifiez votre connexion et réessayez.';

  @override
  String get errorSessionEnded => 'Votre session a pris fin. Reconnectez-vous.';

  @override
  String get errorInvalidCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get errorEmailTaken => 'Un compte existe déjà avec cet e-mail.';

  @override
  String get errorInvalidCode => 'Ce code n\'est pas bon, ou il a expiré.';

  @override
  String get errorEmailNotVerified => 'Vérifiez d\'abord votre e-mail.';

  @override
  String get errorNotAClient =>
      'Disponible une fois que vous êtes client de cette entreprise.';

  @override
  String get errorInvitationExpired =>
      'Cette invitation a expiré. Demandez-en une nouvelle à l\'entreprise.';

  @override
  String get errorInvitationUsed =>
      'Cette invitation a déjà été acceptée par un autre compte.';

  @override
  String get errorContactLinked =>
      'Cette invitation appartient à quelqu\'un déjà lié à un autre compte.';

  @override
  String get errorAccountLinked =>
      'Votre compte est déjà lié à un autre contact dans cette entreprise.';

  @override
  String get errorNotFound => 'Introuvable.';

  @override
  String get errorInvitationNotFound =>
      'Cette invitation n’existe pas. Vérifiez le code et réessayez.';

  @override
  String get errorBusinessNotFound =>
      'Cette entreprise n’est pas dans l’annuaire.';

  @override
  String get errorTooManyRequests =>
      'Trop de tentatives. Patientez un instant et réessayez.';

  @override
  String get errorReleased =>
      'Cet événement a été libéré : il peut être consulté, pas modifié.';

  @override
  String get errorNotAdaptable => 'Cet espace ne peut pas être réaménagé.';

  @override
  String get errorSeatTaken => 'Cette place est déjà prise.';

  @override
  String errorTooManyGuests(int max) {
    return 'Au plus $max noms à la fois.';
  }

  @override
  String get errorInvalidMessage =>
      'Écrivez un message d\'au plus 2000 caractères.';

  @override
  String get fieldName => 'Nom';

  @override
  String get fieldEmail => 'E-mail';

  @override
  String get fieldPassword => 'Mot de passe';

  @override
  String get fieldNewPassword => 'Nouveau mot de passe';

  @override
  String get fieldCode => 'Code';

  @override
  String get validationRequired => 'Obligatoire';

  @override
  String get validationEmail => 'Saisissez un e-mail valide.';

  @override
  String get validationPasswordMin => 'Au moins 8 caractères.';

  @override
  String get validationCode => 'Saisissez le code à 6 chiffres.';

  @override
  String get signInTitle => 'Connexion';

  @override
  String get signInSubtitle =>
      'Un seul compte pour toutes les entreprises avec qui vous travaillez.';

  @override
  String get signInButton => 'Se connecter';

  @override
  String get signInForgot => 'Mot de passe oublié ?';

  @override
  String get signInCreateAccount => 'Pas encore de compte ? Créez-en un';

  @override
  String get signInWorkspace => 'Se connecter à un espace de travail';

  @override
  String get signInWorkspaceHint =>
      'Si une entreprise vous a donné un nom d\'espace de travail et un mot de passe.';

  @override
  String get signInBrowse => 'Parcourir les entreprises';

  @override
  String get signInInvitation => 'J\'ai une invitation';

  @override
  String get createAccountTitle => 'Créer un compte';

  @override
  String get createAccountButton => 'Créer le compte';

  @override
  String get createAccountHaveOne => 'Déjà un compte ? Connectez-vous';

  @override
  String get verifyTitle => 'Vérifiez votre e-mail';

  @override
  String verifyBody(String email) {
    return 'Saisissez le code à 6 chiffres envoyé à $email.';
  }

  @override
  String get verifyButton => 'Vérifier';

  @override
  String get verifyResend => 'Envoyer un nouveau code';

  @override
  String get verifyResent =>
      'Si cette adresse a un compte, un nouveau code est en route.';

  @override
  String get verifyLater => 'Plus tard';

  @override
  String get verifyDone => 'E-mail vérifié.';

  @override
  String get forgotTitle => 'Mot de passe oublié';

  @override
  String get forgotBody =>
      'Saisissez votre e-mail et nous vous enverrons un code pour choisir un nouveau mot de passe.';

  @override
  String get forgotSend => 'Envoyer le code';

  @override
  String get resetTitle => 'Choisissez un nouveau mot de passe';

  @override
  String resetBody(String email) {
    return 'Saisissez le code envoyé à $email et votre nouveau mot de passe.';
  }

  @override
  String get resetButton => 'Définir le mot de passe';

  @override
  String get resetDone =>
      'Mot de passe modifié. Connectez-vous avec le nouveau.';

  @override
  String get navDirectory => 'Annuaire';

  @override
  String get navMyBusinesses => 'Mes entreprises';

  @override
  String get navAccount => 'Compte';

  @override
  String get directoryTitle => 'Entreprises';

  @override
  String get directorySearch => 'Chercher par nom ou ville';

  @override
  String get directoryAllKinds => 'Toutes';

  @override
  String get directoryEmpty => 'Aucune entreprise ne correspond.';

  @override
  String get kindWeddings => 'Mariages';

  @override
  String get kindCorporateEvents => 'Événements d\'entreprise';

  @override
  String get kindConcerts => 'Concerts';

  @override
  String get kindVenues => 'Lieux';

  @override
  String get kindOther => 'Autres';

  @override
  String get businessSendMessage => 'Envoyer un message';

  @override
  String get businessMessageField => 'Message';

  @override
  String get businessMessageHint =>
      'Que préparez-vous ? Dates, nombre d\'invités…';

  @override
  String get businessPhoneField => 'Téléphone (facultatif)';

  @override
  String get businessSend => 'Envoyer';

  @override
  String get businessSent => 'Message envoyé. L\'entreprise vous recontactera.';

  @override
  String get businessVerifyFirst =>
      'Vérifiez votre e-mail pour envoyer un message.';

  @override
  String get businessVerifyNow => 'Vérifier maintenant';

  @override
  String get businessSignInToMessage =>
      'Connectez-vous pour envoyer un message à cette entreprise.';

  @override
  String get businessOpen => 'Ouvrir';

  @override
  String get myBusinessesTitle => 'Mes entreprises';

  @override
  String get myBusinessesEmpty =>
      'Vous n\'êtes encore lié à aucune entreprise. Trouvez-en une dans l\'annuaire, ou acceptez une invitation.';

  @override
  String get levelInterested => 'Demande envoyée';

  @override
  String get levelClient => 'Client';

  @override
  String get levelEnded => 'Accès terminé';

  @override
  String get levelUnknown => 'En attente';

  @override
  String get invitationTitle => 'J\'ai une invitation';

  @override
  String get invitationPasteHint =>
      'Collez le code de l\'e-mail d\'invitation.';

  @override
  String get invitationField => 'Code d\'invitation';

  @override
  String get invitationFind => 'Trouver l\'invitation';

  @override
  String invitationFrom(String business) {
    return '$business vous a invité';
  }

  @override
  String invitationSentTo(String email) {
    return 'Envoyée à $email';
  }

  @override
  String get invitationAccept => 'Accepter';

  @override
  String get invitationAccepted => 'Invitation acceptée.';

  @override
  String get invitationExpired => 'Cette invitation a expiré.';

  @override
  String get invitationAlreadyAccepted =>
      'Cette invitation a déjà été acceptée.';

  @override
  String get invitationSignInFirst =>
      'Connectez-vous ou créez un compte pour l\'accepter.';

  @override
  String get accountTitle => 'Compte';

  @override
  String get accountVerified => 'E-mail vérifié';

  @override
  String get accountNotVerified => 'E-mail non vérifié';

  @override
  String get accountVerify => 'Vérifier l\'e-mail';

  @override
  String get accountLanguage => 'Langue';

  @override
  String get accountSignOut => 'Se déconnecter';

  @override
  String get portalEventsEmpty => 'Pas encore d\'événements.';

  @override
  String get eventsTitle => 'Événements';

  @override
  String get eventUntitled => 'Événement sans titre';

  @override
  String get eventStateHeld => 'Option';

  @override
  String get eventStateConfirmed => 'Confirmé';

  @override
  String get eventStateReleased => 'Libéré';

  @override
  String eventHeldUntil(String date) {
    return 'Réservé jusqu\'au $date';
  }

  @override
  String eventSeatedOf(int seated, int guests) {
    return '$seated/$guests placés';
  }

  @override
  String eventCapacity(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get eventTabPlan => 'Plan';

  @override
  String get eventTabGuests => 'Invités';

  @override
  String get eventTabSeating => 'Placement';

  @override
  String get eventNoPlan => 'Cet événement n\'a pas de plan.';

  @override
  String get eventReadOnly => 'Cet événement peut être consulté, pas modifié.';

  @override
  String get planEditHint =>
      'Touchez un meuble pour le sélectionner, puis faites-le glisser pour le déplacer.';

  @override
  String get planAdd => 'Ajouter du mobilier';

  @override
  String get planRotateLeft => 'Tourner à gauche';

  @override
  String get planRotateRight => 'Tourner à droite';

  @override
  String get planRemove => 'Retirer';

  @override
  String get planSave => 'Enregistrer le plan';

  @override
  String get planDiscard => 'Annuler les modifications';

  @override
  String get planSaved => 'Plan enregistré.';

  @override
  String get planUnsaved => 'Modifications non enregistrées';

  @override
  String get planPaletteEmpty =>
      'Cette entreprise n\'a pas de mobilier à ajouter.';

  @override
  String planSoldSeat(String seats) {
    return 'Cette modification supprime des places vendues ($seats). Demandez d\'abord à l\'entreprise de déplacer ces ventes.';
  }

  @override
  String get planUnseatTitle => 'Des invités perdent leur place';

  @override
  String planUnseatBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count invités occupent des places que cette modification supprime.',
      one: 'Un invité occupe une place que cette modification supprime.',
    );
    return '$_temp0';
  }

  @override
  String get planUnseatKeep => 'Continuer à modifier';

  @override
  String get planUnseatConfirm => 'Enregistrer et les déplacer';

  @override
  String get planUnseatKept =>
      'Non enregistré : aucun invité n\'a perdu sa place.';

  @override
  String get planConflictTitle => 'Le plan a changé';

  @override
  String get planConflictBody =>
      'Quelqu\'un a enregistré ce plan pendant que vous le modifiiez. Rechargez pour voir sa version ; vos modifications ici seront perdues.';

  @override
  String planConflictBodyBy(String name) {
    return '$name a enregistré ce plan pendant que vous le modifiiez. Rechargez pour voir sa version ; vos modifications ici seront perdues.';
  }

  @override
  String get planReload => 'Recharger';

  @override
  String get categoryTable => 'Tables';

  @override
  String get categoryRow => 'Rangées';

  @override
  String get categorySeating => 'Sièges';

  @override
  String get categoryShape => 'Formes';

  @override
  String get categoryStructure => 'Structure';

  @override
  String get categoryZone => 'Zones';

  @override
  String get categoryService => 'Service';

  @override
  String get categoryDecor => 'Décoration';

  @override
  String get categoryMarker => 'Repères';

  @override
  String get categoryAnnotation => 'Notes';

  @override
  String get categoryOther => 'Autres';

  @override
  String get seatFree => 'Libre';

  @override
  String get seatMine => 'Mon invité';

  @override
  String get seatTaken => 'Prise';

  @override
  String seatLabel(String seat) {
    return 'Place $seat';
  }

  @override
  String get seatTakenBody => 'Cette place est prise.';

  @override
  String get seatChooseGuest => 'Qui s\'assoit ici ?';

  @override
  String get seatEmpty => 'Libérer la place';

  @override
  String get seatSeated => 'Invité placé.';

  @override
  String get seatEmptied => 'Place libérée.';

  @override
  String seatSeatedAt(String name, String seat) {
    return '$name est placé en $seat.';
  }

  @override
  String get seatNotSeated => 'Non placé';

  @override
  String get seatAction => 'Placer…';

  @override
  String get seatUnseat => 'Retirer de sa place';

  @override
  String seatTitle(String name) {
    return 'Placer $name';
  }

  @override
  String get seatLabelField => 'Libellé de la place';

  @override
  String get seatLabelHint =>
      'Comme le plan l\'affiche : C12 dans une rangée, 7 · 4 à la table 7.';

  @override
  String seatUnknown(String labels) {
    return 'Aucune place n\'a le libellé $labels.';
  }

  @override
  String seatAmbiguous(String labels) {
    return 'Plusieurs places répondent à $labels. Demandez à l\'entreprise de leur donner des libellés différents.';
  }

  @override
  String seatLabelTaken(String labels) {
    return '$labels est déjà prise.';
  }

  @override
  String get seatOneSeat => 'Saisissez le libellé d\'une place.';

  @override
  String get seatingNoGuests =>
      'Ajoutez d\'abord des invités, dans l\'onglet Invités.';

  @override
  String get seatingHint => 'Touchez une place pour choisir qui s\'y assoit.';

  @override
  String guestsCounter(int guests, int seated) {
    return '$guests invités · $seated placés';
  }

  @override
  String get guestsAdd => 'Ajouter un invité';

  @override
  String get guestsEdit => 'Modifier l\'invité';

  @override
  String get guestsPaste => 'Coller une liste';

  @override
  String get guestsSearch => 'Chercher un invité ou un groupe';

  @override
  String get guestsNone => 'Pas encore d\'invités.';

  @override
  String get guestsNoMatch => 'Aucun invité ne correspond.';

  @override
  String get guestName => 'Nom';

  @override
  String get guestGroup => 'Groupe';

  @override
  String get guestGroupHint =>
      'Une famille ou un groupe, pour les placer ensemble.';

  @override
  String get guestTags => 'Besoins';

  @override
  String get guestAllergy => 'Allergies et régime';

  @override
  String get guestRsvp => 'Réponse';

  @override
  String get guestsPasteTitle => 'Coller une liste d\'invités';

  @override
  String get guestsPasteField => 'Noms';

  @override
  String get guestsPasteHint => 'Un nom par ligne.';

  @override
  String get guestsPasteGroup => 'Groupe pour tous (facultatif)';

  @override
  String guestsPasteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noms',
      one: '1 nom',
    );
    return '$_temp0';
  }

  @override
  String get guestsPasteAdd => 'Ajouter les invités';

  @override
  String guestsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invités ajoutés.',
      one: '1 invité ajouté.',
    );
    return '$_temp0';
  }

  @override
  String get guestRemoved => 'Invité retiré.';

  @override
  String get guestDeleteTitle => 'Retirer cet invité ?';

  @override
  String guestDeleteBody(String name) {
    return '$name quitte la liste des invités et sa place est libérée.';
  }

  @override
  String get tagChild => 'Enfant';

  @override
  String get tagVegetarian => 'Végétarien';

  @override
  String get tagVegan => 'Végan';

  @override
  String get tagAccessibleSeat => 'Place accessible';

  @override
  String get tagHighChair => 'Chaise haute';

  @override
  String get rsvpPending => 'Sans réponse';

  @override
  String get rsvpYes => 'Présent';

  @override
  String get rsvpNo => 'Absent';

  @override
  String get homeWelcome => 'Bienvenue !';

  @override
  String homeWelcomeTo(String workspace) {
    return 'Bienvenue chez $workspace !';
  }

  @override
  String get homeChoose => 'Choisissez par où commencer.';

  @override
  String get homeOpenChats => 'Ouvrir les conversations';

  @override
  String get homeGroupChat => 'Conversation de groupe';

  @override
  String get homeJoinChat => 'Rejoindre une conversation';

  @override
  String get homeChatId => 'ID de la conversation (facultatif)';

  @override
  String get homeChatIdHint =>
      'ex. 550e8400-e29b-41d4-a716-446655440000 (laissez vide pour en créer une)';

  @override
  String get homeOtherUserId =>
      'ID de l\'autre utilisateur (sans ID de conversation)';

  @override
  String get homeOtherUserIdHint => 'ex. 1, 2, 3…';

  @override
  String get homeOtherUserType => 'Type de l\'autre utilisateur';

  @override
  String get homeOtherUserTypeHint => 'ex. admin, user';

  @override
  String get homeJoin => 'Rejoindre';

  @override
  String get homeProfile => 'Profil';

  @override
  String get homeSignOut => 'Se déconnecter';

  @override
  String homeSignOutError(String error) {
    return 'Impossible de se déconnecter : $error';
  }

  @override
  String get eventTabMenu => 'Menu';

  @override
  String get menuStateDraft => 'Brouillon';

  @override
  String get menuStateSubmitted => 'Envoyé';

  @override
  String get menuStateApproved => 'Approuvé';

  @override
  String menuChangeUntil(String date) {
    return 'Vous pouvez le modifier jusqu\'au $date.';
  }

  @override
  String menuClosedOn(String date) {
    return 'Clos le $date.';
  }

  @override
  String menuIntro(String business) {
    return 'Choisissez un menu et ses plats. Enregistrez au fur et à mesure, et envoyez-le à $business quand il est prêt.';
  }

  @override
  String menuWaiting(String business) {
    return 'Envoyé à $business, en attente d\'approbation. Si vous le modifiez, il faudra l\'envoyer de nouveau.';
  }

  @override
  String menuApproved(String business) {
    return 'Ce menu a été approuvé par $business. Pour le modifier, contactez l\'entreprise.';
  }

  @override
  String menuDeadlinePassed(String business) {
    return 'Le délai est passé. Pour modifier le menu, contactez $business.';
  }

  @override
  String get menuReadOnly =>
      'Cet événement a été libéré : son menu peut être consulté, pas modifié.';

  @override
  String get menuNoneOffered =>
      'Aucun menu n\'a encore été proposé pour cet événement.';

  @override
  String get menuChooseTitle => 'Choisissez votre menu';

  @override
  String get menuChildrenTitle => 'Menu enfant';

  @override
  String get menuChildrenHint =>
      'Les invités marqués comme enfants mangent le menu enfant si vous en choisissez un.';

  @override
  String get menuNoChildMenu => 'Pas de menu enfant';

  @override
  String get menuNoChildMenuHint => 'Les enfants mangent le menu adulte.';

  @override
  String menuPricePerPerson(String price) {
    return '$price par personne';
  }

  @override
  String get menuChosen => 'Choisi';

  @override
  String menuChooseExactly(int count) {
    return 'Choisissez-en $count';
  }

  @override
  String menuChooseUpTo(int max) {
    return 'Choisissez-en jusqu\'à $max';
  }

  @override
  String menuChooseRange(int min, int max) {
    return 'Choisissez-en de $min à $max';
  }

  @override
  String get menuPerGuestHint =>
      'Chaque invité reçoit l\'un des plats que vous choisissez. Nous en suggérons un selon ses besoins, et vous pouvez le changer dans l\'onglet Invités.';

  @override
  String get menuServedToAll => 'Tout ce que vous choisissez est servi à tous.';

  @override
  String menuExtraPrice(String price) {
    return '+$price par personne';
  }

  @override
  String menuContains(String allergens) {
    return 'Contient : $allergens';
  }

  @override
  String menuGroupTooFew(int min) {
    return 'Choisissez-en au moins $min.';
  }

  @override
  String menuGroupTooMany(int max) {
    return 'Choisissez-en au plus $max.';
  }

  @override
  String get menuGroupInvalid =>
      'Un choix ici n\'est plus proposé. Vérifiez cette partie.';

  @override
  String get menuMissing => 'Choisissez d\'abord un menu.';

  @override
  String get menuChildInvalid =>
      'Ce menu enfant n\'est plus proposé. Choisissez-en un autre.';

  @override
  String get menuSaveDraft => 'Enregistrer le brouillon';

  @override
  String menuSendTo(String business) {
    return 'Envoyer à $business';
  }

  @override
  String get menuUnsaved => 'Modifications non enregistrées';

  @override
  String get menuDiscard => 'Abandonner';

  @override
  String get menuSaved => 'Menu enregistré comme brouillon.';

  @override
  String menuSubmitted(String business) {
    return 'Menu envoyé à $business.';
  }

  @override
  String get menuIncomplete =>
      'Le menu n\'est pas encore complet : voyez ce qui est marqué en rouge.';

  @override
  String get menuConflictTitle => 'Le menu a changé';

  @override
  String get menuConflictBody =>
      'Quelqu\'un a enregistré ce menu pendant que vous le modifiiez. Il a été rechargé : vérifiez-le et refaites vos modifications.';

  @override
  String get menuTotalsTitle => 'Totaux';

  @override
  String menuAdultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adultes',
      one: '1 adulte',
    );
    return '$_temp0';
  }

  @override
  String menuChildrenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enfants',
      one: '1 enfant',
    );
    return '$_temp0';
  }

  @override
  String get menuTotalsWho =>
      'Sont comptés les invités qui viennent ou n\'ont pas encore répondu.';

  @override
  String get menuPlates => 'Assiettes par plat';

  @override
  String get menuEstimatedTotal => 'Total estimé';

  @override
  String get menuEstimateNote => 'Une simple estimation : ni devis ni facture.';

  @override
  String get menuTotalsAfterSave =>
      'Les totaux se mettent à jour à l\'enregistrement.';

  @override
  String get menuDishSaved => 'Plat enregistré.';

  @override
  String get tagGlutenFree => 'Sans gluten';

  @override
  String get tagLactoseFree => 'Sans lactose';

  @override
  String get allergenGluten => 'Gluten';

  @override
  String get allergenCrustaceans => 'Crustacés';

  @override
  String get allergenEggs => 'Œufs';

  @override
  String get allergenFish => 'Poisson';

  @override
  String get allergenPeanuts => 'Arachides';

  @override
  String get allergenSoy => 'Soja';

  @override
  String get allergenMilk => 'Lait';

  @override
  String get allergenNuts => 'Fruits à coque';

  @override
  String get allergenCelery => 'Céleri';

  @override
  String get allergenMustard => 'Moutarde';

  @override
  String get allergenSesame => 'Sésame';

  @override
  String get allergenSulphites => 'Sulfites';

  @override
  String get allergenLupin => 'Lupin';

  @override
  String get allergenMolluscs => 'Mollusques';

  @override
  String get dishSuggested => 'suggéré';

  @override
  String dishLine(String course, String dish) {
    return '$course : $dish';
  }

  @override
  String dishChooseTitle(String name) {
    return 'Plat de $name';
  }

  @override
  String get dishUseSuggestion => 'Utiliser la suggestion';

  @override
  String get dishUseSuggestionHint => 'Choisi selon les besoins de l\'invité.';

  @override
  String get errorMenuLocked =>
      'Le menu ne peut plus être modifié : il a été approuvé, ou son délai est passé.';

  @override
  String get errorModuleOff =>
      'Ceci n\'est plus disponible pour cet événement.';

  @override
  String get errorMenuIncomplete => 'Le menu n\'est pas encore complet.';

  @override
  String get errorVersionConflict =>
      'Quelqu\'un a modifié ceci entre-temps. Les données ont été rechargées.';

  @override
  String get eventNothingHere =>
      'Il n\'y a encore rien à voir pour cet événement.';

  @override
  String get menuRetired => 'N\'est plus proposé';

  @override
  String get menuChosenRetired =>
      'Le menu choisi n\'est plus proposé. Choisissez-en un autre.';

  @override
  String dishPhotos(String name) {
    return 'Photos de $name';
  }

  @override
  String dishPhotoPosition(int index, int count) {
    return '$index sur $count';
  }

  @override
  String get dishPhotoPrevious => 'Photo précédente';

  @override
  String get dishPhotoNext => 'Photo suivante';

  @override
  String get eventTabPayments => 'Paiements';

  @override
  String get paymentsSimulatedBanner =>
      'Les paiements ici sont simulés : aucun argent n\'est débité.';

  @override
  String paymentsNone(String business) {
    return '$business n\'a encore ajouté aucune échéance pour cet événement.';
  }

  @override
  String get paymentsTotal => 'Total';

  @override
  String get paymentsPaid => 'Payé';

  @override
  String get paymentsOutstanding => 'Reste à payer';

  @override
  String get paymentsOverdue => 'En retard';

  @override
  String chargeDue(String date) {
    return 'Échéance le $date';
  }

  @override
  String get chargeNoDueDate => 'Pas de date d\'échéance';

  @override
  String get chargeStatePending => 'En attente';

  @override
  String get chargeStatePaid => 'Payé';

  @override
  String get chargeStateCancelled => 'Annulé';

  @override
  String chargePaidSimulated(String date) {
    return 'Payé le $date (simulé)';
  }

  @override
  String chargePaidManual(String business, String date) {
    return 'Marqué comme payé par $business le $date';
  }

  @override
  String chargeReference(String reference) {
    return 'Référence $reference';
  }

  @override
  String get chargePay => 'Payer';

  @override
  String get payDialogTitle => 'Payer cette échéance';

  @override
  String get paySimulatedLine =>
      'Paiement simulé : aucun argent n\'est transféré.';

  @override
  String get paySimulateSuccess => 'Simuler un paiement réussi';

  @override
  String get paySimulateDecline => 'Simuler un paiement refusé';

  @override
  String get payResultSucceeded =>
      'Le paiement simulé a abouti et l\'échéance est marquée comme payée.';

  @override
  String get payDeclined =>
      'Le paiement simulé a été refusé. Rien n\'a été débité et l\'échéance reste en attente.';

  @override
  String paySucceeded(String reference) {
    return 'Paiement simulé. Référence $reference.';
  }

  @override
  String get errorChargeClosed =>
      'Cette échéance n\'est plus ouverte : elle a été payée ou annulée entre-temps.';

  @override
  String get errorPaymentsUnavailable =>
      'Les paiements ne sont pas disponibles pour le moment.';

  @override
  String get homeNothingYet => 'Rien pour l\'instant.';

  @override
  String prospectIntro(String business) {
    return 'Ici, vous pouvez lire les propositions que $business vous envoie et y répondre. Dès que vous en acceptez une, votre événement apparaît aussi ici.';
  }

  @override
  String levelProspect(String business) {
    return 'Lisez les propositions que $business vous envoie et répondez-y.';
  }

  @override
  String get proposalsTitle => 'Propositions';

  @override
  String proposalsNone(String business) {
    return '$business ne vous a encore envoyé aucune proposition.';
  }

  @override
  String get proposalStateSent => 'En attente de votre réponse';

  @override
  String get proposalStateAccepted => 'Acceptée';

  @override
  String get proposalStateDeclined => 'Refusée';

  @override
  String get proposalStateExpired => 'Expirée';

  @override
  String proposalNumber(String number, int version) {
    return '$number · version $version';
  }

  @override
  String proposalValidUntil(String date) {
    return 'Valable jusqu\'au $date';
  }

  @override
  String proposalAcceptedOn(String date) {
    return 'Acceptée le $date';
  }

  @override
  String proposalMissing(String business) {
    return 'Cette proposition n\'est plus disponible. $business l\'a peut-être remplacée par une nouvelle version.';
  }

  @override
  String get proposalAnswerHint =>
      'Lisez la proposition et ses conditions, puis acceptez-la et signez-la, ou refusez-la.';

  @override
  String get proposalEventTitle => 'Votre événement';

  @override
  String proposalGuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invités (estimation)',
      one: '1 invité (estimation)',
    );
    return '$_temp0';
  }

  @override
  String get proposalLinesTitle => 'Ce qui est inclus';

  @override
  String proposalLineQuantity(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String get proposalSubtotal => 'Sous-total';

  @override
  String get proposalDiscount => 'Remise';

  @override
  String proposalTax(String rate) {
    return 'Taxes ($rate %)';
  }

  @override
  String get proposalTotal => 'Total';

  @override
  String get proposalScheduleTitle => 'Échéancier';

  @override
  String get proposalTermsTitle => 'Conditions générales';

  @override
  String get proposalOpenPdf => 'Ouvrir le PDF';

  @override
  String get proposalOpenSignedPdf => 'Ouvrir la copie signée';

  @override
  String get proposalPdfNotOpened =>
      'Le PDF a été téléchargé, mais aucune application de cet appareil n\'a pu l\'ouvrir.';

  @override
  String get proposalAccept => 'Accepter et signer';

  @override
  String get proposalDecline => 'Refuser';

  @override
  String proposalAcceptIntro(String business) {
    return 'En signant, vous acceptez cette proposition et ses conditions. $business conserve une trace de votre nom, de la date et de l\'heure, et du document qui vous a été présenté.';
  }

  @override
  String get proposalSignerName => 'Votre nom complet';

  @override
  String get proposalAgree =>
      'J\'ai lu et j\'accepte cette proposition et ses conditions';

  @override
  String proposalFingerprint(String hash) {
    return 'Empreinte du document (SHA-256) : $hash';
  }

  @override
  String get proposalNoDocument =>
      'Le document n\'est pas encore prêt. Réessayez dans un instant.';

  @override
  String get proposalAcceptedToast => 'Proposition acceptée et signée.';

  @override
  String proposalNowClient(String business) {
    return 'Vous êtes maintenant client de $business. Votre événement est dans votre portail.';
  }

  @override
  String get proposalGoToPortal => 'Aller à votre portail';

  @override
  String get proposalDeclineTitle => 'Refuser cette proposition';

  @override
  String proposalDeclineIntro(String business) {
    return '$business sera informé de votre refus. Vous pouvez lui en indiquer la raison si vous le souhaitez.';
  }

  @override
  String get proposalDeclineReason => 'Motif (facultatif)';

  @override
  String get proposalDeclineConfirm => 'Refuser la proposition';

  @override
  String get proposalDeclinedToast => 'Proposition refusée.';

  @override
  String proposalSignedBy(String name, String date) {
    return 'Acceptée et signée par $name le $date.';
  }

  @override
  String proposalRecordedBy(String business, String date) {
    return 'Acceptée le $date, enregistrée par $business.';
  }

  @override
  String get proposalDeclinedNote => 'Vous avez refusé cette proposition.';

  @override
  String proposalDeclineReasonNote(String reason) {
    return 'Votre motif : $reason';
  }

  @override
  String proposalExpiredNote(String business) {
    return 'Cette proposition a expiré. Demandez-en une nouvelle à $business.';
  }

  @override
  String get errorProposalChanged =>
      'Cette proposition a changé depuis que vous l\'avez ouverte. Elle a été rechargée : relisez-la avant de signer.';

  @override
  String get errorProposalExpired =>
      'Cette proposition a expiré et ne peut plus être acceptée. Demandez-en une nouvelle à l\'entreprise.';

  @override
  String get errorProposalClosed =>
      'Cette proposition n\'est plus ouverte : elle a été retirée, acceptée ou refusée entre-temps.';

  @override
  String get errorDateTaken =>
      'La date n\'est plus disponible ; l\'entreprise a été prévenue. Rien n\'a été signé.';
}
