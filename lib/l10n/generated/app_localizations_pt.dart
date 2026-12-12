// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Starter Kit';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonSaved => 'Guardado.';

  @override
  String get commonRetry => 'Tentar de novo';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonBack => 'Voltar';

  @override
  String get pageNotFound => 'Página não encontrada';

  @override
  String get errorGeneric => 'Algo correu mal. Tente de novo.';

  @override
  String get errorNetwork =>
      'Não foi possível contactar o servidor. Verifique a ligação e tente de novo.';

  @override
  String get errorSessionEnded =>
      'A sua sessão terminou. Inicie sessão de novo.';

  @override
  String get errorInvalidCredentials => 'E-mail ou palavra-passe errados.';

  @override
  String get errorEmailTaken => 'Já existe uma conta com este e-mail.';

  @override
  String get errorInvalidCode => 'Esse código não está certo ou expirou.';

  @override
  String get errorEmailNotVerified => 'Verifique primeiro o seu e-mail.';

  @override
  String get errorNotAClient => 'Disponível quando for cliente desta empresa.';

  @override
  String get errorInvitationExpired =>
      'Este convite expirou. Peça um novo à empresa.';

  @override
  String get errorInvitationUsed =>
      'Este convite já foi aceite por outra conta.';

  @override
  String get errorContactLinked =>
      'Este convite pertence a alguém já ligado a outra conta.';

  @override
  String get errorAccountLinked =>
      'A sua conta já está ligada a outro contacto nesta empresa.';

  @override
  String get errorNotFound => 'Não encontrado.';

  @override
  String get errorInvitationNotFound =>
      'Este convite não existe. Verifique o código e tente de novo.';

  @override
  String get errorBusinessNotFound => 'Esta empresa não está no diretório.';

  @override
  String get errorTooManyRequests =>
      'Demasiadas tentativas. Aguarde um momento e tente de novo.';

  @override
  String get errorReleased =>
      'Este evento foi libertado: pode ser consultado, não alterado.';

  @override
  String get errorNotAdaptable => 'Este espaço não pode ser reorganizado.';

  @override
  String get errorSeatTaken => 'Esse lugar já está ocupado.';

  @override
  String errorTooManyGuests(int max) {
    return 'No máximo $max nomes de cada vez.';
  }

  @override
  String get errorInvalidMessage =>
      'Escreva uma mensagem com até 2000 caracteres.';

  @override
  String get fieldName => 'Nome';

  @override
  String get fieldEmail => 'E-mail';

  @override
  String get fieldPassword => 'Palavra-passe';

  @override
  String get fieldNewPassword => 'Nova palavra-passe';

  @override
  String get fieldCode => 'Código';

  @override
  String get validationRequired => 'Obrigatório';

  @override
  String get validationEmail => 'Introduza um e-mail válido.';

  @override
  String get validationPasswordMin => 'Pelo menos 8 caracteres.';

  @override
  String get validationCode => 'Introduza o código de 6 dígitos.';

  @override
  String get signInTitle => 'Iniciar sessão';

  @override
  String get signInSubtitle =>
      'Uma conta para todas as empresas com quem trabalha.';

  @override
  String get signInButton => 'Entrar';

  @override
  String get signInForgot => 'Esqueceu a palavra-passe?';

  @override
  String get signInCreateAccount => 'Ainda não tem conta? Crie uma';

  @override
  String get signInWorkspace => 'Entrar num espaço de trabalho';

  @override
  String get signInWorkspaceHint =>
      'Se uma empresa lhe deu o nome de um espaço de trabalho e uma palavra-passe.';

  @override
  String get signInBrowse => 'Ver empresas';

  @override
  String get signInInvitation => 'Tenho um convite';

  @override
  String get createAccountTitle => 'Criar uma conta';

  @override
  String get createAccountButton => 'Criar conta';

  @override
  String get createAccountHaveOne => 'Já tem conta? Inicie sessão';

  @override
  String get verifyTitle => 'Verifique o seu e-mail';

  @override
  String verifyBody(String email) {
    return 'Introduza o código de 6 dígitos que enviámos para $email.';
  }

  @override
  String get verifyButton => 'Verificar';

  @override
  String get verifyResend => 'Enviar um novo código';

  @override
  String get verifyResent =>
      'Se este endereço tiver conta, vai receber um novo código.';

  @override
  String get verifyLater => 'Mais tarde';

  @override
  String get verifyDone => 'E-mail verificado.';

  @override
  String get forgotTitle => 'Esqueceu a palavra-passe';

  @override
  String get forgotBody =>
      'Introduza o seu e-mail e enviamos-lhe um código para escolher uma nova palavra-passe.';

  @override
  String get forgotSend => 'Enviar código';

  @override
  String get resetTitle => 'Escolha uma nova palavra-passe';

  @override
  String resetBody(String email) {
    return 'Introduza o código que enviámos para $email e a nova palavra-passe.';
  }

  @override
  String get resetButton => 'Definir palavra-passe';

  @override
  String get resetDone => 'Palavra-passe alterada. Inicie sessão com a nova.';

  @override
  String get navDirectory => 'Diretório';

  @override
  String get navMyBusinesses => 'As minhas empresas';

  @override
  String get navAccount => 'Conta';

  @override
  String get directoryTitle => 'Empresas';

  @override
  String get directorySearch => 'Procurar por nome ou cidade';

  @override
  String get directoryAllKinds => 'Todas';

  @override
  String get directoryEmpty => 'Nenhuma empresa corresponde.';

  @override
  String get kindWeddings => 'Casamentos';

  @override
  String get kindCorporateEvents => 'Eventos empresariais';

  @override
  String get kindConcerts => 'Concertos';

  @override
  String get kindVenues => 'Espaços';

  @override
  String get kindOther => 'Outros';

  @override
  String get businessSendMessage => 'Enviar uma mensagem';

  @override
  String get businessMessageField => 'Mensagem';

  @override
  String get businessMessageHint =>
      'O que está a planear? Datas, número de convidados…';

  @override
  String get businessPhoneField => 'Telefone (opcional)';

  @override
  String get businessSend => 'Enviar';

  @override
  String get businessSent =>
      'Mensagem enviada. A empresa vai entrar em contacto consigo.';

  @override
  String get businessVerifyFirst =>
      'Verifique o seu e-mail para enviar uma mensagem.';

  @override
  String get businessVerifyNow => 'Verificar agora';

  @override
  String get businessSignInToMessage =>
      'Inicie sessão para enviar uma mensagem a esta empresa.';

  @override
  String get businessOpen => 'Abrir';

  @override
  String get myBusinessesTitle => 'As minhas empresas';

  @override
  String get myBusinessesEmpty =>
      'Ainda não está ligado a nenhuma empresa. Encontre uma no diretório ou aceite um convite.';

  @override
  String get levelInterested => 'Pedido enviado';

  @override
  String get levelClient => 'Cliente';

  @override
  String get levelEnded => 'Acesso terminado';

  @override
  String get levelUnknown => 'Pendente';

  @override
  String get invitationTitle => 'Tenho um convite';

  @override
  String get invitationPasteHint => 'Cole o código do e-mail do convite.';

  @override
  String get invitationField => 'Código do convite';

  @override
  String get invitationFind => 'Procurar o convite';

  @override
  String invitationFrom(String business) {
    return '$business convidou-o';
  }

  @override
  String invitationSentTo(String email) {
    return 'Enviado para $email';
  }

  @override
  String get invitationAccept => 'Aceitar';

  @override
  String get invitationAccepted => 'Convite aceite.';

  @override
  String get invitationExpired => 'Este convite expirou.';

  @override
  String get invitationAlreadyAccepted => 'Este convite já foi aceite.';

  @override
  String get invitationSignInFirst =>
      'Inicie sessão ou crie uma conta para o aceitar.';

  @override
  String get accountTitle => 'Conta';

  @override
  String get accountVerified => 'E-mail verificado';

  @override
  String get accountNotVerified => 'E-mail por verificar';

  @override
  String get accountVerify => 'Verificar e-mail';

  @override
  String get accountLanguage => 'Idioma';

  @override
  String get accountSignOut => 'Terminar sessão';

  @override
  String get portalEventsEmpty => 'Ainda sem eventos.';

  @override
  String get eventsTitle => 'Eventos';

  @override
  String get eventUntitled => 'Evento sem título';

  @override
  String get eventStateHeld => 'Reservado';

  @override
  String get eventStateConfirmed => 'Confirmado';

  @override
  String get eventStateReleased => 'Libertado';

  @override
  String eventHeldUntil(String date) {
    return 'Reservado até $date';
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
      other: '$count lugares',
      one: '1 lugar',
    );
    return '$_temp0';
  }

  @override
  String get eventTabPlan => 'Planta';

  @override
  String get eventTabGuests => 'Convidados';

  @override
  String get eventTabSeating => 'Lugares';

  @override
  String get eventNoPlan => 'Este evento não tem planta.';

  @override
  String get eventReadOnly => 'Este evento pode ser consultado, não alterado.';

  @override
  String get planEditHint =>
      'Toque numa peça de mobiliário para a selecionar e arraste-a para a mover.';

  @override
  String get planAdd => 'Adicionar mobiliário';

  @override
  String get planRotateLeft => 'Rodar para a esquerda';

  @override
  String get planRotateRight => 'Rodar para a direita';

  @override
  String get planRemove => 'Remover';

  @override
  String get planSave => 'Guardar planta';

  @override
  String get planDiscard => 'Descartar alterações';

  @override
  String get planSaved => 'Planta guardada.';

  @override
  String get planUnsaved => 'Alterações por guardar';

  @override
  String get planPaletteEmpty =>
      'Esta empresa não tem mobiliário para adicionar.';

  @override
  String planSoldSeat(String seats) {
    return 'Esta alteração remove lugares vendidos ($seats). Peça à empresa que mude essas vendas primeiro.';
  }

  @override
  String get planUnseatTitle => 'Convidados perdem o lugar';

  @override
  String planUnseatBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count convidados estão sentados em lugares que esta alteração remove.',
      one: 'Um convidado está sentado num lugar que esta alteração remove.',
    );
    return '$_temp0';
  }

  @override
  String get planUnseatKeep => 'Continuar a editar';

  @override
  String get planUnseatConfirm => 'Guardar e tirá-los do lugar';

  @override
  String get planUnseatKept => 'Não guardado: nenhum convidado perdeu o lugar.';

  @override
  String get planConflictTitle => 'A planta mudou';

  @override
  String get planConflictBody =>
      'Alguém guardou esta planta enquanto editava. Recarregue para ver essa versão; as suas alterações aqui perdem-se.';

  @override
  String planConflictBodyBy(String name) {
    return '$name guardou esta planta enquanto editava. Recarregue para ver essa versão; as suas alterações aqui perdem-se.';
  }

  @override
  String get planReload => 'Recarregar';

  @override
  String get categoryTable => 'Mesas';

  @override
  String get categoryRow => 'Filas';

  @override
  String get categorySeating => 'Assentos';

  @override
  String get categoryShape => 'Formas';

  @override
  String get categoryStructure => 'Estrutura';

  @override
  String get categoryZone => 'Zonas';

  @override
  String get categoryService => 'Serviço';

  @override
  String get categoryDecor => 'Decoração';

  @override
  String get categoryMarker => 'Marcadores';

  @override
  String get categoryAnnotation => 'Notas';

  @override
  String get categoryOther => 'Outros';

  @override
  String get seatFree => 'Livre';

  @override
  String get seatMine => 'Meu convidado';

  @override
  String get seatTaken => 'Ocupado';

  @override
  String seatLabel(String seat) {
    return 'Lugar $seat';
  }

  @override
  String get seatTakenBody => 'Este lugar está ocupado.';

  @override
  String get seatChooseGuest => 'Quem se senta aqui?';

  @override
  String get seatEmpty => 'Libertar o lugar';

  @override
  String get seatSeated => 'Convidado sentado.';

  @override
  String get seatEmptied => 'Lugar libertado.';

  @override
  String seatSeatedAt(String name, String seat) {
    return '$name fica no lugar $seat.';
  }

  @override
  String get seatNotSeated => 'Sem lugar';

  @override
  String get seatAction => 'Sentar…';

  @override
  String get seatUnseat => 'Tirar do lugar';

  @override
  String seatTitle(String name) {
    return 'Sentar $name';
  }

  @override
  String get seatLabelField => 'Etiqueta do lugar';

  @override
  String get seatLabelHint =>
      'Como a planta a mostra: C12 numa fila, 7 · 4 na mesa 7.';

  @override
  String seatUnknown(String labels) {
    return 'Nenhum lugar tem a etiqueta $labels.';
  }

  @override
  String seatAmbiguous(String labels) {
    return 'Vários lugares respondem a $labels. Peça à empresa que lhes dê etiquetas diferentes.';
  }

  @override
  String seatLabelTaken(String labels) {
    return '$labels está ocupado.';
  }

  @override
  String get seatOneSeat => 'Escreva a etiqueta de um lugar.';

  @override
  String get seatingNoGuests =>
      'Adicione primeiro convidados, no separador Convidados.';

  @override
  String get seatingHint => 'Toque num lugar para escolher quem se senta lá.';

  @override
  String guestsCounter(int guests, int seated) {
    return '$guests convidados · $seated sentados';
  }

  @override
  String get guestsAdd => 'Adicionar convidado';

  @override
  String get guestsEdit => 'Editar convidado';

  @override
  String get guestsPaste => 'Colar uma lista';

  @override
  String get guestsSearch => 'Procurar um convidado ou um grupo';

  @override
  String get guestsNone => 'Ainda sem convidados.';

  @override
  String get guestsNoMatch => 'Nenhum convidado corresponde.';

  @override
  String get guestName => 'Nome';

  @override
  String get guestGroup => 'Grupo';

  @override
  String get guestGroupHint =>
      'Uma família ou um grupo, para os sentar juntos.';

  @override
  String get guestTags => 'Necessidades';

  @override
  String get guestAllergy => 'Alergias e dieta';

  @override
  String get guestRsvp => 'Resposta';

  @override
  String get guestsPasteTitle => 'Colar uma lista de convidados';

  @override
  String get guestsPasteField => 'Nomes';

  @override
  String get guestsPasteHint => 'Um nome por linha.';

  @override
  String get guestsPasteGroup => 'Grupo para todos (opcional)';

  @override
  String guestsPasteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nomes',
      one: '1 nome',
    );
    return '$_temp0';
  }

  @override
  String get guestsPasteAdd => 'Adicionar convidados';

  @override
  String guestsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count convidados adicionados.',
      one: '1 convidado adicionado.',
    );
    return '$_temp0';
  }

  @override
  String get guestRemoved => 'Convidado removido.';

  @override
  String get guestDeleteTitle => 'Remover este convidado?';

  @override
  String guestDeleteBody(String name) {
    return '$name sai da lista de convidados e o seu lugar fica livre.';
  }

  @override
  String get tagChild => 'Criança';

  @override
  String get tagVegetarian => 'Vegetariano';

  @override
  String get tagVegan => 'Vegano';

  @override
  String get tagAccessibleSeat => 'Lugar acessível';

  @override
  String get tagHighChair => 'Cadeira de bebé';

  @override
  String get rsvpPending => 'Sem resposta';

  @override
  String get rsvpYes => 'Vai';

  @override
  String get rsvpNo => 'Não vai';

  @override
  String get homeWelcome => 'Bem-vindo!';

  @override
  String homeWelcomeTo(String workspace) {
    return 'Bem-vindo a $workspace!';
  }

  @override
  String get homeChoose => 'Escolha por onde começar.';

  @override
  String get homeOpenChats => 'Abrir conversas';

  @override
  String get homeGroupChat => 'Conversa em grupo';

  @override
  String get homeJoinChat => 'Entrar numa conversa';

  @override
  String get homeChatId => 'ID da conversa (opcional)';

  @override
  String get homeChatIdHint =>
      'ex.: 550e8400-e29b-41d4-a716-446655440000 (deixe vazio para criar uma nova)';

  @override
  String get homeOtherUserId => 'ID do outro utilizador (sem ID de conversa)';

  @override
  String get homeOtherUserIdHint => 'ex.: 1, 2, 3…';

  @override
  String get homeOtherUserType => 'Tipo do outro utilizador';

  @override
  String get homeOtherUserTypeHint => 'ex.: admin, user';

  @override
  String get homeJoin => 'Entrar';

  @override
  String get homeProfile => 'Perfil';

  @override
  String get homeSignOut => 'Terminar sessão';

  @override
  String homeSignOutError(String error) {
    return 'Não foi possível terminar a sessão: $error';
  }

  @override
  String get eventTabMenu => 'Menu';

  @override
  String get menuStateDraft => 'Rascunho';

  @override
  String get menuStateSubmitted => 'Enviado';

  @override
  String get menuStateApproved => 'Aprovado';

  @override
  String menuChangeUntil(String date) {
    return 'Pode alterá-lo até $date.';
  }

  @override
  String menuClosedOn(String date) {
    return 'Fechou a $date.';
  }

  @override
  String menuIntro(String business) {
    return 'Escolha um menu e os seus pratos. Vá guardando e envie-o para $business quando estiver pronto.';
  }

  @override
  String menuWaiting(String business) {
    return 'Enviado para $business, a aguardar aprovação. Se o alterar, terá de o enviar de novo.';
  }

  @override
  String menuApproved(String business) {
    return 'Este menu foi aprovado por $business. Para o alterar, entre em contacto com a empresa.';
  }

  @override
  String menuDeadlinePassed(String business) {
    return 'O prazo terminou. Para alterar o menu, entre em contacto com $business.';
  }

  @override
  String get menuReadOnly =>
      'Este evento foi libertado: o menu pode ser consultado, não alterado.';

  @override
  String get menuNoneOffered =>
      'Ainda não foi proposto nenhum menu para este evento.';

  @override
  String get menuChooseTitle => 'Escolha o seu menu';

  @override
  String get menuChildrenTitle => 'Menu infantil';

  @override
  String get menuChildrenHint =>
      'Os convidados marcados como crianças comem o menu infantil, se escolher um.';

  @override
  String get menuNoChildMenu => 'Sem menu infantil';

  @override
  String get menuNoChildMenuHint => 'As crianças comem o menu de adulto.';

  @override
  String menuPricePerPerson(String price) {
    return '$price por pessoa';
  }

  @override
  String get menuChosen => 'Escolhido';

  @override
  String menuChooseExactly(int count) {
    return 'Escolha $count';
  }

  @override
  String menuChooseUpTo(int max) {
    return 'Escolha até $max';
  }

  @override
  String menuChooseRange(int min, int max) {
    return 'Escolha de $min a $max';
  }

  @override
  String get menuPerGuestHint =>
      'Cada convidado recebe um dos pratos que escolher. Sugerimos um a partir das necessidades de cada um, e pode alterá-lo no separador Convidados.';

  @override
  String get menuServedToAll => 'Tudo o que escolher é servido a todos.';

  @override
  String menuExtraPrice(String price) {
    return '+$price por pessoa';
  }

  @override
  String menuContains(String allergens) {
    return 'Contém: $allergens';
  }

  @override
  String menuGroupTooFew(int min) {
    return 'Escolha pelo menos $min.';
  }

  @override
  String menuGroupTooMany(int max) {
    return 'Escolha no máximo $max.';
  }

  @override
  String get menuGroupInvalid =>
      'Algo escolhido aqui já não está disponível. Reveja esta parte.';

  @override
  String get menuMissing => 'Escolha primeiro um menu.';

  @override
  String get menuChildInvalid =>
      'Esse menu infantil já não está disponível. Escolha outro.';

  @override
  String get menuSaveDraft => 'Guardar rascunho';

  @override
  String menuSendTo(String business) {
    return 'Enviar para $business';
  }

  @override
  String get menuUnsaved => 'Alterações por guardar';

  @override
  String get menuDiscard => 'Descartar';

  @override
  String get menuSaved => 'Menu guardado como rascunho.';

  @override
  String menuSubmitted(String business) {
    return 'Menu enviado para $business.';
  }

  @override
  String get menuIncomplete =>
      'O menu ainda não está completo: veja o que está assinalado a vermelho.';

  @override
  String get menuConflictTitle => 'O menu mudou';

  @override
  String get menuConflictBody =>
      'Alguém guardou este menu enquanto o estava a alterar. Foi recarregado: reveja-o e volte a fazer as suas alterações.';

  @override
  String get menuTotalsTitle => 'Totais';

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
      other: '$count crianças',
      one: '1 criança',
    );
    return '$_temp0';
  }

  @override
  String get menuTotalsWho =>
      'Contam os convidados que vêm ou que ainda não responderam.';

  @override
  String get menuPlates => 'Doses por prato';

  @override
  String get menuEstimatedTotal => 'Total estimado';

  @override
  String get menuEstimateNote =>
      'Apenas uma estimativa: não é um orçamento nem uma fatura.';

  @override
  String get menuTotalsAfterSave => 'Os totais atualizam-se quando guardar.';

  @override
  String get menuDishSaved => 'Prato guardado.';

  @override
  String get tagGlutenFree => 'Sem glúten';

  @override
  String get tagLactoseFree => 'Sem lactose';

  @override
  String get allergenGluten => 'Glúten';

  @override
  String get allergenCrustaceans => 'Crustáceos';

  @override
  String get allergenEggs => 'Ovos';

  @override
  String get allergenFish => 'Peixe';

  @override
  String get allergenPeanuts => 'Amendoins';

  @override
  String get allergenSoy => 'Soja';

  @override
  String get allergenMilk => 'Leite';

  @override
  String get allergenNuts => 'Frutos de casca rija';

  @override
  String get allergenCelery => 'Aipo';

  @override
  String get allergenMustard => 'Mostarda';

  @override
  String get allergenSesame => 'Sésamo';

  @override
  String get allergenSulphites => 'Sulfitos';

  @override
  String get allergenLupin => 'Tremoço';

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
    return 'Prato de $name';
  }

  @override
  String get dishUseSuggestion => 'Usar a sugestão';

  @override
  String get dishUseSuggestionHint =>
      'Escolhido a partir das necessidades do convidado.';

  @override
  String get errorMenuLocked =>
      'O menu já não pode ser alterado: foi aprovado ou o prazo terminou.';

  @override
  String get errorModuleOff => 'Isto já não está disponível para este evento.';

  @override
  String get errorMenuIncomplete => 'O menu ainda não está completo.';

  @override
  String get errorVersionConflict =>
      'Alguém alterou isto entretanto. Foi recarregado.';

  @override
  String get eventNothingHere => 'Ainda não há nada para ver neste evento.';

  @override
  String get menuRetired => 'Já não disponível';

  @override
  String get menuChosenRetired =>
      'O menu escolhido já não está disponível. Escolha outro.';

  @override
  String dishPhotos(String name) {
    return 'Fotografias de $name';
  }

  @override
  String dishPhotoPosition(int index, int count) {
    return '$index de $count';
  }

  @override
  String get dishPhotoPrevious => 'Fotografia anterior';

  @override
  String get dishPhotoNext => 'Fotografia seguinte';

  @override
  String get eventTabPayments => 'Pagamentos';

  @override
  String get paymentsSimulatedBanner =>
      'Os pagamentos aqui são simulados: não é cobrado dinheiro.';

  @override
  String paymentsNone(String business) {
    return '$business ainda não adicionou nenhuma cobrança a este evento.';
  }

  @override
  String get paymentsTotal => 'Total';

  @override
  String get paymentsPaid => 'Pago';

  @override
  String get paymentsOutstanding => 'Em falta';

  @override
  String get paymentsOverdue => 'Em atraso';

  @override
  String chargeDue(String date) {
    return 'Vence a $date';
  }

  @override
  String get chargeNoDueDate => 'Sem data de vencimento';

  @override
  String get chargeStatePending => 'Pendente';

  @override
  String get chargeStatePaid => 'Pago';

  @override
  String get chargeStateCancelled => 'Cancelado';

  @override
  String chargePaidSimulated(String date) {
    return 'Pago a $date (simulado)';
  }

  @override
  String chargePaidManual(String business, String date) {
    return 'Marcado como pago por $business a $date';
  }

  @override
  String chargeReference(String reference) {
    return 'Referência $reference';
  }

  @override
  String get chargePay => 'Pagar';

  @override
  String get payDialogTitle => 'Pagar esta cobrança';

  @override
  String get paySimulatedLine =>
      'Pagamento simulado: não se movimenta dinheiro.';

  @override
  String get paySimulateSuccess => 'Simular um pagamento bem-sucedido';

  @override
  String get paySimulateDecline => 'Simular um pagamento recusado';

  @override
  String get payResultSucceeded =>
      'O pagamento simulado foi aceite e a cobrança está marcada como paga.';

  @override
  String get payDeclined =>
      'O pagamento simulado foi recusado. Nada foi cobrado e a cobrança continua pendente.';

  @override
  String paySucceeded(String reference) {
    return 'Pagamento simulado. Referência $reference.';
  }

  @override
  String get errorChargeClosed =>
      'Esta cobrança já não está em aberto: entretanto foi paga ou cancelada.';

  @override
  String get errorPaymentsUnavailable =>
      'Os pagamentos não estão disponíveis de momento.';

  @override
  String get homeNothingYet => 'Ainda não há nada aqui.';

  @override
  String prospectIntro(String business) {
    return 'Aqui pode ler e responder às propostas que $business lhe envia. Quando aceitar uma, o seu evento também aparece aqui.';
  }

  @override
  String levelProspect(String business) {
    return 'Leia e responda às propostas que $business lhe envia.';
  }

  @override
  String get proposalsTitle => 'Propostas';

  @override
  String proposalsNone(String business) {
    return '$business ainda não lhe enviou nenhuma proposta.';
  }

  @override
  String get proposalStateSent => 'À sua espera';

  @override
  String get proposalStateAccepted => 'Aceite';

  @override
  String get proposalStateDeclined => 'Recusada';

  @override
  String get proposalStateExpired => 'Expirada';

  @override
  String proposalNumber(String number, int version) {
    return '$number · versão $version';
  }

  @override
  String proposalValidUntil(String date) {
    return 'Válida até $date';
  }

  @override
  String proposalAcceptedOn(String date) {
    return 'Aceite a $date';
  }

  @override
  String proposalMissing(String business) {
    return 'Esta proposta já não está disponível. $business pode tê-la substituído por uma nova versão.';
  }

  @override
  String get proposalAnswerHint =>
      'Leia a proposta e os seus termos e depois aceite e assine, ou recuse.';

  @override
  String get proposalEventTitle => 'O seu evento';

  @override
  String proposalGuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count convidados (estimativa)',
      one: '1 convidado (estimativa)',
    );
    return '$_temp0';
  }

  @override
  String get proposalLinesTitle => 'O que inclui';

  @override
  String proposalLineQuantity(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String get proposalSubtotal => 'Subtotal';

  @override
  String get proposalDiscount => 'Desconto';

  @override
  String proposalTax(String rate) {
    return 'Impostos ($rate%)';
  }

  @override
  String get proposalTotal => 'Total';

  @override
  String get proposalScheduleTitle => 'Plano de pagamentos';

  @override
  String get proposalTermsTitle => 'Termos e condições';

  @override
  String get proposalOpenPdf => 'Abrir o PDF';

  @override
  String get proposalOpenSignedPdf => 'Abrir a cópia assinada';

  @override
  String get proposalPdfNotOpened =>
      'O PDF foi transferido, mas nenhuma aplicação deste dispositivo o conseguiu abrir.';

  @override
  String get proposalAccept => 'Aceitar e assinar';

  @override
  String get proposalDecline => 'Recusar';

  @override
  String proposalAcceptIntro(String business) {
    return 'Ao assinar, aceita esta proposta e os seus termos. $business guarda um registo do seu nome, da data e hora e do documento que lhe foi mostrado.';
  }

  @override
  String get proposalSignerName => 'O seu nome completo';

  @override
  String get proposalAgree => 'Li e aceito esta proposta e os seus termos';

  @override
  String proposalFingerprint(String hash) {
    return 'Impressão digital do documento (SHA-256): $hash';
  }

  @override
  String get proposalNoDocument =>
      'O documento ainda não está pronto. Tente de novo dentro de momentos.';

  @override
  String get proposalAcceptedToast => 'Proposta aceite e assinada.';

  @override
  String proposalNowClient(String business) {
    return 'Agora é cliente de $business. O seu evento está no seu portal.';
  }

  @override
  String get proposalGoToPortal => 'Ir para o seu portal';

  @override
  String get proposalDeclineTitle => 'Recusar esta proposta';

  @override
  String proposalDeclineIntro(String business) {
    return '$business fica a saber que recusou. Se quiser, pode dizer-lhe porquê.';
  }

  @override
  String get proposalDeclineReason => 'Motivo (opcional)';

  @override
  String get proposalDeclineConfirm => 'Recusar a proposta';

  @override
  String get proposalDeclinedToast => 'Proposta recusada.';

  @override
  String proposalSignedBy(String name, String date) {
    return 'Aceite e assinada por $name a $date.';
  }

  @override
  String proposalRecordedBy(String business, String date) {
    return 'Aceite a $date, registada por $business.';
  }

  @override
  String get proposalDeclinedNote => 'Recusou esta proposta.';

  @override
  String proposalDeclineReasonNote(String reason) {
    return 'O seu motivo: $reason';
  }

  @override
  String proposalExpiredNote(String business) {
    return 'Esta proposta expirou. Peça uma nova a $business.';
  }

  @override
  String get errorProposalChanged =>
      'Esta proposta mudou desde que a abriu. Foi recarregada: leia-a de novo antes de assinar.';

  @override
  String get errorProposalExpired =>
      'Esta proposta expirou e já não pode ser aceite. Peça uma nova à empresa.';

  @override
  String get errorProposalClosed =>
      'Esta proposta já não está em aberto: foi retirada, aceite ou recusada entretanto.';

  @override
  String get errorDateTaken =>
      'A data já não está disponível; a empresa foi avisada. Nada foi assinado.';
}
