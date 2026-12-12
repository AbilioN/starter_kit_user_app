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
      'Esta empresa todavía no le ha abierto su portal.';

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
}
