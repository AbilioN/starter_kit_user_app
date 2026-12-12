// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Starter Kit';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonSaved => 'Guardado.';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonBack => 'Volver';

  @override
  String get pageNotFound => 'Página no encontrada';

  @override
  String get errorGeneric => 'Algo salió mal. Inténtelo de nuevo.';

  @override
  String get errorNetwork =>
      'No se pudo contactar con el servidor. Compruebe la conexión e inténtelo de nuevo.';

  @override
  String get errorSessionEnded => 'Su sesión terminó. Inicie sesión de nuevo.';

  @override
  String get errorInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get errorEmailTaken => 'Ya existe una cuenta con este correo.';

  @override
  String get errorInvalidCode => 'Ese código no es correcto o ha caducado.';

  @override
  String get errorEmailNotVerified => 'Verifique primero su correo.';

  @override
  String get errorNotAClient =>
      'Disponible cuando sea cliente de esta empresa.';

  @override
  String get errorInvitationExpired =>
      'Esta invitación ha caducado. Pida una nueva a la empresa.';

  @override
  String get errorInvitationUsed => 'Otra cuenta ya aceptó esta invitación.';

  @override
  String get errorContactLinked =>
      'Esta invitación pertenece a alguien ya vinculado a otra cuenta.';

  @override
  String get errorAccountLinked =>
      'Su cuenta ya está vinculada a otro contacto en esta empresa.';

  @override
  String get errorNotFound => 'No encontrado.';

  @override
  String get errorInvitationNotFound =>
      'Esta invitación no existe. Revisa el código e inténtalo de nuevo.';

  @override
  String get errorBusinessNotFound => 'Esta empresa no está en el directorio.';

  @override
  String get errorTooManyRequests =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get errorReleased =>
      'Este evento fue liberado: se puede consultar, no cambiar.';

  @override
  String get errorNotAdaptable => 'Este espacio no se puede reorganizar.';

  @override
  String get errorSeatTaken => 'Ese asiento ya está ocupado.';

  @override
  String errorTooManyGuests(int max) {
    return 'Como máximo $max nombres a la vez.';
  }

  @override
  String get errorInvalidMessage =>
      'Escriba un mensaje de hasta 2000 caracteres.';

  @override
  String get fieldName => 'Nombre';

  @override
  String get fieldEmail => 'Correo electrónico';

  @override
  String get fieldPassword => 'Contraseña';

  @override
  String get fieldNewPassword => 'Nueva contraseña';

  @override
  String get fieldCode => 'Código';

  @override
  String get validationRequired => 'Obligatorio';

  @override
  String get validationEmail => 'Introduzca un correo válido.';

  @override
  String get validationPasswordMin => 'Al menos 8 caracteres.';

  @override
  String get validationCode => 'Introduzca el código de 6 dígitos.';

  @override
  String get signInTitle => 'Iniciar sesión';

  @override
  String get signInSubtitle =>
      'Una cuenta para todas las empresas con las que trabaja.';

  @override
  String get signInButton => 'Entrar';

  @override
  String get signInForgot => '¿Olvidó la contraseña?';

  @override
  String get signInCreateAccount => '¿Aún no tiene cuenta? Cree una';

  @override
  String get signInWorkspace => 'Entrar en un espacio de trabajo';

  @override
  String get signInWorkspaceHint =>
      'Si una empresa le dio el nombre de un espacio de trabajo y una contraseña.';

  @override
  String get signInBrowse => 'Ver empresas';

  @override
  String get signInInvitation => 'Tengo una invitación';

  @override
  String get createAccountTitle => 'Crear una cuenta';

  @override
  String get createAccountButton => 'Crear cuenta';

  @override
  String get createAccountHaveOne => '¿Ya tiene cuenta? Inicie sesión';

  @override
  String get verifyTitle => 'Verifique su correo';

  @override
  String verifyBody(String email) {
    return 'Introduzca el código de 6 dígitos que enviamos a $email.';
  }

  @override
  String get verifyButton => 'Verificar';

  @override
  String get verifyResend => 'Enviar un código nuevo';

  @override
  String get verifyResent =>
      'Si esta dirección tiene cuenta, recibirá un código nuevo.';

  @override
  String get verifyLater => 'Más tarde';

  @override
  String get verifyDone => 'Correo verificado.';

  @override
  String get forgotTitle => 'Olvidé la contraseña';

  @override
  String get forgotBody =>
      'Introduzca su correo y le enviaremos un código para elegir una nueva contraseña.';

  @override
  String get forgotSend => 'Enviar código';

  @override
  String get resetTitle => 'Elija una nueva contraseña';

  @override
  String resetBody(String email) {
    return 'Introduzca el código que enviamos a $email y su nueva contraseña.';
  }

  @override
  String get resetButton => 'Guardar contraseña';

  @override
  String get resetDone => 'Contraseña cambiada. Inicie sesión con la nueva.';

  @override
  String get navDirectory => 'Directorio';

  @override
  String get navMyBusinesses => 'Mis empresas';

  @override
  String get navAccount => 'Cuenta';

  @override
  String get directoryTitle => 'Empresas';

  @override
  String get directorySearch => 'Buscar por nombre o ciudad';

  @override
  String get directoryAllKinds => 'Todas';

  @override
  String get directoryEmpty => 'Ninguna empresa coincide.';

  @override
  String get kindWeddings => 'Bodas';

  @override
  String get kindCorporateEvents => 'Eventos corporativos';

  @override
  String get kindConcerts => 'Conciertos';

  @override
  String get kindVenues => 'Espacios';

  @override
  String get kindOther => 'Otros';

  @override
  String get businessSendMessage => 'Enviar un mensaje';

  @override
  String get businessMessageField => 'Mensaje';

  @override
  String get businessMessageHint =>
      '¿Qué está planeando? Fechas, número de invitados…';

  @override
  String get businessPhoneField => 'Teléfono (opcional)';

  @override
  String get businessSend => 'Enviar';

  @override
  String get businessSent =>
      'Mensaje enviado. La empresa se pondrá en contacto con usted.';

  @override
  String get businessVerifyFirst =>
      'Verifique su correo para enviar un mensaje.';

  @override
  String get businessVerifyNow => 'Verificar ahora';

  @override
  String get businessSignInToMessage =>
      'Inicie sesión para enviar un mensaje a esta empresa.';

  @override
  String get businessOpen => 'Abrir';

  @override
  String get myBusinessesTitle => 'Mis empresas';

  @override
  String get myBusinessesEmpty =>
      'Todavía no está vinculado a ninguna empresa. Encuentre una en el directorio o acepte una invitación.';

  @override
  String get levelInterested => 'Solicitud enviada';

  @override
  String get levelClient => 'Cliente';

  @override
  String get levelEnded => 'Acceso finalizado';

  @override
  String get levelUnknown => 'Pendiente';

  @override
  String get invitationTitle => 'Tengo una invitación';

  @override
  String get invitationPasteHint => 'Pegue el código del correo de invitación.';

  @override
  String get invitationField => 'Código de invitación';

  @override
  String get invitationFind => 'Buscar la invitación';

  @override
  String invitationFrom(String business) {
    return '$business le invitó';
  }

  @override
  String invitationSentTo(String email) {
    return 'Enviada a $email';
  }

  @override
  String get invitationAccept => 'Aceptar';

  @override
  String get invitationAccepted => 'Invitación aceptada.';

  @override
  String get invitationExpired => 'Esta invitación ha caducado.';

  @override
  String get invitationAlreadyAccepted => 'Esta invitación ya fue aceptada.';

  @override
  String get invitationSignInFirst =>
      'Inicie sesión o cree una cuenta para aceptarla.';

  @override
  String get accountTitle => 'Cuenta';

  @override
  String get accountVerified => 'Correo verificado';

  @override
  String get accountNotVerified => 'Correo sin verificar';

  @override
  String get accountVerify => 'Verificar correo';

  @override
  String get accountLanguage => 'Idioma';

  @override
  String get accountSignOut => 'Cerrar sesión';

  @override
  String get portalEventsEmpty => 'Todavía no hay eventos.';

  @override
  String get eventsTitle => 'Eventos';

  @override
  String get eventUntitled => 'Evento sin título';

  @override
  String get eventStateHeld => 'Reservado';

  @override
  String get eventStateConfirmed => 'Confirmado';

  @override
  String get eventStateReleased => 'Liberado';

  @override
  String eventHeldUntil(String date) {
    return 'Reservado hasta el $date';
  }

  @override
  String eventSeatedOf(int seated, int guests) {
    return '$seated/$guests sentados';
  }

  @override
  String eventCapacity(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count asientos',
      one: '1 asiento',
    );
    return '$_temp0';
  }

  @override
  String get eventTabPlan => 'Plano';

  @override
  String get eventTabGuests => 'Invitados';

  @override
  String get eventTabSeating => 'Asientos';

  @override
  String get eventNoPlan => 'Este evento no tiene plano.';

  @override
  String get eventReadOnly => 'Este evento se puede consultar, no cambiar.';

  @override
  String get planEditHint =>
      'Toque un mueble para seleccionarlo y arrástrelo para moverlo.';

  @override
  String get planAdd => 'Añadir mobiliario';

  @override
  String get planRotateLeft => 'Girar a la izquierda';

  @override
  String get planRotateRight => 'Girar a la derecha';

  @override
  String get planRemove => 'Quitar';

  @override
  String get planSave => 'Guardar plano';

  @override
  String get planDiscard => 'Descartar cambios';

  @override
  String get planSaved => 'Plano guardado.';

  @override
  String get planUnsaved => 'Cambios sin guardar';

  @override
  String get planPaletteEmpty =>
      'Esta empresa no tiene mobiliario para añadir.';

  @override
  String planSoldSeat(String seats) {
    return 'Este cambio elimina asientos vendidos ($seats). Pida a la empresa que mueva esas ventas primero.';
  }

  @override
  String get planUnseatTitle => 'Invitados pierden su asiento';

  @override
  String planUnseatBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count invitados están sentados en asientos que este cambio elimina.',
      one: 'Un invitado está sentado en un asiento que este cambio elimina.',
    );
    return '$_temp0';
  }

  @override
  String get planUnseatKeep => 'Seguir editando';

  @override
  String get planUnseatConfirm => 'Guardar y quitarles el asiento';

  @override
  String get planUnseatKept =>
      'No guardado: ningún invitado perdió su asiento.';

  @override
  String get planConflictTitle => 'El plano cambió';

  @override
  String get planConflictBody =>
      'Alguien guardó este plano mientras lo editaba. Recargue para ver esa versión; sus cambios aquí se perderán.';

  @override
  String planConflictBodyBy(String name) {
    return '$name guardó este plano mientras lo editaba. Recargue para ver esa versión; sus cambios aquí se perderán.';
  }

  @override
  String get planReload => 'Recargar';

  @override
  String get categoryTable => 'Mesas';

  @override
  String get categoryRow => 'Filas';

  @override
  String get categorySeating => 'Asientos';

  @override
  String get categoryShape => 'Formas';

  @override
  String get categoryStructure => 'Estructura';

  @override
  String get categoryZone => 'Zonas';

  @override
  String get categoryService => 'Servicio';

  @override
  String get categoryDecor => 'Decoración';

  @override
  String get categoryMarker => 'Marcadores';

  @override
  String get categoryAnnotation => 'Notas';

  @override
  String get categoryOther => 'Otros';

  @override
  String get seatFree => 'Libre';

  @override
  String get seatMine => 'Mi invitado';

  @override
  String get seatTaken => 'Ocupado';

  @override
  String seatLabel(String seat) {
    return 'Asiento $seat';
  }

  @override
  String get seatTakenBody => 'Este asiento está ocupado.';

  @override
  String get seatChooseGuest => '¿Quién se sienta aquí?';

  @override
  String get seatEmpty => 'Vaciar el asiento';

  @override
  String get seatSeated => 'Invitado sentado.';

  @override
  String get seatEmptied => 'Asiento vaciado.';

  @override
  String seatSeatedAt(String name, String seat) {
    return '$name se sienta en $seat.';
  }

  @override
  String get seatNotSeated => 'Sin asiento';

  @override
  String get seatAction => 'Sentar…';

  @override
  String get seatUnseat => 'Quitar del asiento';

  @override
  String seatTitle(String name) {
    return 'Sentar a $name';
  }

  @override
  String get seatLabelField => 'Etiqueta del asiento';

  @override
  String get seatLabelHint =>
      'Tal como la muestra el plano: C12 en una fila, 7 · 4 en la mesa 7.';

  @override
  String seatUnknown(String labels) {
    return 'Ningún asiento tiene la etiqueta $labels.';
  }

  @override
  String seatAmbiguous(String labels) {
    return 'Varios asientos responden a $labels. Pida a la empresa que les dé etiquetas distintas.';
  }

  @override
  String seatLabelTaken(String labels) {
    return '$labels está ocupado.';
  }

  @override
  String get seatOneSeat => 'Escriba la etiqueta de un asiento.';

  @override
  String get seatingNoGuests =>
      'Añada primero invitados, en la pestaña Invitados.';

  @override
  String get seatingHint =>
      'Toque un asiento para elegir quién se sienta allí.';

  @override
  String guestsCounter(int guests, int seated) {
    return '$guests invitados · $seated sentados';
  }

  @override
  String get guestsAdd => 'Añadir invitado';

  @override
  String get guestsEdit => 'Editar invitado';

  @override
  String get guestsPaste => 'Pegar una lista';

  @override
  String get guestsSearch => 'Buscar un invitado o un grupo';

  @override
  String get guestsNone => 'Todavía no hay invitados.';

  @override
  String get guestsNoMatch => 'Ningún invitado coincide.';

  @override
  String get guestName => 'Nombre';

  @override
  String get guestGroup => 'Grupo';

  @override
  String get guestGroupHint => 'Una familia o un grupo, para sentarlos juntos.';

  @override
  String get guestTags => 'Necesidades';

  @override
  String get guestAllergy => 'Alergias y dieta';

  @override
  String get guestRsvp => 'Respuesta';

  @override
  String get guestsPasteTitle => 'Pegar una lista de invitados';

  @override
  String get guestsPasteField => 'Nombres';

  @override
  String get guestsPasteHint => 'Un nombre por línea.';

  @override
  String get guestsPasteGroup => 'Grupo para todos (opcional)';

  @override
  String guestsPasteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nombres',
      one: '1 nombre',
    );
    return '$_temp0';
  }

  @override
  String get guestsPasteAdd => 'Añadir invitados';

  @override
  String guestsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitados añadidos.',
      one: '1 invitado añadido.',
    );
    return '$_temp0';
  }

  @override
  String get guestRemoved => 'Invitado eliminado.';

  @override
  String get guestDeleteTitle => '¿Quitar a este invitado?';

  @override
  String guestDeleteBody(String name) {
    return '$name sale de la lista de invitados y su asiento queda libre.';
  }

  @override
  String get tagChild => 'Niño';

  @override
  String get tagVegetarian => 'Vegetariano';

  @override
  String get tagVegan => 'Vegano';

  @override
  String get tagAccessibleSeat => 'Asiento accesible';

  @override
  String get tagHighChair => 'Trona';

  @override
  String get rsvpPending => 'Sin respuesta';

  @override
  String get rsvpYes => 'Asiste';

  @override
  String get rsvpNo => 'No asiste';

  @override
  String get homeWelcome => '¡Bienvenido!';

  @override
  String homeWelcomeTo(String workspace) {
    return '¡Bienvenido a $workspace!';
  }

  @override
  String get homeChoose => 'Elija por dónde empezar.';

  @override
  String get homeOpenChats => 'Abrir chats';

  @override
  String get homeGroupChat => 'Chat en grupo';

  @override
  String get homeJoinChat => 'Entrar en un chat';

  @override
  String get homeChatId => 'ID del chat (opcional)';

  @override
  String get homeChatIdHint =>
      'p. ej. 550e8400-e29b-41d4-a716-446655440000 (déjelo vacío para crear uno nuevo)';

  @override
  String get homeOtherUserId => 'ID del otro usuario (sin ID de chat)';

  @override
  String get homeOtherUserIdHint => 'p. ej. 1, 2, 3…';

  @override
  String get homeOtherUserType => 'Tipo del otro usuario';

  @override
  String get homeOtherUserTypeHint => 'p. ej. admin, user';

  @override
  String get homeJoin => 'Entrar';

  @override
  String get homeProfile => 'Perfil';

  @override
  String get homeSignOut => 'Cerrar sesión';

  @override
  String homeSignOutError(String error) {
    return 'No se pudo cerrar la sesión: $error';
  }

  @override
  String get eventTabMenu => 'Menú';

  @override
  String get menuStateDraft => 'Borrador';

  @override
  String get menuStateSubmitted => 'Enviado';

  @override
  String get menuStateApproved => 'Aprobado';

  @override
  String menuChangeUntil(String date) {
    return 'Puede cambiarlo hasta el $date.';
  }

  @override
  String menuClosedOn(String date) {
    return 'Se cerró el $date.';
  }

  @override
  String menuIntro(String business) {
    return 'Elija un menú y sus platos. Guarde sobre la marcha y envíelo a $business cuando esté listo.';
  }

  @override
  String menuWaiting(String business) {
    return 'Enviado a $business, pendiente de aprobación. Si lo cambia, tendrá que enviarlo de nuevo.';
  }

  @override
  String menuApproved(String business) {
    return 'Este menú fue aprobado por $business. Para cambiarlo, contacte con la empresa.';
  }

  @override
  String menuDeadlinePassed(String business) {
    return 'El plazo ha terminado. Para cambiar el menú, contacte con $business.';
  }

  @override
  String get menuReadOnly =>
      'Este evento fue liberado: su menú se puede consultar, no cambiar.';

  @override
  String get menuNoneOffered =>
      'Todavía no se ha ofrecido ningún menú para este evento.';

  @override
  String get menuChooseTitle => 'Elija su menú';

  @override
  String get menuChildrenTitle => 'Menú infantil';

  @override
  String get menuChildrenHint =>
      'Los invitados marcados como niños comen el menú infantil si elige uno.';

  @override
  String get menuNoChildMenu => 'Sin menú infantil';

  @override
  String get menuNoChildMenuHint => 'Los niños comen el menú de adultos.';

  @override
  String menuPricePerPerson(String price) {
    return '$price por persona';
  }

  @override
  String get menuChosen => 'Elegido';

  @override
  String menuChooseExactly(int count) {
    return 'Elija $count';
  }

  @override
  String menuChooseUpTo(int max) {
    return 'Elija hasta $max';
  }

  @override
  String menuChooseRange(int min, int max) {
    return 'Elija de $min a $max';
  }

  @override
  String get menuPerGuestHint =>
      'Cada invitado recibe uno de los platos que elija. Sugerimos uno según sus necesidades, y puede cambiarlo en la pestaña Invitados.';

  @override
  String get menuServedToAll => 'Todo lo que elija se sirve a todos.';

  @override
  String menuExtraPrice(String price) {
    return '+$price por persona';
  }

  @override
  String menuContains(String allergens) {
    return 'Contiene: $allergens';
  }

  @override
  String menuGroupTooFew(int min) {
    return 'Elija al menos $min.';
  }

  @override
  String menuGroupTooMany(int max) {
    return 'Elija como máximo $max.';
  }

  @override
  String get menuGroupInvalid =>
      'Algo elegido aquí ya no se ofrece. Revise esta parte.';

  @override
  String get menuMissing => 'Elija primero un menú.';

  @override
  String get menuChildInvalid =>
      'Ese menú infantil ya no se ofrece. Elija otro.';

  @override
  String get menuSaveDraft => 'Guardar borrador';

  @override
  String menuSendTo(String business) {
    return 'Enviar a $business';
  }

  @override
  String get menuUnsaved => 'Cambios sin guardar';

  @override
  String get menuDiscard => 'Descartar';

  @override
  String get menuSaved => 'Menú guardado como borrador.';

  @override
  String menuSubmitted(String business) {
    return 'Menú enviado a $business.';
  }

  @override
  String get menuIncomplete =>
      'El menú aún no está completo: vea lo marcado en rojo.';

  @override
  String get menuConflictTitle => 'El menú cambió';

  @override
  String get menuConflictBody =>
      'Alguien guardó este menú mientras usted lo cambiaba. Se ha vuelto a cargar: revíselo y haga de nuevo sus cambios.';

  @override
  String get menuTotalsTitle => 'Totales';

  @override
  String menuAdultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adultos',
      one: '1 adulto',
    );
    return '$_temp0';
  }

  @override
  String menuChildrenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count niños',
      one: '1 niño',
    );
    return '$_temp0';
  }

  @override
  String get menuTotalsWho =>
      'Cuentan los invitados que asisten o que aún no han respondido.';

  @override
  String get menuPlates => 'Raciones por plato';

  @override
  String get menuEstimatedTotal => 'Total estimado';

  @override
  String get menuEstimateNote =>
      'Solo una estimación: no es un presupuesto ni una factura.';

  @override
  String get menuTotalsAfterSave => 'Los totales se actualizan al guardar.';

  @override
  String get menuDishSaved => 'Plato guardado.';

  @override
  String get tagGlutenFree => 'Sin gluten';

  @override
  String get tagLactoseFree => 'Sin lactosa';

  @override
  String get allergenGluten => 'Gluten';

  @override
  String get allergenCrustaceans => 'Crustáceos';

  @override
  String get allergenEggs => 'Huevos';

  @override
  String get allergenFish => 'Pescado';

  @override
  String get allergenPeanuts => 'Cacahuetes';

  @override
  String get allergenSoy => 'Soja';

  @override
  String get allergenMilk => 'Leche';

  @override
  String get allergenNuts => 'Frutos de cáscara';

  @override
  String get allergenCelery => 'Apio';

  @override
  String get allergenMustard => 'Mostaza';

  @override
  String get allergenSesame => 'Sésamo';

  @override
  String get allergenSulphites => 'Sulfitos';

  @override
  String get allergenLupin => 'Altramuces';

  @override
  String get allergenMolluscs => 'Moluscos';

  @override
  String get dishSuggested => 'sugerido';

  @override
  String dishLine(String course, String dish) {
    return '$course: $dish';
  }

  @override
  String dishChooseTitle(String name) {
    return 'Plato de $name';
  }

  @override
  String get dishUseSuggestion => 'Usar la sugerencia';

  @override
  String get dishUseSuggestionHint =>
      'Elegido según las necesidades del invitado.';

  @override
  String get errorMenuLocked =>
      'El menú ya no se puede cambiar: fue aprobado o su plazo terminó.';

  @override
  String get errorModuleOff => 'Esto ya no está disponible para este evento.';

  @override
  String get errorMenuIncomplete => 'El menú aún no está completo.';

  @override
  String get errorVersionConflict =>
      'Alguien cambió esto mientras tanto. Se ha vuelto a cargar.';

  @override
  String get eventNothingHere => 'Todavía no hay nada que ver en este evento.';

  @override
  String get menuRetired => 'Ya no se ofrece';

  @override
  String get menuChosenRetired =>
      'El menú elegido ya no se ofrece. Elija otro.';

  @override
  String dishPhotos(String name) {
    return 'Fotos de $name';
  }

  @override
  String dishPhotoPosition(int index, int count) {
    return '$index de $count';
  }

  @override
  String get dishPhotoPrevious => 'Foto anterior';

  @override
  String get dishPhotoNext => 'Foto siguiente';

  @override
  String get eventTabPayments => 'Pagos';

  @override
  String get paymentsSimulatedBanner =>
      'Los pagos aquí son simulados: no se cobra dinero.';

  @override
  String paymentsNone(String business) {
    return '$business todavía no ha añadido ningún cargo a este evento.';
  }

  @override
  String get paymentsTotal => 'Total';

  @override
  String get paymentsPaid => 'Pagado';

  @override
  String get paymentsOutstanding => 'Pendiente';

  @override
  String get paymentsOverdue => 'Vencido';

  @override
  String chargeDue(String date) {
    return 'Vence el $date';
  }

  @override
  String get chargeNoDueDate => 'Sin fecha de vencimiento';

  @override
  String get chargeStatePending => 'Pendiente';

  @override
  String get chargeStatePaid => 'Pagado';

  @override
  String get chargeStateCancelled => 'Cancelado';

  @override
  String chargePaidSimulated(String date) {
    return 'Pagado el $date (simulado)';
  }

  @override
  String chargePaidManual(String business, String date) {
    return 'Marcado como pagado por $business el $date';
  }

  @override
  String chargeReference(String reference) {
    return 'Referencia $reference';
  }

  @override
  String get chargePay => 'Pagar';

  @override
  String get payDialogTitle => 'Pagar este cargo';

  @override
  String get paySimulatedLine => 'Pago simulado: no se mueve dinero.';

  @override
  String get paySimulateSuccess => 'Simular un pago correcto';

  @override
  String get paySimulateDecline => 'Simular un pago rechazado';

  @override
  String get payResultSucceeded =>
      'El pago simulado se completó y el cargo figura como pagado.';

  @override
  String get payDeclined =>
      'El pago simulado fue rechazado. No se cobró nada y el cargo sigue pendiente.';

  @override
  String paySucceeded(String reference) {
    return 'Pago simulado. Referencia $reference.';
  }

  @override
  String get errorChargeClosed =>
      'Este cargo ya no está abierto: mientras tanto se pagó o se canceló.';

  @override
  String get errorPaymentsUnavailable =>
      'Los pagos no están disponibles en este momento.';

  @override
  String get homeNothingYet => 'Todavía no hay nada aquí.';

  @override
  String prospectIntro(String business) {
    return 'Aquí puede leer y responder a las propuestas que le envía $business. Cuando acepte una, su evento también aparecerá aquí.';
  }

  @override
  String levelProspect(String business) {
    return 'Lea y responda a las propuestas que le envía $business.';
  }

  @override
  String get proposalsTitle => 'Propuestas';

  @override
  String proposalsNone(String business) {
    return '$business todavía no le ha enviado ninguna propuesta.';
  }

  @override
  String get proposalStateSent => 'Esperando su respuesta';

  @override
  String get proposalStateAccepted => 'Aceptada';

  @override
  String get proposalStateDeclined => 'Rechazada';

  @override
  String get proposalStateExpired => 'Caducada';

  @override
  String proposalNumber(String number, int version) {
    return '$number · versión $version';
  }

  @override
  String proposalValidUntil(String date) {
    return 'Válida hasta el $date';
  }

  @override
  String proposalAcceptedOn(String date) {
    return 'Aceptada el $date';
  }

  @override
  String proposalMissing(String business) {
    return 'Esta propuesta ya no está disponible. Puede que $business la haya sustituido por una nueva versión.';
  }

  @override
  String get proposalAnswerHint =>
      'Lea la propuesta y sus términos; después, acéptela y fírmela, o recházela.';

  @override
  String get proposalEventTitle => 'Su evento';

  @override
  String proposalGuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitados (estimación)',
      one: '1 invitado (estimación)',
    );
    return '$_temp0';
  }

  @override
  String get proposalLinesTitle => 'Qué incluye';

  @override
  String proposalLineQuantity(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String get proposalSubtotal => 'Subtotal';

  @override
  String get proposalDiscount => 'Descuento';

  @override
  String proposalTax(String rate) {
    return 'Impuestos ($rate%)';
  }

  @override
  String get proposalTotal => 'Total';

  @override
  String get proposalScheduleTitle => 'Calendario de pagos';

  @override
  String get proposalTermsTitle => 'Términos y condiciones';

  @override
  String get proposalOpenPdf => 'Abrir el PDF';

  @override
  String get proposalOpenSignedPdf => 'Abrir la copia firmada';

  @override
  String get proposalPdfNotOpened =>
      'El PDF se ha descargado, pero ninguna aplicación de este dispositivo ha podido abrirlo.';

  @override
  String get proposalAccept => 'Aceptar y firmar';

  @override
  String get proposalDecline => 'Rechazar';

  @override
  String proposalAcceptIntro(String business) {
    return 'Al firmar, acepta esta propuesta y sus términos. $business guarda un registro de su nombre, la fecha y la hora, y el documento que se le mostró.';
  }

  @override
  String get proposalSignerName => 'Su nombre completo';

  @override
  String get proposalAgree => 'He leído y acepto esta propuesta y sus términos';

  @override
  String proposalFingerprint(String hash) {
    return 'Huella del documento (SHA-256): $hash';
  }

  @override
  String get proposalNoDocument =>
      'El documento aún no está listo. Inténtelo de nuevo en un momento.';

  @override
  String get proposalAcceptedToast => 'Propuesta aceptada y firmada.';

  @override
  String proposalNowClient(String business) {
    return 'Ya es cliente de $business. Su evento está en su portal.';
  }

  @override
  String get proposalGoToPortal => 'Ir a su portal';

  @override
  String get proposalDeclineTitle => 'Rechazar esta propuesta';

  @override
  String proposalDeclineIntro(String business) {
    return '$business sabrá que la ha rechazado. Si quiere, puede decirle por qué.';
  }

  @override
  String get proposalDeclineReason => 'Motivo (opcional)';

  @override
  String get proposalDeclineConfirm => 'Rechazar la propuesta';

  @override
  String get proposalDeclinedToast => 'Propuesta rechazada.';

  @override
  String proposalSignedBy(String name, String date) {
    return 'Aceptada y firmada por $name el $date.';
  }

  @override
  String proposalRecordedBy(String business, String date) {
    return 'Aceptada el $date, registrada por $business.';
  }

  @override
  String get proposalDeclinedNote => 'Rechazó esta propuesta.';

  @override
  String proposalDeclineReasonNote(String reason) {
    return 'Su motivo: $reason';
  }

  @override
  String proposalExpiredNote(String business) {
    return 'Esta propuesta ha caducado. Pida una nueva a $business.';
  }

  @override
  String get errorProposalChanged =>
      'Esta propuesta ha cambiado desde que la abrió. Se ha vuelto a cargar: léala de nuevo antes de firmar.';

  @override
  String get errorProposalExpired =>
      'Esta propuesta ha caducado y ya no se puede aceptar. Pida una nueva a la empresa.';

  @override
  String get errorProposalClosed =>
      'Esta propuesta ya no está abierta: se retiró, se aceptó o se rechazó mientras tanto.';

  @override
  String get errorDateTaken =>
      'La fecha ya no está disponible; se ha avisado a la empresa. No se ha firmado nada.';
}
