// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get adventPrizeClosed =>
      'O prazo do presente terminou. A caminhada segue aberta.';

  @override
  String adventPrizeConfirmed(int done, int total) {
    return '$done de $total cenas confirmadas';
  }

  @override
  String get adventPrizeEarnedGroup => 'Seu grupo chegou junto ao Natal.';

  @override
  String get adventPrizeEarnedPair =>
      'Você e sua dupla chegaram juntos ao Natal.';

  @override
  String get adventPrizeEarnedSolo =>
      'Você caminhou o Advento inteiro, um passo por dia.';

  @override
  String adventPrizeEarnedTitle(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months meses',
      one: '1 mês',
    );
    return 'Você ganhou $_temp0 de Peregrino+';
  }

  @override
  String get adventPrizeKept =>
      'Seus meses ficam guardados e entram quando sua assinatura terminar.';

  @override
  String get adventPrizeKicker => 'Presente do Advento';

  @override
  String adventPrizeMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months meses',
      one: '1 mês',
    );
    return '$_temp0';
  }

  @override
  String get adventPrizeNeedsLogin =>
      'Entre com sua conta para o presente valer.';

  @override
  String adventPrizePlusUntil(String date) {
    return 'Peregrino+ até $date';
  }

  @override
  String adventPrizePromise(int days, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months meses',
      one: '1 mês',
    );
    return 'Caminhe os $days dias do Advento e ganhe até $_temp0 de Peregrino+.';
  }

  @override
  String adventPrizeRosterBefore(String date) {
    return 'Dupla e grupo valem se estiverem formados até o fim do 1º dia ($date).';
  }

  @override
  String adventPrizeRosterGroup(int count) {
    return 'Você caminha em grupo. Com $count do grupo concluindo, cada um que concluir ganha 3 meses.';
  }

  @override
  String get adventPrizeRosterPair =>
      'Você caminha em dupla. Se os dois concluírem, cada um ganha 2 meses.';

  @override
  String get adventPrizeRosterSolo =>
      'Nesta estação você caminha sozinho. Ao concluir, ganha 1 mês.';

  @override
  String adventPrizeShareLine(int days, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months meses',
      one: '1 mês',
    );
    return 'Quem caminha os $days dias ganha até $_temp0 de Peregrino+. Em dupla ou em grupo, ganha mais.';
  }

  @override
  String adventPrizeStepADay(String date, int max) {
    return 'Um passo por dia; cada cena vale a partir do dia dela. Perdeu um dia? Dá para fazer depois, até $max cenas por dia, até $date.';
  }

  @override
  String adventPrizeTierGroup(int count) {
    return 'Concluir com $count+ do seu grupo';
  }

  @override
  String get adventPrizeTierPair => 'Concluir com sua dupla da Companhia';

  @override
  String get adventPrizeTierSolo => 'Concluir sozinho';

  @override
  String get adventPrizeUnconfirmed =>
      'Alguns dias não foram confirmados (sem internet, rápido demais ou além das cenas do dia). Refaça a cena com conexão para ela valer no presente.';

  @override
  String get adventPrizeWaitingOthers =>
      'Quando sua dupla ou seu grupo concluir, seu presente sobe.';

  @override
  String get appReportCategoryAccount => 'Conta e progresso';

  @override
  String get appReportCategoryBug => 'Algo não funciona';

  @override
  String get appReportCategoryOther => 'Outro';

  @override
  String get appReportCategorySubscription => 'Assinatura e compras';

  @override
  String get appReportCategorySuggestion => 'Sugestão';

  @override
  String get appReportCommentHint =>
      'O que você estava fazendo e o que deu errado…';

  @override
  String get appReportHintAccount =>
      'Login, sincronização ou progresso perdido';

  @override
  String get appReportHintBug =>
      'Tela travou, botão não responde, algo some ou fecha';

  @override
  String get appReportHintOther => 'Algo mais que não se encaixa acima';

  @override
  String get appReportHintSubscription =>
      'Peregrino+, cobrança ou restaurar compra';

  @override
  String get appReportHintSuggestion => 'Uma ideia para o Stway ficar melhor';

  @override
  String get appReportIntro =>
      'Conte o que aconteceu. A versão do app e o aparelho vão junto, para a gente conseguir reproduzir.';

  @override
  String get appReportSent => 'Relato enviado. Obrigado.';

  @override
  String get appReportTitle => 'Relatar um problema';

  @override
  String atlasAlsoCalled(String names) {
    return 'Também: $names';
  }

  @override
  String atlasAppears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aparece em $count versículos',
      one: 'Aparece em 1 versículo',
    );
    return '$_temp0';
  }

  @override
  String get atlasAttribution =>
      'Dados: STEPBible (Tyndale House) e OpenBible.info, CC BY 4.0. Mapa: Natural Earth.';

  @override
  String get atlasChild => 'filho ou filha';

  @override
  String get atlasFamily => 'Família';

  @override
  String get atlasFather => 'pai';

  @override
  String get atlasFirstMention => 'Primeira menção';

  @override
  String get atlasFound => 'Você já encontrou nas cenas';

  @override
  String get atlasLinkedPeople => 'Ligados a este lugar';

  @override
  String atlasMoreRefs(int count) {
    return '+$count';
  }

  @override
  String get atlasMostCited => 'Mais citados';

  @override
  String get atlasMother => 'mãe';

  @override
  String get atlasNoResults => 'Nenhum nome encontrado.';

  @override
  String get atlasOpen => 'Abrir o Atlas';

  @override
  String get atlasPartner => 'cônjuge';

  @override
  String get atlasPassageEmpty =>
      'Este trecho não cita pessoas nem lugares pelo nome.';

  @override
  String get atlasPassageTitle => 'Quem, onde e quando';

  @override
  String get atlasPeople => 'Personagens';

  @override
  String get atlasPerson => 'Pessoa';

  @override
  String get atlasPlace => 'Lugar';

  @override
  String get atlasPlaces => 'Lugares';

  @override
  String get atlasPlacesOf => 'Por onde passou';

  @override
  String get atlasReadLess => 'Ler menos';

  @override
  String get atlasReadMore => 'Ler mais';

  @override
  String get atlasSearchHint => 'Buscar nome';

  @override
  String get atlasSibling => 'irmão ou irmã';

  @override
  String get atlasSoonRow => 'Linha do tempo e mapas: em breve';

  @override
  String get atlasSubtitle => 'Pessoas e lugares da Bíblia';

  @override
  String get atlasTitle => 'Atlas';

  @override
  String get atlasTogether => 'Aparece junto com';

  @override
  String get atlasVerseSection => 'Pessoas e lugares';

  @override
  String atlasVersesShort(int count) {
    return '$count vers.';
  }

  @override
  String get atlasWhen => 'Quando';

  @override
  String get atlasWhere => 'Onde';

  @override
  String get atlasWho => 'Quem';

  @override
  String atlasYearsAd(int from, int to) {
    return 'c. $from–$to d.C.';
  }

  @override
  String atlasYearsBc(int from, int to) {
    return 'c. $from–$to a.C.';
  }

  @override
  String atlasYearsCross(int from, int to) {
    return 'c. $from a.C.–$to d.C.';
  }

  @override
  String get authAccountDisabled =>
      'Esta conta está suspensa ou inativa. Se acha que é um engano, fale com a equipe pelo site stway.com.br.';

  @override
  String get authAccountExists =>
      'Já existe uma conta com este e-mail usando outro método de login.';

  @override
  String get authEnableProviders =>
      'Ative os provedores no Firebase Console: Authentication → Sign-in method → Anonymous e/ou Google.';

  @override
  String get authFirebaseNotReady => 'Firebase ainda não está pronto.';

  @override
  String authGenericError(String code, String message) {
    return 'Erro de Auth ($code): $message';
  }

  @override
  String get authInvalidCredential =>
      'Credencial Google inválida. Cadastre o SHA-1 do app no Firebase e baixe o google-services.json de novo.';

  @override
  String get authLoginInProgress => 'Login em andamento.';

  @override
  String get authMissingIdToken =>
      'Não foi possível entrar com o Google. Tente de novo.';

  @override
  String get authNetworkReset =>
      'Falha de rede ao falar com o Firebase Auth (conexão resetada). Tente de novo em Wi‑Fi estável ou dados móveis.';

  @override
  String get authNoInternet =>
      'Sem conexão com a internet. Verifique o Wi‑Fi/dados do aparelho.';

  @override
  String get authTooManyRequests =>
      'Muitas tentativas. Aguarde um pouco e tente de novo.';

  @override
  String get avatarChangePortrait => 'Alterar retrato';

  @override
  String get avatarOpenProfile => 'Abrir perfil';

  @override
  String bibleBookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livros',
      one: '1 livro',
    );
    return '$_temp0';
  }

  @override
  String bibleBookFallback(int number) {
    return 'Livro $number';
  }

  @override
  String get bibleBookFinished => 'Concluído';

  @override
  String bibleBookFinishedOn(String date) {
    return 'Concluído em $date';
  }

  @override
  String bibleBookReadSemantics(String book, int read, int total) {
    return '$book, $read de $total capítulos lidos';
  }

  @override
  String bibleChapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos',
      one: '1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String bibleChapterCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count caps.',
      one: '1 cap.',
    );
    return '$_temp0';
  }

  @override
  String bibleChapterLabel(int chapter) {
    return 'Capítulo $chapter';
  }

  @override
  String bibleChapterReadSemantics(int chapter) {
    return 'Capítulo $chapter, lido';
  }

  @override
  String bibleChaptersReadOf(int read, int total) {
    return '$read de $total lidos';
  }

  @override
  String get bibleCompareCopiedAll => 'Comparação copiada';

  @override
  String get bibleCompareCopyAll => 'Copiar tudo';

  @override
  String get bibleCompareGreek => 'Grego';

  @override
  String get bibleCompareHebrew => 'Hebraico';

  @override
  String get bibleCompareLiteral => 'Literal';

  @override
  String get bibleCompareLoading => 'Buscando este versículo em cada versão…';

  @override
  String get bibleCompareMissing => 'Esta versão não traz este versículo.';

  @override
  String get bibleCompareNextVerse => 'Próximo versículo';

  @override
  String get bibleCompareOriginalMissing =>
      'O original deste versículo ainda não está no app.';

  @override
  String get bibleComparePrevVerse => 'Versículo anterior';

  @override
  String get bibleCompareReading => 'em leitura';

  @override
  String get bibleCompareRtlHint => 'lê-se da direita para a esquerda ←';

  @override
  String get bibleCompareStudyCta => 'Palavra por palavra no original';

  @override
  String bibleCompareVerseOf(int verse, int total) {
    return 'Versículo $verse de $total';
  }

  @override
  String get bibleDonate => 'Doar';

  @override
  String get bibleHeroContinueReading => 'Continuar leitura';

  @override
  String get bibleHeroFreshBlurb =>
      'Jesus, a Palavra que se fez carne — um bom começo.';

  @override
  String bibleHeroOrContinue(String reference) {
    return 'ou continuar $reference';
  }

  @override
  String get bibleHeroPlanDoneToday => 'Plano: leitura de hoje feita';

  @override
  String get bibleHeroPlanReading => 'Leitura do plano';

  @override
  String bibleHeroPlanTodayLine(String portion, int minutes) {
    return 'Hoje: $portion · ~$minutes min';
  }

  @override
  String get bibleHeroStartHere => 'Continuar leitura';

  @override
  String get bibleIntroAudience => 'Para quem';

  @override
  String bibleIntroAuthorByTradition(String author) {
    return '$author · tradição';
  }

  @override
  String get bibleIntroWhen => 'Quando';

  @override
  String get bibleIntroWho => 'Quem';

  @override
  String bibleListenVoiceMissing(String language) {
    return 'Seu aparelho não tem a voz em $language. Instale nas configurações de voz (texto para fala) do aparelho para ouvir esta versão.';
  }

  @override
  String get bibleLoadError => 'Não foi possível abrir a Bíblia.';

  @override
  String get bibleNewTestament => 'Novo Testamento';

  @override
  String get bibleNoteDelete => 'Apagar anotação';

  @override
  String get bibleNoteHint => 'O que este versículo fala com você? (opcional)';

  @override
  String get bibleNoteSave => 'Salvar anotação';

  @override
  String get bibleNoteSaved => 'Anotação salva';

  @override
  String get bibleNoteShare => 'Compartilhar anotação';

  @override
  String get bibleNoteTagDeus => 'Deus falando';

  @override
  String get bibleNoteTagFamilia => 'Família';

  @override
  String get bibleNoteTagJesus => 'Jesus falando';

  @override
  String get bibleNoteTagMandamento => 'Mandamento';

  @override
  String get bibleNoteTagOracao => 'Oração';

  @override
  String get bibleNoteTagPessoal => 'Pessoal';

  @override
  String get bibleNoteTagProfecia => 'Profecia';

  @override
  String get bibleNoteTagPromessa => 'Promessa';

  @override
  String get bibleNoteTheme => 'Tema';

  @override
  String get bibleOldTestament => 'Antigo Testamento';

  @override
  String get biblePaperAuto => 'Automático';

  @override
  String get biblePaperLight => 'Clara';

  @override
  String get biblePaperNight => 'Noite';

  @override
  String biblePaperSemantics(String paper) {
    return 'Papel $paper';
  }

  @override
  String get biblePaperSepia => 'Sépia';

  @override
  String get biblePickerBackToBooks => 'Voltar aos livros';

  @override
  String get biblePickerTitle => 'Ir para';

  @override
  String bibleReadOf(int read, int total) {
    return '$read de $total';
  }

  @override
  String get bibleReaderChapterDone => 'Capítulo lido';

  @override
  String bibleReaderChapterEnd(String book, int chapter) {
    return 'Fim de $book $chapter';
  }

  @override
  String bibleReaderChapterReadToast(String book, int chapter) {
    return '$book $chapter lido';
  }

  @override
  String get bibleReaderCompleteChapter => 'Concluir capítulo';

  @override
  String get bibleReaderListen => 'Ouvir';

  @override
  String get bibleReaderNextChapter => 'Próximo capítulo';

  @override
  String bibleReaderOpenFailed(String reference) {
    return 'Não foi possível abrir $reference.';
  }

  @override
  String get bibleReaderPaper => 'Papel';

  @override
  String get bibleReaderPrevChapter => 'Capítulo anterior';

  @override
  String get bibleReaderPreviewRef => 'Salmos 119:105';

  @override
  String get bibleReaderPreviewVerse =>
      'A tua palavra é lâmpada para os meus pés e luz para o meu caminho.';

  @override
  String get bibleReaderReadTag => 'lido';

  @override
  String get bibleReaderSettings => 'Ajustes de leitura';

  @override
  String get bibleReaderStop => 'Parar';

  @override
  String bibleReaderSubtitle(int chapter, String translation) {
    return 'Capítulo $chapter · $translation';
  }

  @override
  String get bibleReaderTextSize => 'Tamanho do texto';

  @override
  String bibleReaderTooFastToast(String book, int chapter, int minutes) {
    return '$book $chapter marcado. Para contar na Leitura da Caravana, fique uns $minutes min no capítulo ou ouça o áudio, e conclua de novo.';
  }

  @override
  String get bibleReaderUpNext => 'A seguir';

  @override
  String get bibleReaderVersion => 'Versão';

  @override
  String get bibleSceneHookChapter => 'Cena neste capítulo';

  @override
  String bibleSceneHookMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count neste capítulo',
      one: 'Mais 1 neste capítulo',
    );
    return '$_temp0';
  }

  @override
  String get bibleSceneHookPlay => 'Entrar na cena';

  @override
  String get bibleSceneHookVerse => 'Cena neste trecho';

  @override
  String get bibleSearchBookHit => 'Livro';

  @override
  String get bibleSearchButtonHint => 'Buscar livro, versículo ou palavra…';

  @override
  String get bibleSearchButtonSemantics => 'Buscar livro ou versículo';

  @override
  String get bibleSearchEmpty => 'Nenhum resultado encontrado';

  @override
  String get bibleSearchFieldHint => 'Ex.: Apocalipse, amor, fé…';

  @override
  String get bibleSearchSubtitle => 'Livros e versículos';

  @override
  String get bibleSearchTitle => 'Buscar';

  @override
  String bibleSectionBooksSemantics(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$title, $count livros',
      one: '$title, 1 livro',
    );
    return '$_temp0';
  }

  @override
  String get bibleShareAsText => 'Compartilhar como texto';

  @override
  String get bibleShareImage => 'Compartilhar imagem';

  @override
  String get bibleShareIncludeNote => 'Incluir minha anotação';

  @override
  String bibleShareNoteBy(String name) {
    return 'Anotação de $name';
  }

  @override
  String get bibleShareNoteMine => 'Minha anotação';

  @override
  String get bibleSharePreparing => 'Preparando…';

  @override
  String get bibleShareTextFooter => 'Via Stway';

  @override
  String get bibleShareTitle => 'Compartilhar versículo';

  @override
  String bibleShareVia(String ref) {
    return '$ref — via Stway';
  }

  @override
  String bibleShelfChapters(int read, int total) {
    return '$read de $total capítulos';
  }

  @override
  String get bibleTabRead => 'Lidos';

  @override
  String get bibleTabReading => 'Planos';

  @override
  String get bibleTapToClose => 'Toque para fechar';

  @override
  String get bibleTapToOpen => 'Toque para abrir';

  @override
  String get bibleTitle => 'Bíblia';

  @override
  String bibleTranslationSoonBody(String name) {
    return 'Ainda não temos $name. Em breve essa tradução entra no app. Você pode contribuir com o projeto para ajudar a trazer mais versões.';
  }

  @override
  String get bibleTranslationSoonTitle => 'Tradução em breve';

  @override
  String get bibleVerseCompare => 'Comparar versões';

  @override
  String get bibleVerseCompareShort => 'Comparar';

  @override
  String get bibleVerseCompareShortDetail => 'o versículo em outras versões';

  @override
  String get bibleVerseCopied => 'Versículo copiado';

  @override
  String get bibleVerseCopy => 'Copiar';

  @override
  String get bibleVerseCopyDetail => 'texto com a referência';

  @override
  String bibleVerseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos',
      one: '1 versículo',
    );
    return '$_temp0';
  }

  @override
  String get bibleVerseDeepBody => 'O que está por trás destas palavras.';

  @override
  String get bibleVerseDeepTitle => 'Vá mais fundo';

  @override
  String get bibleVerseKeepBody => 'Guarde, anote ou copie este versículo.';

  @override
  String get bibleVerseKeepTitle => 'Fica com você';

  @override
  String get bibleVerseListenDetail => 'a voz lê daqui em diante';

  @override
  String get bibleVerseListenFromHere => 'Ouvir daqui em diante';

  @override
  String get bibleVerseListenShort => 'Ouvir';

  @override
  String get bibleVerseNote => 'Anotar';

  @override
  String get bibleVerseNoteDetail => 'um tema e o que te falou';

  @override
  String get bibleVerseNoted => 'Anotado';

  @override
  String get bibleVerseNotedDetail => 'toque para ver a nota';

  @override
  String get bibleVerseOriginal => 'No original';

  @override
  String get bibleVerseOriginalAll => 'Ver tudo';

  @override
  String get bibleVerseOriginalDetail => 'hebraico e grego, palavra a palavra';

  @override
  String bibleVersePeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nomes neste versículo',
      one: '1 nome neste versículo',
      zero: 'ninguém nomeado aqui',
    );
    return '$_temp0';
  }

  @override
  String get bibleVersePeopleDetail => 'quem e onde o texto nomeia';

  @override
  String bibleVerseRefsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passagens ligadas',
      one: '1 passagem ligada',
      zero: 'nenhuma ligada',
    );
    return '$_temp0';
  }

  @override
  String get bibleVerseRefsDetail => 'outras passagens ligadas';

  @override
  String get bibleVerseRefsShort => 'Referências';

  @override
  String get bibleVerseSave => 'Guardar';

  @override
  String get bibleVerseSaveDetail => 'volta nos seus guardados';

  @override
  String get bibleVerseSaved => 'Guardado';

  @override
  String get bibleVerseSavedDetail => 'está nos seus guardados';

  @override
  String bibleVerseSemantics(int number, String text) {
    return 'Versículo $number. $text';
  }

  @override
  String get bibleVerseShareDetail => 'um card para enviar';

  @override
  String get bibleVerseStudy => 'Ver no original';

  @override
  String get bibleVerseVoiceBody => 'Em voz alta, em outra versão ou num card.';

  @override
  String get bibleVerseVoiceTitle => 'Ouça e leve adiante';

  @override
  String get bibleVoiceEnglish => 'inglês';

  @override
  String get bibleVoicePortuguese => 'português';

  @override
  String get bibleVoiceSpanish => 'espanhol';

  @override
  String get bonusEarnedLabel => 'Bônus da cena';

  @override
  String bonusIntroAlmost(int steps) {
    return 'Errou 1 palavra: +$steps';
  }

  @override
  String bonusIntroFirstTry(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n acertos de primeira',
      one: '1 acerto de primeira',
    );
    return '$_temp0';
  }

  @override
  String bonusIntroMath(int base, int n) {
    return '$base passos × $n';
  }

  @override
  String get bonusIntroPerfect => 'Cena perfeita! Tudo de primeira.';

  @override
  String bonusIntroRight(int steps) {
    return 'Tudo certo: +$steps';
  }

  @override
  String get bonusIntroRule =>
      'Tudo certo vale tudo. Um erro, metade. Mais, nada.';

  @override
  String bonusIntroStake(int steps) {
    return 'Valendo $steps passos';
  }

  @override
  String get bonusIntroTapToStart => 'Toque para começar';

  @override
  String get bonusIntroTitle => 'Pergunta bônus!';

  @override
  String get bonusIntroWrong => 'Errou 2 ou mais: 0 passos';

  @override
  String get bonusStepsUnit => 'passos';

  @override
  String get bonusWrongTitle => 'Errou';

  @override
  String get bookFinishedBody =>
      'Capítulo por capítulo, até o fim. O selo fica na sua Bíblia com a data de hoje.';

  @override
  String get bookFinishedEyebrow => 'Livro concluído';

  @override
  String bookFinishedTitle(String book) {
    return 'Você concluiu $book';
  }

  @override
  String broughtCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas chegaram pelo seu convite',
      one: '1 pessoa chegou pelo seu convite',
    );
    return '$_temp0';
  }

  @override
  String get broughtInvite => 'Convidar alguém';

  @override
  String broughtMonthsEarned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você já ganhou $count meses de Peregrino+ por convites.',
      one: 'Você já ganhou 1 mês de Peregrino+ por convites.',
    );
    return '$_temp0';
  }

  @override
  String broughtNextMedal(int current, int target, String medal) {
    return '$current de $target para a medalha $medal';
  }

  @override
  String get broughtPitch =>
      'Chame alguém para caminhar na Palavra com você. Quem entrar pelo seu link aparece aqui.';

  @override
  String get broughtPitchTitle => 'Ninguém caminha sozinho';

  @override
  String get broughtPlusBadge => 'Assinou';

  @override
  String broughtSeeAll(int count) {
    return 'Ver todos ($count)';
  }

  @override
  String broughtTileMedalDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Medalha ao trazer $count pessoas',
      one: 'Medalha ao trazer 1 pessoa',
    );
    return '$_temp0';
  }

  @override
  String get broughtTilePlusDetail => '1 mês grátis se a pessoa assinar';

  @override
  String get broughtTilePlusTitle => 'Peregrino+';

  @override
  String get broughtTitle => 'Quem você trouxe';

  @override
  String get broughtViaCompanion => 'pela Companhia';

  @override
  String get broughtViaGift => 'pelo passe de trilha';

  @override
  String get broughtViaGroup => 'pelo grupo';

  @override
  String get broughtViaLink => 'pelo seu link';

  @override
  String get canonEvangelhosBlurb => 'A vida de Jesus';

  @override
  String get canonEvangelhosTitle => 'Evangelhos';

  @override
  String get canonGeraisBlurb => 'Hebreus a Judas';

  @override
  String get canonGeraisTitle => 'Cartas gerais';

  @override
  String get canonHistoriaNtBlurb => 'Atos dos Apóstolos';

  @override
  String get canonHistoriaNtTitle => 'História';

  @override
  String get canonHistoricosBlurb => 'A história de Israel';

  @override
  String get canonHistoricosTitle => 'Históricos';

  @override
  String get canonPaulinasBlurb => 'Romanos a Filemom';

  @override
  String get canonPaulinasTitle => 'Cartas paulinas';

  @override
  String get canonPentateucoBlurb => 'A Lei';

  @override
  String get canonPentateucoTitle => 'Pentateuco';

  @override
  String get canonPoeticosBlurb => 'Jó a Cantares';

  @override
  String get canonPoeticosTitle => 'Poéticos e sabedoria';

  @override
  String get canonProfeciaBlurb => 'Apocalipse';

  @override
  String get canonProfeciaTitle => 'Profecia';

  @override
  String get canonProfetasMaioresBlurb => 'Isaías a Daniel';

  @override
  String get canonProfetasMaioresTitle => 'Profetas maiores';

  @override
  String get canonProfetasMenoresBlurb => 'Oséias a Malaquias';

  @override
  String get canonProfetasMenoresTitle => 'Profetas menores';

  @override
  String get caravanAlbumOnTheWay => 'A caminho';

  @override
  String caravanAnanArrived(String month) {
    return 'Chegamos! O postal de $month é seu.';
  }

  @override
  String caravanAnanArrivedNeed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chegamos! Mais $count cenas suas e o postal é seu.',
      one: 'Chegamos! Mais 1 cena sua e o postal é seu.',
    );
    return '$_temp0';
  }

  @override
  String caravanAnanFast(int day) {
    return 'Que passo! Nesse ritmo, chegamos no dia $day, bem antes do fim do mês.';
  }

  @override
  String caravanAnanFinal(int days, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Últimos $days dias!',
      one: 'Último dia!',
    );
    String _temp1 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Faltam $left cenas',
      one: 'Falta 1 cena',
    );
    return '$_temp0 $_temp1 para a chegada — vamos juntos.';
  }

  @override
  String caravanAnanNeedYou(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count cenas e o postal de $month também é seu.',
      one: 'Mais 1 cena e o postal de $month também é seu.',
    );
    return '$_temp0';
  }

  @override
  String get caravanAnanSaying1 => 'Ninguém caminha sozinho por aqui.';

  @override
  String get caravanAnanSaying2 => 'Um passo de cada vez também é caminho.';

  @override
  String get caravanAnanSaying3 => 'Eu vou na frente — é só seguir a nuvem.';

  @override
  String get caravanAnanSaying4 =>
      'Cada cena sua é um pedaço do caminho de todos.';

  @override
  String get caravanAnanSaying5 => 'Quem caminha junto chega mais longe.';

  @override
  String caravanAnanStalled(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'A caravana está parada há $days dias.',
      one: 'A caravana parou ontem.',
    );
    return '$_temp0 Uma cena sua põe todo mundo em marcha de novo.';
  }

  @override
  String get caravanAnanStart =>
      'A etapa começou! Cada cena sua acende um pedaço do caminho.';

  @override
  String get caravanArrival => 'Chegada';

  @override
  String get caravanBoardBibleHidden => 'Leitura reservada';

  @override
  String get caravanBoardChallenge => 'Desafio';

  @override
  String get caravanBoardChallengeCta => 'Desafiar alguém';

  @override
  String caravanBoardChallenges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count desafios',
      one: '1 desafio',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos',
      one: '1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChaseChallenges(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count desafios até $name',
      one: '1 desafio até $name',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChaseChapters(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos até $name',
      one: '1 capítulo até $name',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChaseDays(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias até $name',
      one: '1 dia até $name',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChaseSteps(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passos até $name',
      one: '1 passo até $name',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChaseTogether(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias juntos até $name',
      one: '1 dia juntos até $name',
    );
    return '$_temp0';
  }

  @override
  String get caravanBoardCompanion => 'Companhia';

  @override
  String get caravanBoardCompanionCta => 'Chamar para a Companhia';

  @override
  String get caravanBoardDays => 'Dias';

  @override
  String get caravanBoardEmpty =>
      'Ninguém entrou neste placar ainda. O mês está aberto.';

  @override
  String get caravanBoardEmptyChallenge =>
      'Ninguém concluiu um Desafio ainda este mês. Chame alguém.';

  @override
  String get caravanBoardEmptyCompanion =>
      'Nenhuma dupla caminhou junta ainda este mês. Chame alguém para a Companhia.';

  @override
  String get caravanBoardEmptyReading =>
      'Ninguém leu um capítulo ainda este mês.';

  @override
  String get caravanBoardError => 'Não deu para carregar este placar.';

  @override
  String get caravanBoardLeading => 'Você vai na frente';

  @override
  String caravanBoardPairAnd(String a, String b) {
    return '$a e $b';
  }

  @override
  String get caravanBoardPrizePodium =>
      'No fechamento do mês, os 3 primeiros de cada modo sobem ao pódio.';

  @override
  String caravanBoardPrizeTitle(String title) {
    return 'No fechamento do mês, quem estiver na frente leva o título $title.';
  }

  @override
  String get caravanBoardReading => 'Leitura';

  @override
  String get caravanBoardReadingCta => 'Abrir a Bíblia';

  @override
  String get caravanBoardSteps => 'Passos';

  @override
  String get caravanBoardTiedLead => 'Empate na frente: um dia a mais decide';

  @override
  String caravanBoardTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias juntos',
      one: '1 dia juntos',
    );
    return '$_temp0';
  }

  @override
  String get caravanBoardYouOut => 'Você ainda não está neste placar.';

  @override
  String get caravanClaimedAnan => 'Até aqui nos ajudou o Senhor.';

  @override
  String get caravanGoalClaim => 'Revelar o postal';

  @override
  String caravanGoalCount(int done, int goal, int mine) {
    String _temp0 = intl.Intl.pluralLogic(
      mine,
      locale: localeName,
      other: '$mine são suas',
      one: '1 é sua',
      zero: 'nenhuma sua ainda',
    );
    return '$done de $goal cenas · $_temp0';
  }

  @override
  String caravanGoalHeadline(String month) {
    return 'Juntos até o postal de $month';
  }

  @override
  String caravanGoalHeadlineShort(String month) {
    return 'Meta Coletiva: Postal de $month';
  }

  @override
  String caravanGoalProgress(int done, int goal, int mine) {
    String _temp0 = intl.Intl.pluralLogic(
      mine,
      locale: localeName,
      other: '$mine são suas',
      one: '1 é sua',
      zero: 'nenhuma sua ainda',
    );
    return 'Avanço total: $done / $goal cenas · $_temp0';
  }

  @override
  String caravanGoalTitle(String month) {
    return 'Etapa de $month';
  }

  @override
  String caravanHereToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passaram hoje',
      one: '1 passou hoje',
    );
    return '$_temp0';
  }

  @override
  String caravanHiddenRanks(int count, int from, int to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peregrinos ($fromº ao $toº)',
      one: '1 peregrino ($fromº)',
    );
    return '$_temp0';
  }

  @override
  String get caravanLeading => 'Você vai na frente da caravana';

  @override
  String caravanNextToPass(int steps, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps passos até $name',
      one: '1 passo até $name',
    );
    return '$_temp0';
  }

  @override
  String get caravanPostcardArrived => 'Até aqui nos ajudou o Senhor';

  @override
  String caravanPostcardInsight(int count) {
    return 'Ninguém caminha sozinho: a caravana fez $count cenas juntos.';
  }

  @override
  String caravanPostcardTitle(String month) {
    return 'Caravana de $month';
  }

  @override
  String get caravanPostcardsSection => 'Caravana';

  @override
  String get caravanPreviewBody =>
      'Toque no olho de cada card para mostrar ou esconder. O que fica apagado só você vê.';

  @override
  String get caravanPreviewCardCaption =>
      'Veja seu perfil como os outros veem e escolha o que aparece.';

  @override
  String get caravanPreviewTitle => 'Como a caravana te vê';

  @override
  String get caravanSeeAll => 'Ver a caravana toda';

  @override
  String get caravanSeePostcard => 'Ver o postal';

  @override
  String get caravanStop1 => '1º pouso';

  @override
  String get caravanStop2 => '2º pouso';

  @override
  String caravanStopToast(String stop) {
    return '$stop! Um pedaço do postal apareceu.';
  }

  @override
  String get caravanWholeEnd => 'Fim da caravana';

  @override
  String get caravanWholeTitle => 'A caravana do mês';

  @override
  String get categoryApocalipseBlurb =>
      'O livro de Apocalipse, escrito por João Evangelista.';

  @override
  String get categoryApocalipseTitle => 'Apocalipse ou Revelação';

  @override
  String get categoryConhecerADeusBlurb =>
      'Deus vem antes de tudo: o Criador, o nome EU SOU, a santidade, o pastor e o Verbo feito carne. Cinco cenas para se aproximar dele.';

  @override
  String get categoryConhecerADeusTitle => 'Conhecer a Deus';

  @override
  String get categoryCristologiaBlurb =>
      'Quem é Jesus: Deus e homem, profeta, sacerdote e rei. A trilha percorre a pessoa e a obra dele — encarnação, cruz, ressurreição e senhorio.';

  @override
  String get categoryCristologiaTitle => 'Cristologia';

  @override
  String get categoryDiscipuladoBlurb =>
      'Seguir Jesus no dia a dia: o Sermão do Monte, a família, a missão e o recomeço. Fé que vira caminho.';

  @override
  String get categoryDiscipuladoTitle => 'Discipulado';

  @override
  String get categoryEntenderABibliaBlurb =>
      'Um panorama da história bíblica: criação, queda, promessa, libertação, o Servo, a ressurreição e a nova criação — sete cenas do arco inteiro.';

  @override
  String get categoryEntenderABibliaTitle => 'Entender a Bíblia';

  @override
  String get categoryEpistolasBlurb =>
      'Vinte e uma cartas às primeiras igrejas — treze de Paulo e oito de outros autores.';

  @override
  String get categoryEpistolasTitle => 'Epístolas ou cartas apostólicas';

  @override
  String get categoryEvangelhosBlurb =>
      'Nascimento, ministério, morte, ressurreição e ascensão de Jesus — Mateus a João.';

  @override
  String get categoryEvangelhosTitle => 'Evangelhos';

  @override
  String get categoryHermeneuticaBlurb =>
      'Como ler a Bíblia com atenção e fidelidade. O texto no seu contexto, o tipo de livro e o lugar de Cristo na história toda, sem forçar um versículo isolado.';

  @override
  String get categoryHermeneuticaTitle => 'Hermenêutica';

  @override
  String get categoryHistoriaIgrejaBlurb =>
      'Como a fé chegou até nós: a vida comum em Atos, a perseguição, os concílios e credos, e a Reforma que voltou ao Evangelho.';

  @override
  String get categoryHistoriaIgrejaTitle => 'História da Igreja';

  @override
  String get categoryHistoricosAtBlurb =>
      'A história de Israel da conquista da Terra Prometida até o exílio babilônico.';

  @override
  String get categoryHistoricosAtTitle => 'Livros históricos';

  @override
  String get categoryHistoricosNtBlurb =>
      'Atos dos Apóstolos — o derramar do Espírito e a expansão do Evangelho.';

  @override
  String get categoryHistoricosNtTitle => 'História da Igreja primitiva';

  @override
  String get categoryIntertestamentarioBlurb =>
      'Os cerca de 400 anos de silêncio entre o Antigo e o Novo Testamento.';

  @override
  String get categoryIntertestamentarioTitle => 'Período intertestamentário';

  @override
  String get categoryLinguasBlurb =>
      'Um primeiro caminho no hebraico e no grego da Bíblia: alfabeto, raízes e como uma tradução nasce. O objetivo é ler com mais cuidado, sem substituir a Bíblia em português.';

  @override
  String get categoryLinguasTitle => 'Línguas originais';

  @override
  String get categoryOracaoBlurb =>
      'O Pai Nosso como escola de oração, a perseverança e a ajuda do Espírito. E o jejum como forma de render o desejo diante do Pai.';

  @override
  String get categoryOracaoTitle => 'Oração';

  @override
  String get categoryPanoramaBlurb =>
      'Os pontos altos de cada livro em poucas cenas. Para conhecer o livro inteiro antes de ir capítulo a capítulo.';

  @override
  String get categoryPanoramaTitle => 'Panorama';

  @override
  String get categoryParabolasMilagresBlurb =>
      'O ensino e os sinais de Jesus. As parábolas mostram como é o Reino; os milagres revelam quem ele é — pão, vista, tempestade, vida — em eco com o Antigo Testamento.';

  @override
  String get categoryParabolasMilagresTitle => 'Parábolas e milagres';

  @override
  String get categoryPazNoDiaBlurb =>
      'Um respiro no meio do dia: lance a ansiedade no Pai e siga com confiança. Cinco cenas curtas para o coração inquieto.';

  @override
  String get categoryPazNoDiaTitle => 'Paz no dia';

  @override
  String get categoryPentateucoBlurb =>
      'Os cinco primeiros livros da Bíblia — a Torá, o Livro da Lei, em ordem cronológica.';

  @override
  String get categoryPentateucoTitle => 'Pentateuco';

  @override
  String get categoryPersonagensBlurb =>
      'Vidas que carregam a história: Abraão, Moisés, Davi, os profetas, Maria, Pedro, Paulo. Cada trilha segue uma pessoa por vários livros, com suas falhas, e o modo como essa vida aponta para Cristo.';

  @override
  String get categoryPersonagensTitle => 'Personagens';

  @override
  String get categoryPoeticosBlurb =>
      'Poesia, sabedoria, provérbios e cânticos — organizados por relevância.';

  @override
  String get categoryPoeticosTitle => 'Livros poéticos';

  @override
  String get categoryProfetasMaioresBlurb =>
      'Isaías a Daniel — obras mais extensas entre os registros proféticos.';

  @override
  String get categoryProfetasMaioresTitle => 'Profetas maiores';

  @override
  String get categoryProfetasMenoresBlurb =>
      'Oséias a Malaquias — doze livros; o nome refere-se à extensão, não à importância.';

  @override
  String get categoryProfetasMenoresTitle => 'Profetas menores';

  @override
  String get categoryPromessaCumprimentoBlurb =>
      'Promessas que Deus faz no Antigo Testamento e o modo como Jesus as cumpre. Descendência, páscoa, rei davídico, servo sofredor e a nova aliança, lidos ao lado do Evangelho.';

  @override
  String get categoryPromessaCumprimentoTitle => 'Promessa e cumprimento';

  @override
  String get categorySistematicaBlurb =>
      'A doutrina reunida a partir da Bíblia inteira: Deus, o ser humano, a salvação, o Espírito, a igreja e o fim da história — e o fio que liga tudo, da criação à nova criação.';

  @override
  String get categorySistematicaTitle => 'Sistemática e dogmática';

  @override
  String get categoryTemasBiblicosBlurb =>
      'Fios que atravessam a Escritura inteira: aliança, reino, presença de Deus, santidade, justiça, exílio e volta. Cada trilha acompanha um tema, de Gênesis ao Apocalipse.';

  @override
  String get categoryTemasBiblicosTitle => 'Temas bíblicos';

  @override
  String get celebrationBackHome => 'Voltar ao início';

  @override
  String get celebrationBackToMap => 'Voltar ao mapa';

  @override
  String celebrationConstancy(int days, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias seguidos no mês',
      one: '1º dia com cena no mês',
    );
    return 'Dia garantido · $_temp0 · +$steps passos';
  }

  @override
  String get celebrationEchoKicker => 'Hoje você viu';

  @override
  String get celebrationHelpContinue => 'Ajude a continuar';

  @override
  String get celebrationInviteSubtitle =>
      'Um companheiro. Sem ranking — só presença.';

  @override
  String get celebrationInviteTitle => 'Uma companhia na trilha';

  @override
  String celebrationModeDone(String mode) {
    return 'Modo $mode concluído';
  }

  @override
  String celebrationModeRetryPrompt(String mode, String subtitle) {
    return 'Que tal responder de novo em $mode? $subtitle';
  }

  @override
  String celebrationModeReviewCta(String mode) {
    return 'Revisar uma cena em $mode';
  }

  @override
  String celebrationModeSwitchCta(String mode) {
    return 'Mudar para $mode';
  }

  @override
  String celebrationModeTryCta(String mode) {
    return 'Tentar em $mode';
  }

  @override
  String celebrationModeTryPrompt(String mode) {
    return 'Quer tentar as perguntas desta cena em $mode?';
  }

  @override
  String get celebrationOtherPaths => 'Outros caminhos';

  @override
  String celebrationRhythmLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas hoje',
      one: '1 cena hoje',
    );
    return '$_temp0. Que tal mudar de caminho?';
  }

  @override
  String celebrationSceneDoneIn(String mode) {
    return 'Cena concluída em $mode';
  }

  @override
  String get celebrationSealKicker => 'Encontro';

  @override
  String celebrationSeeYouTomorrow(int hour) {
    return 'Te vejo amanhã às ${hour}h';
  }

  @override
  String get celebrationStatAccuracy => 'Acertos';

  @override
  String get celebrationStatSteps => 'Passos';

  @override
  String get celebrationStatStepsReplay => 'Refeita · 35%';

  @override
  String get celebrationStatStepsReplayDone => 'Refeitas de hoje já pagaram';

  @override
  String get celebrationStatStepsReview => 'Revisar erros';

  @override
  String get celebrationStatStreak => 'Sequência';

  @override
  String celebrationStatStreakValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get celebrationTomorrowKicker => 'Amanhã';

  @override
  String get challengeSoonBody =>
      'Estamos preparando o desafio: você chama alguém e os dois fazem a mesma cena até domingo. Aguarde: quando abrir, você fica sabendo aqui.';

  @override
  String get challengeSoonItemCall => 'Chame alguém da Caravana';

  @override
  String get challengeSoonItemScene => 'A mesma cena para os dois, até domingo';

  @override
  String get challengeSoonItemWin => 'Ganha quem acertar mais';

  @override
  String get challengeSoonJoined =>
      'Combinado! Avisaremos você quando o desafio abrir.';

  @override
  String get challengeSoonTitle => 'O desafio está chegando';

  @override
  String get chestBencaoMessage =>
      '\"O Senhor te abençoe e te guarde\" — Números 6:24.';

  @override
  String get chestBencaoTitle => 'Bênção rara';

  @override
  String get chestDailyTitle => 'Baú do dia';

  @override
  String get chestGraoMessage => 'Pequeno hoje, semente de algo maior amanhã.';

  @override
  String get chestGraoTitle => 'Grão de trigo';

  @override
  String get chestGuardadaMessage =>
      'Este momento vale um versículo guardado no coração hoje.';

  @override
  String get chestGuardadaTitle => 'Palavra guardada';

  @override
  String get chestLampadaMessage =>
      '\"Lâmpada para os meus pés é a tua palavra\" — Salmos 119:105.';

  @override
  String get chestLampadaTitle => 'Lâmpada acesa';

  @override
  String get chestLockedShort => 'Trancado';

  @override
  String get chestMapaMessage =>
      'Uma curiosidade guardada: cada capítulo lido soma na sua trilha.';

  @override
  String get chestMapaTitle => 'Mapa do dia';

  @override
  String get chestOfferBody =>
      'Você terminou a cena de hoje. Abra e veja o que o caminho guardou.';

  @override
  String get chestOfferTitle => 'Seu baú do dia chegou';

  @override
  String get chestOpen => 'Abrir o baú';

  @override
  String get chestOpenShort => 'Abrir';

  @override
  String get chestOpened => 'Aberto';

  @override
  String get chestPassoMessage =>
      'Mais um dia caminhando — é isso que forma um peregrino.';

  @override
  String get chestPassoTitle => 'Passo firme';

  @override
  String get chestRarityCommon => 'Comum';

  @override
  String get chestRarityRare => 'Rara';

  @override
  String get chestRarityUltra => 'Raríssima';

  @override
  String get chestRarityUncommon => 'Incomum';

  @override
  String get chestRarityVeryRare => 'Muito rara';

  @override
  String get chestReadyShort => 'Pronto para abrir';

  @override
  String get chestRewards => 'Recompensas';

  @override
  String get chestTapHint =>
      'Toque várias vezes seguidas até a barra encher e o baú abrir';

  @override
  String get chestVozMessage =>
      'Sua sequência já fala mais alto que qualquer palavra.';

  @override
  String get chestVozTitle => 'Voz da caravana';

  @override
  String get comebackEyebrow => 'O peregrino';

  @override
  String comebackSubtitle(String name) {
    return '$name, a trilha espera você. Uma cena retoma a sequência.';
  }

  @override
  String comebackSubtitleGap(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$name, faz $count dias sem uma cena. Uma só basta para retomar o caminho.',
      one:
          '$name, faz 1 dia sem uma cena. Uma só basta para retomar o caminho.',
    );
    return '$_temp0';
  }

  @override
  String get comebackTitle => 'Sua sequência te espera';

  @override
  String get comingSoonComingHeader => 'O que vem por aí';

  @override
  String get comingSoonEyebrow => 'Em breve';

  @override
  String get comingSoonMeanwhileCaravan =>
      'Enquanto isso, siga na Caravana: cada cena conta passos na semana.';

  @override
  String get comingSoonMeanwhileCompanion =>
      'Enquanto isso, chame alguém para caminhar com você na Companhia e siga na Caravana.';

  @override
  String get comingSoonNotifyMe => 'Quero ser avisado';

  @override
  String get comingSoonSaving => 'Guardando…';

  @override
  String get commonActive => 'Ativo';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonCollect => 'Coletar';

  @override
  String get commonComingSoon => 'Em breve';

  @override
  String get commonContinue => 'Continuar';

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
      zero: '0 dias',
    );
    return '$_temp0';
  }

  @override
  String get commonGotIt => 'Entendi';

  @override
  String get commonModule => 'Módulo';

  @override
  String get commonNextScene => 'Próxima cena';

  @override
  String get commonNotNow => 'Agora não';

  @override
  String get commonOff => 'Desligado';

  @override
  String commonPlusSteps(int count) {
    return '+$count passos';
  }

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonScene => 'Cena';

  @override
  String commonScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas',
      one: '1 cena',
    );
    return '$_temp0';
  }

  @override
  String get commonSendWhatsApp => 'Mandar no WhatsApp';

  @override
  String get commonShare => 'Compartilhar';

  @override
  String get commonSkip => 'Pular';

  @override
  String get commonStart => 'Começar';

  @override
  String get commonToday => 'Hoje';

  @override
  String get commonTrail => 'Trilha';

  @override
  String get commonTryAgain => 'Tentar de novo';

  @override
  String get commonYou => 'Você';

  @override
  String get companionAwaitingCode => 'Aguardando alguém entrar com o código';

  @override
  String get companionCallSubtitle =>
      'Uma vaga só: chamar outra pessoa desfaz o convite anterior.';

  @override
  String get companionCallTitle => 'Chamar para caminhar junto';

  @override
  String companionDaysTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias caminhando juntos',
      one: '1 dia caminhando juntos',
    );
    return '$_temp0';
  }

  @override
  String companionDaysWithoutStudy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias atrás na jornada',
      one: '1 dia atrás na jornada',
    );
    return '$_temp0';
  }

  @override
  String get companionDelayDustyHeadline => 'Sua falta na trilha';

  @override
  String get companionDelayDustyInsight => 'A poeira já cobriu o caminho';

  @override
  String get companionDelayFreshHeadline => 'Ficando para trás';

  @override
  String get companionDelayFreshInsight =>
      'Está ficando para trás na nossa companhia';

  @override
  String get companionDelayLostHeadline => 'Ainda tem lugar ao meu lado';

  @override
  String get companionDelayLostInsight => 'Mas dá para continuar juntos';

  @override
  String get companionErrorAlreadyHave => 'Você já tem uma companhia.';

  @override
  String get companionErrorCreateInvite => 'Não foi possível criar o convite.';

  @override
  String get companionErrorInvalidCode =>
      'Código inválido ou companhia já está completa.';

  @override
  String get companionErrorLeave =>
      'Não foi possível sair da companhia. Confira a internet.';

  @override
  String get companionErrorLoad =>
      'Não foi possível atualizar sua companhia. Confira a internet.';

  @override
  String get companionErrorSignInCreate =>
      'Entre com Google para criar uma companhia.';

  @override
  String get companionErrorSignInJoin =>
      'Entre com Google para entrar numa companhia.';

  @override
  String get companionErrorSignInWave => 'Entre na conta para acenar no app.';

  @override
  String get companionErrorWave => 'Não foi possível enviar o aceno.';

  @override
  String get companionFallbackName => 'Companheiro';

  @override
  String companionInviteBody(String name) {
    return '$name te chamou para caminhar junto';
  }

  @override
  String companionInviteCalled(String name) {
    return 'Você chamou $name. Quando aceitar, a companhia começa.';
  }

  @override
  String get companionInviteGone => 'Esse convite não está mais aberto.';

  @override
  String get companionInviteLabel => 'Convite de companhia';

  @override
  String get companionNextStepTogether => 'Vamos dar o próximo passo juntos?';

  @override
  String companionPartnerAway(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faz $days dias sem caminhar — a trilha sente falta de $name',
      one: 'Faz 1 dia sem caminhar — a trilha sente falta de $name',
    );
    return '$_temp0';
  }

  @override
  String companionPartnerAwayAfterStep(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return 'Você já deu o passo — $name está a $_temp0 atrás';
  }

  @override
  String companionPartnerNotYet(String name) {
    return 'Você já deu o passo — $name ainda não apareceu';
  }

  @override
  String get companionPresetComeBack => 'Tô te esperando pra limpar a trilha';

  @override
  String get companionPresetMissed => 'Senti sua falta na trilha';

  @override
  String get companionPresetOnTrail => 'Tô te esperando na trilha';

  @override
  String get companionPresetResume => 'Dá pra retomar — tô aqui';

  @override
  String get companionPresetStepCome => 'Dei meu passo hoje. Vem?';

  @override
  String get companionPresetWalkToday => 'Vamos caminhar juntos hoje';

  @override
  String get companionPresetYoursNext => 'Já dei meu passo — falta o seu';

  @override
  String companionShareDefault(String name) {
    return 'Oi $name 👋\nJá dei meus passos de hoje no Stway — tô te esperando!\nVem?';
  }

  @override
  String companionShareDusty(String name, int days) {
    return 'Oi $name 👋\nFaz $days dias que a gente não caminha juntos no Stway.\nO caminho continua aberto — tô te esperando!\nVem?';
  }

  @override
  String get companionShareFallbackName => 'você';

  @override
  String companionShareFresh(String name) {
    return 'Oi $name 👋\nSenti sua falta na nossa caminhada no Stway.\nJá dei meus passos de hoje e tô te esperando!\nVem?';
  }

  @override
  String companionShareLost(String name, int days) {
    return 'Oi $name 👋\nAinda tem lugar ao meu lado!\nFaz $days dias que a gente não caminha juntos no Stway.\n\nMas dá pra retomar — já dei meus passos de hoje.\nVem?';
  }

  @override
  String get companionSheetEyebrow => 'Companhia';

  @override
  String companionSheetFormedBody(int steps) {
    return 'Vocês caminham juntos agora.\nCada dia em que os dois fazem a cena, o cordão cresce e os dois ganham passos: +$steps por dia, com bônus todo mês.';
  }

  @override
  String companionSheetFormedBodyNamed(String name, int steps) {
    return 'Agora você e $name caminham juntos.\nCada dia em que os dois fazem a cena, o cordão cresce e os dois ganham passos: +$steps por dia, com bônus todo mês.';
  }

  @override
  String get companionSheetFormedCta => 'Caminhar juntos';

  @override
  String get companionSheetFormedTitle => 'Companhia formada';

  @override
  String get companionSheetInviteConfirmSubtitle =>
      'Alguém te chamou para caminhar junto.\nUm toque — sem digitar código.';

  @override
  String get companionSheetInviteConfirmTitle => 'Convite de companhia';

  @override
  String get companionSheetInviteCta => 'Chamar um companheiro';

  @override
  String companionSheetPromptBody(int steps) {
    return 'Um companheiro. Cada dia em que os dois fazem a cena, o cordão cresce — e os passos também: +$steps por dia, com bônus todo mês.';
  }

  @override
  String companionSheetPromptBodyDay2(int steps) {
    return 'Dois dias de sequência. Caminhe com uma pessoa — não com trezentos. Cada dia juntos o cordão cresce: +$steps passos por dia para os dois, com bônus todo mês.';
  }

  @override
  String get companionSheetPromptTitle => 'Chame alguém para caminhar';

  @override
  String get companionSheetPromptTitleDay2 => 'Caminha com alguém';

  @override
  String get companionSoonBody =>
      'Estamos preparando a companhia: alguém para caminhar com você, um dia de cada vez. Aguarde: quando abrir, você fica sabendo aqui.';

  @override
  String get companionSoonItemNudge =>
      'Um aceno lembra quem ainda não caminhou';

  @override
  String get companionSoonItemPair => 'Uma pessoa caminha com você';

  @override
  String get companionSoonItemToday => 'Vocês veem quem já caminhou hoje';

  @override
  String get companionSoonJoined =>
      'Combinado! Avisaremos você quando a companhia abrir.';

  @override
  String get companionSoonTitle => 'A companhia está chegando';

  @override
  String get companionWalkedTogetherToday => 'Vocês caminharam juntos hoje';

  @override
  String companionWaveFor(String name) {
    return 'Você já deu o passo — acene para $name';
  }

  @override
  String get companionWeekClosed => 'Semana fechada juntos';

  @override
  String companionWeekDays(int count) {
    return '$count de 7 dias juntos nesta semana';
  }

  @override
  String companionYourTurn(String name) {
    return '$name já caminhou — sua vez';
  }

  @override
  String get contentNameNotAllowed =>
      'Esse nome não pode ser usado. Escolha outro.';

  @override
  String get contentTextNotAllowed =>
      'Esse recado tem palavras que não podem ser usadas.';

  @override
  String cordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get cordLookGoldCord => 'Cordão de ouro';

  @override
  String get cordLookGoldThread => 'Uma semana';

  @override
  String get cordLookRadiant => 'Cordão que brilha';

  @override
  String get cordLookTwo => 'Cordão novo';

  @override
  String cordNextGoldCord(int count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias para o cordão de ouro: + $steps passos',
      one: 'Falta 1 dia para o cordão de ouro: + $steps passos',
    );
    return '$_temp0';
  }

  @override
  String cordNextGoldThread(int count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias para uma semana de cordão: + $steps passos',
      one: 'Falta 1 dia para uma semana de cordão: + $steps passos',
    );
    return '$_temp0';
  }

  @override
  String cordNextRadiant(int count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias para o cordão que brilha: + $steps passos',
      one: 'Falta 1 dia para o cordão que brilha: + $steps passos',
    );
    return '$_temp0';
  }

  @override
  String cordNextYear(int count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias para um ano de cordão: + $steps passos',
      one: 'Falta 1 dia para um ano de cordão: + $steps passos',
    );
    return '$_temp0';
  }

  @override
  String cordPayout(int days, int steps) {
    return 'Cordão de $days dias: + $steps passos';
  }

  @override
  String cordPayoutMilestone(int days, int steps, int bonus) {
    return 'Cordão de $days dias: + $steps passos e + $bonus do marco';
  }

  @override
  String cordStateBroken(int steps) {
    return 'O cordão arrebentou. O próximo dia juntos recomeça: + $steps passos para cada um.';
  }

  @override
  String cordStateFirm(int steps) {
    return 'Cordão firme hoje. Vocês dois ganharam + $steps passos.';
  }

  @override
  String cordStateFraying(int steps) {
    return 'O cordão está desfiando. Ainda dá tempo hoje: + $steps passos para cada um.';
  }

  @override
  String cordStateNone(int steps) {
    return 'Façam a cena no mesmo dia para começar o cordão: + $steps passos para cada um.';
  }

  @override
  String cordStateRepairable(int days, int steps) {
    return 'O cordão arrebentou ontem. Se os dois fizerem a cena hoje, ele volta com $days dias (1 reatar por mês): + $steps passos para cada um.';
  }

  @override
  String cordStateWaitingBoth(int steps) {
    return 'Hoje ainda falta a cena de vocês dois. Juntos, o cordão cresce: + $steps passos para cada um.';
  }

  @override
  String cordStateWaitingMe(int steps) {
    return 'Falta você. Faça a cena e o cordão cresce: + $steps passos para cada um.';
  }

  @override
  String cordStateWaitingThem(String name, int steps) {
    return 'Falta $name. Quando $name fizer a cena, o cordão cresce: + $steps passos para cada um.';
  }

  @override
  String get cordTitle => 'Cordão';

  @override
  String get cordVerse =>
      'O cordão de três dobras não se rompe com facilidade. (Ec 4:12)';

  @override
  String cornerAcceptedBy(String name) {
    return '$name aceitou o desafio';
  }

  @override
  String get cornerActionFailed => 'Não foi possível concluir. Tente de novo.';

  @override
  String get cornerArrivedMark => 'Já jogou';

  @override
  String get cornerAskRevenge => 'Pedir revanche';

  @override
  String get cornerBoardEmptyBody =>
      'Escolha alguém da caravana no mesmo modo e chame para o desafio. Cada um faz a próxima cena da sua trilha; quem chega até domingo dobra os passos da cena (1 vez por semana).';

  @override
  String get cornerBoardEmptyTitle => 'Nenhum desafio ainda';

  @override
  String get cornerBoardFilterEmpty => 'Nenhum ainda';

  @override
  String get cornerBoardIdle =>
      'Nenhum desafio nesta semana. Chame alguém da caravana.';

  @override
  String get cornerBoardPickCta => 'Escolher quem desafiar';

  @override
  String get cornerBurstAccepted => 'Desafio aceito';

  @override
  String get cornerBurstLeft => 'Você saiu do desafio';

  @override
  String get cornerBurstSent => 'Convite enviado';

  @override
  String get cornerBusyAccept =>
      'Você já tem um desafio. Chegue ou saia dele para aceitar.';

  @override
  String get cornerBusyWeek => 'Você já tem um desafio nesta semana.';

  @override
  String get cornerCancelled => 'Desafio cancelado';

  @override
  String cornerChallengeWith(String name) {
    return 'Desafio com $name';
  }

  @override
  String get cornerClosesToday => 'Fecha hoje';

  @override
  String get cornerCtaInvite => 'Chamar para o desafio';

  @override
  String cornerDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias',
      one: 'Falta 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get cornerDeadline => 'Até domingo.';

  @override
  String get cornerDeclinedAnon => 'O convite não foi aceito.';

  @override
  String cornerDeclinedBy(String name) {
    return '$name não aceitou desta vez.';
  }

  @override
  String get cornerDidNotPlay => 'Não jogou';

  @override
  String get cornerDifferentMode => 'Vocês não estão no mesmo modo.';

  @override
  String get cornerFornalhaBusy =>
      'Você já tem um desafio na Fornalha esperando.';

  @override
  String get cornerFornalhaInvite =>
      'Fornalha de amanhã: quem acerta mais dobra, quem perde devolve metade';

  @override
  String get cornerFornalhaNeedsUpdate =>
      'Precisa atualizar o app para a Fornalha';

  @override
  String get cornerFornalhaPlay => 'Entrar na Fornalha';

  @override
  String get cornerFornalhaPlayedAccept =>
      'Você já jogou a Fornalha desse dia. O desafio vale só para quem aceita antes de jogar.';

  @override
  String cornerFornalhaScore(int mine, int theirs) {
    return 'Você $mine × $theirs';
  }

  @override
  String cornerFornalhaStakeRule(int tie) {
    return 'Aposta: quem acertar mais dobra os passos do dia. Quem perder devolve metade. Empate, +$tie cada. Não jogou, perde por W.O.';
  }

  @override
  String cornerFornalhaTheyWon(String name) {
    return '$name venceu na Fornalha';
  }

  @override
  String get cornerFornalhaTie => 'Empate na Fornalha';

  @override
  String get cornerFornalhaToday => 'Fornalha de hoje';

  @override
  String get cornerFornalhaTomorrow => 'Fornalha de amanhã';

  @override
  String get cornerFornalhaYouWon => 'Você venceu na Fornalha';

  @override
  String get cornerHoldAccept => 'Segure para aceitar';

  @override
  String get cornerHoldInvite => 'Segure para chamar';

  @override
  String cornerIncomingFrom(String name) {
    return '$name te chamou para um desafio.';
  }

  @override
  String get cornerIncomingFromAnon => 'Alguém te chamou para um desafio.';

  @override
  String get cornerIncomingTitle => 'Convite de desafio';

  @override
  String cornerInviteTitle(String mission) {
    return 'Desafio: $mission';
  }

  @override
  String get cornerKicker => 'Desafio';

  @override
  String get cornerKindFornalha => 'Fornalha';

  @override
  String get cornerKindScenes => 'Cenas';

  @override
  String get cornerLeftMark => 'Saiu';

  @override
  String cornerMinusSteps(int count) {
    return '−$count passos';
  }

  @override
  String get cornerNeedsCloud => 'Entre com Google para chamar alguém.';

  @override
  String get cornerNoCorner => 'Nenhuma trilha em andamento para o desafio.';

  @override
  String get cornerNoneHeadline => 'Ninguém chegou desta vez';

  @override
  String get cornerNoneLine => 'O desafio fechou no domingo.';

  @override
  String get cornerOnTheWay => 'Falta jogar';

  @override
  String get cornerOtherPerson => 'A outra pessoa';

  @override
  String get cornerOtherPersonLower => 'a outra pessoa';

  @override
  String get cornerPickBlockedOpen =>
      'Você já tem um desafio aberto. Termine ou saia dele para chamar outra pessoa.';

  @override
  String get cornerPickCta => 'Desafiar';

  @override
  String get cornerPickEmpty => 'Ninguém na caravana ainda.';

  @override
  String get cornerPickSearching => 'Vendo a cena…';

  @override
  String get cornerPickSubtitle =>
      'Só dá para desafiar quem está no mesmo modo que você. Cada um faz a sua próxima cena.';

  @override
  String get cornerPickTitle => 'Quem você vai desafiar?';

  @override
  String get cornerPlayNow => 'Jogar agora';

  @override
  String cornerRecordArrived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completas',
      one: '1 completa',
    );
    return '$_temp0';
  }

  @override
  String get cornerRecordChapter => 'Desafios';

  @override
  String cornerRecordTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juntos',
      one: '1 junto',
    );
    return '$_temp0';
  }

  @override
  String get cornerResultLeft => 'Você saiu · sem o prêmio da cena';

  @override
  String cornerResultNone(String name) {
    return 'Com $name · ninguém chegou';
  }

  @override
  String cornerResultTheyArrived(String name) {
    return '$name chegou · você não chegou';
  }

  @override
  String cornerResultTheyLeftMissed(String name) {
    return '$name saiu · você não chegou';
  }

  @override
  String cornerResultTogether(String name) {
    return 'Com $name · os dois chegaram';
  }

  @override
  String cornerResultWon(String name, int count) {
    return 'Com $name · +$count passos';
  }

  @override
  String get cornerRevenge => 'Revanche';

  @override
  String cornerRevengeTitle(String title) {
    return 'Revanche: $title';
  }

  @override
  String cornerRivalry(int mine, int theirs) {
    return 'Confronto $mine × $theirs';
  }

  @override
  String get cornerSameStretch =>
      'Cada um na sua próxima cena até domingo. Quem chegar dobra os passos da cena (1 vez por semana).';

  @override
  String get cornerScoreMine => 'Seus desafios';

  @override
  String get cornerSendFailed =>
      'Não foi possível enviar o convite. Tente de novo.';

  @override
  String get cornerSomeone => 'Alguém';

  @override
  String get cornerStripIdle => 'Nenhum nesta semana';

  @override
  String cornerStripInvitedYou(String name) {
    return '$name te chamou';
  }

  @override
  String cornerStripLost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perdeu',
    );
    return '$_temp0';
  }

  @override
  String cornerStripWaiting(String name) {
    return 'Esperando $name';
  }

  @override
  String cornerStripWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ganhou',
    );
    return '$_temp0';
  }

  @override
  String get cornerTallyLost => 'Perdeu';

  @override
  String get cornerTallyTogether => 'Juntos';

  @override
  String get cornerTallyWon => 'Ganhou';

  @override
  String cornerTheyAhead(String name) {
    return '$name já jogou. Falta você.';
  }

  @override
  String cornerTheyArrived(String name) {
    return '$name chegou';
  }

  @override
  String cornerTheyLeft(String name) {
    return '$name saiu. Você ainda pode chegar.';
  }

  @override
  String cornerTheyLeftClosed(String name) {
    return '$name saiu do desafio.';
  }

  @override
  String get cornerTogether => 'Chegaram juntos';

  @override
  String get cornerTogetherLine => 'Os dois fizeram a cena a tempo.';

  @override
  String cornerWaitingArrival(String name) {
    return 'Você jogou · esperando $name.';
  }

  @override
  String cornerWaitingOn(String name) {
    return 'Esperando $name aceitar.';
  }

  @override
  String get cornerWaitingOnAnon => 'Esperando o aceite.';

  @override
  String get cornerWalk => 'Fazer a cena';

  @override
  String get cornerWhisperEach => 'Cada cena feita conta.';

  @override
  String get cornerWhisperTogether => 'Cenas feitas lado a lado.';

  @override
  String cornerWithPeer(String name) {
    return 'Com $name · até domingo';
  }

  @override
  String get cornerWithdraw => 'Sair do desafio';

  @override
  String cornerWithdrawBody(String name) {
    return '$name continua e ainda pode chegar. Você fica sem o prêmio da cena.';
  }

  @override
  String get cornerWithdrawConfirm => 'Sair';

  @override
  String cornerWithdrawPending(String name) {
    return 'O convite some para $name.';
  }

  @override
  String get cornerWithdrawTitle => 'Sair do desafio?';

  @override
  String get cornerYouArrived => 'Você chegou';

  @override
  String get cornerYouLeft => 'Você saiu do desafio.';

  @override
  String get cornerYourTurn => 'Sua vez';

  @override
  String get crossingChip => 'Travessia';

  @override
  String get deleteAccountAwareness =>
      'Estou ciente de que a conta e os dados serão apagados';

  @override
  String get deleteAccountBody =>
      'Sua conta, o progresso salvo na nuvem, seu lugar nos rankings, grupos e companhias serão apagados. O app pode pedir para você entrar de novo, para confirmar que é você. Não dá para desfazer.';

  @override
  String get deleteAccountDone => 'Conta excluída';

  @override
  String get deleteAccountFailed =>
      'Não foi possível excluir a conta. Tente de novo.';

  @override
  String get deleteAccountSubscriptionNote =>
      'Excluir a conta não cancela a assinatura do Peregrino+. Cancele na App Store ou no Google Play.';

  @override
  String get deleteAccountTitle => 'Excluir conta';

  @override
  String get deleteAccountWrongUser =>
      'Entre com a mesma conta que você quer excluir.';

  @override
  String get dustHeroGapFreeze =>
      'Que bom te ver de volta. Faça a cena hoje e o gelo cobre ontem.';

  @override
  String get dustHeroGapNoFreeze =>
      'Que bom te ver de volta. A cena de hoje segue de onde você parou.';

  @override
  String dustHeroRiskFreeze(int streak, String countdown) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other:
          'Faltam $countdown para a sequência de $streak dias cair. O gelo ainda salva 1 dia.',
      one: 'Faltam $countdown para a sequência cair. O gelo ainda salva 1 dia.',
      zero:
          'Faltam $countdown para a sequência cair. O gelo ainda salva 1 dia.',
    );
    return '$_temp0';
  }

  @override
  String dustHeroRiskNoFreeze(int streak, String countdown) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'Faltam $countdown para a sequência de $streak dias cair.',
      one: 'Faltam $countdown para a sequência cair.',
      zero: 'Faltam $countdown para a sequência cair.',
    );
    return '$_temp0';
  }

  @override
  String get dustUiFreeze1 => 'Sequência em risco · gelo ainda cobre 1 dia';

  @override
  String get dustUiFreeze2 => 'Ainda dá tempo · gelo a postos';

  @override
  String get dustUiFreeze3 => 'Caminhe hoje · gelo cobre 1 falta';

  @override
  String get dustUiNoFreeze1 => 'Sequência em risco · caminhe agora';

  @override
  String get dustUiNoFreeze2 => 'Sem gelo · uma cena protege';

  @override
  String get dustUiNoFreeze3 => 'A sequência espera · uma cena alcança';

  @override
  String entryForkFree(String trail) {
    return 'Seguir de graça por $trail';
  }

  @override
  String get entryMissionDorAnsia01CentralInsight => 'O tesouro puxa o coração';

  @override
  String get entryMissionDorAnsia01HookNote =>
      'O cuidado do Pai é o argumento contra a ansiedade — não a ausência de necessidade.';

  @override
  String get entryMissionDorAnsia01Intro =>
      'Onde está o tesouro, está o coração. Jesus une Mamom e o amanhã.';

  @override
  String get entryMissionDorAnsia01Objective =>
      'Ver como Jesus liga tesouro, senhorio e ansiedade.';

  @override
  String get entryMissionDorAnsia01Title => 'Tesouros e ansiedade';

  @override
  String get entryMissionDorAnsia02CentralInsight =>
      'Cristo basta na fome e na fartura';

  @override
  String get entryMissionDorAnsia02HookNote =>
      'O contentamento de Paulo não é estoicismo: é Cristo na fome e na fartura.';

  @override
  String get entryMissionDorAnsia02Intro =>
      'Paulo aprendeu a estar contente em toda a sorte — em Cristo.';

  @override
  String get entryMissionDorAnsia02Objective =>
      'Trocar a ansiedade do ter pelo contentamento em Cristo.';

  @override
  String get entryMissionDorAnsia02Title => 'Contentamento';

  @override
  String get entryMissionDorAnsia03CentralInsight => 'Há pastor no vale';

  @override
  String get entryMissionDorAnsia03HookNote =>
      'O pastor guia — inclusive no vale. O que some não é a luta; é o medo e a sensação de solidão.';

  @override
  String get entryMissionDorAnsia03Intro =>
      'Nada me faltará — o Salmo 23 é confiança, não magia.';

  @override
  String get entryMissionDorAnsia03Objective =>
      'Ler o Salmo 23 como cuidado, não como amuleto.';

  @override
  String get entryMissionDorAnsia03Title => 'O Senhor é o meu pastor';

  @override
  String get entryMissionDorAnsia04CentralInsight => 'O pão é de hoje';

  @override
  String get entryMissionDorAnsia04HookNote =>
      'Jesus ensina a pedir o dia — não o estoque. O Reino vem antes do pão.';

  @override
  String get entryMissionDorAnsia04Intro =>
      'Pedir o pão de cada dia é o contrário de antecipar o mês inteiro.';

  @override
  String get entryMissionDorAnsia04Objective =>
      'Orar o dia, não o censo do medo.';

  @override
  String get entryMissionDorAnsia04Title => 'Pai nosso';

  @override
  String get entryMissionDorAnsia05CentralInsight => 'A herança está guardada';

  @override
  String get entryMissionDorAnsia05HookNote =>
      'A esperança não nega o sofrimento. Ela o ancora na ressurreição. Continue no Sermão do Monte.';

  @override
  String get entryMissionDorAnsia05Intro =>
      'Pedro ancora sofredores numa herança guardada — depois, o cânon.';

  @override
  String get entryMissionDorAnsia05Objective =>
      'Sair da trilha de dor para o currículo: Sermão do Monte.';

  @override
  String get entryMissionDorAnsia05Title => 'Esperança viva';

  @override
  String get entryMissionEntradaBiblia01CentralInsight =>
      'A história começa em Deus';

  @override
  String get entryMissionEntradaBiblia01HookNote =>
      'Toda a Bíblia parte daqui: um só Deus, um mundo feito por ele.';

  @override
  String get entryMissionEntradaBiblia01Intro =>
      'A história começa com Deus fazendo um mundo bom.';

  @override
  String get entryMissionEntradaBiblia01Objective =>
      'Ver a criação como o ponto de partida de toda a Bíblia.';

  @override
  String get entryMissionEntradaBiblia01Title => 'Criação';

  @override
  String get entryMissionEntradaBiblia02CentralInsight =>
      'A ruptura começa na desconfiança';

  @override
  String get entryMissionEntradaBiblia02HookNote =>
      'O problema da Bíblia começa com desconfiar da palavra de Deus.';

  @override
  String get entryMissionEntradaBiblia02Intro =>
      'Uma pergunta da serpente, e tudo se quebra.';

  @override
  String get entryMissionEntradaBiblia02Objective =>
      'Entender a queda como o problema que o resto da Bíblia resolve.';

  @override
  String get entryMissionEntradaBiblia02Title => 'Queda';

  @override
  String get entryMissionEntradaBiblia03CentralInsight =>
      'Deus responde com uma promessa';

  @override
  String get entryMissionEntradaBiblia03HookNote =>
      'Depois da queda, Deus não desiste: começa a resposta por uma família.';

  @override
  String get entryMissionEntradaBiblia03Intro =>
      'Deus chama um homem para abençoar todas as famílias.';

  @override
  String get entryMissionEntradaBiblia03Objective =>
      'Ver em Abraão o começo do plano de Deus para todos os povos.';

  @override
  String get entryMissionEntradaBiblia03Title => 'Promessa';

  @override
  String get entryMissionEntradaBiblia04CentralInsight =>
      'A salvação vem do Senhor';

  @override
  String get entryMissionEntradaBiblia04HookNote =>
      'O êxodo vira o molde da salvação na Bíblia: Deus liberta quem não pode se salvar.';

  @override
  String get entryMissionEntradaBiblia04Intro =>
      'Entre o exército e o mar, Deus abre um caminho.';

  @override
  String get entryMissionEntradaBiblia04Objective =>
      'Entender o êxodo como o retrato da salvação que a Bíblia repete.';

  @override
  String get entryMissionEntradaBiblia04Title => 'Libertação';

  @override
  String get entryMissionEntradaBiblia05CentralInsight =>
      'Alguém leva a culpa no nosso lugar';

  @override
  String get entryMissionEntradaBiblia05HookNote =>
      'Séculos antes de Jesus, Isaías descreve um Servo que leva a culpa do povo.';

  @override
  String get entryMissionEntradaBiblia05Intro =>
      'Um profeta vê alguém ferido no lugar dos outros.';

  @override
  String get entryMissionEntradaBiblia05Objective =>
      'Ver como os profetas apontam para um Salvador que sofre.';

  @override
  String get entryMissionEntradaBiblia05Title => 'O Servo';

  @override
  String get entryMissionEntradaBiblia06CentralInsight =>
      'A morte não tem a última palavra';

  @override
  String get entryMissionEntradaBiblia06HookNote =>
      'Tudo o que veio antes converge aqui: Jesus vence a morte que entrou na queda.';

  @override
  String get entryMissionEntradaBiblia06Intro =>
      'O túmulo está vazio. A história vira.';

  @override
  String get entryMissionEntradaBiblia06Objective =>
      'Entender a ressurreição como o centro da história bíblica.';

  @override
  String get entryMissionEntradaBiblia06Title => 'Ressurreição';

  @override
  String get entryMissionEntradaBiblia07CentralInsight =>
      'Deus faz novas todas as coisas';

  @override
  String get entryMissionEntradaBiblia07HookNote =>
      'A Bíblia abre com um jardim e fecha com uma cidade. Deus refaz o que a queda quebrou.';

  @override
  String get entryMissionEntradaBiblia07Intro =>
      'A história termina onde começou: Deus com o seu povo.';

  @override
  String get entryMissionEntradaBiblia07Objective =>
      'Ver o fim da Bíblia como a restauração do começo.';

  @override
  String get entryMissionEntradaBiblia07Title => 'Nova criação';

  @override
  String get entryMissionEntradaDeus01CentralInsight =>
      'Deus vem antes de tudo';

  @override
  String get entryMissionEntradaDeus01HookNote =>
      'A primeira frase da Bíblia não fala de nós: fala de Deus, que cria.';

  @override
  String get entryMissionEntradaDeus01Intro =>
      'Antes de tudo, Deus. A Bíblia começa por quem ele é.';

  @override
  String get entryMissionEntradaDeus01Objective =>
      'Ver que conhecer a Deus começa por ele, não por nós.';

  @override
  String get entryMissionEntradaDeus01Title => 'No princípio, Deus';

  @override
  String get entryMissionEntradaDeus02CentralInsight =>
      'Deus se dá a conhecer pelo nome';

  @override
  String get entryMissionEntradaDeus02HookNote =>
      'Moisés pergunta quem o envia. Deus responde com um nome que não depende de ninguém.';

  @override
  String get entryMissionEntradaDeus02Intro =>
      'Na sarça, Deus diz o seu nome a um fugitivo.';

  @override
  String get entryMissionEntradaDeus02Objective =>
      'Entender o que o nome EU SOU revela sobre Deus.';

  @override
  String get entryMissionEntradaDeus02Title => 'EU SOU';

  @override
  String get entryMissionEntradaDeus03CentralInsight => 'Deus é santo';

  @override
  String get entryMissionEntradaDeus03HookNote =>
      'Deus não é uma versão maior de nós. A santidade é o que o separa de tudo.';

  @override
  String get entryMissionEntradaDeus03Intro =>
      'Isaías vê o Senhor no trono, e o templo treme.';

  @override
  String get entryMissionEntradaDeus03Objective =>
      'Ver por que a santidade de Deus muda quem se aproxima dele.';

  @override
  String get entryMissionEntradaDeus03Title => 'Santo, santo, santo';

  @override
  String get entryMissionEntradaDeus04CentralInsight =>
      'O santo cuida de perto';

  @override
  String get entryMissionEntradaDeus04HookNote =>
      'Davi chama o Deus do trono de pastor. O santo não fica longe.';

  @override
  String get entryMissionEntradaDeus04Intro =>
      'O Deus santo também cuida de perto.';

  @override
  String get entryMissionEntradaDeus04Objective =>
      'Ligar a santidade de Deus ao cuidado dele no dia a dia.';

  @override
  String get entryMissionEntradaDeus04Title => 'O Senhor é o meu pastor';

  @override
  String get entryMissionEntradaDeus05CentralInsight =>
      'Em Jesus, Deus se aproximou';

  @override
  String get entryMissionEntradaDeus05HookNote =>
      'João começa como Gênesis: “No princípio”. Agora o Criador vem morar entre nós.';

  @override
  String get entryMissionEntradaDeus05Intro =>
      'Em Jesus, Deus chega mais perto do que nunca.';

  @override
  String get entryMissionEntradaDeus05Objective =>
      'Ver em Jesus a forma mais clara de conhecer a Deus.';

  @override
  String get entryMissionEntradaDeus05Title => 'O Verbo se fez carne';

  @override
  String get entryTrailAnsiedadeDescription =>
      'Cinco cenas para lançar o amanhã no Pai — e seguir no cânon.';

  @override
  String get entryTrailAnsiedadeModuleTitle => 'Lançar a ansiedade';

  @override
  String get entryTrailAnsiedadeTitle => 'Ansiedade';

  @override
  String get entryTrailConhecerADeusDescription =>
      'Cinco cenas do Criador ao Verbo feito carne — e seguir nos Evangelhos.';

  @override
  String get entryTrailConhecerADeusModuleTitle => 'Deus se aproxima';

  @override
  String get entryTrailConhecerADeusTitle => 'Conhecer a Deus';

  @override
  String get entryTrailEntenderABibliaDescription =>
      'Sete cenas da criação à nova criação — e de volta a Gênesis 1–11.';

  @override
  String get entryTrailEntenderABibliaModuleTitle => 'Uma só história';

  @override
  String get entryTrailEntenderABibliaTitle => 'Entender a Bíblia';

  @override
  String get eraChurchBlurb => 'Atos, epístolas e a consumação';

  @override
  String get eraChurchTitle => 'Igreja e cartas';

  @override
  String get eraConquestBlurb => 'Terra prometida e ciclo dos juízes';

  @override
  String get eraConquestTitle => 'Conquista e juízes';

  @override
  String get eraDividedBlurb => 'Israel, Judá e a voz dos profetas';

  @override
  String get eraDividedTitle => 'Reinos e profetas';

  @override
  String get eraExileBlurb => 'Babilônia e a esperança do retorno';

  @override
  String get eraExileTitle => 'Exílio';

  @override
  String get eraExodusBlurb => 'Saída do Egito, Sinai e o deserto';

  @override
  String get eraExodusTitle => 'Êxodo e Lei';

  @override
  String get eraGospelsBlurb => 'Os quatro Evangelhos';

  @override
  String get eraGospelsTitle => 'Vida de Jesus';

  @override
  String get eraOriginsBlurb => 'Criação, Dilúvio e a família de Abraão';

  @override
  String get eraOriginsTitle => 'Origens e patriarcas';

  @override
  String get eraReturnBlurb => 'Templo, muros e o último dos profetas';

  @override
  String get eraReturnTitle => 'Retorno e restauração';

  @override
  String get eraUnitedBlurb => 'Saul, Davi e Salomão';

  @override
  String get eraUnitedTitle => 'Monarquia unida';

  @override
  String exerciseBridgeContextCue(String ref) {
    return 'Diante disso, o que $ref mostra?';
  }

  @override
  String get exerciseBridgeLink => 'O que liga os dois';

  @override
  String get exerciseCheck => 'Verificar';

  @override
  String get exerciseCueMatch => 'Ligue cada par.';

  @override
  String get exerciseCueOrder => 'Monte a sequência.';

  @override
  String get exerciseCueTap => 'Toque o trecho que responde.';

  @override
  String get exerciseFalse => 'Falso';

  @override
  String get exerciseHint => 'Dica';

  @override
  String get exerciseHintShowHint => 'Toque para ver a dica';

  @override
  String get exerciseHintShowQuestion => 'Toque para ver a pergunta';

  @override
  String get exerciseLabelBridge => 'Ponte';

  @override
  String get exerciseLabelClaim => 'Afirmação';

  @override
  String get exerciseLabelPairs => 'Pares';

  @override
  String get exerciseLabelQuestion => 'Pergunta';

  @override
  String get exerciseLabelSequence => 'Sequência';

  @override
  String get exerciseLabelWord => 'Palavra';

  @override
  String get exerciseMatchPair => 'Pareie';

  @override
  String get exerciseMatchPick => 'Escolha';

  @override
  String get exerciseNoteLabel => 'Contexto';

  @override
  String get exercisePairsCue => 'Carimbe cada nome na frase certa';

  @override
  String get exercisePairsUndo => 'Toque num par para desfazer';

  @override
  String get exerciseTitleChoose => 'Escolha a resposta';

  @override
  String get exerciseTitleComplete => 'Complete o versículo';

  @override
  String get exerciseTitleConnect => 'Conecte os trechos';

  @override
  String get exerciseTitleOrder => 'Ordene os fatos';

  @override
  String get exerciseTitleTap => 'Toque a palavra';

  @override
  String get exerciseTitleTrueFalse => 'Julgue o versículo';

  @override
  String get exerciseTrue => 'Verdadeiro';

  @override
  String get exerciseTypeBestInterpretation => 'Interpretação';

  @override
  String get exerciseTypeChoice => 'Escolha';

  @override
  String get exerciseTypeClassify => 'Classifique';

  @override
  String get exerciseTypeComplete => 'Complete';

  @override
  String get exerciseTypeConnect => 'Conecte';

  @override
  String get exerciseTypeExplain => 'Explique';

  @override
  String get exerciseTypeFindInText => 'No texto';

  @override
  String get exerciseTypeInsight => 'Insight';

  @override
  String get exerciseTypeMatch => 'Emparelhe';

  @override
  String get exerciseTypeOrder => 'Ordene';

  @override
  String get exerciseTypeReview => 'Revisão';

  @override
  String get exerciseTypeTap => 'Toque';

  @override
  String get exerciseTypeTextSupported => 'O texto diz';

  @override
  String get exerciseTypeTrueFalse => 'Verdadeiro / Falso';

  @override
  String get exerciseVerbAnswer => 'Responda';

  @override
  String get exerciseVerbJudge => 'Julgue';

  @override
  String get exerciseWordBridgeAsk => 'O que essa ponte mostra?';

  @override
  String get exerciseWordBridgeCue => 'Toque uma palavra em cada texto';

  @override
  String get exerciseZoomLarger => 'Aumentar letra';

  @override
  String get exerciseZoomSmaller => 'Diminuir letra';

  @override
  String get exerciseZoomStage => 'Ampliar texto';

  @override
  String get explainAnswerLabel => 'Resposta certa';

  @override
  String get explainErrorsEmptyBody =>
      'Quando você errar uma pergunta, ela aparece aqui com a resposta certa e o porquê.';

  @override
  String get explainErrorsEmptyTitle => 'Nenhum erro guardado';

  @override
  String explainErrorsEntry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erros guardados, com as explicações',
      one: '1 erro guardado, com a explicação',
    );
    return '$_temp0';
  }

  @override
  String get explainErrorsTitle => 'Erros explicados';

  @override
  String explainYourAnswer(String text) {
    return 'Sua resposta: $text';
  }

  @override
  String get exploreSoonBody =>
      'Pessoas e lugares já estão no Atlas. Agora vêm a linha do tempo e os mapas. Marque o que você mais quer usar: isso decide o que vem primeiro.';

  @override
  String get exploreSoonItemAtlas =>
      'Mapas e lugares: cidades, viagens e onde cada cena aconteceu';

  @override
  String get exploreSoonItemTimeline =>
      'Linha do tempo: reis, profetas e impérios lado a lado';

  @override
  String get exploreSoonJoined => 'Combinado! Avisaremos você quando abrir.';

  @override
  String get exploreSoonMeanwhile =>
      'Enquanto isso, na Bíblia, toque num versículo e veja quem e onde ele cita, ou abra o Atlas para buscar um nome.';

  @override
  String get exploreSoonPickHeader => 'O que você quer usar?';

  @override
  String get exploreSoonTitle => 'Linha do tempo e mapas estão chegando';

  @override
  String get familyAllWalkedToday => 'A casa inteira caminhou hoje!';

  @override
  String get familyAlreadyIn => 'Você já está neste plano.';

  @override
  String get familyEmptySeat => 'Vaga livre';

  @override
  String get familyErrorFailed => 'Não deu certo agora. Tente de novo.';

  @override
  String get familyErrorFull => 'As vagas deste plano já foram usadas.';

  @override
  String get familyErrorHasPlus =>
      'Você já assina o Peregrino+. Cancele a sua assinatura na loja antes de entrar, para não pagar duas vezes.';

  @override
  String get familyErrorInactive => 'Este plano da família está pausado.';

  @override
  String get familyErrorInvalid =>
      'Este convite não vale mais. Peça um link novo.';

  @override
  String get familyErrorNeedsAccount =>
      'Entre na sua conta para aceitar o convite. Ele espera por você.';

  @override
  String get familyErrorOther =>
      'Você já está em outro plano de família. Saia dele no Perfil antes.';

  @override
  String get familyErrorOwn => 'Este é o seu próprio plano.';

  @override
  String get familyInvite => 'Convidar pelo link';

  @override
  String familyInviteMessage(String link) {
    return 'Sem pesquisar: quem era o irmão mais velho, Moisés ou Arão?\n\nSe disse Moisés… errou. Arão era 3 anos mais velho. 😏 (Êxodo 7:7)\n\nColoquei você no meu plano família do Stway 🎁 Todas as trilhas liberadas, sem você pagar nada.\n\nToca aqui pra entrar: $link';
  }

  @override
  String get familyInviteShort => 'Convidar';

  @override
  String familyJoinBody(String name) {
    return '$name chamou você para o plano da família. Você ganha o Peregrino+ enquanto o plano estiver ativo, com a sua conta e o seu caminho.';
  }

  @override
  String get familyJoinCta => 'Entrar no plano';

  @override
  String familyJoinDone(String name) {
    return 'Pronto! Você está na família de $name.';
  }

  @override
  String get familyJoinTitle => 'Peregrino+ da família';

  @override
  String get familyLeave => 'Sair do plano';

  @override
  String get familyLeaveConfirm =>
      'Sair do plano da família? Você perde o Peregrino+ que vem dele.';

  @override
  String get familyLeft => 'Você saiu do plano da família.';

  @override
  String get familyManage => 'Gerenciar';

  @override
  String get familyManageDone => 'Pronto';

  @override
  String get familyMemberYou => 'Você';

  @override
  String familyMissingToday(String names) {
    return 'Hoje ainda falta: $names';
  }

  @override
  String get familyNewLink => 'Gerar link novo';

  @override
  String get familyNewLinkDone =>
      'Link novo pronto. O anterior parou de funcionar.';

  @override
  String get familyNoStreak => 'Sem sequência agora';

  @override
  String familyOwnerNamed(String name) {
    return '$name · titular';
  }

  @override
  String get familyOwnerYou => 'Você · titular';

  @override
  String get familyPaused =>
      'Plano pausado: a assinatura de quem paga não está ativa. Quando ela voltar, todos recebem o Peregrino+ de novo.';

  @override
  String familyPlanOf(String name) {
    return 'Família de $name';
  }

  @override
  String get familyPreparing =>
      'Preparando o seu plano. Leva alguns segundos depois da compra.';

  @override
  String get familyRemove => 'Tirar do plano';

  @override
  String familyRemoveConfirm(String name) {
    return 'Tirar $name do plano? A pessoa perde o Peregrino+ da família na hora e a vaga fica livre.';
  }

  @override
  String familyRemoved(String name) {
    return '$name saiu do plano.';
  }

  @override
  String familySeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vagas livres',
      one: '1 vaga livre',
      zero: 'Todas as vagas estão em uso',
    );
    return '$_temp0';
  }

  @override
  String get familySomeone => 'Peregrino';

  @override
  String get familyStatToday => 'Hoje';

  @override
  String get familyStatTogether => 'Dias juntos';

  @override
  String get familyStatWalks => 'Caminhadas';

  @override
  String familyStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias seguidos',
      one: '1 dia seguido',
    );
    return '$_temp0';
  }

  @override
  String get familyTitle => 'Minha família';

  @override
  String get familyTogetherHint =>
      'Quando todos caminharem no mesmo dia, a coluna acende em dourado.';

  @override
  String get familyWalkPrivate => 'Semana guardada';

  @override
  String get feedbackAlmost => 'Quase';

  @override
  String get feedbackAnswer => 'Resposta';

  @override
  String get feedbackAutoAdvance => 'Avançar sozinho';

  @override
  String get feedbackCheer1 => 'Isso.';

  @override
  String get feedbackCheer2 => 'Acertou.';

  @override
  String get feedbackCheer3 => 'Muito bem.';

  @override
  String get feedbackCheer4 => 'Certo.';

  @override
  String get feedbackCorrect => 'Acertou';

  @override
  String feedbackCorrection(String expected, String got) {
    return '$expected, não $got';
  }

  @override
  String get feedbackEndPartial => 'Encerrar com passos parciais';

  @override
  String get feedbackFollow => 'Seguir.';

  @override
  String get feedbackNotYet => 'Ainda não';

  @override
  String get feedbackOutOfLamps => 'Sem lâmpadas';

  @override
  String get feedbackReadPassage => 'Ler o texto da cena';

  @override
  String get feedbackReportLabel => 'Reportar';

  @override
  String get feedbackReportSent => 'Relato enviado. Obrigado.';

  @override
  String get feedbackReportTooltip => 'Relatar problema nesta pergunta';

  @override
  String get feedbackRequeueHint =>
      'Tente de novo ou deixe para o fim da cena.';

  @override
  String get feedbackRereadHint => 'Releia o texto e tente de novo.';

  @override
  String get feedbackSeeRightWord => 'Veja a palavra certa';

  @override
  String get feedbackSeeText => 'Veja no texto';

  @override
  String get feedbackSkipToEnd => 'Pular e tentar no fim';

  @override
  String get feedbackTryAgain => 'Tente de novo.';

  @override
  String fornalhaAct2Line(String ref, int count) {
    return '$ref · $count perguntas, uma chance cada';
  }

  @override
  String fornalhaAct2LineNoRef(int count) {
    return '$count perguntas, uma chance cada';
  }

  @override
  String get fornalhaBack => 'Voltar ao início';

  @override
  String fornalhaBodyBack(int heat, int goal, int next) {
    return 'Ontem seu multiplicador de domingo desceu para $heat×. Acerte $goal e ele volta a $next×.';
  }

  @override
  String fornalhaBodyStart(int goal, int total) {
    return 'Acerte $goal das $total e ganhe 1× de multiplicador de domingo.';
  }

  @override
  String fornalhaBodyUp(int heat, int goal, int next) {
    return 'Seu multiplicador de domingo está em $heat×. Acerte $goal e ele sobe para $next×.';
  }

  @override
  String fornalhaBonus(int bonus) {
    return '🔥 Pergunta de fogo: +$bonus passos';
  }

  @override
  String get fornalhaCardBody => 'Desafio universal';

  @override
  String get fornalhaCardCta => 'Entre na Fornalha no STWAY';

  @override
  String get fornalhaCardFirst => 'Ninguém entrou ainda. Seja o primeiro.';

  @override
  String fornalhaCardGoal(int goal) {
    return 'Acerte $goal+';
  }

  @override
  String get fornalhaCardGoalDetail =>
      'Acende o dia e sobe seu multiplicador *(+1×)*.';

  @override
  String get fornalhaCardKicker => 'Fornalha · uma chance por dia';

  @override
  String fornalhaCardNext(String time) {
    return 'A próxima acende em $time';
  }

  @override
  String fornalhaCardPlayers(int count) {
    return '$count pessoas já entraram hoje';
  }

  @override
  String fornalhaCardQuestions(int count) {
    return '$count Perguntas';
  }

  @override
  String get fornalhaCardQuestionsDetail =>
      '*1 tentativa* em cada. Trecho diário igual para todos.';

  @override
  String get fornalhaCardRewards => 'Prêmios';

  @override
  String fornalhaCardRewardsDetail(int steps, int fire) {
    return '*+$steps passos* por acerto. Domingo vale *$fire×*.';
  }

  @override
  String fornalhaCardRewardsDetailHot(int steps, int fire) {
    return '*+$steps passos* por acerto. Hoje a pergunta de fogo vale *$fire×*.';
  }

  @override
  String fornalhaCardRule(int total) {
    return '7 dias de prova · $total perguntas · 1 chance · fecha à meia-noite';
  }

  @override
  String fornalhaCardTeaser(String ref) {
    return 'Hoje: $ref. As mesmas perguntas para todo mundo.';
  }

  @override
  String get fornalhaCardTitle => 'Fornalha de hoje';

  @override
  String get fornalhaChallengeCta => 'Desafiar alguém';

  @override
  String fornalhaDayLine(String ref) {
    return '$ref · acerte 2 de 3';
  }

  @override
  String get fornalhaDoneLit => 'Dia aceso';

  @override
  String fornalhaDoneMarks(int score, int total) {
    return '$score de $total acertos.';
  }

  @override
  String fornalhaDoneNext(String time) {
    return 'A próxima fornalha abre em $time';
  }

  @override
  String get fornalhaDoneOut => 'Hoje não acendeu';

  @override
  String fornalhaDoneSteps(int steps) {
    return '+$steps passos';
  }

  @override
  String get fornalhaEshHello =>
      'Sou o Esh: em hebraico, fogo, como o fogo em que Deus iluminava o povo à noite. Aqui não tem lâmpada nem segunda chance.';

  @override
  String fornalhaFireAt(int next, int steps) {
    return 'Com $next×, a pergunta de fogo vale +$steps passos.';
  }

  @override
  String fornalhaFireEach(int steps) {
    return 'Cada multiplicador vale +$steps passos na pergunta de fogo.';
  }

  @override
  String get fornalhaFireHalf => 'Errou? Leva metade.';

  @override
  String get fornalhaFireKicker => 'PERGUNTA DE FOGO';

  @override
  String fornalhaFireValue(int x, int steps) {
    return 'Valendo $x× · $steps passos';
  }

  @override
  String get fornalhaFriendsTitle => 'Sua gente na fornalha';

  @override
  String fornalhaFriendsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas da sua gente ainda não entraram hoje',
      one: '1 pessoa da sua gente ainda não entrou hoje',
    );
    return '$_temp0';
  }

  @override
  String get fornalhaHeatHint => 'Acerte 2 de 3 para acender o dia.';

  @override
  String get fornalhaHoldEnter => 'Segure para entrar na fornalha';

  @override
  String fornalhaHotBody(int heat) {
    return 'Você chegou com $heat×. São 6 perguntas a 20 passos; acerte 4 e suba mais 1×. Depois vem a pergunta de fogo: vale 20 × o seu multiplicador. Errou? Leva metade.';
  }

  @override
  String get fornalhaHotKicker => 'Domingo · a fornalha mais quente';

  @override
  String fornalhaHotSundays(int count, int total) {
    return '$count de $total domingos seguidos a 7×';
  }

  @override
  String get fornalhaHotTitle => 'Fornalha de domingo';

  @override
  String fornalhaIntroBody(int steps) {
    return 'As mesmas perguntas para todo mundo hoje. Uma chance por pergunta, sem lâmpadas. Cada acerto vale $steps passos. Acerte 2 de 3 e o dia acende: seu multiplicador sobe 1×. Domingo vale dobro.';
  }

  @override
  String get fornalhaIntroHeadline => 'Você aguenta o calor?';

  @override
  String get fornalhaIntroHeadlineHot => 'Aguenta a mais quente?';

  @override
  String get fornalhaIntroLead =>
      'Todo dia, um trecho novo e as mesmas perguntas para todo mundo.';

  @override
  String get fornalhaIntroLeadHot =>
      'Domingo vale dobro: 6 perguntas e a pergunta de fogo, as mesmas para todo mundo.';

  @override
  String get fornalhaIntroShort =>
      '3 perguntas por dia. Acerte 2 e o dia acende: +1×.';

  @override
  String get fornalhaIntroTitle => 'Leia antes de entrar';

  @override
  String get fornalhaLightSunday => 'Acender o domingo';

  @override
  String get fornalhaLightToday => 'Acender hoje';

  @override
  String get fornalhaMedalBody =>
      '7 domingos seguidos com a fornalha a 7×. \"Nem cheiro de fogo havia neles.\" (Daniel 3:27)';

  @override
  String get fornalhaMedalTitle => 'Sem cheiro de fumaça';

  @override
  String get fornalhaNewBadge => 'Novo';

  @override
  String get fornalhaNewKicker => 'A Fornalha acendeu';

  @override
  String get fornalhaNotifyBody =>
      'Um aviso por dia, junto do lembrete da sua cena.';

  @override
  String get fornalhaNotifyCta => 'Me avisar';

  @override
  String get fornalhaNotifyDone => 'Combinado. A gente te avisa.';

  @override
  String get fornalhaNotifyTitle => 'Quer saber quando a próxima acender?';

  @override
  String get fornalhaPending =>
      'Sem internet agora: o resultado sobe assim que der.';

  @override
  String fornalhaPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas encararam a fornalha hoje',
      one: '1 pessoa encarou a fornalha hoje',
    );
    return '$_temp0';
  }

  @override
  String get fornalhaRefused =>
      'Esta Fornalha fechou antes de o resultado chegar. Ele fica aqui, mas não conta passos nem dia.';

  @override
  String get fornalhaRefusedTitle => 'Não conferido';

  @override
  String get fornalhaResultGood => 'Você saiu da fornalha. Amanhã tem outra.';

  @override
  String get fornalhaResultLow =>
      'A fornalha esquentou hoje. Releia o trecho e volte amanhã.';

  @override
  String get fornalhaResultPerfect =>
      'Saiu da fornalha sem nenhuma queimadura.';

  @override
  String fornalhaRowMarks(int score, int total) {
    return '$score acertos de $total';
  }

  @override
  String get fornalhaRowTomorrow => 'Outra acende amanhã';

  @override
  String fornalhaScore(int score, int total) {
    return '$score de $total';
  }

  @override
  String get fornalhaSeeResult => 'Ver resultado';

  @override
  String get fornalhaShare => 'Compartilhar resultado';

  @override
  String get fornalhaShareBragGood => 'Passei no teste da fornalha.';

  @override
  String get fornalhaShareBragLow => 'O fogo de hoje me pegou.';

  @override
  String get fornalhaShareBragPerfect => 'Saí sem cheiro de fumaça.';

  @override
  String get fornalhaShareCloses => '⏳ Fecha à meia-noite';

  @override
  String get fornalhaShareDareGood => 'Vem encarar a de hoje também.';

  @override
  String get fornalhaShareDareLow => 'Amanhã tem outra. Vamos juntos?';

  @override
  String get fornalhaShareDarePerfect => 'Entra comigo na de hoje.';

  @override
  String get fornalhaShareDays => '📅 7 dias de prova';

  @override
  String fornalhaShareHeader(String date) {
    return '🔥 FORNALHA · $date';
  }

  @override
  String get fornalhaShareHeat => 'E você, aguenta o calor?';

  @override
  String get fornalhaShareOneShot => '🎯 1 chance';

  @override
  String fornalhaShareQuestions(int total) {
    return '❓ $total perguntas';
  }

  @override
  String get fornalhaShareWeek =>
      'Domingo ela fica 7× mais quente e vale mais pontos.';

  @override
  String get fornalhaShareWeekHot =>
      'Hoje é domingo: 7× mais quente e vale mais pontos.';

  @override
  String get fornalhaStakesLabel => 'O que está em jogo';

  @override
  String get fornalhaStart => 'Entrar na fornalha';

  @override
  String fornalhaStoryKicker(String date) {
    return 'FORNALHA · $date';
  }

  @override
  String fornalhaStoryKickerHot(String date) {
    return '7× MAIS QUENTE · $date';
  }

  @override
  String fornalhaSundayBodyBack(int heat, int goal, int total, int next) {
    return 'Ontem seu multiplicador desceu para $heat×. Acerte $goal das $total e ele volta a $next×.';
  }

  @override
  String fornalhaSundayBodyStart(int goal, int total) {
    return 'Você chega sem multiplicador. Acerte $goal das $total e ganhe 1×.';
  }

  @override
  String fornalhaSundayBodyUp(int heat, int goal, int total, int next) {
    return 'Você chega com $heat×. Acerte $goal das $total e ele sobe para $next×.';
  }

  @override
  String get fornalhaSundayLabelHot => 'Seu multiplicador da semana';

  @override
  String get fornalhaSundayLine =>
      '6 perguntas e a pergunta de fogo. Domingo vale dobro.';

  @override
  String fornalhaSundayTotal(int steps) {
    return 'Hoje: até +$steps passos';
  }

  @override
  String get fornalhaTileFire => 'Pergunta de fogo';

  @override
  String fornalhaTileFireDetail(int fire) {
    return '$fire passos × seu multiplicador. Errou? Metade.';
  }

  @override
  String fornalhaTileGoal(int goal) {
    return 'Acerte $goal';
  }

  @override
  String get fornalhaTileGoalDetail => 'e o dia acende';

  @override
  String fornalhaTileGoalLine(int goal) {
    return 'Acerte $goal e o dia acende';
  }

  @override
  String fornalhaTileQuestions(int count) {
    return '$count perguntas';
  }

  @override
  String get fornalhaTileQuestionsDetail => 'Uma tentativa em cada';

  @override
  String get fornalhaTileSteps => 'Passos';

  @override
  String fornalhaTileStepsDetail(int steps) {
    return '+$steps passos por acerto';
  }

  @override
  String get fornalhaTitle => 'Fornalha';

  @override
  String get fornalhaTitleFriday => 'O domingo já esquenta';

  @override
  String get fornalhaTitleMonday => 'A semana começa no fogo';

  @override
  String get fornalhaTitleSaturday => 'Última chance antes do domingo';

  @override
  String get fornalhaTitleSunday => 'Dia da pergunta de fogo';

  @override
  String get fornalhaTitleThursday => 'Mais lenha na fornalha';

  @override
  String get fornalhaTitleTuesday => 'O calor está subindo';

  @override
  String get fornalhaTitleWednesday => 'Metade do caminho até domingo';

  @override
  String get fornalhaUnavailableBody =>
      'Não deu para carregar a de hoje. Confira a internet e tente de novo.';

  @override
  String get fornalhaUnavailableTitle => 'A Fornalha ainda está acendendo';

  @override
  String fornalhaWeekDemoFull(int max) {
    return 'Semana toda: +$max passos';
  }

  @override
  String get fornalhaWeekDemoLabel => 'Sua semana na fornalha';

  @override
  String get fornalhaWeekTileFull => 'Semana toda';

  @override
  String fornalhaWeekTileFullDetail(int max) {
    return '7 dias acesos: +$max passos';
  }

  @override
  String get fornalhaWeekTileLit => 'Dia aceso';

  @override
  String get fornalhaWeekTileLitDetail =>
      'multiplicador sobe 1×. Errou as 3? Desce 1×.';

  @override
  String get fornalhaWeekTileSunday => 'Domingo';

  @override
  String fornalhaWeekTileSundayDetail(int fire) {
    return 'a pergunta de fogo vale $fire passos × multiplicador';
  }

  @override
  String get fornalhaYou => 'Você';

  @override
  String get groupCallEmpty => 'Ninguém da caravana para chamar agora.';

  @override
  String groupCallFull(int count) {
    return 'Este grupo já tem $count pessoas.';
  }

  @override
  String get groupCallSearchEmpty => 'Ninguém com esse nome na caravana.';

  @override
  String get groupCallSearchHint => 'Buscar pelo nome';

  @override
  String get groupCallShareCta => 'Compartilhar · QR code e código';

  @override
  String get groupCallSubtitle =>
      'O convite aparece no app. Ou compartilhe o QR code e o código.';

  @override
  String get groupCallTitle => 'Chamar pessoas';

  @override
  String get groupCreateCta => 'Criar grupo';

  @override
  String groupDaysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'caminhou há $count dias',
      one: 'caminhou ontem',
    );
    return '$_temp0';
  }

  @override
  String get groupEmptyLeaderBody =>
      'Todos recebem a mesma cena — mesmo quem ainda não chegou nela na trilha.';

  @override
  String get groupEmptyLeaderTitle =>
      'Qual cena o grupo vai fazer nesta semana?';

  @override
  String groupEmptyMemberBody(String leader) {
    return '$leader escolhe a cena que o grupo faz junto.';
  }

  @override
  String get groupEmptyMemberTitle => 'O texto da semana ainda não chegou.';

  @override
  String get groupInviteAccept => 'Aceitar';

  @override
  String groupInviteBody(String name, String kind) {
    return '$name te chamou para o grupo · $kind.';
  }

  @override
  String get groupInviteCta => 'Chamar';

  @override
  String get groupInviteLabel => 'Convite';

  @override
  String get groupInviteSendFailed =>
      'Não foi possível enviar o convite. Tente de novo.';

  @override
  String get groupInviteSending => 'Enviando…';

  @override
  String get groupInviteSent => 'Convite enviado';

  @override
  String get groupInviteUndo => 'Desfazer';

  @override
  String get groupInviteUndoFailed =>
      'Não foi possível desfazer o convite. Tente de novo.';

  @override
  String groupLeaderNoteTitle(String title, String name) {
    return '$title $name';
  }

  @override
  String get groupMemberDidStudy => 'Fez a cena da semana';

  @override
  String get groupMenuClearStudy => 'Tirar cena da semana';

  @override
  String get groupMenuClose => 'Encerrar o grupo';

  @override
  String get groupMenuEdit => 'Editar nome e tipo';

  @override
  String groupMenuGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Meta da semana · $count passos',
      one: 'Meta da semana · 1 passo',
    );
    return '$_temp0';
  }

  @override
  String get groupMenuLeadSection => 'Conduzir o grupo';

  @override
  String get groupMenuLeave => 'Sair do grupo';

  @override
  String get groupMenuPickStudy => 'Escolher cena da semana';

  @override
  String get groupMenuSetGoal => 'Definir meta da semana';

  @override
  String get groupMenuSwapStudy => 'Trocar cena da semana';

  @override
  String get groupMenuTransfer => 'Passar a liderança';

  @override
  String get groupNewTitle => 'Novo grupo';

  @override
  String get groupPickStudyCta => 'Escolher a cena';

  @override
  String get groupPickerConfirmCta => 'Marcar para o grupo';

  @override
  String get groupPickerIntro =>
      'Todos do grupo recebem a mesma cena, mesmo quem ainda não chegou nela.';

  @override
  String get groupPickerMarkScene => 'Marcar a cena';

  @override
  String get groupPickerNoteHint =>
      'Opcional. Ex.: Leiam até quarta, conversamos na quinta.';

  @override
  String get groupPickerNoteLabel => 'Recado para o grupo';

  @override
  String get groupPickerPreviewLabel => 'O grupo vai ver';

  @override
  String get groupPickerSearchEmpty => 'Nenhuma trilha com esse nome.';

  @override
  String get groupPickerSearchHint => 'Buscar trilha ou livro';

  @override
  String get groupPickerTabMine => 'Suas trilhas';

  @override
  String groupRosterSemantics(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name, $count dias nesta semana',
      one: '$name, 1 dia nesta semana',
    );
    return '$_temp0';
  }

  @override
  String groupSeatAlreadyWaved(String name) {
    return 'Você já acenou para $name hoje.';
  }

  @override
  String get groupSeatDaysInWeek => 'Dias na semana';

  @override
  String get groupSeatIdle => 'ainda não caminhou nesta semana';

  @override
  String groupSeatMakeLeader(String name) {
    return 'Passar a liderança para $name';
  }

  @override
  String groupSeatMakeLeaderBody(String name) {
    return '$name passa a marcar a cena, a meta e acenar para o grupo. Você continua na lista.';
  }

  @override
  String get groupSeatNever => 'ainda não caminhou';

  @override
  String get groupSeatSteps => 'Passos';

  @override
  String get groupSeatStudyDone => 'Feito';

  @override
  String get groupSeatStudyNotYet => 'Ainda não';

  @override
  String get groupSeatToday => 'caminhou hoje';

  @override
  String get groupSeatViewProfile => 'Ver perfil';

  @override
  String get groupSeatWeek => 'caminhou nesta semana';

  @override
  String get groupSetupKindLabel => 'Para que é o grupo';

  @override
  String groupSetupLimitHint(int limit) {
    return 'Até $limit pessoas. Grupo grande? Abra outro — discipulado acontece em grupo pequeno.';
  }

  @override
  String get groupSetupNameLabel => 'Nome';

  @override
  String groupSetupRoleLine(String title) {
    return 'No grupo, você aparece como $title.';
  }

  @override
  String get groupStudyDoneTapAgain => 'Você já fez · toque para rever';

  @override
  String get groupStudySwap => 'Trocar';

  @override
  String get groupStudyTapToOpen => 'Toque para fazer a cena';

  @override
  String groupStudyTrailLine(String trail, int n, int total) {
    return '$trail · cena $n de $total';
  }

  @override
  String get groupWeekStudy => 'Cena da semana';

  @override
  String get groupsSoonBody =>
      'Estamos preparando os grupos para células, discipulado e EBD. Aguarde: quando abrirem, você fica sabendo aqui.';

  @override
  String get groupsSoonItemLeader => 'O líder acompanha quem já fez';

  @override
  String get groupsSoonItemStudy => 'Uma cena por semana para o grupo';

  @override
  String get groupsSoonItemTogether =>
      'Todos caminham juntos, com meta semanal';

  @override
  String get groupsSoonJoined =>
      'Combinado! Avisaremos você quando os grupos abrirem.';

  @override
  String get groupsSoonTitle => 'Os grupos estão chegando';

  @override
  String growthDayUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias ',
      one: 'dia ',
    );
    return '$_temp0';
  }

  @override
  String growthDaysToStage(int count, String stage) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias de sequência para $stage',
      one: 'Falta 1 dia de sequência para $stage',
    );
    return '$_temp0';
  }

  @override
  String growthFreezeUsed(String subtitle) {
    return '$subtitle · gelo já usado nesta semana';
  }

  @override
  String growthFruitSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de sequência · deu fruto',
      one: '1 dia de sequência · deu fruto',
    );
    return '$_temp0';
  }

  @override
  String get growthHintDayZero => 'dia 0';

  @override
  String growthNextIn(String stage, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Próximo: $stage · faltam $count dias na sequência',
      one: 'Próximo: $stage · falta 1 dia na sequência',
    );
    return '$_temp0';
  }

  @override
  String growthNextMilestone(String stage) {
    return 'Próximo marco: $stage';
  }

  @override
  String get growthPerfect => 'Cena perfeita';

  @override
  String growthPerfectWith(String subtitle) {
    return 'Cena perfeita · $subtitle';
  }

  @override
  String get growthSeedSubtitle => 'Faça 1 cena hoje para virar Broto';

  @override
  String get growthStageBranch => 'Ramo';

  @override
  String get growthStageFruit => 'Fruto';

  @override
  String get growthStageSeed => 'Semente';

  @override
  String get growthStageSprout => 'Broto';

  @override
  String get growthStageTree => 'Árvore';

  @override
  String get growthWhisper =>
      'Cada dia da sequência sobe um marco: Semente, Broto, Ramo, Árvore e Fruto.';

  @override
  String get guidedPlanActsSubtitle => 'A igreja nasce, um capítulo por dia';

  @override
  String get guidedPlanActsTitle => 'Atos em 28 dias';

  @override
  String get guidedPlanComfortSubtitle => '7 capítulos para luto e perda';

  @override
  String get guidedPlanComfortTitle => 'Consolo na dor';

  @override
  String guidedPlanDayOf(int day, int total) {
    return 'Dia $day de $total';
  }

  @override
  String guidedPlanFinished(String plan) {
    return 'Você concluiu «$plan».';
  }

  @override
  String guidedPlanFreeNote(int count) {
    return 'Os primeiros $count dias são grátis; depois, Peregrino+.';
  }

  @override
  String get guidedPlanFreshStartSubtitle => '7 capítulos sobre voltar';

  @override
  String get guidedPlanFreshStartTitle => 'Recomeço';

  @override
  String get guidedPlanGenesisSubtitle =>
      'Da criação a José, dois capítulos por dia';

  @override
  String get guidedPlanGenesisTitle => 'Gênesis em 25 dias';

  @override
  String get guidedPlanGospelsSubtitle => 'Mateus, Marcos, Lucas e João';

  @override
  String get guidedPlanGospelsTitle => 'Evangelhos em 30 dias';

  @override
  String get guidedPlanJohnSubtitle =>
      'Um capítulo por dia, para conhecer Jesus';

  @override
  String get guidedPlanJohnTitle => 'João em 21 dias';

  @override
  String get guidedPlanNewTestamentSubtitle =>
      'De Mateus a Apocalipse, cerca de 3 capítulos por dia';

  @override
  String get guidedPlanNewTestamentTitle => 'Novo Testamento em 90 dias';

  @override
  String get guidedPlanPeaceSubtitle => '7 capítulos para dias pesados';

  @override
  String get guidedPlanPeaceTitle => 'Paz na ansiedade';

  @override
  String guidedPlanPerDay(int minutes) {
    return '~$minutes min/dia';
  }

  @override
  String get guidedPlanProverbsSubtitle => 'Um capítulo por dia do mês';

  @override
  String get guidedPlanProverbsTitle => 'Provérbios em 31 dias';

  @override
  String get guidedPlanPsalmsSubtitle =>
      'Um capítulo de Provérbios e alguns Salmos por dia';

  @override
  String get guidedPlanPsalmsTitle => 'Salmos e Provérbios em 31 dias';

  @override
  String get guidedPlanRomansSubtitle =>
      'O evangelho explicado, carta por carta';

  @override
  String get guidedPlanRomansTitle => 'Romanos em 16 dias';

  @override
  String get guidedPlanYearSubtitle =>
      'Gênesis a Apocalipse, uns 3 capítulos por dia';

  @override
  String get guidedPlanYearTitle => 'Bíblia em 1 ano';

  @override
  String get heroEndAllBody =>
      'Novas trilhas chegam em breve. Enquanto isso, revise o que ficou ou leia a Bíblia.';

  @override
  String get heroEndAllTitle => 'Você caminhou todas as trilhas';

  @override
  String get heroEndPlusBody =>
      'As próximas trilhas são do Peregrino+. A Bíblia continua aberta para ler.';

  @override
  String get heroEndPlusCta => 'Conhecer o Peregrino+';

  @override
  String get heroEndPlusTitle => 'Você caminhou todas as trilhas abertas';

  @override
  String get homeAddName => 'Pôr seu nome';

  @override
  String get homeAlsoToday => 'Também para hoje';

  @override
  String get homeBibleOfflineSubtitle => 'Leia sem internet';

  @override
  String homeCarouselPosition(int index, int total) {
    return '$index de $total';
  }

  @override
  String get homeCatalogDownloading => 'Baixando…';

  @override
  String get homeCatalogEmptyBody =>
      'As cenas baixam na primeira abertura. Se a conexão falhar, toque para tentar de novo.';

  @override
  String get homeCatalogEmptyTitle => 'As cenas ainda não chegaram';

  @override
  String homeCompanionSteps(int steps) {
    return '+$steps passos se os dois caminharem hoje';
  }

  @override
  String homeCompanionWith(String name) {
    return 'Você e $name';
  }

  @override
  String get homeDefaultName => 'Peregrino';

  @override
  String get homeFreezeSheetBody =>
      'Você perdeu um dia, mas a sequência continua. O gelo salva uma falta por semana — caminhe hoje para seguir.';

  @override
  String get homeFreezeSheetTitle => 'O gelo cobriu ontem';

  @override
  String get homeGreetingAfternoon => 'Boa tarde';

  @override
  String get homeGreetingEvening => 'Boa noite';

  @override
  String get homeGreetingMorning => 'Bom dia';

  @override
  String homeGroupWalkedToday(int done, int total) {
    return '$done de $total já caminharam hoje';
  }

  @override
  String get homeGroupWeek => 'Nesta semana';

  @override
  String get homeGroupYours => 'Seu grupo';

  @override
  String get homeHeroEcho => 'Eco de ontem';

  @override
  String get homeHeroFrozenLine => 'O gelo cobriu ontem · sequência preservada';

  @override
  String get homeHeroMinutes => '~3 min';

  @override
  String get homeHeroPlusLine => 'Esta trilha segue no Peregrino+';

  @override
  String get homeHeroProtect => 'Protege a sequência · ~3 min';

  @override
  String get homeHeroReady => 'Cena pronta';

  @override
  String get homeHeroSceneLeft => 'Falta a cena de hoje';

  @override
  String homeHeroSceneOf(int number, int total) {
    return 'Cena $number de $total';
  }

  @override
  String homeHeroScenesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas hoje',
      one: '1 cena hoje',
    );
    return '$_temp0 · dia garantido';
  }

  @override
  String homeHeroSteps(int count) {
    return 'até +$count passos';
  }

  @override
  String get homeHeroTomorrow => 'Amanhã';

  @override
  String get homeLampsHint => 'Erro apaga uma · zerar encerra';

  @override
  String homeLampsSemantics(int current, int max) {
    return '$current de $max lâmpadas. Cada erro apaga uma.';
  }

  @override
  String get homeLampsTitle => 'Lâmpadas';

  @override
  String homeLiturgyReadCaption(String ref) {
    return 'Ler $ref';
  }

  @override
  String get homeMoodAlive => 'Em dia';

  @override
  String get homeMoodDusty => 'Sequência em risco';

  @override
  String get homeMoodFrozen => 'Protegido pelo gelo';

  @override
  String get homeMoreSeeLess => 'Ver menos';

  @override
  String homeMoreSeeMore(int count) {
    return 'Ver mais · $count';
  }

  @override
  String get homeMoreToday => 'Ainda pelo caminho';

  @override
  String homeOpenProfile(String name) {
    return 'Abrir perfil de $name';
  }

  @override
  String get homePathAllDone => 'Tudo feito por hoje';

  @override
  String homePathLanterns(int done, int total) {
    return '$done de $total caminhos feitos hoje';
  }

  @override
  String get homePathNext => 'A seguir';

  @override
  String get homePlanKind => 'Leitura';

  @override
  String get homePlanPick => 'Escolha um plano no seu ritmo';

  @override
  String homeReviewMistakesCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perguntas para refazer',
      one: '1 pergunta para refazer',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewTitle => 'Revisar erros';

  @override
  String get homeSeeTrails => 'Ver trilhas';

  @override
  String get homeStatAtRisk => 'em risco';

  @override
  String get homeStatFreeze => 'gelo';

  @override
  String get homeStatFreezeUsed => 'gelo usado';

  @override
  String get homeSupportAgainBody =>
      'Seu selo continua. Um novo apoio ajuda a manter o Stway grátis.';

  @override
  String get homeSupportAgainCta => 'Apoiar de novo';

  @override
  String get homeSupportAgainTitle => 'Volte a apoiar';

  @override
  String get homeSupportBody =>
      'Seu apoio mantém o Stway grátis para quem não pode pagar.';

  @override
  String get homeSupportCta => 'Apoiar o Stway';

  @override
  String get homeSupportTitle => 'Ajude a continuar';

  @override
  String get homeTrailDoneBody => 'Escolha a próxima e continue aprendendo.';

  @override
  String get homeTrailDoneTitle => 'Trilha concluída';

  @override
  String homeWeeklyReviewCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas para rever',
      one: '1 cena para rever',
    );
    return '$_temp0';
  }

  @override
  String get homeWordInScene => 'Nesta cena';

  @override
  String homeWordRead(String reference) {
    return 'Ler $reference';
  }

  @override
  String get homeWordWord => 'Palavra';

  @override
  String get intentBadgeHere => 'Você está aqui';

  @override
  String get intentBannerHint => 'Toque para trocar de motivo';

  @override
  String intentBannerSemantics(String name, String tagline) {
    return 'Seu motivo: $name. $tagline.';
  }

  @override
  String intentCtaChoose(String name) {
    return 'Escolher $name';
  }

  @override
  String intentCtaContinue(String name) {
    return 'Continuar com $name';
  }

  @override
  String get intentHabitBlurb =>
      'Uma cena por dia: a sequência nasce de voltar amanhã.';

  @override
  String get intentHabitSkill1 => 'Voltar';

  @override
  String get intentHabitSkill2 => 'Persistir';

  @override
  String get intentHabitSkill3 => 'Crescer';

  @override
  String get intentKnowBlurb =>
      'Aproxime-se: quem Ele é, e o que isso muda em você.';

  @override
  String get intentKnowSkill1 => 'Aproximar';

  @override
  String get intentKnowSkill2 => 'Adorar';

  @override
  String get intentKnowSkill3 => 'Confiar';

  @override
  String get intentNoneTagline => 'Toque para escolher';

  @override
  String get intentNoneTitle => 'Ainda não escolhido';

  @override
  String intentOpensTrail(String trail) {
    return 'Abre: $trail';
  }

  @override
  String intentOrdinal(String ordinal) {
    return 'Motivo $ordinal';
  }

  @override
  String intentOrdinalBadge(String ordinal, String badge) {
    return 'Motivo $ordinal · $badge';
  }

  @override
  String get intentPeaceBlurb =>
      'Um respiro no meio do dia: lance a ansiedade e siga.';

  @override
  String get intentPeaceSkill1 => 'Respirar';

  @override
  String get intentPeaceSkill2 => 'Lançar';

  @override
  String get intentPeaceSkill3 => 'Descansar';

  @override
  String get intentRuleFootnote =>
      'Define a trilha de entrada · depois o app segue a última que você andou';

  @override
  String get intentSheetEyebrow => 'Seu motivo';

  @override
  String get intentSheetTitle => 'O que te traz aqui?';

  @override
  String get intentSwitch => 'Trocar';

  @override
  String get intentUnderstandBlurb =>
      'Uma história só: do começo ao fio que une a Bíblia.';

  @override
  String get intentUnderstandSkill1 => 'Ler';

  @override
  String get intentUnderstandSkill2 => 'Ligar';

  @override
  String get intentUnderstandSkill3 => 'Guardar';

  @override
  String get introDontShowAgain => 'Não mostrar de novo';

  @override
  String get introSettingsHint =>
      'Você pode mudar isso em Ajustes › Preferências › Telas de apresentação.';

  @override
  String get inviteAcceptCta => 'Aceitar convite';

  @override
  String inviteCalledYou(String name) {
    return '$name te chamou';
  }

  @override
  String inviteCardBody(String name) {
    return '$name te chamou para caminhar junto — sem disputa, só presença.';
  }

  @override
  String get inviteCardHeadline => 'Caminhem juntos';

  @override
  String get inviteCardInstallHint =>
      'Já tem o app? Toque no link do convite.\nAinda não? Baixe o Stway e toque de novo.';

  @override
  String get inviteCodeCopied => 'Código copiado';

  @override
  String get inviteCodeHint => 'Código';

  @override
  String inviteCompanionShareText(String link) {
    return 'Sem pesquisar: quem disse \"aonde quer que tu fores, eu irei\"?\n\nSe pensou num casal… errou. Foi Rute pra sogra, Noemi. 😏 (Rute 1:16)\n\nNo Stway você lê a cena e o quiz te pega nesses detalhes.\n\nQuer caminhar comigo? Sem ranking: um só anima o outro a não parar. 🤝\n\nAceita aqui (se não tiver o app, o link leva pra baixar): $link';
  }

  @override
  String get inviteCreateFailed =>
      'Não foi possível criar o convite. Tente de novo.';

  @override
  String get inviteHaveCodeSubtitle =>
      'Se você copiou o código no WhatsApp, ele já aparece aqui';

  @override
  String get inviteHaveCodeTitle => 'Tenho um código';

  @override
  String get inviteJoinCta => 'Entrar';

  @override
  String get inviteLinkHint =>
      'O link abre o app e aceita sem digitar o código';

  @override
  String inviteLinkJoined(String name) {
    return 'Você entrou pelo convite de $name';
  }

  @override
  String get invitePreparing => 'Preparando…';

  @override
  String get inviteReadyTitle => 'Seu convite está pronto';

  @override
  String inviteRoomShareText(String code, String installUrl) {
    return 'Sem pesquisar: Jonas foi engolido por uma baleia?\n\nSe disse sim… errou. Foi um \"grande peixe\". 😏 (Jonas 1:17)\n\nÉ isso o Stway: você lê a cena e o quiz te pega no detalhe.\n\nVem comigo? Meu código: $code\n$installUrl';
  }

  @override
  String get inviteScanHint => 'Aponte para o QR do convite';

  @override
  String get inviteScanQr => 'Escanear QR';

  @override
  String get inviteShareCta => 'Compartilhar convite';

  @override
  String get inviteShareSubject => 'Convite Stway — caminhem juntos';

  @override
  String get inviteSheetSubtitleCompanion =>
      'Toque no link, mostre o QR ou envie o card';

  @override
  String get inviteSomeone => 'Alguém';

  @override
  String get inviteTrailGiftLine =>
      'Quem aceitar escolhe uma trilha do Peregrino+ e caminha nela inteira, sem pagar. É o seu passe deste mês.';

  @override
  String get inviteTrailGiftShareLine =>
      '🎁 Aceitando, você ganha uma trilha do Peregrino+ por minha conta. Você escolhe qual.';

  @override
  String get inviteTrailGiftTitle => 'Uma trilha de presente';

  @override
  String get journeyAntigoTestamentoBody =>
      'De Gênesis a Malaquias: a criação, os patriarcas, a Lei, a conquista, os reis, os salmos, a sabedoria e os profetas. Cada livro é uma trilha, do Pentateuco ao silêncio entre os Testamentos.';

  @override
  String journeyAt(String count) {
    return 'aos $count passos';
  }

  @override
  String get journeyBeyondHorizon => 'Ainda além do horizonte';

  @override
  String get journeyEyebrow => 'Jornada';

  @override
  String get journeyHere => 'Você está aqui';

  @override
  String get journeyLineAntioch =>
      'Onde os discípulos foram chamados cristãos.';

  @override
  String get journeyLineBabylon => 'Onde Daniel orou de janela aberta.';

  @override
  String get journeyLineBeersheba => 'Onde Abraão invocou o Deus eterno.';

  @override
  String get journeyLineBethel => 'Onde Jacó sonhou com a escada.';

  @override
  String get journeyLineBethlehem => 'Onde o Menino nasceu.';

  @override
  String get journeyLineCapernaum => 'Onde Jesus morou e ensinou.';

  @override
  String get journeyLineCarmel => 'Onde o fogo desceu sobre o altar.';

  @override
  String get journeyLineEden => 'Onde tudo começou.';

  @override
  String get journeyLineEgypt => 'Onde José guardou pão para a fome.';

  @override
  String get journeyLineElah => 'Onde Davi enfrentou o gigante.';

  @override
  String get journeyLineGethsemane =>
      'Onde Jesus orou: seja feita a tua vontade.';

  @override
  String get journeyLineHaran => 'Onde Abraão ouviu: sai da tua terra.';

  @override
  String get journeyLineHebron => 'Onde Abraão armou suas tendas.';

  @override
  String get journeyLineJericho => 'Onde as muralhas caíram.';

  @override
  String get journeyLineJerusalem => 'Onde o túmulo ficou vazio.';

  @override
  String get journeyLineJordan => 'Onde o povo atravessou a seco.';

  @override
  String get journeyLineNazareth => 'Onde Jesus cresceu.';

  @override
  String get journeyLineNewJerusalem => 'Onde Deus enxuga toda lágrima.';

  @override
  String get journeyLineNineveh => 'Onde Jonas pregou e a cidade ouviu.';

  @override
  String get journeyLinePatmos => 'Onde João viu as visões do fim.';

  @override
  String get journeyLineRedSea => 'Onde o mar se abriu.';

  @override
  String get journeyLineRome => 'Onde Paulo pregou até o fim.';

  @override
  String get journeyLineShechem => 'Onde Deus prometeu a terra a Abraão.';

  @override
  String get journeyLineShiloh => 'Onde Ana orou por um filho.';

  @override
  String get journeyLineSinai => 'Onde a Lei foi dada.';

  @override
  String get journeyLineUr => 'De onde Abraão partiu.';

  @override
  String journeyLockedFinish(String trail) {
    return 'Termine $trail para abrir';
  }

  @override
  String get journeyLockedHint =>
      'Conclua a trilha anterior para liberar esta.';

  @override
  String journeyModeAhead(String mode) {
    return '$mode à frente';
  }

  @override
  String journeyModeInProgress(String mode) {
    return '$mode em curso';
  }

  @override
  String journeyNext(String place, int count) {
    return 'Próxima: $place · faltam $count passos';
  }

  @override
  String journeyNextShort(int count, String place) {
    return '$count até $place';
  }

  @override
  String get journeyNovoTestamentoBody =>
      'De Mateus ao Apocalipse: a vida de Jesus nos Evangelhos, o nascimento da igreja em Atos, as cartas às primeiras comunidades e a esperança da volta de Cristo.';

  @override
  String get journeyNow => 'Agora';

  @override
  String get journeyOpen => 'Abrir a jornada';

  @override
  String journeyPhase(String nn) {
    return 'Fase $nn';
  }

  @override
  String get journeyPlaceAntioch => 'Antioquia';

  @override
  String get journeyPlaceBabylon => 'Babilônia';

  @override
  String get journeyPlaceBeersheba => 'Berseba';

  @override
  String get journeyPlaceBethel => 'Betel';

  @override
  String get journeyPlaceBethlehem => 'Belém';

  @override
  String get journeyPlaceCapernaum => 'Cafarnaum';

  @override
  String get journeyPlaceCarmel => 'Carmelo';

  @override
  String get journeyPlaceEden => 'Éden';

  @override
  String get journeyPlaceEgypt => 'Egito';

  @override
  String get journeyPlaceElah => 'Vale de Elá';

  @override
  String get journeyPlaceGethsemane => 'Getsêmani';

  @override
  String get journeyPlaceHaran => 'Harã';

  @override
  String get journeyPlaceHebron => 'Hebrom';

  @override
  String get journeyPlaceJericho => 'Jericó';

  @override
  String get journeyPlaceJerusalem => 'Jerusalém';

  @override
  String get journeyPlaceJordan => 'Jordão';

  @override
  String get journeyPlaceNazareth => 'Nazaré';

  @override
  String get journeyPlaceNewJerusalem => 'Nova Jerusalém';

  @override
  String get journeyPlaceNineveh => 'Nínive';

  @override
  String get journeyPlacePatmos => 'Patmos';

  @override
  String get journeyPlaceRedSea => 'Mar Vermelho';

  @override
  String get journeyPlaceRome => 'Roma';

  @override
  String get journeyPlaceShechem => 'Siquém';

  @override
  String get journeyPlaceShiloh => 'Siló';

  @override
  String get journeyPlaceSinai => 'Sinai';

  @override
  String get journeyPlaceUr => 'Ur';

  @override
  String get journeyPlusCtaDetail => 'com o Peregrino+';

  @override
  String journeyReadDone(String ref) {
    return 'Você já leu $ref';
  }

  @override
  String get journeyReadLead =>
      'Cada lugar tem o capítulo onde aconteceu. Ler acende ele na aba Lidos.';

  @override
  String journeyReadRef(String ref) {
    return 'Ler $ref';
  }

  @override
  String journeyScenesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count cenas',
      one: 'Falta 1 cena',
    );
    return '$_temp0';
  }

  @override
  String get journeySetPieceEyebrow => 'Nova parada da jornada';

  @override
  String get journeySheetLead =>
      'Cada passo leva você por um lugar da Bíblia, do Éden à Nova Jerusalém.';

  @override
  String get journeySheetTitle => 'Sua jornada';

  @override
  String get journeySoonHint =>
      'Em breve · esta trilha ainda está sendo escrita.';

  @override
  String journeyStopNumber(int number) {
    return 'Parada $number';
  }

  @override
  String get juntosAccept => 'Aceitar';

  @override
  String get juntosBeforeLeaveBody =>
      'Escolha quem vai conduzir o grupo depois de você.';

  @override
  String get juntosBeforeLeaveTitle => 'Antes de sair';

  @override
  String get juntosBondNotStudying => 'Sem caminhar';

  @override
  String get juntosBondNotYet => 'Ainda não';

  @override
  String get juntosBondYourTurn => 'Sua vez';

  @override
  String get juntosCallFromCaravan => 'Chamar alguém da Caravana';

  @override
  String get juntosCancelInvite => 'Cancelar convite';

  @override
  String get juntosCancelInviteError =>
      'Não foi possível cancelar o convite. Tente de novo.';

  @override
  String get juntosCaravanEmptyBody =>
      'O ranking aparece com pelo menos mais uma pessoa caminhando. Chame alguém para a caravana — ou comece por uma companhia.';

  @override
  String get juntosCaravanEmptyTitle => 'A caravana ainda é pequena';

  @override
  String get juntosCaravanInviteCta => 'Chamar para a caravana';

  @override
  String get juntosCaravanLoadError =>
      'Não foi possível carregar a caravana. Puxe para atualizar.';

  @override
  String get juntosCaravanMonthBody => 'Cada cena soma. Dia 1 zera tudo.';

  @override
  String get juntosCaravanMonthCloses => 'Fecha em';

  @override
  String get juntosCaravanMonthTitle => 'Quem lidera o mês?';

  @override
  String juntosCaravanPilgrimsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peregrinos da caravana',
      one: '1 peregrino da caravana',
    );
    return '$_temp0';
  }

  @override
  String get juntosCaravanShareSubject => 'Te desafio no Stway';

  @override
  String juntosCaravanShareText(String url) {
    return 'Sem pesquisar: quantos animais de cada espécie Noé levou na arca?\n\nSe respondeu um casal… errou. Dos animais puros foram sete casais. 😏 (Gênesis 7:2)\n\nÉ isso o Stway: você lê a cena e o quiz te pega no detalhe que você nunca reparou.\n\nTe desafio: uma semana caminhando comigo, todo dia. Topa?\n$url';
  }

  @override
  String get juntosCaravanSignInLive =>
      'Entre com Google para ver a caravana ao vivo.';

  @override
  String get juntosCaravanTimeout =>
      'A caravana demorou para responder. Puxe para atualizar.';

  @override
  String get juntosChallengeCtaFornalha => 'Desafiar na Fornalha';

  @override
  String get juntosChallengeCtaScenes => 'Desafiar nas Cenas';

  @override
  String juntosChallengeExplainerBody(String reward) {
    return 'Mesmo modo, cada um na sua próxima cena, até domingo. Quem chegar ganha $reward — se os dois chegarem, os dois ganham.';
  }

  @override
  String get juntosChallengeExplainerTitle => 'Quem chega até domingo?';

  @override
  String get juntosChallengeFornalhaCardBody =>
      'Fornalha de amanhã. Quem acertar mais dobra os passos do dia. Quem perder devolve metade.';

  @override
  String get juntosChallengeFornalhaStepOne => 'Mesma Fornalha';

  @override
  String get juntosChallengeFornalhaStepOneDetail =>
      'a de amanhã, para os dois';

  @override
  String get juntosChallengeFornalhaStepThree => 'Perdeu';

  @override
  String get juntosChallengeFornalhaStepThreeDetail =>
      'devolve metade dos passos do dia';

  @override
  String juntosChallengeFornalhaStepTwo(int steps) {
    return 'dobra o dia: até + $steps passos';
  }

  @override
  String get juntosChallengeFornalhaStepTwoTitle => 'Acertou mais';

  @override
  String get juntosChallengePickBody => 'Um contra um. Escolha a arena.';

  @override
  String get juntosChallengePickTitle => 'Quem você encara?';

  @override
  String get juntosChallengeScenesCardBody =>
      'Os dois têm até domingo para fazer a próxima cena. Quem chegar dobra os passos da cena.';

  @override
  String juntosChallengeScenesCardBodyUsed(int steps) {
    return 'Próxima cena até domingo. O dobro desta semana já foi; chegou, +$steps passos. Segunda tem dobro de novo.';
  }

  @override
  String get juntosChallengeScenesStepOne => 'Mesmo modo';

  @override
  String get juntosChallengeScenesStepOneDetail =>
      'cada um faz a sua próxima cena';

  @override
  String juntosChallengeScenesStepThree(int steps) {
    return 'dobra a cena: até + $steps passos';
  }

  @override
  String get juntosChallengeScenesStepThreeTitle => 'Quem chegar';

  @override
  String juntosChallengeScenesStepThreeUsed(int steps) {
    return 'dobro da semana já usado: + $steps passos';
  }

  @override
  String get juntosChallengeScenesStepTwo => 'Até domingo';

  @override
  String get juntosChallengeScenesStepTwoDetail => 'para fazer a próxima cena';

  @override
  String get juntosChallengeStepOne => 'Um contra um';

  @override
  String get juntosChallengeStepOneDetail =>
      'você e quem você chamar, no mesmo modo';

  @override
  String get juntosChallengeStepThree => 'Quem vence';

  @override
  String get juntosChallengeStepThreeDetail =>
      'ganha passos na cena ou na Fornalha';

  @override
  String get juntosChallengeStepTwo => 'Um por vez';

  @override
  String get juntosChallengeStepTwoDetail => 'termine este para abrir outro';

  @override
  String get juntosChoose => 'Escolher';

  @override
  String juntosChromeTabAlert(String label) {
    return '$label, novidade';
  }

  @override
  String get juntosCloseConfirm => 'Encerrar';

  @override
  String get juntosCloseRoomBody =>
      'O grupo fica inativo para todos: o código para de funcionar e ninguém registra mais nada. Membros, propósito e respostas continuam guardados, e você pode reabrir depois.';

  @override
  String get juntosCloseRoomTitle => 'Encerrar o grupo?';

  @override
  String get juntosCompanionEmptyBody =>
      'Chame alguém para caminhar com você. No dia em que os dois fazem a cena, o cordão cresce.';

  @override
  String get juntosCompanionEmptyTitle => 'Nenhuma companhia ainda';

  @override
  String get juntosCompanionExplainerRule =>
      'Os dois fazem a cena todo dia. Se um falta, o cordão arrebenta para os dois.';

  @override
  String get juntosCompanionExplainerTitle => 'Quem caminha com você?';

  @override
  String get juntosCompanionFallback => 'Companheiro';

  @override
  String juntosCompanionTileCordDetail(int count) {
    return '+ $count passos por dia juntos, e mais com 7, 30 e 100 dias';
  }

  @override
  String get juntosCompanionTileCordTitle => 'Cordão';

  @override
  String get juntosCompanionTilePlusDetail =>
      '1 mês grátis de Peregrino+ para você';

  @override
  String get juntosCompanionTilePlusTitle => 'Assinou o Plus';

  @override
  String juntosCompanionTileSceneDetail(int count) {
    return 'de quem você chamar: + $count passos para você';
  }

  @override
  String get juntosCompanionTileSceneTitle => 'Primeira cena';

  @override
  String juntosCompanionYourTurn(String name) {
    return '$name já fez a cena. Falta você.';
  }

  @override
  String get juntosCompanionYourTurnCta => 'Fazer a cena agora';

  @override
  String get juntosCompanionsOfflineBody =>
      'Entre com Google para caminhar com alguém de verdade.';

  @override
  String get juntosCompanionsOfflineTitle => 'Companhia precisa da nuvem';

  @override
  String get juntosConnecting => 'Conectando…';

  @override
  String get juntosCreateInviteError =>
      'Não foi possível criar o convite. Tente de novo.';

  @override
  String get juntosCreateRoom => 'Criar grupo';

  @override
  String get juntosDeclineInviteError =>
      'Não foi possível recusar o convite. Tente de novo.';

  @override
  String get juntosEditRoomTitle => 'Editar grupo';

  @override
  String juntosFirstMilestone(int count) {
    return 'Primeiro marco: $count dias juntos';
  }

  @override
  String get juntosGuestBody =>
      'A Caravana, a companhia e os grupos ficam na sua conta. Entre para ver quem está no caminho com você.';

  @override
  String get juntosGuestCta => 'Entrar';

  @override
  String get juntosGuestTitle => 'Caminhe junto';

  @override
  String get juntosHaveCode => 'Tenho um código';

  @override
  String juntosInboxNews(int count) {
    return 'Novidades · $count';
  }

  @override
  String get juntosIntroCaravanDemoLabel => 'A etapa do mês';

  @override
  String get juntosIntroCaravanHeadline => 'Ninguém caminha sozinho';

  @override
  String get juntosIntroCaravanLead =>
      'A caravana é todo mundo que caminha no Stway neste mês. Cada cena sua conta para você e empurra o grupo todo até o postal do mês.';

  @override
  String get juntosIntroCaravanTileLevel => 'Seu nível';

  @override
  String juntosIntroCaravanTileLevelDetail(int scenes, int weeks) {
    return '$scenes cenas novas na semana é semana firme; $weeks firmes e você sobe';
  }

  @override
  String get juntosIntroCaravanTilePostcard => 'Postal do mês';

  @override
  String juntosIntroCaravanTilePostcardDetail(int count) {
    return 'a caravana bate a meta e quem fez $count cenas no mês ganha o postal';
  }

  @override
  String get juntosIntroCaravanTileRank => 'Ranking do mês';

  @override
  String get juntosIntroCaravanTileRankDetail =>
      'seus passos do mês; no dia 1 todo mundo volta ao zero';

  @override
  String get juntosIntroChallengeAnan =>
      'Você chama, escolhe a arena e a gente vê quem vence.';

  @override
  String get juntosIntroChallengeDemoLabel => 'Cenas · até domingo';

  @override
  String get juntosIntroChallengeHeadline => 'Um contra um';

  @override
  String get juntosIntroChallengeLead =>
      'Chame alguém que joga no mesmo modo que você e escolha a arena: Cenas, até domingo, ou a Fornalha de amanhã.';

  @override
  String get juntosIntroChallengeTileFornalha => 'Fornalha';

  @override
  String juntosIntroChallengeTileFornalhaDetail(int steps) {
    return 'a de amanhã: quem acertar mais dobra os passos (até + $steps passos); quem perder devolve metade';
  }

  @override
  String get juntosIntroChallengeTileScenes => 'Cenas';

  @override
  String juntosIntroChallengeTileScenesDetail(int steps) {
    return 'próxima cena até domingo; chegou, dobra os passos: até + $steps passos (1x por semana)';
  }

  @override
  String get juntosIntroChallengeTileWho => 'Com quem';

  @override
  String get juntosIntroChallengeTileWhoDetail =>
      'alguém da Caravana que joga no seu modo';

  @override
  String get juntosIntroCompanionAnan =>
      '“O cordão de três dobras não se rompe com facilidade.” Eclesiastes 4:12';

  @override
  String get juntosIntroCompanionDemoLabel =>
      'Dias seguidos juntos · passos a mais';

  @override
  String get juntosIntroCompanionHeadline => 'O cordão de três dobras';

  @override
  String get juntosIntroCompanionLead =>
      'Chame alguém para caminhar com você. Os dois fazem a cena todo dia e o cordão cresce. Se um falta, ele arrebenta para os dois. Voltaram os dois no dia seguinte? O cordão é reatado (1 vez por mês).';

  @override
  String get juntosIntroCompanionTileDay => 'Todo dia';

  @override
  String juntosIntroCompanionTileDayDetail(int count) {
    return 'os dois fizeram a cena: + $count passos para cada um';
  }

  @override
  String get juntosIntroCompanionTileLong => 'Dias juntos';

  @override
  String juntosIntroCompanionTileLongDetail(int max) {
    return 'com 7, 30, 100 e 365 dias seguidos: até + $max passos';
  }

  @override
  String get juntosIntroCompanionTileMonth => 'Todo mês';

  @override
  String juntosIntroCompanionTileMonthDetail(int first, int second, int max) {
    return 'um bônus que cresce: + $first, + $second… até + $max passos';
  }

  @override
  String get juntosIntroCta => 'Vamos juntos';

  @override
  String juntosIntroDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get juntosIntroGroupsAnan =>
      'Célula, discipulado, EBD ou família: caminhando junto, ninguém fica para trás.';

  @override
  String get juntosIntroGroupsDemoLabel => 'Metade fez a cena, o baú abre';

  @override
  String get juntosIntroGroupsLead =>
      'Um grupo fechado, com líder que marca a cena e a leitura da semana; cada um vai no seu ritmo e o grupo vê quem já chegou.';

  @override
  String get juntosIntroGroupsTileSeal => 'Selo de constância';

  @override
  String get juntosIntroGroupsTileSealDetail =>
      'quem fez tudo o que o líder marcou ganha o selo da semana';

  @override
  String get juntosIntroGroupsTileWeek => 'Semana do grupo';

  @override
  String get juntosIntroGroupsTileWeekDetail =>
      'o líder marca a cena e a leitura até a reunião';

  @override
  String juntosIntroStepsShort(int count) {
    return '+ $count';
  }

  @override
  String get juntosInviteAdventBody =>
      'Juntos, o presente sobe. Quem conclui as cenas ganha Peregrino+:';

  @override
  String get juntosInviteAdventTitle => 'Chame alguém para o Advento';

  @override
  String get juntosInviteCompanion => 'Chamar um companheiro';

  @override
  String get juntosInviteReferralCap =>
      'Cada pessoa que assinar é 1 mês a mais, até 12 meses por ano.';

  @override
  String get juntosInviteReferralEyebrow => 'Convite que vira presente';

  @override
  String get juntosInviteReferralHow =>
      'Vale o convite da Companhia e do grupo.';

  @override
  String get juntosInviteReferralTitle =>
      'Convide alguém para caminhar com você';

  @override
  String get juntosInviteShort => 'Chamar';

  @override
  String get juntosJoin => 'Entrar';

  @override
  String get juntosJoinError => 'Não foi possível entrar. Tente de novo.';

  @override
  String get juntosJoinRoomHint => 'Código que você recebeu';

  @override
  String get juntosJoinRoomTitle => 'Entrar no grupo';

  @override
  String get juntosLeader => 'Líder';

  @override
  String juntosLeaveAllCompanionsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'As $count companhias terminam. Você fica sem companheiro.',
      one: 'A companhia termina. Você fica sem companheiro.',
    );
    return '$_temp0';
  }

  @override
  String get juntosLeaveAllCompanionsCta => 'Encerrar todas as companhias';

  @override
  String get juntosLeaveAllCompanionsTitle => 'Encerrar todas as companhias?';

  @override
  String get juntosLeaveAllConfirm => 'Encerrar todas';

  @override
  String get juntosLeaveCompanionBody =>
      'A companhia com esta pessoa termina. A caravana continua.';

  @override
  String get juntosLeaveCompanionCta => 'Sair da companhia';

  @override
  String get juntosLeaveCompanionTitle => 'Sair da companhia?';

  @override
  String get juntosLeaveConfirm => 'Sair';

  @override
  String get juntosLeaveRoomBody =>
      'Você sai da lista. Para voltar, use o código de novo.';

  @override
  String get juntosLeaveRoomTitle => 'Sair do grupo?';

  @override
  String juntosLevelSteady(int count, int total, String next) {
    return '$count de $total semanas firmes para $next';
  }

  @override
  String juntosLevelTitle(String tier) {
    return 'Seu nível · $tier';
  }

  @override
  String get juntosLevelTop => 'Você chegou ao nível mais alto';

  @override
  String juntosLevelWeek(int count, int goal) {
    return 'Esta semana: $count de $goal cenas novas';
  }

  @override
  String get juntosLevelWeekDone => 'Semana firme garantida';

  @override
  String juntosMilestoneLeft(int count, int next) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count para o marco de $next',
      one: 'Falta 1 para o marco de $next',
    );
    return '$_temp0';
  }

  @override
  String juntosNextMilestone(int count) {
    return 'Próximo marco: $count dias';
  }

  @override
  String juntosOnlineSemantics(String countLabel) {
    return '$countLabel. Ver quem está por aqui';
  }

  @override
  String get juntosOpenInvite => 'Convite aberto';

  @override
  String get juntosOpenInviteMissing => 'Falta uma pessoa do outro lado';

  @override
  String get juntosOrInviteCompanion => 'Ou chamar um companheiro';

  @override
  String get juntosRoomBenefitChest => 'Baú do grupo';

  @override
  String juntosRoomBenefitChestDetail(int count) {
    return 'metade do grupo fez a cena: + $count passos para você';
  }

  @override
  String get juntosRoomBenefitList => 'Lista';

  @override
  String get juntosRoomBenefitListDetail =>
      'quem já fez a cena e, para quem sumiu, você acena';

  @override
  String get juntosRoomBenefitStudy => 'Mesma cena';

  @override
  String get juntosRoomBenefitStudyDetail =>
      'a mesma cena da semana para o grupo todo';

  @override
  String get juntosRoomChestAlready => 'Baú já coletado nesta semana';

  @override
  String juntosRoomChestClaimed(int count) {
    return 'Baú do grupo · +$count passos';
  }

  @override
  String juntosRoomChestOpen(int count) {
    return 'Abrir o baú do grupo · +$count passos';
  }

  @override
  String get juntosRoomFull =>
      'Grupo cheio. Para mais gente, abra outro grupo.';

  @override
  String get juntosRoomGoalHint => 'Soma da semana. Em branco, tira a meta.';

  @override
  String get juntosRoomGoalLabel => 'Meta do grupo';

  @override
  String juntosRoomGoalProgress(int sum, int goal) {
    return '$sum / $goal passos';
  }

  @override
  String get juntosRoomGoalTitle => 'Meta de passos do grupo';

  @override
  String get juntosRoomJoinError =>
      'Não foi possível entrar no grupo. Tente de novo.';

  @override
  String juntosRoomJoined(String name) {
    return 'Você entrou em $name.';
  }

  @override
  String get juntosRoomJoinedGeneric => 'Você entrou no grupo.';

  @override
  String get juntosRoomOptions => 'Opções do grupo';

  @override
  String juntosRoomShareText(
    String name,
    String url,
    String code,
    String storeUrl,
  ) {
    return 'Sem pesquisar: qual fruta Eva comeu?\n\nSe respondeu maçã… a Bíblia não diz. 😏 (Gênesis 3:6)\n\nÉ isso o Stway: você lê a cena e o quiz te pega no detalhe.\n\nBora pro nosso grupo \"$name\"? A gente vê quem não deixa a semana passar em branco 👀\n$url\n(ou com o código $code)\n\nAinda não tem o app? $storeUrl';
  }

  @override
  String get juntosRoomStudySet => 'Cena marcada para o grupo';

  @override
  String get juntosRoomStudySetError =>
      'Não foi possível marcar a cena. Tente de novo.';

  @override
  String juntosRoomTodayCount(int done, int total) {
    return '$done de $total fizeram a cena hoje';
  }

  @override
  String get juntosRoomTodayMissingYou => 'Falta você';

  @override
  String get juntosRoomWeekLabel => 'Semana do grupo';

  @override
  String get juntosRoomsEmptyBody =>
      'Um grupo fechado: célula, discipulado ou EBD. Marque a cena da semana e veja quem já chegou — o convite vai no app ou no WhatsApp.';

  @override
  String get juntosRoomsEmptyEyebrow => 'Célula · Discipulado · EBD';

  @override
  String get juntosRoomsEmptyTitle => 'O grupo no mesmo caminho';

  @override
  String get juntosRoomsOfflineBody =>
      'O grupo fica na sua conta. Entre com Google para criar ou usar um código.';

  @override
  String get juntosRoomsOfflineFoot => 'Sem login, o código não funciona';

  @override
  String get juntosRoomsOfflineTitle => 'Entre para criar o grupo';

  @override
  String get juntosSeenToday => 'Visto hoje';

  @override
  String get juntosShowQrShare => 'Compartilhar';

  @override
  String get juntosSomeone => 'Alguém';

  @override
  String get juntosStudyToday => 'Caminhar hoje';

  @override
  String get juntosStudyingNow => 'Por aqui hoje';

  @override
  String get juntosSwitchRoomBody => 'Você sai do grupo em que está agora.';

  @override
  String juntosSwitchRoomTitle(String name) {
    return 'Entrar em $name?';
  }

  @override
  String get juntosTabCaravan => 'Caravana';

  @override
  String get juntosTabChallenge => 'Desafio';

  @override
  String get juntosTabCompanion => 'Companhia';

  @override
  String get juntosTabGroups => 'Grupos';

  @override
  String get juntosThisWeek => 'Esta semana';

  @override
  String get juntosTogetherLegend => 'juntos';

  @override
  String juntosTogetherOfSeven(int count) {
    return '$count de 7 juntos';
  }

  @override
  String get juntosTransferBody =>
      'Quem assumir marca a cena, a meta e acena para o grupo. Você continua na lista.';

  @override
  String juntosTransferDone(String name) {
    return '$name agora conduz o grupo';
  }

  @override
  String get juntosTransferError =>
      'Não foi possível passar a liderança. Tente de novo.';

  @override
  String get juntosTransferTitle => 'Passar a liderança';

  @override
  String get juntosWaiting => 'Aguardando';

  @override
  String get juntosWalkedToday => 'Caminhou hoje';

  @override
  String juntosWaveAt(String name) {
    return 'Acenar para $name';
  }

  @override
  String get juntosWaveError => 'Não foi possível acenar. Tente de novo.';

  @override
  String juntosWavedAt(String name) {
    return 'Você acenou para $name';
  }

  @override
  String juntosWavedAtYou(String name) {
    return '$name acenou para você';
  }

  @override
  String get juntosWho => 'Quem?';

  @override
  String get languageCaptionDevice => 'Usa o idioma do aparelho.';

  @override
  String get languageCaptionEn => 'Inglês (Estados Unidos).';

  @override
  String get languageCaptionEs => 'Espanhol (Espanha).';

  @override
  String get languageCaptionPt => 'Português do Brasil.';

  @override
  String get languageDevice => 'Do aparelho';

  @override
  String get languageHint =>
      'Os textos das trilhas e a Bíblia continuam em português por enquanto.';

  @override
  String get languageSheetTitle => 'Em que língua a gente conversa?';

  @override
  String get languageShortDevice => 'Auto';

  @override
  String get languageShortEn => 'EN';

  @override
  String get languageShortEs => 'ES';

  @override
  String get languageShortPt => 'PT';

  @override
  String get languageTitle => 'Idioma';

  @override
  String layerCount(int done) {
    return '$done de 3 leituras';
  }

  @override
  String get layerDeeperCta => 'Ir mais a fundo';

  @override
  String layerDeeperHint(String name) {
    return 'A mesma cena, agora em $name';
  }

  @override
  String layerDescend(String name) {
    return 'Continuar em $name';
  }

  @override
  String get layerDone => 'Lida';

  @override
  String layerEarnedSteps(int steps) {
    return 'Você ganhou $steps passos nesta leitura.';
  }

  @override
  String layerLockedAfter(String name) {
    return 'Abre depois de $name';
  }

  @override
  String get layerOpen => 'Aberta';

  @override
  String layerReplay(String name) {
    return 'Continuar em $name';
  }

  @override
  String layerReplaySteps(int steps) {
    return 'até $steps passos';
  }

  @override
  String get layerSheetEyebrow => 'Leituras desta cena';

  @override
  String layerWorthSteps(int steps) {
    return 'até $steps passos';
  }

  @override
  String get leagueActiveToday => 'Caminhou · por aqui';

  @override
  String leagueBonusEncourage(int count) {
    return '+$count passos de encorajamento';
  }

  @override
  String leagueDriftUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Subiu $count posições hoje',
      one: 'Subiu 1 posição hoje',
    );
    return '$_temp0';
  }

  @override
  String leagueLevelUpBodyOnly(String tier) {
    return 'Agora você caminha no nível\n$tier';
  }

  @override
  String get leagueLevelUpTitle => 'Você subiu de nível';

  @override
  String leaguePromotedLevelOnly(String tier) {
    return 'Agora no nível $tier';
  }

  @override
  String leaguePromotedTitle(String tier) {
    return 'Você subiu para $tier';
  }

  @override
  String get leagueRoleLeader => 'Líder';

  @override
  String get leagueRolePodium => 'Pódio';

  @override
  String get leagueRoleVice => 'Vice';

  @override
  String leagueSeenDate(String date) {
    return 'Visto $date';
  }

  @override
  String leagueSeenOn(String date) {
    return 'Visto em $date';
  }

  @override
  String get leagueSeenToday => 'Visto hoje';

  @override
  String leagueSeenTodayWalked(String date) {
    return 'Visto hoje · caminhou $date';
  }

  @override
  String leagueStudying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count por aqui',
      one: '1 por aqui',
      zero: '0 por aqui',
    );
    return '$_temp0';
  }

  @override
  String get leagueTierCedro => 'Cedro';

  @override
  String get leagueTierEstrela => 'Estrela';

  @override
  String get leagueTierOliveira => 'Oliveira';

  @override
  String get leagueTierSemente => 'Semente';

  @override
  String get leagueTierVideira => 'Videira';

  @override
  String leagueWalkedDate(String date) {
    return 'Caminhou $date';
  }

  @override
  String leagueWalkedSeen(String walk, String seen) {
    return 'Caminhou $walk · visto $seen';
  }

  @override
  String get leagueWalkedToday => 'Caminhou hoje';

  @override
  String get legalPrivacy => 'Privacidade';

  @override
  String get legalTerms => 'Termos de uso';

  @override
  String get lessonAnanBubbleInvite => 'Toque em mim: tenho ajuda e muito mais';

  @override
  String get lessonAnanHelpLabel => 'Pedir ajuda ao Anan';

  @override
  String get lessonAnanHelpSeal => 'Ajuda';

  @override
  String get lessonAnanHintCta => 'Ver a pista';

  @override
  String get lessonAnanStuck => 'Ajuda?';

  @override
  String get lessonAnanTeach => 'Toque em mim';

  @override
  String get lessonBackToQuestion => 'Voltar à pergunta';

  @override
  String get lessonBonus => 'Bônus';

  @override
  String lessonBonusMultiplierHint(int n) {
    return 'Bônus ×$n';
  }

  @override
  String lessonBonusValue(int steps) {
    return 'Bônus · valendo $steps passos';
  }

  @override
  String get lessonBoss => 'Travessia';

  @override
  String get lessonDuration => '~3 min';

  @override
  String get lessonExitAnyway => 'Sair mesmo assim';

  @override
  String lessonExitBody(int act, int total) {
    return 'Você está na pergunta $act de $total. Ao voltar, a cena continua daqui. Os passos só contam quando você terminar.';
  }

  @override
  String lessonExitBodyFresh(int act, int total) {
    return 'Você está na pergunta $act de $total. Se sair agora, começa de novo na próxima vez.';
  }

  @override
  String get lessonExitTitle => 'Sair da cena?';

  @override
  String get lessonFactsLabel => 'O que o texto diz';

  @override
  String get lessonGuideAnswersChoice =>
      'Aqui você responde. Nesta, escolha uma das opções e toque em Verificar.';

  @override
  String get lessonGuideAnswersClassify =>
      'Aqui você responde. Nesta, coloque cada item no grupo certo e toque em Verificar.';

  @override
  String get lessonGuideAnswersOrder =>
      'Aqui você responde. Nesta, arraste os itens até ficarem na ordem certa e toque em Verificar.';

  @override
  String get lessonGuideAnswersPairs =>
      'Aqui você responde. Nesta, ligue cada item ao seu par e toque em Verificar.';

  @override
  String get lessonGuideAnswersTrueFalse =>
      'Aqui você responde. Nesta, a frase é Verdadeira ou Falsa? Escolha e toque em Verificar.';

  @override
  String get lessonGuideAnswersWord =>
      'Aqui você responde. Nesta, escolha a palavra certa e toque em Verificar.';

  @override
  String get lessonGuideBar =>
      'Aqui em cima ficam seus passos na cena e suas lâmpadas. Cada erro apaga uma.';

  @override
  String get lessonGuideBoard =>
      'O palco continua aqui. A resposta está sempre no texto: leia com calma antes de escolher.';

  @override
  String get lessonGuideHello =>
      'Lembra de mim? Agora vou te mostrar como a cena funciona.';

  @override
  String get lessonGuideHelp =>
      'Se travar, me dê um toque. Tenho uma pista e outras opções. E pista não apaga lâmpada.';

  @override
  String get lessonGuideListen =>
      'Prefere ouvir? Toque aqui e o trecho é lido para você.';

  @override
  String get lessonGuideStage =>
      'Este é o palco: o trecho da Bíblia desta cena. As perguntas saem daqui. Toque nele e ele vira.';

  @override
  String get lessonGuideStart =>
      'Quando estiver pronto, toque em Começar. Lá dentro eu te mostro o resto.';

  @override
  String get lessonGuideStudy =>
      'Em Original você vê as palavras deste versículo em hebraico ou grego, sem sair da cena.';

  @override
  String get lessonInsightSubtitle => 'O que ficou';

  @override
  String lessonIntroBossPulse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Travessia · $count perguntas',
      one: 'Travessia · 1 pergunta',
    );
    return '$_temp0';
  }

  @override
  String lessonLampsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count lâmpadas — cada erro apaga uma.',
      one: 'Resta 1 lâmpada — cada erro apaga uma.',
      zero: 'As lâmpadas acabaram — cada erro apaga uma.',
    );
    return '$_temp0';
  }

  @override
  String get lessonLifeDone => 'Marquei';

  @override
  String get lessonLifeEyebrow => 'Prática de hoje';

  @override
  String get lessonLifeLater => 'Depois';

  @override
  String get lessonLifeSubtitle => 'Viva o texto fora do app';

  @override
  String get lessonListen => 'Ouvir o texto';

  @override
  String get lessonListenStop => 'Parar';

  @override
  String get lessonLoadError =>
      'Não foi possível carregar as perguntas desta cena. Tente de novo.';

  @override
  String get lessonLocked => 'Esta cena ainda está bloqueada.';

  @override
  String get lessonPassageTitle => 'Texto da cena';

  @override
  String lessonPlusGrantedBy(String name) {
    return '$name liberou esta cena do Peregrino+ para você.';
  }

  @override
  String get lessonPractice => 'Treino';

  @override
  String lessonQuestionProgress(int current, int total) {
    return 'Pergunta $current de $total';
  }

  @override
  String lessonRateExtra(int steps, int pct) {
    return 'Cena extra · até $steps passos ($pct%)';
  }

  @override
  String lessonRateReplay(int steps, int pct) {
    return 'Cena refeita · até $steps passos ($pct%)';
  }

  @override
  String lessonRateReplayDone(int count) {
    return 'Cena refeita · as $count refeitas de hoje já pagaram. Amanhã vale de novo.';
  }

  @override
  String lessonRateReview(int steps, int left) {
    return 'Revisar erros · +$steps por acerto · $left pagos hoje';
  }

  @override
  String lessonRateReviewDone(int count) {
    return 'Revisar erros · os $count acertos de hoje já pagaram. Amanhã vale de novo.';
  }

  @override
  String lessonResumeToast(int act, int total) {
    return 'Continuando da pergunta $act de $total.';
  }

  @override
  String lessonStepsSoFar(int steps) {
    return '+$steps passos';
  }

  @override
  String get lessonStrongTeachBody =>
      'Toque em Original no versículo do palco: a palavra em hebraico ou grego, sem sair da cena.';

  @override
  String get lessonStrongTeachCta => 'Ver no original';

  @override
  String get lessonStrongTeachTitle => 'Toque na referência';

  @override
  String get lessonStudyRefCta => 'Original';

  @override
  String get lessonVerseFallback => 'Versículo';

  @override
  String get liturgyAdvent => 'Advento';

  @override
  String get liturgyAdventSubtitle => 'Tempo de espera e preparação';

  @override
  String get liturgyChristmas => 'Natal';

  @override
  String get liturgyChristmasSubtitle => 'O Verbo se fez carne';

  @override
  String get liturgyEaster => 'Páscoa';

  @override
  String get liturgyEasterSubtitle => 'Cristo ressuscitou';

  @override
  String get liturgyHolyWeek => 'Semana Santa';

  @override
  String get liturgyHolyWeekSubtitle => 'Da cruz à espera da ressurreição';

  @override
  String get liturgyLent => 'Quaresma';

  @override
  String get liturgyLentSubtitle => 'Deserto, jejum e retorno';

  @override
  String get liturgyOrdinary => 'Tempo comum';

  @override
  String get liturgyOrdinarySubtitle => 'Crescimento na Palavra, dia a dia';

  @override
  String get liturgyPentecost => 'Pentecostes';

  @override
  String get liturgyPentecostSubtitle => 'O Espírito é derramado';

  @override
  String get loginAppleError => 'Falha no login com Apple';

  @override
  String get loginEntering => 'Entrando…';

  @override
  String get loginGoogleError => 'Falha no login com Google';

  @override
  String get loginGuestBody =>
      'Sua primeira cena está feita. Entre para guardar seus passos e seguir para a próxima.';

  @override
  String get loginGuestGateBody =>
      'Com a conta, seus passos ficam guardados e você pode assinar e caminhar junto com outras pessoas.';

  @override
  String get loginGuestTitle => 'Salve sua caminhada';

  @override
  String get loginHydrateError =>
      'Não foi possível carregar seu progresso. Verifique a conexão e tente de novo.';

  @override
  String get loginLoadingBody =>
      'Carregando seus passos, sua sequência e suas cenas…';

  @override
  String get loginReconnect => 'Tentar reconectar';

  @override
  String get loginTermsNotice =>
      'Ao entrar, você aceita os termos de uso e a política de privacidade.';

  @override
  String get loginTitle => 'Entre para continuar';

  @override
  String get loginWithApple => 'Continuar com Apple';

  @override
  String get loginWithGoogle => 'Continuar com Google';

  @override
  String get mascotAllClear => 'Tudo claro. Volte amanhã para continuar.';

  @override
  String get mascotBossHigh => 'A travessia ficou para trás. Siga o mapa.';

  @override
  String get mascotBossLow =>
      'Travessia feita. Vale reforçar o que ainda tremeu.';

  @override
  String get mascotCaravanDetailLead =>
      'Segure o 1º até o domingo e você avança de caravana.';

  @override
  String get mascotCaravanDetailOut =>
      'Cada cena move a caravana. Continue nesta semana.';

  @override
  String mascotCaravanDetailZone(int rank) {
    return '$rankº agora · os primeiros sobem no domingo.';
  }

  @override
  String get mascotCaravanLead => 'Você lidera a caravana';

  @override
  String mascotCaravanRank(int rank) {
    return '$rankº na caravana';
  }

  @override
  String get mascotCaravanZone => 'Zona de subida';

  @override
  String get mascotFailedDetail =>
      'As lâmpadas acabaram antes do fim. A cena espera você — de novo, com calma.';

  @override
  String get mascotFailedKicker => 'Faltou luz';

  @override
  String get mascotGood => 'Boa cena. A trilha te espera amanhã.';

  @override
  String get mascotHeadlineBoss => 'Travessia concluída';

  @override
  String get mascotHeadlinePerfect => 'Tudo certo · bônus de passos';

  @override
  String get mascotHeadlineReplay => 'Você voltou ao texto';

  @override
  String get mascotHeadlineScene => 'Cena concluída';

  @override
  String get mascotKickerBoss => 'Travessia final';

  @override
  String get mascotKickerPerfect => 'Cena limpa';

  @override
  String get mascotKickerReplay => 'Revisão';

  @override
  String get mascotKickerScene => 'Mais uma cena';

  @override
  String get mascotModeHint =>
      'Foi tranquilo? Esta é a Observação, a primeira leitura. Depois vêm Compreensão e Interpretação.';

  @override
  String get mascotModeHintMastered =>
      'Você está lendo com atenção. Na próxima trilha, já pode começar em Compreensão.';

  @override
  String get mascotPerfect => 'Nenhuma lâmpada perdida. Isso fica.';

  @override
  String get mascotReinforce =>
      'Cena feita. Reforce o que faltou — a memória agradece.';

  @override
  String get mascotReplay => 'Voltar ao texto fortalece o que já caminhou.';

  @override
  String get medalAccuracyEliteHint =>
      'Manteve 95%+ de acertos em 150 questões ou mais';

  @override
  String get medalAccuracyEliteTitle => 'Mira certeira';

  @override
  String get medalAdventDoorTitle => 'Porta aberta';

  @override
  String get medalAdventHalfHint => 'Caminhe metade dos dias do Advento';

  @override
  String get medalAdventHalfTitle => 'Meio do caminho';

  @override
  String get medalAdventLivedTitle => 'Estação vivida';

  @override
  String get medalAdventSubtitle => 'Espera e preparação';

  @override
  String get medalAdventTitle => 'Advento';

  @override
  String medalAdventTrackSubtitle(String year) {
    return 'Espera e preparação — $year';
  }

  @override
  String medalAdventVaultTitle(String year) {
    return 'Advento $year';
  }

  @override
  String get medalAdventWeekHint => 'Sete dias de sequência no Advento';

  @override
  String get medalAdventWeekTitle => 'Semana de espera';

  @override
  String get medalAllLevelsDone => 'Todos os níveis concluídos.';

  @override
  String get medalBibleBeforeHint =>
      'Leu um capítulo no mesmo dia, antes da cena';

  @override
  String get medalBibleBeforeTitle => 'Palavra antes';

  @override
  String get medalComebackHint =>
      'A porta estava aberta — voltou após 21 dias ou mais';

  @override
  String get medalComebackTitle => 'Volta firme';

  @override
  String get medalFormationPerfect10Title => 'Olho firme';

  @override
  String get medalFormationPerfect25Hint => '25 cenas com 100% de acertos';

  @override
  String get medalFormationPerfect25Title => 'Tudo certo';

  @override
  String get medalFormationPerfect3Title => 'Passos nítidos';

  @override
  String get medalFornalhaFireHint =>
      'Chegou a 7× na Fornalha por 7 domingos seguidos (Dn 3:27)';

  @override
  String get medalFornalhaFireTitle => 'Sem cheiro de fumaça';

  @override
  String get medalFounderHint => 'Testou o Stway antes do lançamento';

  @override
  String get medalFounderTitle => 'Desbravador';

  @override
  String get medalHeadlineDiscovery => 'Descoberta';

  @override
  String get medalHeadlineJourney => 'Medalha da jornada';

  @override
  String get medalHeadlineLevelUp => 'Subiu de nível';

  @override
  String get medalHeadlineLit => 'Medalha acesa';

  @override
  String get medalHeadlineLocked => 'A desbloquear';

  @override
  String get medalHeadlineNew => 'Nova medalha';

  @override
  String get medalHeadlineRare => 'Rara';

  @override
  String get medalHeadlineTrail => 'Medalha da trilha';

  @override
  String medalHintAdventDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Caminhe $count dias no Advento',
      one: 'Caminhe 1 dia no Advento',
    );
    return '$_temp0';
  }

  @override
  String medalHintBringPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Traga $count pessoas novas pelo seu convite',
      one: 'Traga 1 pessoa nova pelo seu convite',
    );
    return '$_temp0';
  }

  @override
  String medalHintLentDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Caminhe $count dias na Quaresma',
      one: 'Caminhe 1 dia na Quaresma',
    );
    return '$_temp0';
  }

  @override
  String medalHintMemorizeVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Firme $count versículos na memorização',
      one: 'Firme 1 versículo na memorização',
    );
    return '$_temp0';
  }

  @override
  String medalHintPerfectScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Termine $count cenas com 100% de acertos',
      one: 'Termine uma cena com 100% de acertos',
    );
    return '$_temp0';
  }

  @override
  String medalHintReadChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leia $count capítulos',
      one: 'Leia 1 capítulo na Bíblia',
    );
    return '$_temp0';
  }

  @override
  String medalHintShareVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compartilhe $count versículos',
      one: 'Compartilhe 1 versículo',
    );
    return '$_temp0';
  }

  @override
  String medalHintStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mantenha $count dias de sequência',
      one: 'Mantenha 1 dia de sequência',
    );
    return '$_temp0';
  }

  @override
  String medalHowToEarn(String hint) {
    return 'Como ganhar: $hint';
  }

  @override
  String get medalInvite100Title => 'Pescador de gente';

  @override
  String get medalInvite10Title => 'Casa cheia';

  @override
  String get medalInvite1Title => 'Porta aberta';

  @override
  String get medalJourneyVaultSubtitle => 'Faísca acende; medalha fica';

  @override
  String get medalJourneyVaultTitle => 'Cofre da jornada';

  @override
  String get medalLeaderHint => 'Ficou em 1º no ranking geral por um dia';

  @override
  String get medalLeaderTitle => 'Líder da caravana';

  @override
  String get medalLentFirstStepTitle => 'Primeiro passo no deserto';

  @override
  String get medalLentHalfHint => 'Caminhe metade dos dias da Quaresma';

  @override
  String get medalLentHalfTitle => 'Meio do deserto';

  @override
  String get medalLentLivedTitle => 'Quaresma vivida';

  @override
  String get medalLentSubtitle => 'Deserto, jejum e retorno';

  @override
  String get medalLentTitle => 'Quaresma';

  @override
  String medalLentTrackSubtitle(String year) {
    return 'Deserto, jejum e retorno — $year';
  }

  @override
  String medalLentVaultTitle(String year) {
    return 'Quaresma $year';
  }

  @override
  String get medalMemoryVerse15Title => 'Palavra guardada';

  @override
  String get medalMemoryVerse3Title => 'Versos no coração';

  @override
  String get medalMemoryVerse50Title => 'Escritura viva';

  @override
  String get medalMysteryHint => 'Revelam-se no caminho — sem dica no cofre.';

  @override
  String medalMysteryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descobertas',
      one: 'Uma descoberta',
    );
    return '$_temp0';
  }

  @override
  String medalNowTier(String tier) {
    return 'Agora em $tier';
  }

  @override
  String get medalPathStreak14Title => 'Duas semanas';

  @override
  String get medalPathStreak30Title => 'Mês constante';

  @override
  String get medalPathStreak7Title => 'Semana firme';

  @override
  String get medalPerfectBossHint => 'Venceu uma travessia com 100% de acertos';

  @override
  String get medalPerfectBossTitle => 'Prova impecável';

  @override
  String medalProximityAction(int count, String units, String track) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $units · $track',
      one: 'Falta $units · $track',
    );
    return '$_temp0';
  }

  @override
  String medalProximityLeft(
    int count,
    String units,
    String tier,
    String track,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $units para $tier em $track',
      one: 'Falta $units para $tier em $track',
    );
    return '$_temp0';
  }

  @override
  String medalProximityRemaining(int count, String units) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $units',
      one: 'Falta $units',
    );
    return '$_temp0';
  }

  @override
  String medalProximityShortLeft(int count, String tier) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count para $tier',
      one: 'Falta 1 para $tier',
    );
    return '$_temp0';
  }

  @override
  String medalProximityShortToward(int current, int target, String tier) {
    return '$current/$target rumo a $tier';
  }

  @override
  String medalProximityToward(String units, String tier, String track) {
    return '$units rumo a $tier em $track';
  }

  @override
  String get medalRareVaultSubtitle =>
      'Medalhas excepcionais — só aparecem quando você ganha';

  @override
  String get medalRareVaultTitle => 'Raras';

  @override
  String get medalReflectionDeepHint =>
      'Registrou 40 reflexões no diário de cenas';

  @override
  String get medalReflectionDeepTitle => 'Diário profundo';

  @override
  String get medalSeasonFirstWeekTitle => 'Primeira semana';

  @override
  String get medalTierAurora => 'Ultra rara';

  @override
  String get medalTierBronze => 'Bronze';

  @override
  String get medalTierDiamond => 'Diamante';

  @override
  String get medalTierGold => 'Ouro';

  @override
  String get medalTierIron => 'Ferro';

  @override
  String get medalTierMirra => 'Mirra';

  @override
  String get medalTierPlatinum => 'Platina';

  @override
  String get medalTierSilver => 'Prata';

  @override
  String get medalTrackComplete => 'Completa';

  @override
  String get medalTrackFormationSubtitle => 'Acertos e domínio nas cenas';

  @override
  String get medalTrackFormationTitle => 'Formação';

  @override
  String get medalTrackInviteSubtitle =>
      'Gente nova que chegou pelo seu convite';

  @override
  String get medalTrackInviteTitle => 'Convite';

  @override
  String get medalTrackMemorySubtitle => 'Versículos guardados no coração';

  @override
  String get medalTrackMemoryTitle => 'Memória';

  @override
  String get medalTrackPathSubtitle => 'Sequência na jornada';

  @override
  String get medalTrackPathTitle => 'Caminho';

  @override
  String get medalTrackUnlit => 'A acender';

  @override
  String get medalTrackWitnessSubtitle => 'Compartilhar a Palavra';

  @override
  String get medalTrackWitnessTitle => 'Testemunho';

  @override
  String get medalTrackWordSubtitle => 'Leitura bíblica na jornada';

  @override
  String get medalTrackWordTitle => 'Palavra';

  @override
  String medalTrailFinalModeHint(String mode) {
    return 'Conclua a trilha no modo $mode';
  }

  @override
  String get medalTrailFirstSceneHint => 'Conclua 1 cena nesta trilha';

  @override
  String get medalTrailFirstSceneTitle => 'Primeira cena';

  @override
  String get medalTrailFlawlessHint =>
      'Concluiu uma trilha inteira com 100% em todas as cenas';

  @override
  String get medalTrailFlawlessTitle => 'Trilha impecável';

  @override
  String medalTrailModeHint(String mode) {
    return 'Conclua o modo $mode';
  }

  @override
  String get medalTrailTrackSubtitle => 'Progresso nesta trilha';

  @override
  String medalUnitAdventDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias no Advento',
      one: '1 dia no Advento',
    );
    return '$_temp0';
  }

  @override
  String medalUnitBroughtPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas trazidas',
      one: '1 pessoa trazida',
    );
    return '$_temp0';
  }

  @override
  String medalUnitChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos',
      one: '1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String medalUnitLentDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias na Quaresma',
      one: '1 dia na Quaresma',
    );
    return '$_temp0';
  }

  @override
  String medalUnitMemorizedVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos memorizados',
      one: '1 versículo memorizado',
    );
    return '$_temp0';
  }

  @override
  String medalUnitPerfectScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas perfeitas',
      one: '1 cena perfeita',
    );
    return '$_temp0';
  }

  @override
  String medalUnitSharedVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos compartilhados',
      one: '1 versículo compartilhado',
    );
    return '$_temp0';
  }

  @override
  String medalUnitStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de sequência',
      one: '1 dia de sequência',
    );
    return '$_temp0';
  }

  @override
  String medalVaultAllMedals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Todas as $count medalhas',
      one: '1 medalha',
    );
    return '$_temp0';
  }

  @override
  String get medalVaultCompleteBody =>
      'Você iluminou cada medalha deste cofre. Continue caminhando na Palavra.';

  @override
  String get medalVaultCompleteLabel => 'Cofre completo';

  @override
  String get medalVaultDiscoveries => 'Descobertas';

  @override
  String get medalVaultEmptyHint =>
      'Cada cena concluída aproxima você de uma medalha. A primeira está perto.';

  @override
  String get medalVaultMysteryEmpty => 'Revelam-se no caminho — sem dica.';

  @override
  String get medalVaultMysteryMore => 'Outras se revelam no caminho.';

  @override
  String medalVaultNextSemantics(String message) {
    return 'Próxima medalha: $message';
  }

  @override
  String get medalVaultTitle => 'Medalhas';

  @override
  String get medalWalkingInLightHint =>
      'Manteve 85%+ de acertos (mín. 50 questões)';

  @override
  String get medalWalkingInLightTitle => 'Andando na luz';

  @override
  String get medalWitnessShare10Title => 'Semeador';

  @override
  String get medalWitnessShare3Title => 'Palavra levada';

  @override
  String get medalWitnessShare50Title => 'Voz na caravana';

  @override
  String get medalWordChapters100Title => 'Leitor constante';

  @override
  String get medalWordChapters25Title => 'Leitor atento';

  @override
  String get medalWordChapters3Title => 'Palavra aberta';

  @override
  String get memoryCard => 'Versículo';

  @override
  String memoryCaughtUpBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Próxima revisão em $days dias.',
      one: 'Próxima revisão amanhã.',
      zero: 'Nenhum verso para revisar agora.',
    );
    return '$_temp0';
  }

  @override
  String get memoryCaughtUpTitle => 'Tudo em dia';

  @override
  String get memoryDoneCapReached =>
      'Os passos do Memorizar de hoje já foram todos. Amanhã rende de novo.';

  @override
  String memoryDoneHeld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos firmaram',
      one: '1 versículo firmou',
    );
    return '$_temp0';
  }

  @override
  String memoryDoneLearning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voltam amanhã',
      one: '1 volta amanhã',
    );
    return '$_temp0';
  }

  @override
  String memoryDoneNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amanhã: $count versos para revisar',
      one: 'Amanhã: 1 verso para revisar',
      zero: 'Amanhã: nada para revisar',
    );
    return '$_temp0';
  }

  @override
  String memoryDoneStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sequência de $count dias garantida',
      one: 'Sequência de 1 dia garantida',
    );
    return '$_temp0';
  }

  @override
  String get memoryDoneTitle => 'Sessão concluída';

  @override
  String get memoryEntryDoneToday => 'Feito hoje';

  @override
  String memoryEntryDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versos para revisar hoje',
      one: '1 verso para revisar hoje',
    );
    return '$_temp0';
  }

  @override
  String memoryEntryReward(int steps) {
    return 'até +$steps';
  }

  @override
  String get memoryEntrySubtitle => 'Versículos para guardar no coração';

  @override
  String get memoryFinish => 'Concluir';

  @override
  String get memoryFrontHint => 'Recite de cabeça. Depois, revele.';

  @override
  String get memoryKnown => 'Já sei';

  @override
  String get memoryListen => 'Ouvir';

  @override
  String get memoryMore => 'Mais versículos';

  @override
  String get memoryNotYet => 'Ainda não';

  @override
  String get memoryPractice => 'Treinar mesmo assim';

  @override
  String get memoryPracticeNote =>
      'Treino livre: não muda as revisões nem rende passos.';

  @override
  String get memoryReveal => 'Revelar';

  @override
  String get memoryRungFew => 'Agora, quase sem ajuda';

  @override
  String get memoryRungFill => 'Monte o versículo, palavra por palavra';

  @override
  String get memoryRungInitials => 'Só as iniciais';

  @override
  String get memoryRungRead => 'Leia com calma';

  @override
  String get memorySubtitle => 'Fixe na memória';

  @override
  String get memoryTagNew => 'Verso novo';

  @override
  String get memoryTagPractice => 'Treino';

  @override
  String get memoryTagReview => 'Revisão';

  @override
  String get memoryTitle => 'Memorizar';

  @override
  String get modeBadgeCleared => 'Concluída';

  @override
  String get modeBadgeCurrent => 'Atual';

  @override
  String get modeBadgeHere => 'Você está aqui';

  @override
  String get modeBadgeInProgress => 'Em andamento';

  @override
  String get modeBadgeLocked => 'Bloqueada';

  @override
  String get modeBadgeRecommended => 'Recomendado para você';

  @override
  String get modeBadgeReview => 'Revisão';

  @override
  String get modeBannerHint => 'Toque para trocar de modo';

  @override
  String modeBannerSemantics(String name, String tagline) {
    return 'Modo: $name. $tagline.';
  }

  @override
  String get modeCaminhadaBlurb =>
      'Ligue os fatos: causas, contexto e o fio da narrativa.';

  @override
  String get modeCaminhadaExample =>
      'Por que a luz vem antes do sol, que só aparece no quarto dia?';

  @override
  String get modeCaminhadaLabel => 'Compreensão';

  @override
  String get modeCaminhadaShort => 'Causas, contexto e o fio da história';

  @override
  String get modeCaminhadaSkill1 => 'Relacionar';

  @override
  String get modeCaminhadaSkill2 => 'Comparar';

  @override
  String get modeCaminhadaSkill3 => 'Encadear';

  @override
  String get modeCaminhadaTagline => 'O que o texto comunica';

  @override
  String get modeCaptionCleared => 'concluída';

  @override
  String get modeCaptionCurrent => 'atual';

  @override
  String get modeCaptionLocked => 'bloqueada';

  @override
  String modeCleared(String name) {
    return '$name concluída';
  }

  @override
  String get modeClearedReview => 'Concluída · revise quando quiser';

  @override
  String modeCtaContinue(String name) {
    return 'Continuar em $name';
  }

  @override
  String modeCtaReview(String name) {
    return 'Revisar $name';
  }

  @override
  String modeCtaStart(String name) {
    return 'Começar em $name';
  }

  @override
  String modeCtaStudy(String name) {
    return 'Caminhar em $name';
  }

  @override
  String modeCurrent(String name) {
    return '$name atual';
  }

  @override
  String modeDescentSemantics(
    String name,
    String ordinal,
    String tagline,
    String status,
  ) {
    return '$name, modo $ordinal. $tagline. $status';
  }

  @override
  String get modeExampleLabel => 'Exemplo · Gn 1:3';

  @override
  String modeLockHint(String name) {
    return 'Conclua $name para liberar';
  }

  @override
  String modeLocked(String name) {
    return '$name bloqueada';
  }

  @override
  String modeNamed(String name) {
    return 'Modo $name';
  }

  @override
  String modeOrdinal(String ordinal) {
    return 'Modo $ordinal';
  }

  @override
  String modeOrdinalBadge(String ordinal, String badge) {
    return 'Modo $ordinal · $badge';
  }

  @override
  String get modePickerTitle => 'Como você quer\ncaminhar?';

  @override
  String get modePickerTopBar => 'Antes de partir';

  @override
  String modePlacementLine(int pct) {
    return 'Você acertou $pct% de primeira em Observação. Nesta trilha, já pode começar em Compreensão.';
  }

  @override
  String modePrevAlmostDone(String name) {
    return '$name quase concluída';
  }

  @override
  String get modeProfundezasBlurb =>
      'Busque o sentido: o que o texto revela de Deus e para você.';

  @override
  String get modeProfundezasExample =>
      'O que a luz antes do sol revela sobre quem sustenta a criação?';

  @override
  String get modeProfundezasLabel => 'Interpretação';

  @override
  String get modeProfundezasShort => 'O que revela de Deus e para você';

  @override
  String get modeProfundezasSkill1 => 'Interpretar';

  @override
  String get modeProfundezasSkill2 => 'Sustentar';

  @override
  String get modeProfundezasSkill3 => 'Aplicar';

  @override
  String get modeProfundezasTagline => 'O que o texto significa';

  @override
  String get modeRuleFootnote =>
      'Três leituras do mesmo texto · conclua um modo para liberar o próximo';

  @override
  String get modeRuleShort => 'Conclua um modo para liberar o próximo';

  @override
  String modeScenesLeft(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count cenas de $name',
      one: 'Falta 1 cena de $name',
    );
    return '$_temp0';
  }

  @override
  String modeScenesProgress(int done, int total) {
    return '$done de $total cenas';
  }

  @override
  String get modeSementeBlurb =>
      'Repare nas palavras, nos fatos e na ordem em que acontecem.';

  @override
  String get modeSementeExample => 'O que Deus disse no primeiro dia?';

  @override
  String get modeSementeLabel => 'Observação';

  @override
  String get modeSementeShort => 'Palavras, fatos e a ordem deles';

  @override
  String get modeSementeSkill1 => 'Reconhecer';

  @override
  String get modeSementeSkill2 => 'Identificar';

  @override
  String get modeSementeSkill3 => 'Ordenar';

  @override
  String get modeSementeTagline => 'O que o texto diz';

  @override
  String modeSessionFootnote(String mode) {
    return 'Troca só nesta sessão · ao fechar o app, volta para $mode';
  }

  @override
  String get modeSheetEyebrow => 'Modo';

  @override
  String get modeSheetTitle => 'Como você quer caminhar?';

  @override
  String get modeStartFirstScene => 'Comece pela primeira cena';

  @override
  String get modeSwitch => 'Trocar';

  @override
  String get moderationAlsoBlock => 'Bloquear também';

  @override
  String get moderationBlock => 'Bloquear';

  @override
  String moderationBlockConfirm(String name) {
    return 'Bloquear $name';
  }

  @override
  String get moderationBlockFailed =>
      'Não foi possível bloquear. Tente de novo.';

  @override
  String moderationBlockHint(String name) {
    return '$name some dos rankings para você e não consegue mais te chamar, desafiar ou reconhecer.';
  }

  @override
  String moderationBlocked(String name) {
    return 'Você bloqueou $name.';
  }

  @override
  String get moderationCommentHint => 'Conte o que aconteceu (opcional)';

  @override
  String get moderationMenuLabel => 'Denunciar ou bloquear';

  @override
  String get moderationMenuSubtitle => 'O que você quer fazer?';

  @override
  String get moderationReasonHarassment => 'Assédio ou ameaça';

  @override
  String get moderationReasonOffensiveName => 'Nome ofensivo';

  @override
  String get moderationReasonOffensivePhoto => 'Foto imprópria';

  @override
  String get moderationReasonOther => 'Outro motivo';

  @override
  String get moderationReasonSpam => 'Spam ou golpe';

  @override
  String get moderationReport => 'Denunciar';

  @override
  String get moderationReportFailed =>
      'Não foi possível enviar. Tente de novo.';

  @override
  String get moderationReportHint =>
      'Nome, foto ou atitude imprópria. A equipe analisa em até 24 horas.';

  @override
  String get moderationReportSent =>
      'Denúncia enviada. Obrigado por cuidar da caravana.';

  @override
  String moderationReportTitle(String name) {
    return 'Denunciar $name';
  }

  @override
  String get moderationSend => 'Enviar denúncia';

  @override
  String get moderationUnblock => 'Desbloquear';

  @override
  String moderationUnblockHint(String name) {
    return '$name volta a aparecer para você.';
  }

  @override
  String moderationUnblocked(String name) {
    return 'Você desbloqueou $name.';
  }

  @override
  String get moderationUnknownName => 'Peregrino';

  @override
  String get monthCloseCardCta => 'Ver';

  @override
  String get monthCloseCompanheiro => 'Companheiros do mês';

  @override
  String monthCloseCompanheiroLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias caminhando juntos',
      one: '1 dia caminhando juntos',
    );
    return '$_temp0';
  }

  @override
  String monthCloseConstanteLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias com cena ou Fornalha',
      one: '1 dia com cena ou Fornalha',
    );
    return '$_temp0';
  }

  @override
  String monthCloseCoverScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cenas caminhadas juntos',
      one: 'cena caminhada juntos',
    );
    return '$_temp0';
  }

  @override
  String monthCloseCoverTitle(String month) {
    return 'O caminho de $month';
  }

  @override
  String monthCloseDesafianteLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count desafios concluídos',
      one: '1 desafio concluído',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseEyebrow => 'Caravana';

  @override
  String monthCloseGoalBeyond(int percent) {
    return 'E a Caravana seguiu caminhando: $percent% da meta.';
  }

  @override
  String get monthCloseGoalEyebrow => 'A meta da Caravana';

  @override
  String monthCloseGoalMet(int day) {
    return 'Meta batida no dia $day';
  }

  @override
  String monthCloseGoalMissed(int percent) {
    return 'Chegamos a $percent% da meta';
  }

  @override
  String get monthCloseGoalMissedLine =>
      'Cada cena contou. O próximo mês começa junto.';

  @override
  String monthCloseGoalOf(int goal) {
    return 'de $goal cenas';
  }

  @override
  String monthCloseGuardiao(String book) {
    return 'Guardião de $book';
  }

  @override
  String monthCloseGuardiaoLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos lidos',
      one: '1 capítulo lido',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseGuardiaoPlain => 'Guardião da Palavra';

  @override
  String monthCloseNextCta(String month) {
    return 'Caminhar em $month';
  }

  @override
  String monthCloseNextEyebrow(String month) {
    return '$month começou';
  }

  @override
  String monthCloseNextGoal(int goal) {
    return 'Nova meta da Caravana: $goal cenas';
  }

  @override
  String get monthCloseNextLine =>
      'Pódio e títulos começam do zero. Todo mundo larga junto.';

  @override
  String get monthClosePodium => 'Pódio';

  @override
  String monthClosePodiumMode(String mode) {
    return 'Pódio · $mode';
  }

  @override
  String get monthClosePodiumYou => 'Você';

  @override
  String monthClosePosterCaravan(int scenes, int walkers) {
    return '$scenes cenas · $walkers pessoas';
  }

  @override
  String monthClosePosterEyebrow(String month, String year) {
    return 'Caravana · $month $year';
  }

  @override
  String get monthClosePosterWalked => 'Eu caminhei';

  @override
  String monthCloseShareText(String month, String url) {
    return 'A Caravana de $month no STWAY. $url';
  }

  @override
  String get monthCloseSheetBody =>
      'Veja quem ficou no pódio e quem levou Constante, Guardião, Companheiros e Desafiante.';

  @override
  String monthCloseSheetBodyWon(String titles) {
    return 'Você levou: $titles.';
  }

  @override
  String get monthCloseSheetCta => 'Ver o fechamento';

  @override
  String monthCloseSheetTitle(String month) {
    return 'A Caravana de $month fechou';
  }

  @override
  String monthCloseSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passos',
      one: '1 passo',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseTie => 'Empate: todos levam';

  @override
  String get monthCloseUnnamed => 'Peregrino';

  @override
  String monthCloseWalkers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas caminharam juntas',
      one: '1 pessoa caminhou na Caravana',
    );
    return '$_temp0';
  }

  @override
  String monthCloseYouDaysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String monthCloseYouEyebrowMonth(String month) {
    return 'Seu $month';
  }

  @override
  String get monthCloseYouNone =>
      'Este mês passou sem cena sua. O próximo começa agora, e a Caravana espera por você.';

  @override
  String monthCloseYouPart(String mine, int total) {
    return 'Suas $mine estão entre as $total cenas da Caravana.';
  }

  @override
  String monthCloseYouScenesShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas',
      one: '1 cena',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseYouWon => 'Você levou';

  @override
  String get monthTitleCompanheiro => 'Companheiro';

  @override
  String get monthTitleCompanheiroWhat => 'A dupla que mais caminhou junta';

  @override
  String get monthTitleConstante => 'Constante';

  @override
  String get monthTitleConstanteWhat => 'Quem mais apareceu no caminho';

  @override
  String get monthTitleDesafiante => 'Desafiante';

  @override
  String get monthTitleDesafianteWhat => 'Quem mais encarou Desafios';

  @override
  String get monthTitleGuardiao => 'Guardião';

  @override
  String get monthTitleGuardiaoWhat => 'Quem mais leu a Bíblia';

  @override
  String monthTitlePodium(int place) {
    return '$placeº lugar no pódio';
  }

  @override
  String get morphAbsolute => 'absoluto';

  @override
  String get morphAdjective => 'adjetivo';

  @override
  String get morphAdverb => 'advérbio';

  @override
  String get morphAdverbConjAc => 'advérbio/conj. (ac)';

  @override
  String get morphArticle => 'artigo';

  @override
  String get morphBoth => 'ambos';

  @override
  String get morphCaseAccusative => 'acusativo';

  @override
  String get morphCaseDative => 'dativo';

  @override
  String get morphCaseGenitive => 'genitivo';

  @override
  String get morphCaseNominative => 'nominativo';

  @override
  String get morphCaseVocative => 'vocativo';

  @override
  String get morphConjConsecutive => 'conjunção consecut./conj.';

  @override
  String get morphConjunction => 'conjunção';

  @override
  String get morphConstruct => 'construto';

  @override
  String get morphDemonstrativeArticle => 'artigo demonstrativo';

  @override
  String get morphDetermined => 'determinado';

  @override
  String get morphDivineName => 'nome divino';

  @override
  String get morphDual => 'dual';

  @override
  String get morphExplainAbsolute =>
      'Absoluto = forma livre do nome, sem “de…” colado.';

  @override
  String get morphExplainAdjective =>
      'Adjetivo = qualifica o nome (“bom”, “grande”, “santo”).';

  @override
  String get morphExplainAdverb =>
      'Advérbio = modifica a ação (“ainda”, “muito”, “ali”).';

  @override
  String get morphExplainAorist =>
      'Aoristo = ação vista como um ponto (sem duração).';

  @override
  String get morphExplainArticle =>
      'Artigo = marca o determinado (“o”, “a”) no hebraico.';

  @override
  String get morphExplainCohortative =>
      'Coortativo = “vamos…” / desejo na 1ª pessoa (“façamos”).';

  @override
  String get morphExplainConjunction =>
      'Conjunção = une frases ou palavras (“e”, “mas”, “que”).';

  @override
  String get morphExplainConstruct =>
      'Construto = “de…” — liga dois nomes (casa de Davi).';

  @override
  String get morphExplainDetermined =>
      'Determinado = forma marcada como “o/a” (definida).';

  @override
  String get morphExplainDivineName =>
      'Nome divino = referência a Deus no original.';

  @override
  String get morphExplainDual =>
      'Dual = exatamente dois (olhos, mãos, ou um par).';

  @override
  String get morphExplainFem =>
      'Feminino = gênero gramatical no original (não é “fêmea” em português).';

  @override
  String get morphExplainFuture => 'Futuro = ação ainda por vir.';

  @override
  String get morphExplainHifil =>
      'Hifil = causativo (“fazer alguém fazer”, “fazer acontecer”).';

  @override
  String get morphExplainHitpael =>
      'Hitpael = reflexivo ou recíproco (“fazer a si mesmo”, “uns aos outros”).';

  @override
  String get morphExplainHofal =>
      'Hofal = passiva do hifil (“foi feito causar”).';

  @override
  String get morphExplainImperative => 'Imperativo = ordem ou pedido direto.';

  @override
  String get morphExplainImperfectGk =>
      'Imperfeito grego = ação contínua ou repetida no passado.';

  @override
  String get morphExplainImperfectHeb =>
      'Imperfecto = ação em curso, habitual ou futura.';

  @override
  String get morphExplainInfAbsolute =>
      'Infinitivo absoluto = ênfase (“certamente fará”, “fazer de fato”).';

  @override
  String get morphExplainInfConstruct =>
      'Infinitivo construto = forma verbal que se liga a outra palavra (“ao fazer”).';

  @override
  String get morphExplainJussive =>
      'Jussivo = desejo ou ordem suave na 3ª pessoa (“que ele…”).';

  @override
  String get morphExplainMasc =>
      'Masculino = gênero gramatical no original (não é “macho” em português).';

  @override
  String get morphExplainNeuter =>
      'Neutro = gênero gramatical sem masculino nem feminino (comum no grego).';

  @override
  String get morphExplainNifal =>
      'Nifal = voz passiva ou reflexiva (“foi feito”, “se fez”).';

  @override
  String get morphExplainNoun =>
      'Substantivo = nomeia pessoa, lugar, coisa ou ideia.';

  @override
  String get morphExplainObjectMarker =>
      'Marcador de objeto = aponta o complemento direto no hebraico (não se traduz).';

  @override
  String get morphExplainParticiple =>
      'Particípio = ação como qualidade ou estado contínuo (“o que faz”).';

  @override
  String get morphExplainParticle =>
      'Partícula = palavra pequena que amarra o sentido (não é o “miolo” do versículo).';

  @override
  String get morphExplainPerfect =>
      'Perfeito = ação vista como completa (muitas vezes no passado).';

  @override
  String get morphExplainPerson1 => '1ª pessoa = eu / nós — quem fala.';

  @override
  String get morphExplainPerson2 => '2ª pessoa = tu / vós — a quem se fala.';

  @override
  String get morphExplainPerson3 =>
      '3ª pessoa = ele / ela / eles — de quem se fala.';

  @override
  String get morphExplainPiel =>
      'Piel = ação intensa ou causativa (“fazer de verdade”, “intensificar”).';

  @override
  String get morphExplainPl =>
      'Plural = mais de um. Em alguns nomes (como Elohim), pode marcar majestade, não quantidade.';

  @override
  String get morphExplainPrep =>
      'Preposição = liga o sentido (“em”, “para”, “com”, “sobre”).';

  @override
  String get morphExplainPresent => 'Presente = ação agora ou habitual.';

  @override
  String get morphExplainPronominal =>
      'Pronominal = o sufixo funciona como pronome (“meu”, “nosso”, “deles”).';

  @override
  String get morphExplainProper =>
      'Próprio = nome de pessoa, lugar ou título específico.';

  @override
  String get morphExplainPual =>
      'Pual = passiva do piel (“foi feito com intensidade”).';

  @override
  String get morphExplainQal =>
      'Qal = ação simples, no sentido básico do verbo.';

  @override
  String get morphExplainSing =>
      'Singular = um só — uma pessoa, coisa ou ação.';

  @override
  String get morphExplainSuffix =>
      'Sufixo = terminção colada na palavra (muitas vezes “meu”, “teu”, “dele”).';

  @override
  String get morphExplainVerb => 'Verbo = a ação ou o estado no versículo.';

  @override
  String get morphExplainWayyiqtol =>
      'Wayyiqtol = narrativa sequencial (“e então…”), típica das histórias.';

  @override
  String get morphExplainWeqatal =>
      'Weqatal = sequência no perfeito — continua a linha narrativa ou instrutiva.';

  @override
  String get morphExtraGentilic => 'gentílico';

  @override
  String get morphExtraLocal => 'local';

  @override
  String get morphExtraProper => 'nome próprio';

  @override
  String get morphExtraTitle => 'título';

  @override
  String get morphFem => 'fem.';

  @override
  String get morphGenderFeminine => 'feminino';

  @override
  String get morphGenderMasculine => 'masculino';

  @override
  String get morphInConstruct => 'em construto';

  @override
  String get morphInterjection => 'interjeição';

  @override
  String get morphLangAramaic => 'aramaico';

  @override
  String get morphLangGreek => 'grego';

  @override
  String get morphLangHebrew => 'hebraico';

  @override
  String get morphMasc => 'masc.';

  @override
  String get morphMoodImperative => 'imperativo';

  @override
  String get morphMoodIndicative => 'indicativo';

  @override
  String get morphMoodInfinitive => 'infinitivo';

  @override
  String get morphMoodOptative => 'optativo';

  @override
  String get morphMoodParticiple => 'particípio';

  @override
  String get morphMoodSubjunctive => 'subjuntivo';

  @override
  String get morphNegativeParticle => 'partícula negativa';

  @override
  String get morphNeuter => 'neutro';

  @override
  String get morphNoun => 'substantivo';

  @override
  String get morphNounCommon => 'comum';

  @override
  String get morphNounGentilic => 'gentílico';

  @override
  String get morphNounPlace => 'lugar';

  @override
  String get morphNounProper => 'próprio';

  @override
  String get morphNounTitle => 'título';

  @override
  String get morphNumberDual => 'dual';

  @override
  String get morphNumberPlural => 'plural';

  @override
  String get morphNumberSingular => 'singular';

  @override
  String get morphObjectMarker => 'marcador de objeto';

  @override
  String get morphParticle => 'partícula';

  @override
  String get morphParticleInterrogative => 'partícula interrogativa';

  @override
  String get morphPerson1 => '1ª pessoa';

  @override
  String get morphPerson1p => '1ª pl.';

  @override
  String get morphPerson1s => '1ª sing.';

  @override
  String get morphPerson2 => '2ª pessoa';

  @override
  String get morphPerson2p => '2ª pl.';

  @override
  String get morphPerson2s => '2ª sing.';

  @override
  String get morphPerson3 => '3ª pessoa';

  @override
  String get morphPerson3p => '3ª pl.';

  @override
  String get morphPerson3s => '3ª sing.';

  @override
  String get morphPhraseConj => 'Conjunção.';

  @override
  String morphPhraseConjGloss(String gloss) {
    return 'Conjunção — $gloss.';
  }

  @override
  String morphPhraseHead(String head) {
    return '$head.';
  }

  @override
  String morphPhraseHeadGloss(String head, String gloss) {
    return '$head — $gloss.';
  }

  @override
  String morphPhrasePersonOfNumber(String person, String number) {
    return '$person do $number';
  }

  @override
  String get morphPhrasePrep => 'Preposição.';

  @override
  String morphPhrasePrepGloss(String gloss) {
    return 'Preposição — $gloss.';
  }

  @override
  String get morphPhrasePrepSuffix => 'Preposição com sufixo pronominal.';

  @override
  String morphPhrasePrepSuffixGloss(String gloss) {
    return 'Preposição com sufixo — $gloss.';
  }

  @override
  String morphPhraseVerbBits(String bits, String gloss) {
    return '$bits — $gloss.';
  }

  @override
  String morphPhraseVerbBitsPlain(String bits) {
    return '$bits.';
  }

  @override
  String get morphPl => 'pl.';

  @override
  String get morphPrep => 'preposição';

  @override
  String get morphPronominalSuffix => 'sufixo pronominal';

  @override
  String get morphPronounDemonstrative => 'pronome demonstrativo';

  @override
  String get morphPronounPersonal => 'pronome pessoal';

  @override
  String get morphPronounPossessive => 'pronome possessivo';

  @override
  String get morphPronounReciprocal => 'pronome reciproc./correl.';

  @override
  String get morphPronounReflexive => 'pronome reflexivo';

  @override
  String get morphPronounRelative => 'pronome relativo';

  @override
  String get morphRelativeParticle => 'partícula relativa';

  @override
  String get morphSing => 'sing.';

  @override
  String get morphStemHifil => 'hifil';

  @override
  String get morphStemHitpael => 'hitpael';

  @override
  String get morphStemHofal => 'hofal';

  @override
  String get morphStemNifal => 'nifal';

  @override
  String get morphStemPiel => 'piel';

  @override
  String get morphStemPolal => 'polal';

  @override
  String get morphStemPual => 'pual';

  @override
  String get morphStemPulal => 'pulal';

  @override
  String get morphStemQal => 'qal';

  @override
  String get morphSuffix => 'sufixo';

  @override
  String get morphSuffixDirectional => 'direcional';

  @override
  String get morphSuffixNunParagogic => 'nun paragógico';

  @override
  String get morphSuffixParagogic => 'paragógico';

  @override
  String get morphSuffixPronominal => 'pronominal';

  @override
  String get morphTenseAorist => 'aoristo';

  @override
  String get morphTenseCohortative => 'coortativo';

  @override
  String get morphTenseFuture => 'futuro';

  @override
  String get morphTenseImperative => 'imperativo';

  @override
  String get morphTenseImperfectGk => 'imperfeito';

  @override
  String get morphTenseImperfectHeb => 'imperfecto';

  @override
  String get morphTenseInfAbsolute => 'infinitivo absoluto';

  @override
  String get morphTenseInfConstruct => 'infinitivo construto';

  @override
  String get morphTenseJussive => 'jussivo';

  @override
  String get morphTenseParticiple => 'particípio';

  @override
  String get morphTenseParticiplePassive => 'particípio passivo';

  @override
  String get morphTensePerfect => 'perfeito';

  @override
  String get morphTensePluperfect => 'mais-que-perfeito';

  @override
  String get morphTensePresent => 'presente';

  @override
  String get morphTenseSecondAorist => '2º aoristo/futuro';

  @override
  String get morphTenseUndefined => 'tempo indefinido';

  @override
  String get morphTenseWayyiqtol => 'sequencial imperfecto (wayyiqtol)';

  @override
  String get morphTenseWeqatal => 'sequencial perfeito (weqatal)';

  @override
  String get morphVerb => 'verbo';

  @override
  String get morphVoiceActive => 'ativa';

  @override
  String get morphVoiceImpersonal => 'impessoal';

  @override
  String get morphVoiceMidPassDeponent => 'médio-passiva deponente';

  @override
  String get morphVoiceMiddle => 'média';

  @override
  String get morphVoiceMiddleDeponent => 'média deponente';

  @override
  String get morphVoiceMiddlePassive => 'médio-passiva';

  @override
  String get morphVoicePassive => 'passiva';

  @override
  String get morphVoicePassiveDeponent => 'passiva deponente';

  @override
  String get motiveComfortLabel => 'Consolo na dor';

  @override
  String get motiveComfortLine => 'Para dias de luto, perda ou cansaço.';

  @override
  String get motiveFaithLabel => 'Firmar a fé';

  @override
  String get motiveFaithLine => 'Entender o que você crê, e por quê.';

  @override
  String get motiveFreshStartLabel => 'Recomeçar';

  @override
  String get motiveFreshStartLine => 'Voltar para Deus, ou voltar a ler.';

  @override
  String get motiveJesusLabel => 'Conhecer Jesus';

  @override
  String get motiveJesusLine =>
      'Ver quem ele é, contado por quem andou com ele.';

  @override
  String get motivePeaceLabel => 'Paz na ansiedade';

  @override
  String get motivePeaceLine =>
      'Trocar o peso do dia por palavras que acalmam.';

  @override
  String get motiveWholeLabel => 'A história inteira';

  @override
  String get motiveWholeLine => 'Do começo ao fim, para ver o fio todo.';

  @override
  String get motiveWisdomLabel => 'Sabedoria';

  @override
  String get motiveWisdomLine => 'Conselho antigo para as escolhas de hoje.';

  @override
  String get myTrailsGift => 'Presente';

  @override
  String get myTrailsPrincipal => 'Principal';

  @override
  String get myTrailsSecondary => 'Secundária';

  @override
  String get nameSheetSubtitle =>
      'Aparece na saudação e para quem caminha com você.';

  @override
  String get nameSheetTitle => 'Como podemos te chamar?';

  @override
  String get navBible => 'Bíblia';

  @override
  String navTabWithNews(String tab) {
    return '$tab, com novidades';
  }

  @override
  String get navTogether => 'Juntos';

  @override
  String get navTrails => 'Explorar';

  @override
  String newTrailEyebrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trilhas novas',
      one: 'Trilha nova',
    );
    return '$_temp0';
  }

  @override
  String get newTrailOpen => 'Ver a trilha';

  @override
  String get newTrailPlusChip => 'Peregrino+';

  @override
  String newTrailScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas',
      one: '1 cena',
    );
    return '$_temp0';
  }

  @override
  String get newTrailsPick => 'Por qual você começa?';

  @override
  String get nextStepDeepenCta => 'Começar';

  @override
  String nextStepDeepenLineCaminhada(int percent) {
    return 'Você foi firme: $percent% de primeira. Agora as mesmas cenas perguntam por quê.';
  }

  @override
  String nextStepDeepenLineProfundezas(int percent) {
    return 'Você foi firme: $percent% de primeira. Agora as mesmas cenas perguntam o que o texto revela.';
  }

  @override
  String nextStepDeepenTitle(String trail, String mode) {
    return '$trail em $mode';
  }

  @override
  String get nextStepEyebrow => 'Seu próximo passo';

  @override
  String get nextStepLater => 'Agora não';

  @override
  String get nextStepReinforceCta => 'Treinar';

  @override
  String nextStepReinforceLine(int correct, int total) {
    return 'Você acertou $correct de $total. São 5 perguntas das suas últimas cenas.';
  }

  @override
  String get nextStepReinforcePlusCta => 'Treinar com o Peregrino+';

  @override
  String get nextStepWeakChoice => 'Treinar escolher a melhor resposta';

  @override
  String get nextStepWeakComplete => 'Treinar completar o versículo';

  @override
  String get nextStepWeakConnect => 'Treinar ligar um texto ao outro';

  @override
  String get nextStepWeakInterpret => 'Treinar interpretar o texto';

  @override
  String get nextStepWeakOrder => 'Treinar a ordem dos fatos';

  @override
  String nextStepWeakOther(String gesture) {
    return 'Treinar “$gesture”';
  }

  @override
  String get nextStepWeakTap => 'Treinar a palavra exata';

  @override
  String get nextStepWeakText => 'Treinar achar a resposta no texto';

  @override
  String get nextStepWeakTrueFalse => 'Treinar conferir afirmações';

  @override
  String get noticeOk => 'Entendi';

  @override
  String noticeRenameBody(String name) {
    return 'Seu nome agora é $name, porque o anterior não seguia as regras da comunidade. É assim que a Caravana, os grupos e a companhia veem você.';
  }

  @override
  String get noticeRenameTitle => 'Trocamos o seu nome';

  @override
  String get noticeWarningTitle => 'Aviso da equipe STWAY';

  @override
  String get notifChannelDesc =>
      'Meta diária, cenas, prática, memorização e favoritos';

  @override
  String get notifChannelName => 'Lembretes Stway';

  @override
  String get notifContinueTitle => 'Continue de onde parou';

  @override
  String notifCordBody(int steps) {
    return 'Faça a cena hoje: o cordão cresce e vocês dois ganham + $steps passos.';
  }

  @override
  String notifCordFrayTitle(String name) {
    return 'O cordão com $name está desfiando';
  }

  @override
  String notifCordRepairTitle(String name) {
    return 'O cordão com $name arrebentou ontem. Hoje dá para reatar';
  }

  @override
  String notifFavoritesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você tem $count favoritos. Releia um e treine a memória.',
      one: 'Você guardou um versículo. Que tal revisá-lo agora?',
    );
    return '$_temp0';
  }

  @override
  String get notifFavoritesTitle => 'Seus favoritos';

  @override
  String get notifFornalhaAlso => 'A Fornalha de hoje também está acesa.';

  @override
  String get notifFornalhaBody =>
      'As mesmas perguntas para todo mundo. Cada dia aceso sobe seu multiplicador.';

  @override
  String get notifFornalhaTitle => 'A Fornalha de hoje está acesa';

  @override
  String get notifFornalhaTomorrowAlso => 'E tem Fornalha nova.';

  @override
  String get notifLastCallBody =>
      'Paramos os lembretes de cena até você voltar. A próxima cena fica no mesmo lugar.';

  @override
  String get notifLastCallTitle => 'O caminho fica aqui';

  @override
  String get notifMedalNearTitle => 'Uma medalha está perto';

  @override
  String notifMemoryBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos no deck. Memorizar firma o que você leu.',
      one: 'Um versículo espera por você. Dois minutos bastam.',
    );
    return '$_temp0';
  }

  @override
  String notifMistakesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tem $count erros para reforçar. Um reforço curto firma o que você viu.',
      one: 'Tem 1 erro para reforçar. Um reforço curto firma o que você viu.',
    );
    return '$_temp0';
  }

  @override
  String notifPlanDayBody(String title) {
    return '$title: o grupo começa o dia junto.';
  }

  @override
  String notifPlanDayTitle(int n, int total) {
    return 'Dia $n de $total abriu';
  }

  @override
  String notifPlanEveningBody(String title) {
    return '$title: ainda dá tempo de cumprir hoje.';
  }

  @override
  String notifPlanEveningTitle(int n) {
    return 'Falta o dia $n do propósito';
  }

  @override
  String get notifPracticeTitle => 'Hora de praticar';

  @override
  String get notifQuietBody => 'Alguns minutos no texto de hoje.';

  @override
  String get notifReadingPlanBody =>
      'Sua porção da Bíblia de hoje está esperando.';

  @override
  String notifReadingPlanGuidedBody(int day, String plan) {
    return 'Dia $day de «$plan» está esperando.';
  }

  @override
  String get notifReadingPlanTitle => 'Hora da leitura';

  @override
  String get notifSceneLeftBody =>
      'Falta a cena de hoje para seguir a sequência.';

  @override
  String get notifSceneWaitingTitle => 'Sua cena te espera';

  @override
  String notifSceneWaitsBody(String name, String title) {
    return '$name, $title espera.';
  }

  @override
  String get notifSignature => 'O Peregrino';

  @override
  String get notifTodaySceneTitle => 'Cena de hoje';

  @override
  String get notifTrialEndingBody =>
      'Gerencie sua assinatura Peregrino+ nas configurações se não quiser continuar.';

  @override
  String get notifTrialEndingTitle => 'Seu teste grátis termina amanhã';

  @override
  String notifWalkStartsBody(int total) {
    return 'Dia 1 de $total: hoje a estação abre para todo mundo.';
  }

  @override
  String notifWalkStartsTitle(String title) {
    return '$title começou';
  }

  @override
  String get notifWeeklyReviewBody =>
      'Reveja o “Hoje:” das cenas que você fez.';

  @override
  String get notifWeeklyReviewTitle => 'Sua revisão da semana está pronta';

  @override
  String get nudgeAlreadySubtitle =>
      'Você já acenou hoje. Mande também no WhatsApp, se quiser.';

  @override
  String get nudgeCardCta => 'Vem retomar comigo no Stway';

  @override
  String nudgeCardDaysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias sem caminhar',
      one: '1 dia sem caminhar',
    );
    return '$_temp0';
  }

  @override
  String get nudgeCardHeadline => 'Senti sua falta hoje';

  @override
  String get nudgeCardWaiting => 'Te esperando';

  @override
  String nudgeCardWalked(String name) {
    return '$name já caminhou';
  }

  @override
  String get nudgeCompanionFallback => 'Companheiro';

  @override
  String get nudgeDefaultMessage => 'Tô te esperando na trilha';

  @override
  String nudgeInAppSubtitle(String name) {
    return 'Um aceno no app — $name vê ao abrir o Stway.';
  }

  @override
  String get nudgeSendFailed => 'Não foi possível enviar o aceno.';

  @override
  String nudgeSent(String name) {
    return 'Aceno enviado. $name vê ao abrir o Stway.';
  }

  @override
  String get nudgeShareSubject => 'Vamos caminhar juntos?';

  @override
  String get nudgeSignInSubtitle =>
      'Entre na conta para acenar no app, ou mande no WhatsApp.';

  @override
  String nudgeTitle(String name) {
    return 'Acenar para $name';
  }

  @override
  String nudgeWriteHint(String name) {
    return 'Escreva para $name';
  }

  @override
  String get nudgeWriteOwn => 'Escrever o meu';

  @override
  String get offlineBody =>
      'Na primeira abertura, o Stway baixa o currículo da nuvem. Precisa de internet uma vez — depois fica no aparelho.';

  @override
  String get offlineDownloadFailed =>
      'Não foi possível baixar as cenas. Tente de novo em instantes.';

  @override
  String get offlineDownloading => 'Baixando…';

  @override
  String get offlineNoInternet =>
      'Sem internet no momento. Ligue o Wi‑Fi ou os dados e tente de novo.';

  @override
  String get offlineTitle => 'As cenas ainda não chegaram';

  @override
  String get onboardingDarkVerse =>
      'No princípio… havia trevas sobre a face do abismo.';

  @override
  String get onboardingDemoAnswer => 'princípio';

  @override
  String get onboardingDemoAnswerConfused => 'entendimento';

  @override
  String get onboardingDemoAnswerFar => 'correu';

  @override
  String get onboardingDemoAnswerPeace => 'descanso';

  @override
  String get onboardingDemoOthers => 'Deus|terra';

  @override
  String get onboardingDemoOthersConfused => 'abriu|Escrituras';

  @override
  String get onboardingDemoOthersFar => 'viu|abraçou';

  @override
  String get onboardingDemoOthersPeace => 'cansados|sobrecarregados';

  @override
  String get onboardingDemoQuestion => 'Quando Deus criou os céus e a terra?';

  @override
  String get onboardingDemoQuestionConfused =>
      'O que Jesus abriu nos discípulos?';

  @override
  String get onboardingDemoQuestionFar => 'O que o pai fez quando viu o filho?';

  @override
  String get onboardingDemoQuestionPeace =>
      'O que Jesus promete a quem está cansado?';

  @override
  String get onboardingDemoRef => 'Gênesis 1:1';

  @override
  String get onboardingDemoRefConfused => 'Lucas 24:45';

  @override
  String get onboardingDemoRefFar => 'Lucas 15:20';

  @override
  String get onboardingDemoRefPeace => 'Mateus 11:28';

  @override
  String get onboardingDemoRight =>
      'Isso! Você leu procurando, e o texto ficou. Cada cena é assim: 3 minutos.';

  @override
  String get onboardingDemoRightConfused =>
      'Isso! Entender é presente dEle, e ler procurando abre caminho. É assim em cada cena.';

  @override
  String get onboardingDemoRightFar =>
      'Isso. O pai não esperou o filho chegar: correu. É Ele quem vem ao seu encontro.';

  @override
  String get onboardingDemoRightPeace =>
      'Isso. Descanso é promessa dEle, não prêmio para quem aguenta. Cada cena é um respiro de 3 minutos.';

  @override
  String get onboardingDemoStart => 'Começar minha 1ª cena';

  @override
  String get onboardingDemoVerse =>
      'No princípio, criou Deus os céus e a terra.';

  @override
  String get onboardingDemoVerseConfused =>
      'Então lhes abriu o entendimento para compreenderem as Escrituras.';

  @override
  String get onboardingDemoVerseFar =>
      'Vinha ele ainda longe, quando o pai o viu e, cheio de compaixão, correu e o abraçou.';

  @override
  String get onboardingDemoVersePeace =>
      'Venham a mim, todos os que estão cansados e sobrecarregados, e eu darei descanso a vocês.';

  @override
  String get onboardingDemoWrong => 'Quase! Leia de novo com calma.';

  @override
  String get onboardingHaveAccount => 'Já tenho conta';

  @override
  String get onboardingIntentHabitCaption => 'todo dia';

  @override
  String get onboardingIntentHabitTitle => 'Criar uma sequência';

  @override
  String get onboardingIntentKnowCaption => 'de perto';

  @override
  String get onboardingIntentKnowTitle => 'Conhecer a Deus';

  @override
  String get onboardingIntentPeaceCaption => 'um respiro';

  @override
  String get onboardingIntentPeaceTitle => 'Paz no dia';

  @override
  String get onboardingIntentUnderstandCaption => 'de verdade';

  @override
  String get onboardingIntentUnderstandTitle => 'Entender a Bíblia';

  @override
  String get onboardingLetThereBeLight => 'E disse Deus: Haja luz.';

  @override
  String get onboardingLightAnan => 'Eu sou o Anan. Vou caminhar com você.';

  @override
  String get onboardingLightRef => 'Salmo 119:105';

  @override
  String get onboardingLightVerse =>
      'Lâmpada para os meus pés é a tua palavra, e luz para o meu caminho.';

  @override
  String get onboardingNameHint => 'seu nome';

  @override
  String get onboardingOpening => 'Abrindo…';

  @override
  String get onboardingPainConfused => 'Leio, mas não entendo';

  @override
  String get onboardingPainConfusedDetail =>
      'Como a Bíblia se organiza e como ler cada parte. Depois, Gênesis com outros olhos.';

  @override
  String get onboardingPainFar => 'Me afastei de Deus';

  @override
  String get onboardingPainFarDetail =>
      'Quem Deus é, pelo que Ele mesmo revela. Depois, Jesus nos Evangelhos. Um primeiro passo de volta para Ele.';

  @override
  String get onboardingPainHint =>
      'Escolha a que mais parece com você. A gente começa por aí.';

  @override
  String get onboardingPainHintAccountReady =>
      'Sua conta está pronta. Escolha a que mais parece com você, e a gente começa por aí.';

  @override
  String onboardingPainOpens(String trail) {
    return 'Você começa pela trilha $trail';
  }

  @override
  String get onboardingPainPeace => 'A ansiedade tira minha paz';

  @override
  String get onboardingPainPeaceDetail =>
      'Palavra para os dias de ansiedade: cenas curtas para respirar e confiar a Ele o seu dia. Depois, o Sermão do Monte.';

  @override
  String get onboardingPainQuestion => 'E você, onde está hoje?';

  @override
  String get onboardingPainStops => 'Começo a Bíblia e paro no meio';

  @override
  String get onboardingPainStopsDetail =>
      'Da Criação a Babel, em cenas de 3 minutos. Um passo por dia, sem maratona.';

  @override
  String get onboardingTurnConfused =>
      'Aqui você lê respondendo, e cada erro vem explicado.';

  @override
  String get onboardingTurnFar =>
      'Aqui você volta a conhecer quem Ele é, uma cena por dia.';

  @override
  String get onboardingTurnPeace =>
      'Aqui tem uma trilha feita para os dias de ansiedade.';

  @override
  String get onboardingTurnStops =>
      'Aqui é uma cena de 3 minutos por dia, e amanhã outra.';

  @override
  String get onboardingTurnTitleConfused => 'Não entender não é falta de fé.';

  @override
  String get onboardingTurnTitleFar => 'Ele não saiu do lugar.';

  @override
  String get onboardingTurnTitlePeace => 'Ansiedade não é falta de fé.';

  @override
  String get onboardingTurnTitleStops => 'Parar não é falta de fé.';

  @override
  String get onboardingTurnWhyConfused =>
      'A Bíblia é uma biblioteca de 66 livros, e ninguém te mostrou por onde entrar.';

  @override
  String get onboardingTurnWhyFar =>
      'Na parábola, o pai vê o filho ainda de longe e corre ao encontro dele (Lucas 15:20).';

  @override
  String get onboardingTurnWhyPeace =>
      'A própria Palavra manda lançar sobre Ele toda a ansiedade (1 Pedro 5:7).';

  @override
  String get onboardingTurnWhyStops =>
      'Plano de um ano é maratona.\nE ninguém corre maratona no primeiro dia.\nFé se constrói passo a passo.';

  @override
  String oneTrailBody(String walking, String target) {
    return 'Você está caminhando em $walking. Para começar $target, termine $walking ou saia dela.';
  }

  @override
  String get oneTrailEyebrow => 'Uma trilha por vez';

  @override
  String oneTrailKeep(String trail) {
    return 'Continuar em $trail';
  }

  @override
  String oneTrailLeave(String trail) {
    return 'Sair de $trail';
  }

  @override
  String get oneTrailPlusLine =>
      'No Peregrino+, você caminha em várias trilhas ao mesmo tempo, sem perder o que já fez.';

  @override
  String get oneTrailTitle => 'Você já está em uma trilha';

  @override
  String panoramaMoveBody(String plusTrail, String freeTrail) {
    return '$plusTrail agora faz parte do Panorama, no Peregrino+. Seu progresso e seus passos ficam guardados. De graça, você segue a Bíblia inteira capítulo a capítulo, por $freeTrail.';
  }

  @override
  String get panoramaMoveEyebrow => 'Panorama no Peregrino+';

  @override
  String panoramaMoveFree(String trail) {
    return 'Seguir por $trail';
  }

  @override
  String panoramaMovePlus(String trail) {
    return 'Continuar $trail com o Peregrino+';
  }

  @override
  String get panoramaMoveTitle => 'Sua leitura segue de graça';

  @override
  String pausedSceneBody(int act, int total) {
    return 'Você parou na pergunta $act de $total. Continue de onde saiu: lâmpadas e acertos estão guardados.';
  }

  @override
  String pausedSceneBodyTrail(int act, int total, String trail) {
    return 'Em $trail, você parou na pergunta $act de $total. Continue de onde saiu: lâmpadas e acertos estão guardados.';
  }

  @override
  String pausedSceneCardSemantics(String title) {
    return 'Continuar a cena $title';
  }

  @override
  String pausedSceneCardSubtitle(int act, int total, String trail) {
    return 'Pergunta $act de $total · $trail';
  }

  @override
  String get pausedSceneCta => 'Continuar a cena';

  @override
  String get pausedSceneEyebrow => 'Cena parada no meio';

  @override
  String get paywallAlreadyPlus => 'Você já é Peregrino+';

  @override
  String get paywallAppleEula => 'Termos da Apple (EULA)';

  @override
  String get paywallAutoRenew =>
      'Renova automaticamente pelo mesmo preço até você cancelar. Cancele quando quiser na App Store ou no Google Play, até 24 horas antes da renovação.';

  @override
  String get paywallBestValue => 'Melhor valor';

  @override
  String get paywallBillingIssue =>
      'Houve um problema no pagamento. Atualize na loja para não perder o acesso.';

  @override
  String get paywallBuyLifetime => 'Garantir meu vitalício';

  @override
  String get paywallBuyOnce => 'Comprar';

  @override
  String get paywallCancelAnytime => 'Cancele quando quiser.';

  @override
  String paywallCtaNoteTrial(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias grátis, depois $price',
      one: '1 dia grátis, depois $price',
    );
    return '$_temp0';
  }

  @override
  String paywallEndsOn(String date) {
    return 'Cancelada. Seu acesso vai até $date.';
  }

  @override
  String get paywallFamilyHow =>
      'Cada pessoa usa a própria conta. Você assina e manda o link; quem entra por ele ganha o Peregrino+ enquanto o seu plano estiver ativo. Dá para tirar ou trocar as pessoas no Perfil.';

  @override
  String get paywallFamilyIntro =>
      'O mesmo Peregrino+ para quem caminha com você em casa. Cada pessoa tem a própria conta e o próprio caminho.';

  @override
  String paywallFamilyPerPerson(String price) {
    return '$price por pessoa no ano';
  }

  @override
  String paywallFamilySeatsLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você + $count pessoas',
      one: 'Você + 1 pessoa',
    );
    return '$_temp0';
  }

  @override
  String get paywallForFamily => 'Família';

  @override
  String get paywallForSolo => 'Só eu';

  @override
  String get paywallFounderBadge => 'Lançamento';

  @override
  String paywallFounderBody(String price) {
    return 'Um valor de lançamento para quem chega primeiro ao Stway. Você paga $price uma vez e tem o Peregrino+ para sempre, sem renovação.';
  }

  @override
  String paywallFounderDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'faltam $days dias',
      one: 'falta 1 dia',
      zero: 'último dia',
    );
    return '$_temp0';
  }

  @override
  String paywallFounderLimitCap(int cap) {
    return 'Só para as primeiras $cap pessoas.';
  }

  @override
  String paywallFounderLimitUntil(String date, int cap) {
    return 'Só até $date ou até acabarem as $cap vagas.';
  }

  @override
  String get paywallFounderNote => 'Pague uma vez. É seu para sempre.';

  @override
  String paywallFounderRemaining(int cap) {
    return 'de $cap vagas restantes';
  }

  @override
  String get paywallFounderTitle => 'Vitalício de lançamento';

  @override
  String get paywallFreeForever =>
      'A Bíblia inteira, capítulo a capítulo, e as portas de entrada continuam grátis — uma trilha por vez. Sempre.';

  @override
  String get paywallHeadline => 'Mantenha seu ritmo';

  @override
  String get paywallHeroBody =>
      'Todas as trilhas abertas, no seu ritmo. E seu apoio mantém o Stway grátis para quem não pode pagar.';

  @override
  String get paywallHeroTitle => 'Caminhe sem limites';

  @override
  String paywallLaunchFreeBody(String date) {
    return 'Tudo do Peregrino+ liberado até $date. Depois, você decide se quer continuar.';
  }

  @override
  String get paywallLaunchFreeTitle => 'Grátis no lançamento';

  @override
  String get paywallLifetimeActive => 'Vitalício: não expira.';

  @override
  String paywallLifetimeNote(String price) {
    return '$price uma vez · acesso vitalício, sem renovação';
  }

  @override
  String get paywallManage => 'Gerenciar assinatura';

  @override
  String get paywallManageHint =>
      'Mudar de plano ou cancelar é na App Store ou no Google Play.';

  @override
  String get paywallMoreComing => 'E muitos outros benefícios estão a caminho.';

  @override
  String get paywallOffersFailed =>
      'Não conseguimos carregar os planos. Confira sua conexão e tente de novo.';

  @override
  String get paywallOnceShort => 'pagamento único';

  @override
  String paywallPerPersonShort(String price) {
    return '$price por pessoa';
  }

  @override
  String get paywallPerkBadgeBody =>
      'Um selo exclusivo no seu perfil e na Caravana.';

  @override
  String get paywallPerkBadgeTitle => 'Selo de Peregrino no perfil';

  @override
  String get paywallPerkGiftBody =>
      'Todo mês, 1 trilha do Peregrino+ inteira de presente para quem você escolher. Quem recebe não paga nada.';

  @override
  String get paywallPerkGiftTitle => 'Uma trilha de presente por mês';

  @override
  String get paywallPerkGroupsBody =>
      'Como líder, você leva o grupo por qualquer trilha de tema ou estação.';

  @override
  String get paywallPerkGroupsTitle => 'Grupos com todas as trilhas';

  @override
  String get paywallPerkManyTrailsBody =>
      'No grátis é uma trilha por vez. No Peregrino+, você abre quantas quiser, cada uma no seu ritmo.';

  @override
  String get paywallPerkManyTrailsTitle => 'Trilhas ilimitadas';

  @override
  String get paywallPerkPanoramaBody =>
      'Os pontos altos de cada livro, guiados cena a cena. A Bíblia capítulo a capítulo continua grátis.';

  @override
  String get paywallPerkPanoramaTitle => 'Panorama da Bíblia';

  @override
  String get paywallPerkPlansBody =>
      'Os Evangelhos em 30 dias, o Novo Testamento em 90 e outros caminhos.';

  @override
  String get paywallPerkPlansTitle => 'Planos de leitura';

  @override
  String get paywallPerkPostcardsBody =>
      'Compartilhe a revelação do postal em vídeo, pronta para o status e os stories.';

  @override
  String get paywallPerkPostcardsTitle => 'Postal animado';

  @override
  String get paywallPerkRecognitionBody =>
      'Veja quem reconheceu a sua jornada e as suas medalhas.';

  @override
  String get paywallPerkRecognitionTitle => 'Quem reconheceu sua jornada';

  @override
  String get paywallPerkReinforceBody =>
      'Você vê onde tropeça. Depois, um treino na medida para você.';

  @override
  String get paywallPerkReinforceTitle => 'Treino do que você mais erra';

  @override
  String get paywallPerkSeasonBody =>
      'O Advento, o Natal, a Páscoa e as próximas estações quando chegarem: uma cena por dia e a revisão de cada semana.';

  @override
  String get paywallPerkSeasonTitle => 'Estações completas';

  @override
  String get paywallPerkThemesBody =>
      'Vida Cristã, Teologia, Oração, Família, História da Igreja e mais, inteiras desde a 1ª cena.';

  @override
  String get paywallPerkThemesTitle => 'Todas as trilhas de tema';

  @override
  String get paywallPerkYearReviewBody =>
      'A retrospectiva é de todos. No Peregrino+, ela vira um vídeo para compartilhar.';

  @override
  String get paywallPerkYearReviewTitle => 'Seu ano em vídeo';

  @override
  String get paywallPerksHeader => 'O que vem no Peregrino+';

  @override
  String get paywallPitch =>
      'Seu apoio mantém o Stway grátis para quem não pode pagar.\nE você ainda ganha os benefícios abaixo.';

  @override
  String get paywallPlanAnnual => 'Anual';

  @override
  String get paywallPlanCouple => 'Casal';

  @override
  String paywallPlanFamilyOf(int count) {
    return 'Família · $count pessoas';
  }

  @override
  String get paywallPlanFounder => 'Pioneiro';

  @override
  String get paywallPlanLifetime => 'Vitalício';

  @override
  String get paywallPlanMonthly => 'Mensal';

  @override
  String paywallPriceAnnual(String price) {
    return '$price por ano';
  }

  @override
  String paywallPriceLifetime(String price) {
    return '$price pagamento único';
  }

  @override
  String paywallPriceMonthly(String price) {
    return '$price por mês';
  }

  @override
  String paywallPriceMonths(int months, String price) {
    return '$price por $months meses';
  }

  @override
  String paywallPricePerMonthShort(String price) {
    return '$price/mês';
  }

  @override
  String paywallPricePerYearShort(String price) {
    return '$price/ano';
  }

  @override
  String paywallPriceWeekly(String price) {
    return '$price por semana';
  }

  @override
  String paywallPromoSubscribeNote(String date) {
    return 'Você pode assinar desde já: o plano começa hoje, pelas regras da loja, sem esperar $date.';
  }

  @override
  String get paywallPurchaseAlreadyOwned =>
      'Esta conta da loja já tem o Peregrino+. Toque em Restaurar compra.';

  @override
  String get paywallPurchaseFailed => 'Não foi possível concluir a compra.';

  @override
  String get paywallPurchaseNoAccess =>
      'A compra foi feita, mas o Peregrino+ não veio para esta conta. Toque em Restaurar compra.';

  @override
  String get paywallPurchasePending =>
      'Pagamento em processamento. O Peregrino+ abre assim que a loja confirmar.';

  @override
  String paywallRenewsOn(String date) {
    return 'Renova em $date.';
  }

  @override
  String get paywallRestore => 'Restaurar compra';

  @override
  String get paywallRestoreDone =>
      'Assinatura restaurada. Que bom ter você de volta!';

  @override
  String get paywallRestoreFailed => 'Não foi possível restaurar a compra.';

  @override
  String get paywallRestoreNone =>
      'Nenhuma assinatura ativa nesta conta da loja.';

  @override
  String paywallSave(int percent) {
    return 'Economize $percent%';
  }

  @override
  String get paywallSeeAllPerks => 'Ver todos os benefícios';

  @override
  String get paywallSeeFewerPerks => 'Ver menos';

  @override
  String paywallStartTrial(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Começar $count dias grátis',
      one: 'Começar 1 dia grátis',
    );
    return '$_temp0';
  }

  @override
  String get paywallSubscribe => 'Assinar';

  @override
  String get paywallThanks => 'Obrigado por apoiar o Stway.';

  @override
  String paywallTimelineChargeBody(String price) {
    return 'Começa a cobrança: $price. Cancele antes e não paga nada.';
  }

  @override
  String paywallTimelineDay(int day, String date) {
    return 'Dia $day · $date';
  }

  @override
  String get paywallTimelineReminderBody =>
      'Avisamos que o teste está acabando.';

  @override
  String paywallTimelineTitle(int days) {
    return 'Como funciona o teste de $days dias grátis';
  }

  @override
  String get paywallTimelineToday => 'Hoje';

  @override
  String get paywallTimelineTodayBody =>
      'Tudo do Peregrino+ liberado, sem pagar nada.';

  @override
  String get paywallTitheBody =>
      'da receita líquida do Peregrino+ vai para missões e tradução da Bíblia.';

  @override
  String get paywallTitheField =>
      'Sua assinatura sustenta o campo missionário.';

  @override
  String get paywallTitheLink => 'Ver o manifesto';

  @override
  String get paywallTitheTitle => 'O dízimo do Stway';

  @override
  String get paywallTitle => 'Peregrino+';

  @override
  String paywallTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias grátis',
      one: '1 dia grátis',
    );
    return '$_temp0';
  }

  @override
  String paywallTrialUntil(String date) {
    return 'Teste grátis até $date. Depois, renova sozinho.';
  }

  @override
  String get paywallUnavailable =>
      'Assinatura ainda não disponível nesta versão.';

  @override
  String get paywallWelcomeBody =>
      'Seu apoio mantém o Stway grátis para quem não pode pagar.';

  @override
  String get paywallWelcomeTitle => 'Você é Peregrino+!';

  @override
  String get paywallYourPlan => 'Seu plano';

  @override
  String get pilgrimAccuracyForming => 'Ainda em formação';

  @override
  String get pilgrimAccuracyGood => 'Boa compreensão nas cenas';

  @override
  String get pilgrimAccuracySharp => 'Leitura afiada das Escrituras';

  @override
  String get pilgrimAccuracySteady => 'Caminhando com firmeza';

  @override
  String get pilgrimAccuracyTitle => 'Acertos';

  @override
  String get pilgrimBadge => 'Peregrino';

  @override
  String pilgrimBooksDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concluídos',
      one: '1 concluído',
    );
    return '$_temp0';
  }

  @override
  String pilgrimChaptersBooks(int chapters, int books) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters capítulos',
      one: '1 capítulo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      books,
      locale: localeName,
      other: '$books livros',
      one: '1 livro',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String pilgrimChaptersWordMedal(int chapters) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters capítulos',
      one: '1 capítulo',
    );
    return '$_temp0 · medalha Palavra';
  }

  @override
  String get pilgrimCollections => 'Cofre';

  @override
  String pilgrimCompletedOn(String date) {
    return 'Concluída em $date';
  }

  @override
  String pilgrimCorrectOf(int correct, int total) {
    return '$correct de $total';
  }

  @override
  String get pilgrimCorrectOnJourney => 'perguntas certas na jornada';

  @override
  String pilgrimCorrectRatio(int correct, int total) {
    return '$correct/$total certas';
  }

  @override
  String get pilgrimFallbackName => 'Peregrino';

  @override
  String pilgrimLastSeen(String when) {
    return 'Visto por último · $when';
  }

  @override
  String get pilgrimLastStudyDay => 'Última vez no caminho';

  @override
  String get pilgrimLedOverall => 'Já liderou o ranking geral';

  @override
  String pilgrimMoreBooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count livros',
      one: '+1 livro',
    );
    return '$_temp0';
  }

  @override
  String pilgrimMoreTrails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count trilhas',
      one: '+1 trilha',
    );
    return '$_temp0';
  }

  @override
  String get pilgrimNoReadingYet => 'Ainda sem leitura registrada';

  @override
  String get pilgrimNoTrailYet => 'Nenhuma trilha em andamento ainda.';

  @override
  String get pilgrimOnTheJourney => 'na jornada';

  @override
  String get pilgrimPrivacyBody =>
      'Toque no olho de cada card para escolher o que a caravana vê.';

  @override
  String get pilgrimPrivacyTitle => 'Privacidade do perfil';

  @override
  String get pilgrimPrivateBody =>
      'Escolheu não compartilhar detalhes com a caravana.';

  @override
  String get pilgrimPrivateTitle => 'Perfil privado';

  @override
  String pilgrimRank(int rank) {
    return '$rankº no ranking';
  }

  @override
  String get pilgrimRankLeader => 'Líder do ranking';

  @override
  String get pilgrimRankListed => 'No ranking';

  @override
  String get pilgrimRankPodium => 'No pódio';

  @override
  String get pilgrimRankRunnerUp => 'Vice-líder';

  @override
  String get pilgrimSceneFallback => 'Cena';

  @override
  String pilgrimScenesOf(int done, int total) {
    return '$done de $total cenas';
  }

  @override
  String get pilgrimScriptures => 'Escrituras';

  @override
  String get pilgrimSealsAndTrails => 'Selos e trilhas';

  @override
  String get pilgrimStatScenes => 'Cenas';

  @override
  String get pilgrimStatSteps => 'Passos';

  @override
  String get pilgrimStreak => 'Sequência';

  @override
  String get pilgrimStreakOngoing => 'Em andamento';

  @override
  String get pilgrimTrail => 'Trilha';

  @override
  String get pilgrimTrails => 'Trilhas';

  @override
  String pilgrimTrailsInProgress(int count) {
    return '$count em curso';
  }

  @override
  String get pilgrimYourTrail => 'Sua trilha';

  @override
  String get pilgrimYourTrails => 'Suas trilhas';

  @override
  String get pioneerBadge => 'Pioneiro';

  @override
  String get planAllRead => 'Tudo lido';

  @override
  String get planAlreadyRead => 'Já lidos';

  @override
  String get planAlreadyReadMark => 'Já li, marcar o dia';

  @override
  String get planAnswerCta => 'Responder';

  @override
  String get planAnswerDelete => 'Apagar';

  @override
  String get planAnswerDeleteBody => 'Ela some para todo o grupo.';

  @override
  String get planAnswerDeleteTitle => 'Apagar esta resposta?';

  @override
  String get planAnswerEmpty => 'Você abriu a roda. Agora é a vez do grupo.';

  @override
  String get planAnswerError => 'Não foi possível enviar. Tente de novo.';

  @override
  String get planAnswerHint =>
      'Toque e segure uma resposta para denunciar ou apagar.';

  @override
  String get planAnswerSaved => 'Resposta enviada.';

  @override
  String get planAnswerSend => 'Enviar';

  @override
  String get planAnswerSheetHint => 'Escreva em poucas linhas. Só o grupo vê.';

  @override
  String planAnswersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas já responderam.',
      one: '1 pessoa já respondeu.',
      zero: 'Ninguém respondeu ainda.',
    );
    return '$_temp0';
  }

  @override
  String get planAnswersLocked => 'Responda para ver o que o grupo escreveu.';

  @override
  String get planAnswersLockedPrivate =>
      'Sua resposta fica com você e o líder.';

  @override
  String get planAnswersNowOpen => 'Quem responder vê as respostas do grupo.';

  @override
  String get planAnswersNowPrivate => 'Agora só você vê as respostas.';

  @override
  String get planAnswersPrivateNote =>
      'Neste grupo, as respostas ficam com o líder.';

  @override
  String planApproxDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$count dias',
      one: '~1 dia',
    );
    return '$_temp0';
  }

  @override
  String planApproxHours(int hours) {
    return '~$hours h';
  }

  @override
  String planApproxMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String planApproxMinutesPerDay(String duration) {
    return '~$duration';
  }

  @override
  String planApproxMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$count meses',
      one: '~1 mês',
    );
    return '$_temp0';
  }

  @override
  String get planAtYourPace => 'No seu ritmo';

  @override
  String planAutoTitle(String what, int count) {
    return '$what em $count dias';
  }

  @override
  String get planBibleFinished => 'Você concluiu a Bíblia neste plano.';

  @override
  String get planCardDoneToday => 'Leitura de hoje feita';

  @override
  String get planCardIdle => 'Canônico ou cronológico, no seu tempo';

  @override
  String planCardToday(int minutes, String order) {
    return '$minutes min hoje · $order';
  }

  @override
  String planCatchUpHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias para recuperar',
      one: '1 dia para recuperar',
    );
    return '$_temp0';
  }

  @override
  String get planCatchUpTag => 'Recuperar';

  @override
  String planChain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Corrente de $count dias',
      one: 'Corrente de 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get planChainBody =>
      'Quando metade do grupo cumpre o dia na data, a corrente cresce.';

  @override
  String get planChainZero => 'Comece a corrente';

  @override
  String planChaptersReadOnDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos lidos',
      one: '1 capítulo lido',
      zero: 'Sem leitura neste dia',
    );
    return '$_temp0';
  }

  @override
  String planChaptersSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos pulados',
      one: '1 capítulo pulado',
    );
    return '$_temp0';
  }

  @override
  String get planCloseReveal => 'Fechar e revelar';

  @override
  String get planClosing => 'Fechando…';

  @override
  String get planClosingBannerTitle => 'O propósito do grupo foi fechado';

  @override
  String planCoverDay(int n, int total) {
    return 'Dia $n de $total';
  }

  @override
  String get planCoverNoneToday => 'Ninguém foi hoje ainda';

  @override
  String planCoverStarts(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Começa em $days dias',
      one: 'Começa amanhã',
      zero: 'Começa hoje',
    );
    return '$_temp0';
  }

  @override
  String planCoverToday(int done, int total) {
    return '$done de $total já foram hoje';
  }

  @override
  String planCoverTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count caminham juntos',
      one: '1 caminha aqui',
    );
    return '$_temp0';
  }

  @override
  String get planDailyReading => 'Leitura por dia';

  @override
  String planDateRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0 · $from a $to';
  }

  @override
  String get planDayAhead => 'Ainda vem';

  @override
  String planDayDate(int n, String date) {
    return 'Dia $n · $date';
  }

  @override
  String planDayDone(int n) {
    return 'Dia $n feito';
  }

  @override
  String planDayDoneToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leitura do dia concluída · $count capítulos',
      one: 'Leitura do dia concluída · 1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String get planDayEditNote => 'Recado de quem conduz (opcional)';

  @override
  String get planDayEditQuestion => 'Pergunta';

  @override
  String get planDayEmpty => 'Sem cena nem capítulo neste dia';

  @override
  String planDayNoteLine(String text) {
    return 'Recado: $text';
  }

  @override
  String planDayNumber(int day) {
    return 'Dia $day';
  }

  @override
  String planDayQuestionLine(String text) {
    return 'Pergunta: $text';
  }

  @override
  String get planDaysRead => 'Dias lidos';

  @override
  String get planDeadlineBody =>
      'Dividimos o que falta em porções iguais até o prazo — na ordem da Bíblia ou na ordem dos acontecimentos. Capítulos que você já leu são pulados.';

  @override
  String planDeadlineMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mês',
    );
    return '$_temp0';
  }

  @override
  String get planDeadlineQuestion => 'Em quanto tempo quer ler a Bíblia?';

  @override
  String planDeadlineYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anos',
      one: '1 ano',
    );
    return '$_temp0';
  }

  @override
  String planDeadlineYearsMonths(String years, String months) {
    return '$years e $months';
  }

  @override
  String get planDecreaseTime => 'Menos tempo';

  @override
  String get planDone => 'Feito';

  @override
  String planEditorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias com algo para fazer',
      one: '1 dia com algo para fazer',
      zero: 'Nenhum dia no período',
    );
    return '$_temp0';
  }

  @override
  String get planEditorDayOpen => 'Já abriu';

  @override
  String planEditorDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get planEditorDuration => 'Duração';

  @override
  String get planEditorDurationBody =>
      'Quantas semanas o grupo caminha junto. Você escolhe o dia de começar; o fim fecha a última semana.';

  @override
  String planEditorDurationSeason(String name) {
    return 'Segue as datas do $name: um dia do propósito para cada dia da estação.';
  }

  @override
  String planEditorDurationTrail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas',
      one: '1 cena',
    );
    return '$_temp0 da trilha $name, uma por dia. Dias de descanso não contam.';
  }

  @override
  String get planEditorEnd => 'Termina';

  @override
  String get planEditorHideDays => 'Esconder os dias';

  @override
  String get planEditorHowLong => 'Por quanto tempo';

  @override
  String planEditorNameDefault(int count) {
    return 'Propósito de $count dias';
  }

  @override
  String get planEditorNeedContent =>
      'Escolha a cena da trilha ou o capítulo da Bíblia para começar.';

  @override
  String get planEditorQuestion => 'Pergunta do dia';

  @override
  String planEditorReadingEnds(int n) {
    return 'O livro acaba no dia $n; depois, sem capítulo.';
  }

  @override
  String planEditorReadingPreview(String first, String last) {
    return 'Dia 1: $first · último dia: $last';
  }

  @override
  String get planEditorRename => 'Editar o nome';

  @override
  String get planEditorRestHint =>
      'Toque num dia para deixá-lo de descanso: nele não abre nada.';

  @override
  String get planEditorRestShort => 'Dias da semana com propósito';

  @override
  String get planEditorSave => 'Salvar';

  @override
  String get planEditorSaveError => 'Não foi possível salvar o propósito.';

  @override
  String get planEditorSaveNew => 'Começar o propósito';

  @override
  String get planEditorSaved => 'Propósito salvo. O grupo já vê.';

  @override
  String planEditorScenesAll(int count) {
    return 'Todas ($count)';
  }

  @override
  String planEditorShowDays(int count) {
    return 'Ver a pergunta de cada dia ($count)';
  }

  @override
  String get planEditorStart => 'Começa';

  @override
  String get planEditorTitleEdit => 'Editar propósito';

  @override
  String get planEditorTitleNew => 'Novo propósito';

  @override
  String planEditorWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String get planEditorWhatDaily => 'O que o grupo faz todo dia';

  @override
  String get planEmptyCta => 'Criar o propósito';

  @override
  String get planEmptyLabel => 'Propósito do grupo';

  @override
  String get planEmptyLeaderBody =>
      'Escolha a trilha, o livro e as datas. Todo dia o grupo recebe uma cena, um capítulo e uma pergunta.';

  @override
  String get planEmptyLeaderTitle => 'Qual será o propósito do grupo?';

  @override
  String planEmptyMemberBody(String leader) {
    return '$leader escolhe a trilha, o livro e as datas. Depois, o dia de cada um aparece aqui.';
  }

  @override
  String get planEmptyMemberTitle => 'O propósito ainda não começou';

  @override
  String get planEndBody =>
      'Os dias que faltam somem e o propósito termina hoje. O que o grupo já fez continua contado.';

  @override
  String get planEndConfirm => 'Encerrar';

  @override
  String get planEndConfirmAction => 'Encerrar';

  @override
  String get planEndConfirmBody =>
      'Seu progresso no plano será zerado. Os capítulos já marcados como lidos na Bíblia permanecem.';

  @override
  String get planEndConfirmTitle => 'Encerrar plano?';

  @override
  String get planEndCta => 'Encerrar plano';

  @override
  String get planEndTitle => 'Encerrar o propósito?';

  @override
  String get planEstimate => 'Estimativa';

  @override
  String get planFinished => 'Plano concluído';

  @override
  String planFirstDay(String items) {
    return 'No dia 1: $items';
  }

  @override
  String get planGoScene => 'Abrir a cena';

  @override
  String get planHearthEnds => 'Termina em';

  @override
  String planHearthEndsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Termina em $days dias',
      one: 'Termina amanhã',
      zero: 'Termina hoje',
    );
    return '$_temp0';
  }

  @override
  String get planHearthLabel => 'Quem caminha junto';

  @override
  String get planHearthStarts => 'Começa em';

  @override
  String get planIncreaseTime => 'Mais tempo';

  @override
  String get planInviteBody =>
      'Você escolhe quando começa e quando termina. Todo dia o grupo recebe algo para fazer junto: um capítulo, uma cena e uma pergunta.';

  @override
  String get planInviteTitle => 'Criar um propósito';

  @override
  String get planItemManual => 'Marcar o dia como feito';

  @override
  String get planItemManualBody =>
      'Hoje é só você e Deus. Marque quando terminar.';

  @override
  String get planItemQuestion => 'Pergunta do dia';

  @override
  String planItemRead(String ref) {
    return 'Ler $ref';
  }

  @override
  String planItemScene(String title) {
    return 'Cena: $title';
  }

  @override
  String get planJoin => 'Estou dentro';

  @override
  String get planJoined => 'Você está dentro';

  @override
  String planJoinedCount(int count, int total) {
    return '$count de $total estão dentro';
  }

  @override
  String planJoinedToast(String when) {
    return 'Você está dentro. O dia 1 abre $when.';
  }

  @override
  String planLabelDay(int n, int total) {
    return 'Propósito · Dia $n de $total';
  }

  @override
  String get planLabelEnded => 'Propósito encerrado';

  @override
  String planLabelStartsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Propósito · começa em $days dias',
      one: 'Propósito · começa amanhã',
      zero: 'Propósito · começa hoje',
    );
    return '$_temp0';
  }

  @override
  String get planLastDayDone => 'Era o último dia do propósito.';

  @override
  String get planLockedGuidedBody =>
      'Seus 3 dias grátis deste plano acabaram. Ele continua no Peregrino+; a Bíblia inteira segue grátis.';

  @override
  String get planMarkDayRead => 'Marcar leitura do dia';

  @override
  String get planMenuAnswersOpen => 'Abrir as respostas ao grupo';

  @override
  String get planMenuAnswersPrivate => 'Fechar as respostas (só o líder vê)';

  @override
  String get planMenuCreate => 'Criar propósito';

  @override
  String get planMenuEdit => 'Editar propósito';

  @override
  String get planMenuEnd => 'Encerrar o propósito';

  @override
  String planMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get planModeDaily => 'Tempo por dia';

  @override
  String get planModeDeadline => 'Prazo';

  @override
  String planNextOpens(int n, String when) {
    return 'O dia $n abre $when.';
  }

  @override
  String get planNextReading => 'Próxima leitura';

  @override
  String planNotStartedBody(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Começa em $days dias, $date.',
      one: 'Começa amanhã, $date.',
    );
    return '$_temp0 No primeiro dia, a cena e o capítulo do grupo aparecem aqui.';
  }

  @override
  String get planNotStartedTitle => 'O propósito ainda não começou';

  @override
  String get planOrderAlphabetical => 'Ordem alfabética';

  @override
  String get planOrderAlphabeticalShort => 'Alfabética';

  @override
  String get planOrderCanonical => 'Ordem da Bíblia';

  @override
  String get planOrderCanonicalShort => 'Canônica';

  @override
  String get planOrderChronological => 'Ordem cronológica';

  @override
  String get planOrderChronologicalShort => 'Cronológica';

  @override
  String get planPendingChapters => 'Capítulos pendentes';

  @override
  String planPerDay(int count) {
    return '$count por dia';
  }

  @override
  String get planPickReadingChapter => 'Capítulo';

  @override
  String get planPickReadingSave => 'Começar aqui';

  @override
  String get planPickReadingSubtitle =>
      'O grupo lê em sequência a partir daqui.';

  @override
  String get planPickReadingTitle => 'Livro e capítulo de partida';

  @override
  String get planPickSceneTitle => 'Cena de partida';

  @override
  String planPortionMeta(int minutes, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$minutes min · $count capítulos',
      one: '~$minutes min · 1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String planProgressBible(int percent) {
    return '$percent% da Bíblia lida';
  }

  @override
  String planProgressGuided(int percent) {
    return '$percent% do plano';
  }

  @override
  String planPulseDone(int done, int total, int n) {
    return '$done de $total já cumpriram o dia $n';
  }

  @override
  String planPulseNone(int n) {
    return 'Ninguém cumpriu o dia $n ainda. Seja o primeiro.';
  }

  @override
  String get planPulseTitle => 'Hoje no grupo';

  @override
  String planQ1(String ref) {
    return 'O que $ref mostra sobre quem Deus é?';
  }

  @override
  String planQ10(String ref) {
    return 'Que promessa ou aviso aparece em $ref?';
  }

  @override
  String planQ2(String ref) {
    return 'Qual frase de $ref ficou com você hoje?';
  }

  @override
  String planQ3(String ref) {
    return 'O que $ref pede de você nesta semana?';
  }

  @override
  String planQ4(String ref) {
    return 'Onde você se vê em $ref?';
  }

  @override
  String planQ5(String ref) {
    return 'O que surpreendeu você em $ref?';
  }

  @override
  String planQ6(String ref) {
    return 'Pelo que $ref faz você agradecer?';
  }

  @override
  String planQ7(String ref) {
    return 'Que pergunta você levaria ao grupo sobre $ref?';
  }

  @override
  String planQ8(String ref) {
    return 'Como $ref aponta para Jesus?';
  }

  @override
  String planQ9(String ref) {
    return 'O que você quer pedir a Deus depois de ler $ref?';
  }

  @override
  String planQuestionDayTitle(int n) {
    return 'Pergunta do dia $n';
  }

  @override
  String get planQuestionTodayTitle => 'Pergunta de hoje';

  @override
  String planReadChapter(String chapter) {
    return 'Ler $chapter';
  }

  @override
  String planReadingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de leitura',
      one: '1 dia de leitura',
    );
    return '$_temp0';
  }

  @override
  String get planRemaining => 'Restante';

  @override
  String get planReminderBody =>
      'Um aviso por dia, na hora que você escolher, até a leitura do dia.';

  @override
  String get planReminderHeader => 'Lembrete diário';

  @override
  String planReminderHour(String hour) {
    return '${hour}h';
  }

  @override
  String get planReminderOff => 'Desligado';

  @override
  String get planRestToday => 'Hoje é dia de descanso';

  @override
  String get planReveal => 'Ver a revelação';

  @override
  String get planRevealConstantBody => 'Cumpriu mais dias na data certa.';

  @override
  String planRevealEyebrow(String room) {
    return 'Propósito · $room';
  }

  @override
  String get planRevealFaithfulBody =>
      'Cumpriram todos os dias. Cada um ganha o selo.';

  @override
  String planRevealFaithfulCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas cumpriram todos os dias do propósito.',
      one: '1 pessoa cumpriu todos os dias do propósito.',
    );
    return '$_temp0';
  }

  @override
  String get planRevealFaithfulNone =>
      'Desta vez ninguém cumpriu todos os dias. O próximo propósito é uma nova chance.';

  @override
  String get planRevealFaithfulTitle => 'Constantes no propósito';

  @override
  String planRevealGroupLine(int pct) {
    return 'O grupo cumpriu $pct% dos dias do propósito.';
  }

  @override
  String get planRevealGroupPct =>
      'dos dias do propósito, o grupo cumpriu junto';

  @override
  String get planRevealYourSeal =>
      'Você ganhou o selo Constante. Ele fica ao lado do seu nome no grupo.';

  @override
  String planSeatAnswerDay(int n) {
    return 'Dia $n';
  }

  @override
  String planSeatAnswersHidden(String name) {
    return 'Responda os mesmos dias para ver o que $name escreveu.';
  }

  @override
  String get planSeatAnswersLabel => 'Respostas';

  @override
  String get planSeatDays => 'Dias do propósito';

  @override
  String get planSeatIn => 'Dentro';

  @override
  String get planSeatLabel => 'Propósito';

  @override
  String get planSeatNotIn => 'Ainda não';

  @override
  String get planSectionDeadline => 'Terminar em';

  @override
  String get planSectionOrder => 'Ordem';

  @override
  String get planSectionTime => 'Tempo disponível';

  @override
  String get planSetupBody =>
      'Montamos a porção diária para caber nesse tempo — na ordem da Bíblia ou na ordem dos acontecimentos. Capítulos que você já leu são pulados.';

  @override
  String get planSetupQuestion => 'Quanto tempo você tem por dia?';

  @override
  String planSkippedChaptersToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos já lidos foram pulados',
      one: '1 capítulo já lido foi pulado',
    );
    return '$_temp0';
  }

  @override
  String planSourceChangedFollows(String name, int now) {
    return '$name: $now dias. A duração e as perguntas seguem a escolha nova.';
  }

  @override
  String planSourceChangedLonger(String name, int now, int before) {
    return '$name é maior que a escolha anterior: $now dias em vez de $before. A duração e as perguntas seguem a escolha nova.';
  }

  @override
  String planSourceChangedSame(String name, int now) {
    return '$name tem a mesma duração da escolha anterior: $now dias. As perguntas seguem a escolha nova.';
  }

  @override
  String planSourceChangedShorter(String name, int now, int before) {
    return '$name é menor que a escolha anterior: $now dias em vez de $before. A duração e as perguntas seguem a escolha nova.';
  }

  @override
  String get planSourceFromTomorrow =>
      'O propósito já começou: a troca vale a partir de amanhã.';

  @override
  String get planSourcePick => 'Escolher';

  @override
  String get planSourceQuestionBody =>
      'Todo dia o grupo responde uma pergunta, tirada da cena do dia ou, sem cena, do capítulo. Escolha para ver cada dia e trocar a que quiser.';

  @override
  String get planSourceQuestionNone =>
      'Escolha a cena ou o capítulo: a pergunta sai deles.';

  @override
  String get planSourceQuestionOff =>
      'Desligada: o grupo faz a cena e lê o capítulo, sem pergunta para responder.';

  @override
  String get planSourceReading => 'Capítulo da Bíblia';

  @override
  String get planSourceReadingEmpty =>
      'O grupo ainda não tem leitura. Escolha um livro e o capítulo de partida.';

  @override
  String planSourceReadingFrom(String book, int from) {
    return '$book, a partir do capítulo $from';
  }

  @override
  String get planSourceReadingScenes =>
      'Segue as cenas: cada dia traz o capítulo da passagem da cena do dia.';

  @override
  String get planSourceRemove => 'Tirar';

  @override
  String planSourceRestart(String date) {
    return 'O propósito recomeça no dia 1, em $date. Quem já entrou continua dentro.';
  }

  @override
  String get planSourceScene => 'Cena da trilha';

  @override
  String planSourceSceneCount(int scenes, int days) {
    return 'Uma cena por dia: $scenes de $days dias têm cena.';
  }

  @override
  String get planSourceSceneEmpty =>
      'O grupo ainda não tem cena marcada. Escolha a cena de partida da trilha.';

  @override
  String planSourceSceneFrom(String trail, String title) {
    return '$trail · a partir de “$title”';
  }

  @override
  String planSourceSeason(String name) {
    return '$name · cada dia traz a cena do dia da estação, na mesma data.';
  }

  @override
  String get planStartAnother => 'Começar outro propósito';

  @override
  String planStartCta(String duration) {
    return 'Começar plano · $duration/dia';
  }

  @override
  String get planStepRead => 'Leitura';

  @override
  String get planStepScene => 'Cena';

  @override
  String planStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias seguidos',
      one: '1 dia seguido',
      zero: 'Comece a sequência hoje',
    );
    return '$_temp0';
  }

  @override
  String get planSuggestGeneral => 'Geral';

  @override
  String get planSuggestLife => 'Para a vida';

  @override
  String get planSuggestText => 'Sobre o texto';

  @override
  String get planSuggestTitle => 'Sugestões';

  @override
  String get planSwitchBody =>
      'O plano atual será encerrado. Os capítulos já lidos continuam marcados na Bíblia.';

  @override
  String get planSwitchTitle => 'Trocar de plano?';

  @override
  String get planThisWeek => 'Esta semana';

  @override
  String get planTimePerDay => 'Tempo por dia';

  @override
  String get planTitle => 'Plano de leitura';

  @override
  String get planTodayDoneBody =>
      'Porção de hoje concluída. Volte amanhã — ou continue explorando a Bíblia livremente.';

  @override
  String get planTomorrow => 'amanhã';

  @override
  String get planWaitReveal => 'Quem conduz vai revelar como o grupo foi.';

  @override
  String planYouDid(int done, int total) {
    return 'Você cumpriu $done de $total dias';
  }

  @override
  String get planYourTurn => 'Sua vez';

  @override
  String get planYourTurnHint => 'Toque e escreva a sua.';

  @override
  String get plansChooseNext => 'Escolher o próximo plano';

  @override
  String get plansContinueWithPlus => 'Continuar com o Peregrino+';

  @override
  String plansDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String plansFinishDaily(String date) {
    return 'Lendo todo dia, termina em $date';
  }

  @override
  String plansFinishPace(String date, int days) {
    return 'No seu ritmo (${days}x por semana), termina perto de $date';
  }

  @override
  String plansFreeDaysShort(int days) {
    return '$days dias grátis';
  }

  @override
  String get plansGuidedFreeShort =>
      'Guiados: 3 dias grátis, depois Peregrino+';

  @override
  String get plansIntroBody =>
      'Escolha o motivo abaixo. O plano vem pronto: um pouco por dia, do começo ao fim.';

  @override
  String plansIntroDays(int min, int max) {
    return 'De $min a $max dias';
  }

  @override
  String get plansIntroTitle => 'Por que você quer ler?';

  @override
  String get plansInviteCta => 'Convidar para este plano';

  @override
  String get plansInviteSubject => 'Lê comigo?';

  @override
  String plansInviteText(String plan, String link) {
    return 'Comecei «$plan» no Stway, um pouco por dia. Lê comigo? Cada um no seu celular, e a gente conversa sobre o que leu: $link';
  }

  @override
  String get plansMapCaption => 'Cada capítulo lido no app, em plano ou não';

  @override
  String plansMapCount(int read, int total) {
    return '$read de $total capítulos lidos';
  }

  @override
  String get plansMapEmpty => 'Leia um capítulo e ele acende aqui.';

  @override
  String get plansMapTitle => 'Sua Bíblia';

  @override
  String plansMotiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planos',
      one: '1 plano',
    );
    return '$_temp0';
  }

  @override
  String plansMotivePlansLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planos para isso',
      one: '1 plano para isso',
    );
    return '$_temp0';
  }

  @override
  String plansNextMilestone(int left, String book) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Faltam $left capítulos para terminar $book',
      one: 'Falta 1 capítulo para terminar $book',
    );
    return '$_temp0';
  }

  @override
  String get plansOpenPlan => 'Abrir o plano';

  @override
  String get plansOtherWhyTitle => 'Ler por outro porquê';

  @override
  String plansPercentDone(int percent) {
    return '$percent% feito';
  }

  @override
  String get plansPreviewFirstDays => 'Primeiros dias';

  @override
  String get plansPreviewLengthTitle => 'Duração';

  @override
  String plansPreviewReplaces(String plan) {
    return 'Começar este plano encerra «$plan». O que você já leu continua contando.';
  }

  @override
  String plansPreviewRhythm(int goal) {
    return 'Ler $goal dias por semana já é um bom ritmo. Sem atraso: o dia só avança quando você lê.';
  }

  @override
  String plansPreviewRhythmDetail(int goal) {
    return '$goal dias por semana';
  }

  @override
  String get plansPreviewRhythmTitle => 'Seu ritmo';

  @override
  String plansRangeShort(int min, int max) {
    return '$min a $max';
  }

  @override
  String get plansResumeCta => 'Retomar plano';

  @override
  String get plansShareAchievement => 'Compartilhar';

  @override
  String plansShareCardBibleTitle(int percent) {
    return '$percent% da Bíblia lida';
  }

  @override
  String get plansShareCardEyebrowBible => 'Minha Bíblia';

  @override
  String get plansShareCardEyebrowPlan => 'Meu plano de leitura';

  @override
  String plansShareCardMapLine(int read, int total) {
    return '$read de $total capítulos';
  }

  @override
  String plansShareCardWhy(String why) {
    return 'Por quê: $why';
  }

  @override
  String get plansShareCta => 'Compartilhar meu progresso';

  @override
  String plansShareTextBible(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Já li $count capítulos da Bíblia no Stway.',
      one: 'Já li 1 capítulo da Bíblia no Stway.',
    );
    return '$_temp0';
  }

  @override
  String plansShareTextPlan(String plan) {
    return 'Estou lendo «$plan» no Stway.';
  }

  @override
  String get plansStartCta => 'Começar plano';

  @override
  String get plansStatusActive => 'Em andamento';

  @override
  String get plansStatusDone => 'Concluído';

  @override
  String plansStatusResume(int day) {
    return 'Retomar no dia $day';
  }

  @override
  String get plansTileEndTitle => 'Com fim';

  @override
  String get plansTileFreeBadge => 'Grátis';

  @override
  String plansTileFreeDetail(int days) {
    return '$days dias grátis em cada plano guiado';
  }

  @override
  String get plansTileFreeTitle => 'Para provar';

  @override
  String plansTileMinutesDetail(int min, int max) {
    return '$min a $max min de leitura';
  }

  @override
  String get plansTileMinutesTitle => 'Por dia';

  @override
  String get plansTilePlusBadge => 'Peregrino+';

  @override
  String get plansTileWhyDetail => 'No topo da leitura, todo dia';

  @override
  String get plansTileWhyTitle => 'Seu porquê';

  @override
  String get plansTogetherBody =>
      'Quem lê com alguém volta mais. Chame uma pessoa para o mesmo plano: cada um no seu celular, e vocês conversam sobre o que leram.';

  @override
  String get plansTogetherBodyNoPlan =>
      'Mostre quanto da Bíblia você já leu e chame alguém para ler também.';

  @override
  String get plansTogetherTitle => 'Ler junto';

  @override
  String get plansWholeBibleMeta => 'Você escolhe os minutos por dia';

  @override
  String get plansWholeBibleSubtitle =>
      'Canônica ou cronológica, no tempo que você tem';

  @override
  String get plansWholeBibleTitle => 'Bíblia inteira';

  @override
  String get plansWhyAskBody => 'Um porquê ajuda a voltar nos dias difíceis.';

  @override
  String get plansWhyAskTitle => 'Por que você quer ler?';

  @override
  String get plansWhyEyebrow => 'Seu porquê';

  @override
  String get plansWhyOwnHint => 'Ex.: quero ler com minha filha';

  @override
  String get plansWhyOwnLabel => 'Com suas palavras (opcional)';

  @override
  String get plansWhySave => 'Guardar';

  @override
  String get plansWhySheetBody => 'Ele fica no topo do plano, todo dia.';

  @override
  String get plansWhySheetTitle => 'Seu porquê';

  @override
  String get plusBillingHomeAction => 'Ver meu plano';

  @override
  String get plusBillingHomeBody =>
      'A loja não conseguiu cobrar. Atualize o pagamento para não perder o acesso quando o plano vencer.';

  @override
  String get plusBillingHomeTitle => 'Problema no pagamento do Peregrino+';

  @override
  String get plusCodeAlready => 'Você já ganhou nesta ação.';

  @override
  String get plusCodeCancelled => 'Este código não vale mais.';

  @override
  String get plusCodeCta => 'Usar código';

  @override
  String get plusCodeDoneBody =>
      'É um presente: não pede cartão e não renova sozinho.';

  @override
  String get plusCodeDoneTitle => 'Peregrino+ liberado';

  @override
  String plusCodeDoneTitleUntil(String date) {
    return 'Peregrino+ liberado até $date';
  }

  @override
  String get plusCodeExpired => 'Este código venceu.';

  @override
  String plusCodeExpiredOn(String date) {
    return 'Este código venceu em $date.';
  }

  @override
  String get plusCodeFailed =>
      'Não foi possível liberar agora. Tente de novo com o mesmo código.';

  @override
  String get plusCodeHasPlus =>
      'Você já tem o Peregrino+. O código continua valendo para outra pessoa.';

  @override
  String get plusCodeInvalid => 'Código não encontrado. Confira as letras.';

  @override
  String get plusCodeNeedsAccount => 'Entre na sua conta para usar o código.';

  @override
  String get plusCodeProfileCaption => 'Passe de trilha ou Peregrino+';

  @override
  String get plusCodeSheetSubtitle =>
      'Cole a mensagem que você recebeu ou digite o código.';

  @override
  String get plusCodeTooMany =>
      'Muitas tentativas. Espere uma hora e tente de novo.';

  @override
  String get plusCodeUsed => 'Este código já foi usado.';

  @override
  String get plusEndedHomeBody =>
      'Suas revisões, planos guiados, o Panorama e as trilhas da estação estão esperando. A Bíblia inteira, capítulo a capítulo, continua grátis, como sempre.';

  @override
  String get plusEndedHomeTitle => 'Seu Peregrino+ acabou';

  @override
  String get plusGraceHomeBody =>
      'Você ainda tem alguns dias de acesso enquanto a loja confirma. Abra para conferir seu plano.';

  @override
  String get plusGraceHomeTitle => 'Seu Peregrino+ venceu há pouco';

  @override
  String get plusLockedSheetBody =>
      'Esta trilha faz parte do Peregrino+. A Bíblia inteira, capítulo a capítulo, e as portas de entrada continuam grátis — uma trilha por vez.';

  @override
  String get plusLockedSheetCta => 'Conhecer o Peregrino+';

  @override
  String get plusNoticeContinue => 'Continuar com o Peregrino+';

  @override
  String plusNoticeEndedBody(String date) {
    return 'O lançamento terminou em $date. Obrigado por caminhar com a gente desde o começo.';
  }

  @override
  String get plusNoticeEndedTitle => 'O Peregrino+ grátis acabou';

  @override
  String plusNoticeEndingBody(String date) {
    return 'Ele vai até $date. Depois, você escolhe se quer continuar.';
  }

  @override
  String get plusNoticeEndingTitle => 'Seu Peregrino+ grátis está acabando';

  @override
  String get plusNoticeFreeBible => 'A Bíblia, livro a livro';

  @override
  String get plusNoticeFreeHeader => 'Continua grátis, sempre';

  @override
  String get plusNoticeFreeLearning =>
      'Revisão da semana, erros explicados e a evolução da sua leitura';

  @override
  String get plusNoticeFreeScenes =>
      'Uma trilha por vez, nos 3 modos — e as portas de entrada';

  @override
  String get plusNoticeFreeSocial => 'Caravana e companhia';

  @override
  String get plusNoticeFreeSocialCaravan => 'Caravana';

  @override
  String get plusNoticeFreeStreak => 'Sua sequência diária e os lembretes';

  @override
  String get plusNoticeLockedHeader => 'Só no Peregrino+';

  @override
  String plusNoticeLockedHeaderSoon(String date) {
    return 'A partir de $date, só no Peregrino+';
  }

  @override
  String plusOfferDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias',
      one: 'Falta 1 dia',
    );
    return '$_temp0';
  }

  @override
  String plusOfferFromPrice(String price) {
    return 'Depois, a partir de $price/mês. Cancele quando quiser.';
  }

  @override
  String get plusOfferScenesBody =>
      'Você está criando um hábito. O Peregrino+ ajuda a não parar e mantém o Stway grátis para quem não pode pagar.';

  @override
  String plusOfferScenesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas concluídas',
      one: '1 cena concluída',
    );
    return '$_temp0';
  }

  @override
  String plusOfferTryFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Testar $count dias grátis',
      one: 'Testar 1 dia grátis',
    );
    return '$_temp0';
  }

  @override
  String get plusOfferWinbackBody =>
      'Seu Peregrino+ acabou, mas suas revisões, planos e as trilhas da estação continuam aqui. Voltar é um toque — e mantém o Stway grátis para quem não pode pagar.';

  @override
  String get plusOfferWinbackTitle => 'Seu Peregrino+ sente sua falta';

  @override
  String get plusPerksHeader => 'Com o Peregrino+';

  @override
  String plusPerksMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'E mais $count benefícios',
      one: 'E mais 1 benefício',
    );
    return '$_temp0';
  }

  @override
  String get portraitAvatar => 'Avatar';

  @override
  String get portraitAvatarHint => 'Um peregrino ilustrado';

  @override
  String get portraitEyebrow => 'Retrato';

  @override
  String get portraitLetter => 'Letra';

  @override
  String get portraitLetterHint => 'As iniciais do nome';

  @override
  String get portraitNoPhoto => 'Sem foto nesta conta';

  @override
  String get portraitPhoto => 'Foto';

  @override
  String get portraitPhotoHint => 'A foto da sua conta';

  @override
  String get portraitTitle => 'Como você aparece no perfil';

  @override
  String get postcardEyebrow => 'Novo postal';

  @override
  String get postcardRedo => 'Refazer a cena';

  @override
  String get postcardReveal => 'Revelar o postal';

  @override
  String get postcardSavedNew => 'Novo postal guardado';

  @override
  String postcardShareChip(int index, int total, String trail) {
    return 'Postal $index de $total · $trail';
  }

  @override
  String postcardShareFrom(String name) {
    return 'De: $name';
  }

  @override
  String get postcardShareImage => 'Imagem';

  @override
  String get postcardShareRendering => 'Preparando o vídeo…';

  @override
  String get postcardShareSheetTitle => 'Como quer enviar o postal?';

  @override
  String get postcardShareTagline => 'Um postal da minha caminhada';

  @override
  String postcardShareText(String insight, String ref) {
    return '$insight\n$ref\n\nUm postal da minha caminhada no Stway.';
  }

  @override
  String get postcardShareTo => 'Para: você';

  @override
  String get postcardShareVideo => 'Postal animado';

  @override
  String get postcardShareVideoFailed =>
      'Não foi possível gerar o vídeo. Enviei a imagem.';

  @override
  String get postcardShareVideoPlus => 'Peregrino+';

  @override
  String get postcardTapHint => 'Toque no postal para revelar';

  @override
  String get postcardYouWereHere => 'Você esteve aqui';

  @override
  String postcardsCount(int done, int total) {
    return '$done de $total';
  }

  @override
  String get postcardsEmptyBody => 'Conclua uma cena para revelar o primeiro.';

  @override
  String get postcardsEmptyTitle => 'Seus postais ficam aqui';

  @override
  String get postcardsTitle => 'Postais';

  @override
  String get practiceEmptyBody =>
      'Continue as cenas. Quando errar, a pergunta volta aqui.';

  @override
  String get practiceEmptyTitle => 'Nenhum erro guardado ainda';

  @override
  String get practiceIntro =>
      'Volte às perguntas em que você errou. Cada acerto limpa a pergunta da fila.';

  @override
  String get practiceSubtitle => 'Reforce as passagens';

  @override
  String get practiceTitle => 'Revisar erros';

  @override
  String get profileAccuracyBody =>
      'Respostas certas de primeira, por modo e por gesto.';

  @override
  String get profileAccuracyEmpty =>
      'Responda algumas cenas para ver aqui seu acerto por modo e por gesto.';

  @override
  String profileAccuracyFewGestures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Com $count respostas em pelo menos dois gestos, aparecem o ponto forte e o que reforçar.',
      one:
          'Com 1 resposta em pelo menos dois gestos, aparecem o ponto forte e o que reforçar.',
    );
    return '$_temp0';
  }

  @override
  String profileAccuracyLine(int percent, int correct, int total) {
    return '$percent% · $correct de $total';
  }

  @override
  String get profileAccuracyNoAnswers => 'Sem respostas ainda';

  @override
  String get profileAccuracyStrongest => 'Ponto forte';

  @override
  String get profileAccuracyToStrengthen => 'A reforçar';

  @override
  String profileBestStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Melhor sequência: $count dias',
      one: 'Melhor sequência: 1 dia',
    );
    return '$_temp0';
  }

  @override
  String profileBooksFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'livros concluídos',
      one: 'livro concluído',
    );
    return '$_temp0';
  }

  @override
  String get profileCoverBody =>
      'Escolha a pintura de uma cena que você já fez. Quem abrir seu perfil vê esta capa.';

  @override
  String get profileCoverChange => 'Trocar capa';

  @override
  String get profileCoverEmpty =>
      'Faça sua primeira cena para ganhar uma pintura de capa.';

  @override
  String get profileCoverLatest => 'Mais recente';

  @override
  String get profileCoverTitle => 'Capa do perfil';

  @override
  String profileDaysOnTop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias no topo',
      one: '1 dia no topo',
    );
    return '$_temp0';
  }

  @override
  String get profileDaysPerWeek => 'dias por semana';

  @override
  String get profileGroupSealsBody =>
      'Ganhos nos fechamentos do seu grupo, nas semanas em que você fez tudo o que o líder marcou.';

  @override
  String profileGrowthSteady(String mode, int pct) {
    return 'Sua leitura está firme: $pct% de acerto em $mode.';
  }

  @override
  String profileGrowthUp(String mode, int from, int to) {
    return 'Sua leitura cresceu: em $mode, você acertava $from% e agora acerta $to%.';
  }

  @override
  String get profileGrowthWaiting =>
      'Continue caminhando: em algumas semanas, aqui aparece como a sua leitura cresceu.';

  @override
  String get profileInTheWord => 'Na Palavra';

  @override
  String get profileInTheWordWhisper =>
      'Versos que você guarda, anota e os que já saíram daqui.';

  @override
  String get profileLampHelp =>
      'Cada lamparina é uma semana: o azeite sobe a cada dia caminhado e a chama cresce.';

  @override
  String get profileLastThreeMonths => 'Últimos 3 meses';

  @override
  String profileMonthRank(int rank) {
    return '$rankº no ranking do mês';
  }

  @override
  String profileMonthWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias no mês',
      one: '1 dia no mês',
      zero: 'Nenhum dia no mês',
    );
    return '$_temp0';
  }

  @override
  String profileNearAlbum(String trail) {
    return 'Álbum $trail';
  }

  @override
  String profileNearAlbumLine(int done, int total, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'faltam $left',
      one: 'falta 1',
    );
    return '$done de $total postais · $_temp0';
  }

  @override
  String profileNearSeal(String name) {
    return 'Selo de $name';
  }

  @override
  String profileNearSealLine(String trail) {
    return 'Na próxima cena de $trail';
  }

  @override
  String get profileNearTitle => 'Quase lá';

  @override
  String get profileNotes => 'Anotações';

  @override
  String get profileNotesAll => 'Todas';

  @override
  String get profileNumbersPrivacyLabel =>
      'Seu placar (posição, dias no topo e acerto)';

  @override
  String profileOfSevenDays(int count) {
    return '$count de 7 dias';
  }

  @override
  String get profileOpenBible => 'Abrir a Bíblia';

  @override
  String profileOpenRef(String ref) {
    return 'Abrir $ref';
  }

  @override
  String get profilePlusGestureNudge =>
      'Ponto forte, o que reforçar e o treino na medida são do Peregrino+.';

  @override
  String get profilePlusGestureNudgeCta => 'Conhecer';

  @override
  String profilePrivacyHiddenSemantics(String label) {
    return '$label oculto da caravana';
  }

  @override
  String profilePrivacyHiddenToast(String label) {
    return '$label fica só com você.';
  }

  @override
  String profilePrivacyShownSemantics(String label) {
    return '$label visível para a caravana';
  }

  @override
  String profilePrivacyShownToast(String label) {
    return '$label aparece no seu perfil na caravana.';
  }

  @override
  String get profileSavedVerses => 'Guardados';

  @override
  String get profileSavedVersesEmpty =>
      'Na leitura, toque num versículo e escolha Guardar para voltar a ele depois.';

  @override
  String get profileSectionAccuracy => 'Taxa de acertos';

  @override
  String get profileSectionAccuracyHint => 'Percentual de acertos nas cenas';

  @override
  String get profileSectionBibleHint => 'Livros e capítulos lidos';

  @override
  String get profileSectionDaysOnTop => 'Dias no topo';

  @override
  String get profileSectionDaysOnTopHint =>
      'Quantos dias ficou em 1º no ranking geral';

  @override
  String get profileSectionGroupSeals => 'Selos de grupo';

  @override
  String get profileSectionGroupSealsHint =>
      'Selos \"Constante na semana\" dos grupos';

  @override
  String get profileSectionLastScene => 'Última cena';

  @override
  String get profileSectionLastSceneHint => 'Nome da última cena concluída';

  @override
  String get profileSectionMedals => 'Medalhas';

  @override
  String get profileSectionMedalsHint => 'Medalhas da jornada';

  @override
  String get profileSectionPresence => 'Presença';

  @override
  String get profileSectionPresenceHint =>
      'Semana, sequência e marcos, de Semente a Fruto';

  @override
  String get profileSectionRanking => 'Ranking e passos';

  @override
  String get profileSectionRankingHint => 'Posição e passos totais';

  @override
  String get profileSectionStudyHint =>
      'Acerto por profundidade, semanas e gestos';

  @override
  String get profileSectionTrailsHint =>
      'Progresso nas trilhas e selos adquiridos';

  @override
  String get profileSectionWordHint =>
      'Quantos favoritos e anotações (o texto fica só com você)';

  @override
  String get profileSharedVerses => 'Enviados';

  @override
  String get profileSharedVersesEmpty =>
      'Versículos que você compartilhar aparecem aqui — só a referência.';

  @override
  String profileSince(String month, int year) {
    return 'Peregrino desde $month de $year';
  }

  @override
  String get profileStatStreak => 'Dias seguidos';

  @override
  String profileStreakGoalDone(int goal) {
    return 'Compromisso de $goal dias cumprido. Siga firme.';
  }

  @override
  String profileStreakOf(int streak, int goal) {
    return 'Sequência de $streak de $goal dias';
  }

  @override
  String profileStreakOfGoal(int goal) {
    return 'de $goal';
  }

  @override
  String profileStreakRemaining(int left, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Faltam $left dias para cumprir o compromisso de $goal dias.',
      one: 'Falta 1 dia para cumprir o compromisso de $goal dias.',
    );
    return '$_temp0';
  }

  @override
  String get profileStreakStart => 'Uma cena hoje acende o primeiro dia.';

  @override
  String profileStudyErrors(int count) {
    return 'Ver erros ($count)';
  }

  @override
  String get profileStudyErrorsNone => 'Erros explicados';

  @override
  String get profileStudyTitle => 'Meu caminho';

  @override
  String get profileThisWeek => 'Esta semana';

  @override
  String profileThisWeekSemantics(int count) {
    return 'Esta semana: $count de 7 dias caminhados';
  }

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileTitlesHeading => 'Títulos da Caravana';

  @override
  String get profileTodayLower => 'hoje';

  @override
  String get profileWeekHistory => 'Histórico das semanas';

  @override
  String profileWeeksWalkedSemantics(int walked, int weeks) {
    return '$walked dias caminhados nas últimas $weeks semanas';
  }

  @override
  String profileWordFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favoritos',
      one: '1 favorito',
    );
    return '$_temp0';
  }

  @override
  String profileWordNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anotações',
      one: '1 anotação',
    );
    return '$_temp0';
  }

  @override
  String profileWordShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count compartilhados',
      one: '1 compartilhado',
    );
    return '$_temp0';
  }

  @override
  String get profileYourJourney => 'Sua jornada';

  @override
  String get promiseTrail01Intro =>
      'Tudo começa com uma promessa: terra, descendência e bênção para todas as famílias da terra. Siga esse fio de Abraão até Cristo.';

  @override
  String get promiseTrail01Note =>
      'Deus promete a um homem sem filhos que, por meio dele, todas as famílias da terra serão abençoadas.';

  @override
  String get promiseTrail01Title => 'Em ti, todas as famílias';

  @override
  String get promiseTrail02Intro =>
      'Abrão ainda não tem filho. Deus o leva para fora e manda olhar o céu.';

  @override
  String get promiseTrail02Note =>
      'Abrão creu, e isso lhe foi contado como justiça. Paulo vai voltar a este versículo.';

  @override
  String get promiseTrail02Title => 'Conte as estrelas';

  @override
  String get promiseTrail03Intro =>
      'O filho da promessa sobe o monte. A promessa parece em risco.';

  @override
  String get promiseTrail03Note =>
      'No Moriá, Deus provê o cordeiro no lugar do filho, e confirma a promessa com juramento.';

  @override
  String get promiseTrail03Title => 'O Senhor proverá';

  @override
  String get promiseTrail04Intro =>
      'Séculos depois, a família de Abraão é um povo escravo no Egito. Parece que a promessa morreu. Deus não esqueceu.';

  @override
  String get promiseTrail04Note =>
      'Deus se apresenta como o Deus de Abraão, de Isaque e de Jacó: a promessa antiga move o resgate.';

  @override
  String get promiseTrail04Title => 'Deus se lembra';

  @override
  String get promiseTrail05Intro =>
      'Livre do Egito, o povo chega ao Sinai. A promessa ganha forma de aliança.';

  @override
  String get promiseTrail05Note =>
      'Israel será um reino de sacerdotes: a bênção de Abraão passa por um povo para alcançar as nações.';

  @override
  String get promiseTrail05Title => 'Um povo para as nações';

  @override
  String get promiseTrail06Intro =>
      'Já na terra, Josué reconta a história e chama o povo a escolher a quem servir.';

  @override
  String get promiseTrail06Note =>
      'A terra foi dada; a fidelidade do povo vai falhar. A promessa vai precisar de alguém maior que Israel.';

  @override
  String get promiseTrail06Title => 'Na terra prometida';

  @override
  String get promiseTrail07Intro =>
      'O povo falha, mas Deus não desiste. Agora a promessa se concentra num rei: Davi.';

  @override
  String get promiseTrail07Note =>
      'Deus escolhe o menor dos filhos de Jessé. Da linhagem de Davi virá o rei cujo trono não terá fim (2 Samuel 7).';

  @override
  String get promiseTrail07Title => 'O rei escolhido';

  @override
  String get promiseTrail08Intro =>
      'Os profetas anunciam alguém que carrega a culpa dos outros.';

  @override
  String get promiseTrail08Note =>
      'Como no Moriá, alguém toma o lugar de outro: o Servo é ferido pelas nossas transgressões.';

  @override
  String get promiseTrail08Title => 'O Servo ferido';

  @override
  String get promiseTrail09Intro =>
      'A aliança do Sinai foi quebrada. Deus promete outra.';

  @override
  String get promiseTrail09Note =>
      'Deus promete escrever a lei no coração e perdoar o pecado. Jesus vai chamar o cálice da ceia de nova aliança.';

  @override
  String get promiseTrail09Title => 'Uma nova aliança';

  @override
  String get promiseTrail10Intro =>
      'Mateus abre o Novo Testamento com Jesus, filho de Davi, filho de Abraão. O fio chega a uma pessoa.';

  @override
  String get promiseTrail10Note =>
      'Emanuel, Deus conosco: o filho prometido a Abraão e o rei prometido a Davi são o mesmo.';

  @override
  String get promiseTrail10Title => 'Filho de Davi, filho de Abraão';

  @override
  String get promiseTrail11Intro =>
      'O cumprimento chega pequeno: numa manjedoura, anunciado a pastores.';

  @override
  String get promiseTrail11Note =>
      'A grande alegria é para todo o povo: eco da bênção prometida a todas as famílias da terra.';

  @override
  String get promiseTrail11Title => 'Alegria para todo o povo';

  @override
  String get promiseTrail12Intro =>
      'Paulo fecha o fio: a promessa feita a Abraão chega a quem crê.';

  @override
  String get promiseTrail12Note =>
      'Em Cristo, a bênção de Abraão alcança as nações pela fé. E a promessa ainda aponta para a nova criação.';

  @override
  String get promiseTrail12Title => 'A bênção chega a você';

  @override
  String get promiseTrailMapCardBody =>
      'Veja o que ficou firme em cada parte do fio e o que pede revisão.';

  @override
  String get promiseTrailMapFirm => 'Firme';

  @override
  String promiseTrailMapReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erros para revisar',
      one: '1 erro para revisar',
    );
    return '$_temp0';
  }

  @override
  String get promiseTrailMapReviewCta => 'Revisar';

  @override
  String get promiseTrailMapReviewIntro =>
      'Os erros deste bloco, de novo. Sem pressa.';

  @override
  String promiseTrailMapReviewTitle(String block) {
    return 'Revisão: $block';
  }

  @override
  String get promiseTrailMapSheetBody =>
      'Cada bloco mostra os erros que ainda estão na sua revisão. Revise e o bloco fica firme.';

  @override
  String get promiseTrailMapSynthesis => 'Síntese';

  @override
  String get promiseTrailMapTitle => 'Mapa da Promessa';

  @override
  String get promiseTrailModule1 => 'A promessa feita';

  @override
  String get promiseTrailModule2 => 'A promessa guardada';

  @override
  String get promiseTrailModule3 => 'A promessa anunciada';

  @override
  String get promiseTrailModule4 => 'A promessa cumprida';

  @override
  String get promiseTrailQ1A => 'O cordeiro que Deus provê';

  @override
  String get promiseTrailQ1B => 'A obediência que salva';

  @override
  String get promiseTrailQ1C => 'O monte como lugar de culto';

  @override
  String get promiseTrailQ1Correct =>
      'Deus provê o cordeiro no Moriá; João aponta Jesus como o Cordeiro.';

  @override
  String get promiseTrailQ1Hint => 'Veja quem provê e o que é provido.';

  @override
  String get promiseTrailQ1Question =>
      'O que Gênesis 22:8 comunica que se liga a João 1:29?';

  @override
  String get promiseTrailQ1WrongB =>
      'Abraão obedece, mas quem provê o cordeiro é Deus.';

  @override
  String get promiseTrailQ1WrongC =>
      'João não fala do monte: fala do Cordeiro que tira o pecado.';

  @override
  String get promiseTrailQ2A => 'A lei do Sinai repetida';

  @override
  String get promiseTrailQ2B => 'A nova aliança no sangue de Jesus';

  @override
  String get promiseTrailQ2C => 'Uma aliança só para os profetas';

  @override
  String get promiseTrailQ2Correct =>
      'Jeremias promete uma nova aliança; na ceia, Jesus diz que ela vem no seu sangue.';

  @override
  String get promiseTrailQ2Hint =>
      'Procure a palavra que os dois textos repetem.';

  @override
  String get promiseTrailQ2Question =>
      'O que Jeremias 31:31 comunica que se liga a Lucas 22:20?';

  @override
  String get promiseTrailQ2WrongA =>
      'Jeremias diz que não será como a aliança feita com os pais.';

  @override
  String get promiseTrailQ2WrongC =>
      'A aliança é com a casa de Israel; Jesus a dá aos discípulos no cálice.';

  @override
  String get promiseTrailQ3A => 'A bênção fica só com Israel';

  @override
  String get promiseTrailQ3B => 'A bênção vem pela circuncisão';

  @override
  String get promiseTrailQ3C => 'O evangelho chega às nações pela fé';

  @override
  String get promiseTrailQ3Correct =>
      'Paulo lê Gênesis 12 como o evangelho anunciado a Abraão: as nações abençoadas pela fé.';

  @override
  String get promiseTrailQ3Hint => 'Veja quem é abençoado e por qual caminho.';

  @override
  String get promiseTrailQ3Question =>
      'O que Gênesis 12:3 comunica que se liga a Gálatas 3:8?';

  @override
  String get promiseTrailQ3WrongA =>
      'A promessa já dizia todas as famílias da terra.';

  @override
  String get promiseTrailQ3WrongB =>
      'Paulo diz que Deus justifica as nações pela fé.';

  @override
  String get promiseTrailSynthIntro =>
      'Três pontes para ligar o que foi prometido ao que se cumpriu.';

  @override
  String get promiseTrailSynthNote =>
      'Desde o começo, a bênção prometida a Abraão era para todas as nações.';

  @override
  String get promiseTrailSynthObjective =>
      'Ligar a promessa a Abraão ao seu cumprimento em Cristo.';

  @override
  String get promiseTrailSynthTitle => 'Travessia: a promessa inteira';

  @override
  String get promiseTrailTrailDescription =>
      'De Abraão a Cristo em 12 cenas: o fio que costura a Bíblia. Cada cena também conta na trilha de origem.';

  @override
  String get promiseTrailTrailTitle => 'A Promessa';

  @override
  String get questDone => 'Feito';

  @override
  String get questDoneLower => 'feito';

  @override
  String get questMilestone100Subtitle => '100% — continue caminhando';

  @override
  String get questMilestone100Title => 'Jornada percorrida';

  @override
  String get questMilestone25Subtitle => '25% da trilha';

  @override
  String get questMilestone25Title => 'Bom começo';

  @override
  String get questMilestone50Subtitle => '50% da trilha';

  @override
  String get questMilestone50Title => 'Meio do caminho';

  @override
  String get questMilestone75Subtitle => '75% da trilha';

  @override
  String get questMilestone75Title => 'Quase lá';

  @override
  String get realmAntigoTestamento => 'Antigo Testamento';

  @override
  String get realmEyebrowAntigoTestamento => 'A promessa';

  @override
  String get realmEyebrowNovoTestamento => 'O cumprimento';

  @override
  String get realmEyebrowTeologia => 'O fundamento';

  @override
  String get realmEyebrowVidaCrista => 'O caminhar';

  @override
  String get realmNovoTestamento => 'Novo Testamento';

  @override
  String get realmOther => 'Outros';

  @override
  String get realmTaglineAntigoTestamento =>
      'Da criação aos profetas — o caminho da aliança';

  @override
  String get realmTaglineNovoTestamento =>
      'Cristo, a Igreja e a esperança que não falha';

  @override
  String get realmTaglineTeologia => 'Hermenêutica, línguas e a doutrina da fé';

  @override
  String get realmTaglineVidaCrista => 'Discipulado, oração e a história da fé';

  @override
  String get realmTeologia => 'Teologia';

  @override
  String get realmVidaCrista => 'Vida Cristã';

  @override
  String get recognitionAMedal => 'Uma medalha';

  @override
  String get recognitionAlready => 'Você já reconheceu';

  @override
  String recognitionCardHearts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corações na sua jornada',
      one: '1 coração na sua jornada',
    );
    return '$_temp0';
  }

  @override
  String recognitionDaysAgo(int count) {
    return 'Há $count dias';
  }

  @override
  String get recognitionEmptySheet =>
      'Ainda ninguém reconheceu sua jornada.\nNa caravana, outros podem tocar no coração.';

  @override
  String get recognitionFailedGive => 'Não foi possível reconhecer';

  @override
  String get recognitionFailedWithdraw => 'Não foi possível retirar';

  @override
  String get recognitionGivenTapWithdraw => 'Reconhecida · toque para retirar';

  @override
  String recognitionHeadlineMedal(String name, String title) {
    return '$name reconheceu $title';
  }

  @override
  String recognitionHeadlineMedalUnknown(String name) {
    return '$name reconheceu uma medalha sua';
  }

  @override
  String recognitionHeadlineWalk(String name) {
    return '$name reconheceu sua cena';
  }

  @override
  String recognitionHeartOnMedal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corações nesta medalha',
      one: '1 coração nesta medalha',
    );
    return '$_temp0';
  }

  @override
  String get recognitionHomeSeeWho => 'Ver quem reconheceu';

  @override
  String get recognitionHomeTitleAnonymous => 'Alguém reconheceu sua jornada';

  @override
  String get recognitionHomeTitleMany => 'Reconheceram sua jornada';

  @override
  String recognitionHomeTitleSingle(String name) {
    return '$name reconheceu sua jornada';
  }

  @override
  String get recognitionMedalDone => 'Medalha reconhecida';

  @override
  String get recognitionMedalFirstScene => 'Primeira cena';

  @override
  String get recognitionMedalInterpretation => 'Interpretação';

  @override
  String get recognitionMedalObservation => 'Observação';

  @override
  String get recognitionMedalUnderstanding => 'Compreensão';

  @override
  String get recognitionRecognizeScene => 'Reconhecer a cena';

  @override
  String get recognitionRemoved => 'Reconhecimento retirado';

  @override
  String get recognitionSceneDone => 'Cena reconhecida';

  @override
  String recognitionSceneOf(String date) {
    return 'Cena de $date';
  }

  @override
  String get recognitionSummaryEmpty =>
      'Cena do dia e medalhas que outros viram em você.';

  @override
  String get recognitionTapToWithdraw => 'Toque de novo para retirar';

  @override
  String get recognitionWhichMedal => 'Qual medalha você viu?';

  @override
  String get recognitionWhoLockedBody => 'O Peregrino+ mostra quem foi.';

  @override
  String get recognitionWhoTitle => 'Quem reconheceu';

  @override
  String get recognitionYesterday => 'Ontem';

  @override
  String get recognitionYourScene => 'Sua cena';

  @override
  String referralBankedLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses de Plus guardados por convites',
      one: '1 mês de Plus guardado por convites',
    );
    return '$_temp0';
  }

  @override
  String get referralInviteLine =>
      'Se a pessoa assinar o Peregrino+, você ganha 1 mês de Peregrino+ grátis.';

  @override
  String referralRewardGranted(String name) {
    return '$name assinou o Peregrino+ pelo seu convite. Você ganhou 1 mês de Plus!';
  }

  @override
  String get referralRewardGrantedAnon =>
      'Alguém assinou o Peregrino+ pelo seu convite. Você ganhou 1 mês de Plus!';

  @override
  String referralRewardKept(String name) {
    return '$name assinou o Peregrino+ pelo seu convite. Seu mês ganho fica guardado para quando o seu Plus acabar.';
  }

  @override
  String get referralRewardKeptAnon =>
      'Alguém assinou o Peregrino+ pelo seu convite. Seu mês ganho fica guardado para quando o seu Plus acabar.';

  @override
  String reinforceCta(String gesture) {
    return 'Reforçar $gesture';
  }

  @override
  String get reinforceEmpty =>
      'Ainda não há perguntas desse gesto nas cenas que você fez.';

  @override
  String reinforceMissionIntro(String gesture) {
    return 'Perguntas de $gesture das cenas que você já fez.';
  }

  @override
  String reinforceMissionTitle(String gesture) {
    return 'Reforço: $gesture';
  }

  @override
  String get reminderDailyEyebrow => 'Lembrete diário';

  @override
  String reminderHour(int hour) {
    return '${hour}h';
  }

  @override
  String get reminderMorning => 'Manhã';

  @override
  String get reminderNight => 'Noite';

  @override
  String get reminderNoon => 'Meio-dia';

  @override
  String reminderPathDay(int day, int goal) {
    return 'Dia $day de $goal feito  ·  1 cena por dia';
  }

  @override
  String get reminderPathEyebrow => 'Seu caminho';

  @override
  String get reminderPromptEyebrow => 'Até amanhã';

  @override
  String reminderRemindAt(int hour) {
    return 'Lembrar às ${hour}h';
  }

  @override
  String get reminderSubtitle =>
      'Um horário fixo cola o hábito. Amanhã te avisamos da próxima cena.';

  @override
  String get reminderSubtitleSettings =>
      'Um aviso por dia, no horário que você escolher.';

  @override
  String get reminderTitle => 'Em que hora lembramos você?';

  @override
  String get reportCategoryFeedback => 'Feedback confuso';

  @override
  String get reportCategoryInterpretation => 'Interpretação questionável';

  @override
  String get reportCategoryOther => 'Outro';

  @override
  String get reportCategoryTheological => 'Erro teológico';

  @override
  String get reportCategoryTypo => 'Ortografia / texto';

  @override
  String get reportCategoryWrongAnswer => 'Resposta marcada errada';

  @override
  String get reportCommentHint => 'Opcional: conte o que parece errado…';

  @override
  String get reportHintFeedback =>
      'Explicação após a resposta confunde ou erra';

  @override
  String get reportHintInterpretation =>
      'Leitura do texto bíblico parece forçada ou imprecisa';

  @override
  String get reportHintOther => 'Algo mais que não se encaixa acima';

  @override
  String get reportHintTheological =>
      'Doutrina ou doutrina implícita parece incorreta';

  @override
  String get reportHintTypo => 'Erro de digitação, referência ou formatação';

  @override
  String get reportHintWrongAnswer =>
      'A opção marcada como certa parece errada';

  @override
  String get reportIntro =>
      'Ajude a melhorar a trilha — erro teológico, interpretação, resposta ou texto.';

  @override
  String get reportSend => 'Enviar relato';

  @override
  String get reportSendError => 'Não foi possível enviar. Tente de novo.';

  @override
  String get reportSending => 'Enviando…';

  @override
  String get reportSignInRequired => 'Entre com Google para enviar o relato.';

  @override
  String get reportTitle => 'Reportar';

  @override
  String get resetAwareness => 'Estou ciente de que vou perder o progresso';

  @override
  String get resetBody =>
      'Todos os passos, a sequência e o progresso serão apagados. A introdução volta a aparecer. Não dá para desfazer.';

  @override
  String get resetConfirm => 'Confirmar';

  @override
  String resetConfirmCountdown(int seconds) {
    return 'Confirmar · ${seconds}s';
  }

  @override
  String get resetTitle => 'Apagar progresso';

  @override
  String get reviewSlotTaken =>
      'A revisão de hoje já foi feita — esta fica para amanhã.';

  @override
  String get roomCloseWeek => 'Fechar a semana e revelar';

  @override
  String get roomCloseWeekBusy => 'Fechando…';

  @override
  String get roomCloseWeekConfirmBody =>
      'Quem fez tudo até agora ganha o selo. Você pode fechar de novo antes de domingo se mais gente terminar.';

  @override
  String get roomCloseWeekConfirmTitle => 'Fechar a semana agora?';

  @override
  String get roomCloseWeekFailed =>
      'Não foi possível fechar a semana. Tente de novo.';

  @override
  String get roomCloseWeekHint =>
      'Faça na reunião: o grupo vê junto quem caminhou a semana toda.';

  @override
  String roomClosedNotice(String room, String name, String date) {
    return 'O grupo «$room» foi encerrado por $name em $date.';
  }

  @override
  String roomClosedNoticeAnon(String room, String date) {
    return 'O grupo «$room» foi encerrado pelo líder em $date.';
  }

  @override
  String roomClosedNoticeMine(String room, String date) {
    return 'Você encerrou o grupo «$room» em $date. Tudo continua guardado.';
  }

  @override
  String get roomClosingBannerBody =>
      'Veja como o grupo foi e quem ganhou o selo.';

  @override
  String get roomClosingBannerTitle => 'A semana do grupo foi fechada';

  @override
  String get roomErrorClosedJoin => 'Este grupo foi encerrado pelo líder.';

  @override
  String get roomErrorCreate =>
      'Não foi possível criar o grupo. Tente de novo.';

  @override
  String get roomErrorCreateFirst => 'Crie o grupo antes de chamar alguém.';

  @override
  String roomErrorFull(int limit) {
    return 'Este grupo já tem $limit pessoas.';
  }

  @override
  String roomErrorFullAskLeader(int limit) {
    return 'Este grupo já tem $limit pessoas. Peça ao líder para abrir outro grupo.';
  }

  @override
  String get roomErrorInvalidCode => 'Código inválido ou grupo não encontrado.';

  @override
  String get roomErrorLoad =>
      'Não foi possível abrir seu grupo. Confira a internet.';

  @override
  String get roomErrorLostGroup => 'Não achamos o grupo em que você estava.';

  @override
  String get roomErrorRemovedJoin =>
      'O líder tirou você deste grupo. Para voltar, peça um convite.';

  @override
  String get roomErrorSignInCreate => 'Entre com Google para criar um grupo.';

  @override
  String get roomErrorSignInJoin => 'Entre com Google para entrar num grupo.';

  @override
  String get roomFallbackName => 'Grupo';

  @override
  String roomFormingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count pessoas',
      one: 'Falta 1 pessoa',
    );
    return '$_temp0 para o grupo começar. Até lá, propósito, semana e presentes do grupo esperam.';
  }

  @override
  String get roomFormingCompanion => 'Só vocês dois? Caminhem em Companhia';

  @override
  String get roomFormingInvite => 'Chamar pessoas';

  @override
  String roomFormingTitle(int count) {
    return 'O grupo começa com $count';
  }

  @override
  String get roomKindAmigos => 'Círculo';

  @override
  String get roomKindCelula => 'Célula';

  @override
  String get roomKindDiscipulado => 'Discipulado';

  @override
  String get roomKindEbd => 'EBD';

  @override
  String get roomKindFamilia => 'Família';

  @override
  String get roomKindOutro => 'Outro';

  @override
  String get roomLeaderAmigos => 'Anfitrião';

  @override
  String get roomLeaderCelula => 'Líder';

  @override
  String get roomLeaderDiscipulado => 'Discipulador';

  @override
  String get roomLeaderEbd => 'Professor';

  @override
  String get roomLeaderFamilia => 'Responsável';

  @override
  String get roomLeaderOutro => 'Líder';

  @override
  String roomLeaderWeekDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get roomLeaderWeekScene => 'cena';

  @override
  String get roomLeaderWeekTitle => 'Acompanhamento da semana';

  @override
  String get roomLeaveAloneBody =>
      'Só você está no grupo. Ao sair, ele é encerrado. Nada é apagado.';

  @override
  String get roomLeaveAloneTitle => 'Sair e encerrar o grupo?';

  @override
  String get roomNameHintAmigos => 'Ex.: Círculo da facul';

  @override
  String get roomNameHintCelula => 'Ex.: Célula Norte';

  @override
  String get roomNameHintDiscipulado => 'Ex.: Discipulado de quinta';

  @override
  String get roomNameHintEbd => 'Ex.: EBD Jovens';

  @override
  String get roomNameHintFamilia => 'Ex.: Família Souza';

  @override
  String get roomNameHintOutro => 'Ex.: Grupo de oração';

  @override
  String get roomReadingBook => 'Livro';

  @override
  String get roomReadingChange => 'Trocar';

  @override
  String get roomReadingDone => 'Leitura feita nesta semana · toque para reler';

  @override
  String get roomReadingFrom => 'Do capítulo';

  @override
  String get roomReadingLabel => 'Leitura da semana';

  @override
  String get roomReadingOrOther => 'Ou escolha outro texto';

  @override
  String get roomReadingPickBody =>
      'Escolha capítulos da Bíblia para o grupo ler até a reunião.';

  @override
  String get roomReadingPickTitle => 'Marcar a leitura da semana';

  @override
  String roomReadingPickerSubtitle(int max) {
    return 'Até $max capítulos de um livro.';
  }

  @override
  String roomReadingProgressTap(int done, int total) {
    return '$done de $total lidos nesta semana · toque para ler';
  }

  @override
  String get roomReadingSameAsStudy => 'Mesmo texto da cena';

  @override
  String roomReadingSameAsStudyBody(String reading, String study) {
    return '$reading — a passagem de “$study”. O grupo lê o capítulo e faz a cena.';
  }

  @override
  String get roomReadingSave => 'Marcar para o grupo';

  @override
  String get roomReadingSaved => 'Leitura marcada para o grupo';

  @override
  String get roomReadingTo => 'Até o capítulo';

  @override
  String roomReadingTooFast(int minutes) {
    return 'Capítulo marcado. Para contar na leitura do grupo, leia com calma (uns $minutes min) ou ouça o áudio, e conclua de novo.';
  }

  @override
  String get roomRemoveMemberAction => 'Remover do grupo';

  @override
  String roomRemoveMemberBody(String name) {
    return '$name sai da lista e não volta pelo código. Se quiser $name de volta, mande um convite.';
  }

  @override
  String get roomRemoveMemberConfirm => 'Remover';

  @override
  String roomRemoveMemberDone(String name) {
    return '$name saiu do grupo.';
  }

  @override
  String roomRemoveMemberTitle(String name) {
    return 'Remover $name do grupo?';
  }

  @override
  String get roomRemovedNotice =>
      'O líder tirou você do grupo. Você pode criar um grupo ou entrar em outro.';

  @override
  String get roomReopen => 'Reabrir o grupo';

  @override
  String get roomReopenFailed => 'Não deu para reabrir o grupo. Tente de novo.';

  @override
  String get roomRevealAgain => 'Ver a revelação de novo';

  @override
  String get roomRevealAnanHigh =>
      'Que caminhada! O grupo foi firme, junto, do começo ao fim.';

  @override
  String get roomRevealAnanLow =>
      'Cada passo conta. Vem aí uma nova chance de caminhar junto.';

  @override
  String get roomRevealAnanMid =>
      'Caminhamos juntos. Agora é dar o próximo passo.';

  @override
  String get roomRevealAnanSeal =>
      'O selo Constante é seu! Ele já brilha ao lado do seu nome.';

  @override
  String get roomRevealConstantBody =>
      'Esteve com a Palavra o maior número de dias.';

  @override
  String get roomRevealConstantTitle => 'Mais constante';

  @override
  String get roomRevealDone => 'Amém';

  @override
  String roomRevealEyebrow(String room) {
    return 'Fechamento · $room';
  }

  @override
  String get roomRevealFaithfulBody =>
      'Fizeram tudo o que o líder marcou. Cada um ganha o selo.';

  @override
  String roomRevealFaithfulCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas fizeram tudo o que o líder marcou.',
      one: '1 pessoa fez tudo o que o líder marcou.',
    );
    return '$_temp0';
  }

  @override
  String get roomRevealFaithfulNone =>
      'Desta vez ninguém completou tudo. A próxima semana começa segunda.';

  @override
  String get roomRevealFaithfulSeal =>
      'Cada uma leva o selo Constante para o perfil.';

  @override
  String get roomRevealFaithfulTitle => 'Constantes na semana';

  @override
  String get roomRevealGiftCta => 'Dar um passe de trilha a alguém';

  @override
  String get roomRevealGiftHint =>
      'Seu passe do mês libera uma trilha do Peregrino+ inteira para quem você escolher.';

  @override
  String get roomRevealGiftPickBody =>
      'Escolha a trilha. Depois envie o link para quem você quer premiar.';

  @override
  String get roomRevealGiftPickTitle => 'Qual trilha?';

  @override
  String get roomRevealGroupHigh => 'Que caminhada!';

  @override
  String roomRevealGroupLine(int pct) {
    return 'O grupo fez $pct% do que o líder marcou nesta semana.';
  }

  @override
  String get roomRevealGroupLow => 'Cada passo conta';

  @override
  String get roomRevealGroupMid => 'Caminhamos juntos';

  @override
  String get roomRevealGroupPct => 'do que o líder marcou, o grupo fez junto';

  @override
  String get roomRevealGrownBody =>
      'Acertou mais nesta semana do que nas próprias semanas anteriores.';

  @override
  String get roomRevealGrownTitle => 'Quem mais cresceu';

  @override
  String get roomRevealShareCta => 'Mandar o resumo no grupo';

  @override
  String get roomRevealTapHint => 'Toque para revelar';

  @override
  String get roomRevealTitle => 'A semana do grupo';

  @override
  String get roomRevealYourSeal =>
      'Você ganhou o selo Constante na semana. Ele fica ao lado do seu nome no grupo.';

  @override
  String roomSealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selos Constante na semana',
      one: '1 selo Constante na semana',
    );
    return '$_temp0';
  }

  @override
  String roomShareConstant(String names) {
    return 'Mais constante: $names';
  }

  @override
  String roomShareFaithful(String names) {
    return 'Constantes (ganharam o selo): $names';
  }

  @override
  String roomShareFooter(String link) {
    return 'Caminhamos juntos no STWAY: $link';
  }

  @override
  String roomShareGrown(String names) {
    return 'Quem mais cresceu: $names';
  }

  @override
  String get roomStudyFallbackTitle => 'Cena da semana';

  @override
  String sceneAddress(String collection, String trail, int number) {
    return '$collection › $trail › Cena $number';
  }

  @override
  String get sceneStudyCta => 'Para aprofundar';

  @override
  String get sceneStudyKeyword => 'Palavra-chave';

  @override
  String get sceneStudyLinks => 'Ligações na Bíblia';

  @override
  String get sceneStudyThink => 'Para pensar';

  @override
  String sealsAllRevealed(int done, int total) {
    return '$done de $total — todos os selos revelados.';
  }

  @override
  String sealsCountFact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selos — fato e verso, no texto.',
      one: '1 selo — fato e verso, no texto.',
    );
    return '$_temp0';
  }

  @override
  String get sealsEmptyHint => 'Fato e verso de quem o texto já mostrou.';

  @override
  String get sealsSemanticsLocked => 'Selo ainda fechado';

  @override
  String sealsSemanticsNamed(String name) {
    return 'Selo $name';
  }

  @override
  String sealsStartsAt(String name) {
    return 'Ainda no texto — começa em $name.';
  }

  @override
  String sealsStillInText(int done, int total, String name) {
    return '$done de $total — ainda no texto: $name';
  }

  @override
  String get sealsTitle => 'Selos';

  @override
  String get seasonCandleHope => 'Esperança';

  @override
  String get seasonCandleJoy => 'Alegria';

  @override
  String get seasonCandleLove => 'Amor';

  @override
  String get seasonCandlePeace => 'Paz';

  @override
  String seasonCardJoined(int count) {
    return '$count peregrinos já entraram';
  }

  @override
  String seasonCardWalkedToday(int count) {
    return '$count hoje';
  }

  @override
  String seasonCardWalking(int count) {
    return '$count peregrinos caminhando';
  }

  @override
  String seasonChristCandle(int total) {
    return 'Caminhe os $total dias e acenda a vela do Natal.';
  }

  @override
  String get seasonChristCandleLit => 'A vela do Natal está acesa.';

  @override
  String seasonDayLine(int day, String title) {
    return 'Dia $day · $title';
  }

  @override
  String get seasonDayMissed => 'Ainda dá para caminhar';

  @override
  String seasonDayOf(String day, int total) {
    return 'Dia $day de $total';
  }

  @override
  String seasonDayTrailLocked(int day, String trail) {
    return 'Dia $day · $trail';
  }

  @override
  String seasonDaysWalked(int done, int total) {
    return '$done / $total dias caminhados';
  }

  @override
  String get seasonEnded => 'Estação encerrada';

  @override
  String get seasonGiftTag => 'Presente de lançamento';

  @override
  String get seasonHowItWorks => 'Como funciona';

  @override
  String seasonOpensIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Abre em $days dias',
      one: 'Abre amanhã',
      zero: 'Abre hoje',
    );
    return '$_temp0';
  }

  @override
  String seasonPlusFromDay(int day) {
    return 'Peregrino+ a partir do dia $day.';
  }

  @override
  String get seasonReviewEmpty =>
      'Ainda não há perguntas desta semana no aparelho. Abra um dia primeiro.';

  @override
  String get seasonReviewMissionIntro =>
      'Três perguntas dos textos por onde você já passou.';

  @override
  String get seasonReviewMissionTitle => 'Revisão da semana';

  @override
  String get seasonReviewPreparing => 'Preparando…';

  @override
  String get seasonReviewStart => '3 perguntas de revisão';

  @override
  String seasonStartsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Começa em $count dias',
      one: 'Começa em 1 dia',
    );
    return '$_temp0';
  }

  @override
  String seasonTodayInsight(String insight) {
    return 'Hoje: $insight';
  }

  @override
  String get seasonWaitingBody =>
      'Aguarde: ela aparece aqui quando estiver perto de abrir.';

  @override
  String get seasonWaitingTitle => 'Nova trilha especial a caminho';

  @override
  String get seasonWalkAdvento2026Day01Insight => 'Deus se aproximou';

  @override
  String get seasonWalkAdvento2026Day01Title => 'O Verbo se fez carne';

  @override
  String get seasonWalkAdvento2026Day02Insight => 'Deus é o centro, não eu';

  @override
  String get seasonWalkAdvento2026Day02Title => 'No princípio';

  @override
  String get seasonWalkAdvento2026Day03Insight => 'Fomos feitos para refletir';

  @override
  String get seasonWalkAdvento2026Day03Title => 'Imagem';

  @override
  String get seasonWalkAdvento2026Day04Insight => 'A fé anda quando Deus chama';

  @override
  String get seasonWalkAdvento2026Day04Title => 'Chamado';

  @override
  String get seasonWalkAdvento2026Day05Insight =>
      'A promessa é maior que o medo';

  @override
  String get seasonWalkAdvento2026Day05Title => 'Estrelas';

  @override
  String get seasonWalkAdvento2026Day06Insight => 'Deus proverá o cordeiro';

  @override
  String get seasonWalkAdvento2026Day06Title => 'Moriah';

  @override
  String get seasonWalkAdvento2026Day07Insight => 'Deus levanta libertador';

  @override
  String get seasonWalkAdvento2026Day07Title => 'Moisés';

  @override
  String get seasonWalkAdvento2026Day08Insight => 'O sangue guarda a casa';

  @override
  String get seasonWalkAdvento2026Day08Title => 'Páscoa';

  @override
  String get seasonWalkAdvento2026Day09Insight => 'O Reino tem voz';

  @override
  String get seasonWalkAdvento2026Day09Title => 'O Rei no monte';

  @override
  String get seasonWalkAdvento2026Day10Insight => 'O Reino cabe no vazio';

  @override
  String get seasonWalkAdvento2026Day10Title => 'Pobres de espírito';

  @override
  String get seasonWalkAdvento2026Day11Insight => 'Há conforto para quem chora';

  @override
  String get seasonWalkAdvento2026Day11Title => 'Os que choram';

  @override
  String get seasonWalkAdvento2026Day12Insight => 'Shalom é missão';

  @override
  String get seasonWalkAdvento2026Day12Title => 'Pacificadores';

  @override
  String get seasonWalkAdvento2026Day13Insight => 'O céu se abre sobre o Filho';

  @override
  String get seasonWalkAdvento2026Day13Title => 'Batismo';

  @override
  String get seasonWalkAdvento2026Day14Insight => 'O monte ensina o Reino';

  @override
  String get seasonWalkAdvento2026Day14Title => 'Sermão';

  @override
  String get seasonWalkAdvento2026Day15Insight => 'Orar é pedir o Reino';

  @override
  String get seasonWalkAdvento2026Day15Title => 'Pai nosso';

  @override
  String get seasonWalkAdvento2026Day16Insight => 'Nada me faltará';

  @override
  String get seasonWalkAdvento2026Day16Title => 'Meu pastor';

  @override
  String get seasonWalkAdvento2026Day17Insight => 'Cristo desceu até a cruz';

  @override
  String get seasonWalkAdvento2026Day17Title => 'Humildade';

  @override
  String get seasonWalkAdvento2026Day18Insight =>
      'O Reino se escuta em história';

  @override
  String get seasonWalkAdvento2026Day18Title => 'Parábolas';

  @override
  String get seasonWalkAdvento2026Day19Insight => 'O Reino toca o corpo';

  @override
  String get seasonWalkAdvento2026Day19Title => 'Milagres';

  @override
  String get seasonWalkAdvento2026Day20Insight => 'O tesouro puxa o coração';

  @override
  String get seasonWalkAdvento2026Day20Title => 'Ansiedade';

  @override
  String get seasonWalkAdvento2026Day21Insight => 'O pão antecipa a entrega';

  @override
  String get seasonWalkAdvento2026Day21Title => 'Ceia';

  @override
  String get seasonWalkAdvento2026Day22Insight => 'O Rei reina pregado';

  @override
  String get seasonWalkAdvento2026Day22Title => 'Cruz';

  @override
  String get seasonWalkAdvento2026Day23Insight => 'A espera não foi vã';

  @override
  String get seasonWalkAdvento2026Day23Title => 'Ressurreição';

  @override
  String get seasonWalkAdvento2026Day24Insight => 'O sétimo dia é dádiva';

  @override
  String get seasonWalkAdvento2026Day24Title => 'Descanso';

  @override
  String get seasonWalkAdvento2026Day25Insight => 'Alegrai-vos no Senhor';

  @override
  String get seasonWalkAdvento2026Day25Title => 'Alegria';

  @override
  String get seasonWalkAdvento2026Day26Insight =>
      'O Rei prometido nasce pequeno';

  @override
  String get seasonWalkAdvento2026Day26Title => 'A pequena Belém';

  @override
  String get seasonWalkAdvento2026Subtitle =>
      'Espera do Verbo · uma cena por dia';

  @override
  String seasonWeek(int week) {
    return 'Semana $week';
  }

  @override
  String seasonWeekCandle(int week, String candle) {
    return 'Semana $week · $candle';
  }

  @override
  String get seasonWeekInsightsHeader => 'Os 7 “Hoje:” desta semana';

  @override
  String get seasonWeekReview => 'Revisão da semana';

  @override
  String seasonWeekReviewTitle(int week) {
    return 'Revisão da semana $week';
  }

  @override
  String get setPieceCrossingEyebrow => 'Travessia';

  @override
  String get setPieceSeasonEyebrow => 'Nova estação';

  @override
  String get setPieceStreakEyebrow => 'Sequência';

  @override
  String get setPieceStreakGoalLine =>
      'Compromisso cumprido. Agora é seguir caminhando.';

  @override
  String setPieceStreakLine(int count) {
    return '$count dias de sequência no caminho.';
  }

  @override
  String setPieceStreakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get setPieceTrailEyebrow => 'Trilha concluída';

  @override
  String setPieceTrailLine(String mode) {
    return 'Você chegou ao fim no modo $mode.';
  }

  @override
  String get setPieceTrailLineBase => 'Você chegou ao fim desta trilha.';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get settingsAboutPage => 'Conheça o Stway';

  @override
  String get settingsAboutPageSubtitle => 'Nome, missão, visão e valores';

  @override
  String get settingsAboutSubtitle =>
      'Aprenda a Bíblia em cenas curtas, no seu ritmo.';

  @override
  String get settingsAboutTitle => 'Sobre o Stway';

  @override
  String get settingsAccount => 'Conta';

  @override
  String get settingsAppearanceTitle => 'Aparência';

  @override
  String get settingsAutoAdvance => 'Avançar sozinho';

  @override
  String settingsAutoAdvanceOn(int seconds) {
    return 'Nas cenas, ao acertar, a próxima pergunta abre sozinha em $seconds s.';
  }

  @override
  String get settingsAutoAdvancePreview => 'ASSIM FICA DEPOIS DE UM ACERTO';

  @override
  String settingsAutoAdvanceSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get settingsAutoAdvanceTimeLabel => 'Tempo da contagem';

  @override
  String get settingsBackupInvalid => 'Backup inválido.';

  @override
  String get settingsBackupSheetBody =>
      'Exporte o progresso como texto, ou copie um backup e toque em restaurar.';

  @override
  String get settingsBackupSubject => 'Backup Stway';

  @override
  String get settingsBlockedEmpty => 'Você não bloqueou ninguém.';

  @override
  String get settingsBlockedPeople => 'Pessoas bloqueadas';

  @override
  String settingsBlockedPeopleSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas',
      one: '1 pessoa',
      zero: 'Ninguém bloqueado',
    );
    return '$_temp0';
  }

  @override
  String get settingsCheckUpdate => 'Procurar atualização';

  @override
  String get settingsCheckingUpdate => 'Procurando atualização…';

  @override
  String get settingsCreditsRowSubtitle => 'Textos bíblicos e ferramentas';

  @override
  String get settingsCreditsSubtitle =>
      'Textos bíblicos e ferramentas usados no Stway.';

  @override
  String get settingsCreditsTitle => 'Traduções e créditos';

  @override
  String get settingsDailyReminder => 'Lembrete diário';

  @override
  String get settingsDangerSubtitle => 'Não tem como desfazer.';

  @override
  String get settingsDangerTitle => 'Apagar dados';

  @override
  String get settingsDataTitle => 'Seus dados';

  @override
  String settingsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get settingsDeleteAccount => 'Excluir conta';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Apaga a conta e os dados na nuvem · pede confirmação';

  @override
  String get settingsDeleteProgress => 'Apagar progresso';

  @override
  String get settingsDeleteProgressSubtitle =>
      'Apaga o progresso de vez · pede confirmação';

  @override
  String settingsDeviceId(String id) {
    return 'Dispositivo · $id';
  }

  @override
  String get settingsDeviceOnly => 'Só neste aparelho';

  @override
  String get settingsExport => 'Exportar';

  @override
  String get settingsFontExtra => 'Extra';

  @override
  String get settingsFontLarge => 'Grande';

  @override
  String get settingsFontMedium => 'Médio';

  @override
  String get settingsFontSmall => 'Pequeno';

  @override
  String get settingsGenesisTitle => 'Gênesis 1–11';

  @override
  String get settingsGuestSignIn => 'Entrar e salvar minha caminhada';

  @override
  String get settingsHelpSubtitle =>
      'Rever como tudo funciona ou contar o que deu errado.';

  @override
  String get settingsHelpTitle => 'Ajuda';

  @override
  String get settingsInCloud => 'Na nuvem';

  @override
  String get settingsIntentHint =>
      'Define a trilha de entrada. Depois, o app segue a última trilha que você andou.';

  @override
  String get settingsIntentLabel => 'Seu motivo';

  @override
  String get settingsIntentNone => 'Ainda não escolhido';

  @override
  String get settingsIntros => 'Telas de apresentação';

  @override
  String get settingsIntrosSubtitle =>
      'Juntos e Fornalha explicam as regras ao abrir';

  @override
  String settingsLastBackup(String date) {
    return 'Último backup · $date';
  }

  @override
  String settingsLastShort(String date) {
    return 'Último · $date';
  }

  @override
  String get settingsManifesto => 'Nosso manifesto';

  @override
  String get settingsManifestoSubtitle => 'No que cremos e o dízimo do Stway';

  @override
  String get settingsManualBackup => 'Backup manual';

  @override
  String get settingsManualBackupSubtitle =>
      'Exportar ou restaurar o progresso';

  @override
  String get settingsPasteBackupFirst =>
      'Cole o backup na área de transferência primeiro.';

  @override
  String get settingsPlusFreeBadge => 'Grátis';

  @override
  String settingsPlusLaunchFree(String date) {
    return 'Grátis no lançamento até $date';
  }

  @override
  String get settingsPlusSubscribe => 'Assinar o Peregrino+';

  @override
  String get settingsPlusTeaser =>
      'Trilhas da estação, planos de leitura e revisão da semana';

  @override
  String get settingsProgressInCloud => 'Progresso na nuvem';

  @override
  String get settingsProgressRestored => 'Progresso restaurado.';

  @override
  String get settingsRateApp => 'Avaliar o STWAY';

  @override
  String get settingsRateAppSubtitle => 'Deixe sua nota na loja';

  @override
  String settingsReminderAt(int hour) {
    return 'Às ${hour}h · toque para mudar';
  }

  @override
  String get settingsRemindersTitle => 'Lembretes';

  @override
  String get settingsReplayIntro => 'Rever introdução';

  @override
  String get settingsReplayIntroSubtitle => 'A apresentação do começo, de novo';

  @override
  String get settingsReplaySceneGuide => 'Rever o guia da cena';

  @override
  String get settingsReplaySceneGuideSubtitle =>
      'O Anan mostra de novo como a cena funciona';

  @override
  String get settingsReplaySceneGuideToast =>
      'Na próxima cena, o Anan te guia de novo.';

  @override
  String get settingsReportProblem => 'Relatar um problema';

  @override
  String get settingsReportProblemSubtitle =>
      'Algo não funcionou? Conte para nós';

  @override
  String get settingsRestoreFromClipboard =>
      'Restaurar da área de transferência';

  @override
  String get settingsSampleVerse =>
      'No princípio, criou Deus os céus e a terra.';

  @override
  String get settingsSaveName => 'Salvar nome';

  @override
  String settingsSavedInCloud(String date) {
    return 'Salvo na nuvem · $date';
  }

  @override
  String settingsScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas',
      one: '1 cena',
    );
    return '$_temp0';
  }

  @override
  String settingsScenesPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas por dia',
      one: '1 cena por dia',
    );
    return '$_temp0';
  }

  @override
  String get settingsSignInAgain =>
      'Entre de novo para sincronizar o progresso.';

  @override
  String get settingsSignOut => 'Sair da conta';

  @override
  String get settingsSignOutFailed => 'Não foi possível sair. Tente de novo.';

  @override
  String get settingsSignOutSubtitle =>
      'Limpa este aparelho · o progresso fica na nuvem';

  @override
  String settingsSignedInAs(String email) {
    return 'Conectado como $email';
  }

  @override
  String get settingsSounds => 'Sons';

  @override
  String get settingsSoundsSubtitle => 'Efeitos nas cenas';

  @override
  String get settingsStreakGoalHint =>
      'Até quantos dias você quer levar sua sequência.';

  @override
  String get settingsStreakGoalLabel => 'Compromisso de sequência';

  @override
  String settingsStudyAttribution(String attribution) {
    return 'Original (Strong) — $attribution';
  }

  @override
  String get settingsStudySubtitle => 'O modo das cenas e o seu motivo.';

  @override
  String get settingsStudyTitle => 'Como você caminha';

  @override
  String get settingsSubscriptionActive => 'Assinatura ativa';

  @override
  String get settingsSubtitle => 'Conta, aparência e lembretes';

  @override
  String get settingsSupport => 'Ajude a continuar';

  @override
  String get settingsTabAbout => 'Sobre';

  @override
  String get settingsTabAccount => 'Conta';

  @override
  String get settingsTabPreferences => 'Preferências';

  @override
  String get settingsTextSize => 'Tamanho do texto';

  @override
  String get settingsTextSizeHint => 'O versículo abaixo muda junto.';

  @override
  String get settingsThemeAuto => 'Automático';

  @override
  String get settingsThemeBlurbAuto =>
      'Manhã, tarde e noite acompanham o horário do seu dia.';

  @override
  String get settingsThemeBlurbDark =>
      'Céu de noite: menos brilho para ler antes de dormir.';

  @override
  String get settingsThemeBlurbLight =>
      'Papel claro e céu de manhã — bom para ler de dia.';

  @override
  String get settingsThemeBlurbMedium =>
      'Meia-luz azul: descansa os olhos sem apagar a tela.';

  @override
  String get settingsThemeCaptionAuto => 'Muda com o horário';

  @override
  String get settingsThemeCaptionDark => 'Sempre escuro';

  @override
  String get settingsThemeCaptionLight => 'Sempre claro';

  @override
  String get settingsThemeCaptionMedium => 'Sempre em meia-luz';

  @override
  String get settingsThemeDark => 'Escuro';

  @override
  String get settingsThemeHint =>
      'Um tema fixo, ou automático conforme o horário.';

  @override
  String get settingsThemeLabel => 'Tema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeMedium => 'Médio';

  @override
  String settingsThemeOrdinal(String ordinal) {
    return 'Tema $ordinal';
  }

  @override
  String get settingsThemeSheetTitle => 'Como você quer ver o app?';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String settingsUpToDate(String version) {
    return 'Você está na versão mais recente · $version';
  }

  @override
  String get settingsVersion => 'Versão';

  @override
  String get settingsWhatsNew => 'Novidades';

  @override
  String get settingsWhatsNewSubtitle => 'O que chegou nesta versão';

  @override
  String get settingsYourName => 'Seu nome';

  @override
  String shellReferralBonus(int count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seus convites valeram +$steps passos',
      one: 'Seu convite valeu +$steps passos',
    );
    return '$_temp0';
  }

  @override
  String get shellTogetherSubtitle => 'Companhia · Desafio · Caravana · Grupos';

  @override
  String get shellTrailsSubtitle => 'O mapa da jornada';

  @override
  String get splashPreparing => 'Preparando sua jornada…';

  @override
  String get stageListenShort => 'Ouvir';

  @override
  String get storeRatingBody =>
      'Sua avaliação na loja ajuda outras pessoas a acharem o caminho. Leva menos de um minuto.';

  @override
  String get storeRatingCta => 'Avaliar na loja';

  @override
  String get storeRatingEyebrow => 'Avaliar';

  @override
  String get storeRatingOpenFailed => 'Não deu para abrir a loja agora.';

  @override
  String get storeRatingTitle => 'Que tal avaliar o STWAY?';

  @override
  String get streakDayEmpty => 'sem cena';

  @override
  String get streakDayFrozen => 'protegido pelo gelo';

  @override
  String get streakDayRepaired => 'recuperado';

  @override
  String streakDaySemantics(String day, String status) {
    return '$day: $status';
  }

  @override
  String streakDayTodaySemantics(String day, String status) {
    return 'Hoje, $day: $status';
  }

  @override
  String get streakRepairAction => 'Recuperar';

  @override
  String streakRepairBody(int broken, int restored) {
    String _temp0 = intl.Intl.pluralLogic(
      broken,
      locale: localeName,
      other:
          'Sua sequência de $broken dias recomeçou, e tudo bem. Se quiser, ela volta para $restored dias. Dá para fazer isso 1× por mês.',
      one:
          'Sua sequência de 1 dia recomeçou, e tudo bem. Se quiser, ela volta para $restored dias. Dá para fazer isso 1× por mês.',
    );
    return '$_temp0';
  }

  @override
  String streakRepairCanReturn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias ainda podem voltar',
      one: '1 dia ainda pode voltar',
    );
    return '$_temp0';
  }

  @override
  String streakRepairContinueWith(int count) {
    return 'Continue com $count · 1× neste mês';
  }

  @override
  String streakRepairDismiss(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ficar com $count dias',
      one: 'Ficar com 1 dia',
    );
    return '$_temp0';
  }

  @override
  String streakRepairDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sequência de volta · $count dias',
      one: 'Sequência de volta · 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get streakRepairTitle => 'Que bom te ver de volta';

  @override
  String streakShareDays(int count, int steps, String signature) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '🔥 $count dias no Stway!\n\nEstou aprendendo a Bíblia em cenas curtas — $steps passos até agora.$signature\n\nBaixe o Stway e venha junto.',
      one:
          '🔥 1 dia no Stway!\n\nEstou aprendendo a Bíblia em cenas curtas — $steps passos até agora.$signature\n\nBaixe o Stway e venha junto.',
    );
    return '$_temp0';
  }

  @override
  String streakShareStart(String signature) {
    return '🔥 Comecei a aprender a Bíblia com o Stway.$signature\n\nBaixe o Stway e venha junto.';
  }

  @override
  String streakShareSteps(int steps, String signature) {
    return '🔥 Estou aprendendo a Bíblia no Stway — $steps passos até agora.$signature\n\nBaixe o Stway e venha junto.';
  }

  @override
  String get streakShareSubject => 'Minha sequência no Stway';

  @override
  String get streakShareTooltip => 'Compartilhar sequência';

  @override
  String get strongKindConjunction => 'Conjunção';

  @override
  String get strongKindGreek => 'Grego';

  @override
  String get strongKindHebrew => 'Hebraico';

  @override
  String get strongKindParticle => 'Partícula';

  @override
  String get strongKindPrefix => 'Prefixo';

  @override
  String get strongKindPronoun => 'Pronome';

  @override
  String get strongKindPunctuation => 'Pontuação';

  @override
  String get strongKindSuffix => 'Sufixo';

  @override
  String get strongNoteConjunction =>
      'Conjunção prefixada (vav). O sentido está no verbo ou no nome que ela liga.';

  @override
  String get strongNoteParticle =>
      'Partícula gramatical do sistema STEP, não um número Strong clássico.';

  @override
  String get strongNotePrefix =>
      'Preposição ou artigo inseparável — cola-se à palavra seguinte. Não é verbete do Strong clássico.';

  @override
  String get strongNotePronoun =>
      'Pronome sufixado: quem recebe ou possui o que a palavra diz.';

  @override
  String get strongNotePunctuation =>
      'Marca de leitura do texto hebraico, não uma palavra.';

  @override
  String get strongNoteSuffix =>
      'Terminação gramatical, não um verbete de dicionário.';

  @override
  String studyAnswersOf(int correct, int total) {
    return '$correct de $total respostas';
  }

  @override
  String studyDepthAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respostas',
      one: '1 resposta',
    );
    return '$_temp0';
  }

  @override
  String get studyDepthNext => 'seu próximo passo';

  @override
  String get studyDepthNone => 'nenhuma ainda';

  @override
  String get studyDepthTitle => 'Profundidade';

  @override
  String get studyDepthToExplore => 'a explorar';

  @override
  String get studyFirstTry => 'de primeira';

  @override
  String get studyGesturesTapHint => 'Toque num gesto para treinar só ele.';

  @override
  String get studyGesturesTitle => 'Seus gestos';

  @override
  String get studyWeeksEmpty =>
      'Jogue uma cena e a barra desta semana acende aqui.';

  @override
  String get studyWeeksTitle => 'Últimas semanas';

  @override
  String get suggestionAuthorEmail => 'E-mail';

  @override
  String get suggestionAuthorEmailHint => 'nome@email.com';

  @override
  String get suggestionAuthorHintContact =>
      'Informe telefone, e-mail ou Instagram.';

  @override
  String get suggestionAuthorHintEmail => 'Confira o e-mail.';

  @override
  String get suggestionAuthorHintInstagram => 'Confira o Instagram.';

  @override
  String get suggestionAuthorHintName =>
      'Escreva o nome — pelo menos 2 letras.';

  @override
  String get suggestionAuthorHintPhone => 'Confira o telefone, com DDD.';

  @override
  String get suggestionAuthorInstagramHint => '@usuario';

  @override
  String get suggestionAuthorName => 'Nome';

  @override
  String get suggestionAuthorNameHint => 'Como a pessoa se apresenta';

  @override
  String get suggestionAuthorPhone => 'Telefone';

  @override
  String get suggestionAuthorSent =>
      'Sugestão enviada. Obrigado por indicar o autor.';

  @override
  String get suggestionAuthorSubtitle => 'Quem ainda falta no mapa?';

  @override
  String get suggestionAuthorTitle => 'Sugerir um autor';

  @override
  String get suggestionHintAntigoTestamento =>
      'Ex.: Salmos, Êxodo, os profetas…';

  @override
  String get suggestionHintNovoTestamento =>
      'Ex.: o Sermão do Monte, Romanos, Atos…';

  @override
  String get suggestionHintOther =>
      'Ex.: um tema, um livro ou uma pergunta que ainda falta…';

  @override
  String get suggestionHintTeologia => 'Ex.: Trindade, hermenêutica, hebraico…';

  @override
  String get suggestionHintVidaCrista =>
      'Ex.: oração, jejum, a história da igreja…';

  @override
  String get suggestionSend => 'Enviar sugestão';

  @override
  String get suggestionSendError => 'Não foi possível enviar. Tente de novo.';

  @override
  String get suggestionSending => 'Enviando…';

  @override
  String get suggestionSignInToSend => 'Entre para enviar a sugestão.';

  @override
  String get suggestionTrailHintBoth =>
      'Escolha uma coleção e descreva a trilha.';

  @override
  String get suggestionTrailHintRealm => 'Escolha onde essa trilha encaixa.';

  @override
  String get suggestionTrailHintText =>
      'Escreva a trilha — pelo menos 4 letras.';

  @override
  String get suggestionTrailPlaceholder =>
      'Escolha uma coleção e descreva a trilha…';

  @override
  String get suggestionTrailRealmLabel => 'Onde encaixa';

  @override
  String get suggestionTrailSent => 'Sugestão enviada. Obrigado.';

  @override
  String get suggestionTrailSubtitle => 'O que ainda falta no mapa?';

  @override
  String get suggestionTrailTextLabel => 'A trilha';

  @override
  String get suggestionTrailTitle => 'Sugerir uma trilha';

  @override
  String supportAmount(String price) {
    return 'Apoiar com $price';
  }

  @override
  String get supportBody =>
      'O Stway é grátis para todos. Seu apoio paga servidores e novas trilhas. Não libera nada no app: é um presente, e você ganha o selo de apoiador.';

  @override
  String get supportFinePrint =>
      'Pagamento único pela App Store ou Google Play. Não é assinatura.';

  @override
  String get supportHeadline => 'Ajude o Stway a continuar';

  @override
  String get supportThanksBody =>
      'Seu apoio ajuda mais gente a caminhar na Palavra. O selo de apoiador já está no seu perfil.';

  @override
  String get supportThanksTitle => 'Obrigado!';

  @override
  String get supportTitle => 'Apoiar o Stway';

  @override
  String get supporterBadge => 'Apoiador';

  @override
  String takeawaysReadChapter(String chapter) {
    return 'Ler $chapter inteiro';
  }

  @override
  String get takeawaysReviewLabel => 'Para rever';

  @override
  String takeawaysRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você encontrou $count coisas no texto',
      one: 'Você encontrou 1 coisa no texto',
    );
    return '$_temp0';
  }

  @override
  String get takeawaysRowReviewOnly => 'Veja o que rever no texto';

  @override
  String get takeawaysSubtitle => 'Toque numa frase para estudar o versículo.';

  @override
  String get takeawaysTitle => 'O que você viu no texto';

  @override
  String get todayPostcardSlideHint => 'Seu postal';

  @override
  String get todayShareInsight => 'Compartilhar esta frase';

  @override
  String get todayShareNudgeA => 'Alguém perto de você precisa ouvir isso.';

  @override
  String get todayShareNudgeB => 'Compartilhe a Palavra. Ela muda vidas.';

  @override
  String get todayShareNudgeC => 'Leve essa frase a alguém hoje.';

  @override
  String get todayShareNudgeMark => 'Palavra';

  @override
  String get todaySharePostcard => 'Compartilhar postal';

  @override
  String tomorrowDayOf(int streak, int goal) {
    return 'Dia $streak de $goal';
  }

  @override
  String tomorrowLine(String title) {
    return 'Amanhã: $title';
  }

  @override
  String get tomorrowNextTrail => 'Próxima trilha';

  @override
  String get tomorrowNextTrailOnMap => 'A próxima trilha já está no mapa.';

  @override
  String get tomorrowSevenDays => 'Sete dias. O hábito pegou.';

  @override
  String get tomorrowStoryContinues => 'A história continua no texto.';

  @override
  String get tomorrowTodayYouSaw => 'Hoje você viu';

  @override
  String tomorrowYesterday(String text) {
    return 'Ontem: $text';
  }

  @override
  String get trailGiftCardBody =>
      'Seu passe do mês libera ela inteira para quem você escolher.';

  @override
  String get trailGiftCardTitle => 'Dar esta trilha a alguém';

  @override
  String get trailGiftCodeSubtitle =>
      'Cole a mensagem com o link do passe ou digite o código de 8 letras.';

  @override
  String get trailGiftEyebrow => 'Passe de trilha';

  @override
  String get trailGiftFailed =>
      'Não foi possível abrir o passe. Tente de novo.';

  @override
  String get trailGiftGivePickSubtitle =>
      'Quem receber caminha nela inteira, sem pagar e sem prazo.';

  @override
  String get trailGiftGivePickTitle => 'Qual trilha você vai liberar?';

  @override
  String get trailGiftInvalid => 'Este passe não existe. Confira o link.';

  @override
  String get trailGiftMonthChoose => 'Escolher a trilha eu mesmo';

  @override
  String get trailGiftMonthOpen =>
      'Você chamou alguém para a Companhia, e o passe deste mês foi junto no convite. Quem aceitar ganha uma trilha do Peregrino+ e escolhe qual. Se preferir, escolha você a trilha agora.';

  @override
  String get trailGiftMonthOpenLink =>
      'Seu passe deste mês está pronto e ninguém recebeu ainda. Quem abrir o link escolhe a trilha.';

  @override
  String get trailGiftMonthPick => 'Escolher a trilha por ela';

  @override
  String get trailGiftMonthReady =>
      'Você tem 1 passe neste mês. Mande para alguém: a pessoa escolhe uma trilha do Peregrino+ e caminha nela inteira, sem pagar e sem prazo.';

  @override
  String trailGiftMonthReserved(String trail) {
    return 'Seu passe deste mês está guardado para $trail. Ninguém recebeu ainda.';
  }

  @override
  String get trailGiftMonthReshare => 'Compartilhar de novo';

  @override
  String get trailGiftMonthSend => 'Enviar o passe';

  @override
  String get trailGiftMonthSwap => 'Trocar a trilha';

  @override
  String get trailGiftMonthTitle => 'Sua assinatura libera alguém';

  @override
  String get trailGiftMonthTrial =>
      'Depois do teste grátis, você libera 1 trilha do Peregrino+ por mês para quem quiser.';

  @override
  String get trailGiftNeedsAccount =>
      'Entre na sua conta para receber o passe. Ele abre sozinho logo depois.';

  @override
  String get trailGiftNotNeeded =>
      'Você já tem esta trilha. O passe fica para outra pessoa.';

  @override
  String get trailGiftOwn => 'Este passe é seu. Compartilhe com alguém.';

  @override
  String trailGiftPending(String trail) {
    return 'Termine $trail, que você recebeu, para receber outro passe. Este passe continua com quem enviou.';
  }

  @override
  String get trailGiftPickSubtitle =>
      'Escolha qual trilha do Peregrino+ é sua. Ela fica aberta inteira, sem prazo.';

  @override
  String trailGiftPickTitle(String name) {
    return '$name te deu uma trilha';
  }

  @override
  String get trailGiftProfileCaption =>
      'Cole o link ou digite o código de 8 letras';

  @override
  String get trailGiftProfileTitle => 'Recebeu um passe de trilha?';

  @override
  String trailGiftReceivedBody(String name) {
    return '$name liberou esta trilha para você. Ela é sua, inteira e sem prazo.';
  }

  @override
  String get trailGiftSendFailed =>
      'Não foi possível criar o passe. Tente de novo.';

  @override
  String get trailGiftShareCta => 'Compartilhar o passe';

  @override
  String trailGiftShareOpenText(String link, String code) {
    return 'Sem pesquisar: o que os magos deram a Jesus?\n\nOuro, incenso e mirra. Acertou? 😏 (Mateus 2:11)\n\nAgora é minha vez: te dei uma trilha do Stway, você escolhe qual 🎁 E ela fica sua, inteira.\n\nAbre aqui: $link\nAinda não tem o app? Instala, entra e toca em “Recebeu um passe de trilha?” no Perfil. Código: $code';
  }

  @override
  String get trailGiftShareSubject => 'Uma trilha do Stway para você';

  @override
  String trailGiftShareText(String trail, String link, String code) {
    return 'Sem pesquisar: o que os magos deram a Jesus?\n\nOuro, incenso e mirra. Acertou? 😏 (Mateus 2:11)\n\nAgora é minha vez: te dei de presente a trilha $trail no Stway 🎁 Inteira, é sua.\n\nAbre aqui: $link\nAinda não tem o app? Instala, entra e toca em “Recebeu um passe de trilha?” no Perfil. Código: $code';
  }

  @override
  String get trailGiftSheetBody =>
      'Quem receber caminha nesta trilha inteira, sem pagar e sem prazo. Você tem 1 passe por mês.';

  @override
  String trailGiftSheetSwap(String trail) {
    return 'Seu passe deste mês está guardado para $trail e ninguém o recebeu ainda. Compartilhar esta trilha no lugar?';
  }

  @override
  String get trailGiftSheetSwapOpen =>
      'Seu passe deste mês está no seu convite de companhia e ninguém aceitou ainda. Compartilhar esta trilha no lugar?';

  @override
  String trailGiftSheetUsed(String trail, String name) {
    return 'Neste mês você liberou $trail para $name. Um novo passe chega no dia 1º.';
  }

  @override
  String get trailGiftSomeone => 'Alguém';

  @override
  String get trailGiftTaken => 'Outra pessoa já recebeu este passe.';

  @override
  String get trailMapCrossing => 'Travessia';

  @override
  String trailMapGoToScene(String scene) {
    return 'Ir para $scene';
  }

  @override
  String trailMapSceneLockedBody(String scene) {
    return 'Termine “$scene” para abrir esta cena. Elas vão em ordem: cada uma prepara a próxima.';
  }

  @override
  String get trailsCleared => 'Concluída';

  @override
  String trailsContinueSemantics(String title) {
    return 'Continuar · $title';
  }

  @override
  String get trailsDonateBody =>
      'Uma contribuição voluntária para as próximas trilhas.';

  @override
  String get trailsDonateCta => 'Doar';

  @override
  String get trailsDonateTitle => 'Ajude a continuar';

  @override
  String trailsDoneOfTotal(int done, int total) {
    return '$done de $total';
  }

  @override
  String get trailsDoorIntroBible =>
      'A Bíblia inteira, livro a livro. O Antigo Testamento guarda a promessa; o Novo mostra o cumprimento em Jesus. No Panorama, os pontos altos de cada livro em poucas cenas.';

  @override
  String get trailsDoorIntroHowItWorks =>
      'Cada trilha é feita de etapas e cenas curtas. Ao terminar uma trilha, a seguinte se abre.';

  @override
  String get trailsDoorIntroLabel => 'Antes de começar';

  @override
  String get trailsDoorIntroLife =>
      'A fé no dia a dia. Discipulado, oração e a história da igreja: como seguir Jesus hoje, como orar e como a fé chegou até nós.';

  @override
  String get trailsDoorIntroStudy =>
      'Ferramentas para ler a Bíblia com mais cuidado: hermenêutica, hebraico e grego, doutrina e a pessoa de Cristo, sempre a partir do próprio texto.';

  @override
  String get trailsDoorIntroThemes =>
      'A Bíblia lida por fios, não por livros: as pessoas que a carregam, as promessas e o cumprimento, os grandes temas e as parábolas. Cada trilha segue um fio por vários livros.';

  @override
  String get trailsDownloading => 'Baixando…';

  @override
  String get trailsEmptyBody =>
      'O currículo baixa na primeira abertura. Se a rede oscilar, toque para tentar de novo.';

  @override
  String get trailsEmptyTitle => 'As cenas ainda não chegaram';

  @override
  String get trailsHorizonBody => 'Novas trilhas estão sendo preparadas.';

  @override
  String get trailsHorizonEyebrow => 'No horizonte';

  @override
  String get trailsHubBibleBody => 'Antigo e Novo Testamento, e o Panorama.';

  @override
  String get trailsHubStudy => 'Fundamentos';

  @override
  String get trailsHubStudyBody => 'Hermenêutica, línguas e doutrina.';

  @override
  String get trailsHubThemes => 'Temas';

  @override
  String get trailsHubThemesBody => 'Sabedoria e os fios da Bíblia.';

  @override
  String get trailsInProgress => 'Em andamento';

  @override
  String get trailsJourneySoonBody =>
      'Estas trilhas ainda estão sendo preparadas.';

  @override
  String trailsLabeledScenesOf(String label, int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$label · $done de $total cenas',
      one: '$label · $done de 1 cena',
    );
    return '$_temp0';
  }

  @override
  String get trailsLeaveAllAwareness =>
      'Estou ciente de que vou perder o progresso, as medalhas e os selos das trilhas abertas';

  @override
  String get trailsLeaveAllBody =>
      'Tudo das trilhas abertas some — cenas, modos, baús, medalhas, selos e postais. Trilhas concluídas, passos e sequência do app permanecem. Não dá para desfazer.';

  @override
  String get trailsLeaveAllCta => 'Sair de todas as trilhas';

  @override
  String get trailsLeaveAllDone => 'Pronto. Escolha uma trilha para recomeçar.';

  @override
  String get trailsLeaveAllTitle => 'Sair de todas as trilhas?';

  @override
  String get trailsLeaveAwareness =>
      'Estou ciente de que vou perder o progresso, as medalhas e os selos desta trilha';

  @override
  String get trailsLeaveBody =>
      'Tudo desta trilha some — cenas, modos, baús, medalhas, selos e postais. Passos e sequência do app permanecem. Não dá para desfazer.';

  @override
  String get trailsLeaveCta => 'Sair da trilha';

  @override
  String get trailsLeaveTitle => 'Sair da trilha?';

  @override
  String trailsModeAllSealed(String mode) {
    return '$mode concluída · os três modos desta trilha estão selados';
  }

  @override
  String trailsModeChip(String mode) {
    return 'Modo $mode';
  }

  @override
  String trailsModeCleared(String mode) {
    return '$mode concluída';
  }

  @override
  String trailsModeNextHint(String mode, String next) {
    return '$mode concluída · o próximo modo é $next';
  }

  @override
  String trailsModeReplayHint(String cleared, String active) {
    return '$cleared concluída · progresso abaixo é do modo $active';
  }

  @override
  String trailsModesCleared(String modes) {
    return '$modes concluídas';
  }

  @override
  String trailsOpenMore(String first, int count) {
    return '$first e mais $count';
  }

  @override
  String get trailsOpenSubtitle => 'Escolha por onde continuar.';

  @override
  String get trailsOpenTitle => 'Suas trilhas abertas';

  @override
  String trailsRealmTrailCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trilhas',
      one: '1 trilha',
    );
    return '$_temp0';
  }

  @override
  String trailsRealmTrailsDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total trilhas',
      one: '$done de 1 trilha',
    );
    return '$_temp0';
  }

  @override
  String trailsScenesOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total cenas',
      one: '$done de 1 cena',
    );
    return '$_temp0';
  }

  @override
  String trailsScenesShort(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total cenas',
      one: '$done/1 cena',
    );
    return '$_temp0';
  }

  @override
  String get trailsShelfBible => 'Bíblia';

  @override
  String get trailsShelfThemes => 'Temáticos';

  @override
  String trailsStage(String roman) {
    return 'Etapa $roman';
  }

  @override
  String get trailsSuggestedStart => 'Sugestão para começar';

  @override
  String trailsTrailNumber(String roman) {
    return 'Trilha $roman';
  }

  @override
  String ttsNoVoices(String language) {
    return 'Nenhuma voz em $language instalada. Instale nas configurações de texto para fala do aparelho.';
  }

  @override
  String get ttsSectionVoice => 'Voz da leitura';

  @override
  String get ttsSpeedFast => 'Rápido';

  @override
  String get ttsSpeedNormal => 'Normal';

  @override
  String get ttsSpeedSlow => 'Devagar';

  @override
  String get ttsTest => 'Testar voz';

  @override
  String get ttsTestStop => 'Parar';

  @override
  String get ttsVoiceAuto => 'Automática';

  @override
  String get ttsVoiceFemale => 'feminina';

  @override
  String ttsVoiceHint(String language) {
    return 'Vozes instaladas neste aparelho para $language.';
  }

  @override
  String get ttsVoiceMale => 'masculina';

  @override
  String ttsVoiceNumbered(int number) {
    return 'Voz $number';
  }

  @override
  String get updateCheckFailed => 'Não foi possível verificar agora.';

  @override
  String get updateDefaultMessage =>
      'Tem versão nova do STWAY esperando por você, com novidades e correções. Atualize para ver tudo o que chegou.';

  @override
  String get updateEyebrow => 'Atualização';

  @override
  String get updateInStore => 'Na loja';

  @override
  String get updateNow => 'Atualizar agora';

  @override
  String get updateSoftTitle => 'Nova versão disponível';

  @override
  String get updateStoreOpenFailed =>
      'Não foi possível abrir a loja. Tente de novo.';

  @override
  String get vaultSeeAll => 'Ver coleção completa';

  @override
  String get verseStudyAttribution =>
      'Léxico e texto etiquetado: STEPBible / Tyndale House Cambridge (CC BY 4.0). Tradução do léxico: A soma da Palavra (somadapalavra.com.br), CC BY 4.0. Referências cruzadas: openbible.info (CC BY).';

  @override
  String get verseStudyCopied => 'Copiado';

  @override
  String get verseStudyCrossRefs => 'Referências cruzadas';

  @override
  String get verseStudyDefinition => 'Definição';

  @override
  String get verseStudyEmptyBody =>
      'O léxico Strong, a gramática e cada vez que ela aparece nas Escrituras abrem aqui.';

  @override
  String get verseStudyEmptyTitle => 'Toque numa palavra original';

  @override
  String get verseStudyEyebrow => 'No original';

  @override
  String get verseStudyFirst => 'primeira';

  @override
  String verseStudyGlossCount(String gloss, int count) {
    return '$gloss · $count×';
  }

  @override
  String get verseStudyGoToText => 'Ir para o texto';

  @override
  String get verseStudyInThisBook => 'Neste livro — em ordem canônica.';

  @override
  String get verseStudyInThisVerse => 'Neste versículo';

  @override
  String get verseStudyLast => 'última';

  @override
  String get verseStudyLemma => 'Lema';

  @override
  String get verseStudyListenLemma => 'Ouvir o original';

  @override
  String get verseStudyLoadFailed => 'Não foi possível carregar o original.';

  @override
  String get verseStudyLoading => 'Abrindo o léxico…';

  @override
  String get verseStudyMorphTap => 'Toque um termo para explicar';

  @override
  String get verseStudyNeedsRestart =>
      'Feche e abra o app de novo para carregar o original.';

  @override
  String get verseStudyNoCrossRefs =>
      'Sem conexões catalogadas para este versículo.';

  @override
  String get verseStudyNoData => 'Sem dados de originais para este versículo.';

  @override
  String get verseStudyNoOtherHits => 'Sem outras ocorrências neste recorte.';

  @override
  String get verseStudyNotLiteral =>
      'A Tradução Brasileira não traz esta forma à letra neste versículo.';

  @override
  String verseStudyOccurrencesIn(String book) {
    return 'Ocorrências em $book';
  }

  @override
  String get verseStudyOnlyHere => 'Só neste versículo no índice.';

  @override
  String verseStudyOriginalForm(String lang) {
    return 'Forma no $lang';
  }

  @override
  String get verseStudyOtherBooks => 'Em outros livros';

  @override
  String get verseStudyOtherBooksBody =>
      'A primeira aparição em cada livro, em ordem canônica.';

  @override
  String get verseStudyParticleNearby =>
      'Esta partícula aparece milhares de vezes. Abaixo, as formas perto deste versículo.';

  @override
  String verseStudyParticleNote(int count) {
    return 'Partícula gramatical · $count formas no cânon. O sentido está no nome ou no verbo que ela acompanha.';
  }

  @override
  String verseStudySpan(int count, String first, String last) {
    return '$count lugares · de $first a $last';
  }

  @override
  String get verseStudyTabLinks => 'Conexões';

  @override
  String verseStudyTabLinksCount(int count) {
    return 'Conexões · $count';
  }

  @override
  String get verseStudyTabUses => 'Usos';

  @override
  String verseStudyTabUsesCount(int count) {
    return 'Usos · $count';
  }

  @override
  String get verseStudyTabWord => 'Palavra';

  @override
  String get verseStudyThisForm => 'Nesta forma';

  @override
  String get verseStudyTranslations => 'Como a TB traduz';

  @override
  String verseStudyTranslationsAlso(String list) {
    return 'Também: $list';
  }

  @override
  String get verseStudyTranslationsBody =>
      'A mesma palavra original aparece com estes sentidos na Tradução Brasileira.';

  @override
  String verseStudyTranslationsHere(String word) {
    return 'Aqui: $word';
  }

  @override
  String get verseStudyVerseUnavailable =>
      'Versículo indisponível nesta tradução.';

  @override
  String get verseStudyViewInterlinear => 'Interlinear';

  @override
  String get verseStudyViewVerse => 'Versículo';

  @override
  String get walkCountdownDays => 'dias';

  @override
  String get walkCountdownHours => 'horas';

  @override
  String get walkCountdownLabel => 'Abre em';

  @override
  String get walkCountdownMinutes => 'min';

  @override
  String get walkCountdownSeconds => 'seg';

  @override
  String get walkCrowdEmpty => 'Ninguém entrou ainda.\nSeja o primeiro.';

  @override
  String get walkCrowdHeader => 'Quem vai caminhar junto';

  @override
  String get walkCrowdListSubtitle => 'Toque em alguém para ver o perfil.';

  @override
  String walkTogetherDayOf(int day, int total) {
    return 'Dia $day de $total';
  }

  @override
  String walkTogetherDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias no mesmo ritmo',
      one: '1 dia no mesmo ritmo',
    );
    return '$_temp0';
  }

  @override
  String get walkTogetherInvite => 'Chamar alguém';

  @override
  String get walkTogetherJoin => 'Contar comigo';

  @override
  String get walkTogetherKicker => 'Estação';

  @override
  String get walkTogetherOpen => 'Abrir o calendário';

  @override
  String walkTogetherPitch(int count) {
    return '$count dias · uma cena por dia.';
  }

  @override
  String walkTogetherShareSubject(String title) {
    return '$title · Stway';
  }

  @override
  String walkTogetherShareText(
    String title,
    String pitch,
    String start,
    String url,
  ) {
    return 'Sem pesquisar: quantos magos visitaram Jesus?\n\nSe respondeu três… a Bíblia não diz. 😏 (Mateus 2:1)\n\nVem comigo no $title do Stway? Você lê a cena e o quiz te pega no detalhe.\n$pitch\nComeça em $start.\n\n$url';
  }

  @override
  String walkTogetherStartsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Começa em $days dias',
      one: 'Começa amanhã',
      zero: 'Começa hoje',
    );
    return '$_temp0';
  }

  @override
  String walkTogetherToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fizeram o dia de hoje',
      one: '1 fez o dia de hoje',
      zero: 'ninguém fez o dia ainda',
    );
    return '$_temp0';
  }

  @override
  String walkTogetherWalkers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peregrinos',
      one: '1 peregrino',
      zero: 'Ninguém ainda',
    );
    return '$_temp0';
  }

  @override
  String get waveCta => 'Acenar';

  @override
  String get waveKindCheer => 'Força, o grupo está com você';

  @override
  String get waveKindMiss => 'Sentimos sua falta';

  @override
  String get waveKindPlan => 'Entra no propósito com a gente?';

  @override
  String get waveKindPray => 'Estou orando por você';

  @override
  String get waveKindStudy => 'Vem caminhar com o grupo';

  @override
  String waveSheetSubtitle(String name) {
    return 'Escolha o recado. Chega como notificação para $name.';
  }

  @override
  String get webRedeemDone =>
      'Peregrino+ ativado. A assinatura do site agora está na sua conta.';

  @override
  String webRedeemExpired(String email) {
    return 'O link venceu. Um novo foi enviado para $email.';
  }

  @override
  String get webRedeemFailed =>
      'Não foi possível ativar a assinatura do site. Tente de novo em instantes.';

  @override
  String get webRedeemInvalid =>
      'Este link de ativação não vale mais. Se você já ativou, o Peregrino+ está na sua conta.';

  @override
  String get webRedeemNeedsAccount =>
      'Entre na sua conta e toque no link de novo para ativar o Peregrino+ do site.';

  @override
  String get webRedeemOtherAccount =>
      'Esta assinatura do site já está ligada a outra conta do Stway.';

  @override
  String get weeklyReviewDoneBody =>
      'Revisão feita. Na próxima semana tem outra.';

  @override
  String weeklyReviewEmptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faça pelo menos $count cenas novas na semana para ter a revisão.',
      one: 'Faça pelo menos 1 cena nova na semana para ter a revisão.',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReviewEmptyTitle => 'Ainda não há revisão';

  @override
  String weeklyReviewHeadline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas nesta semana',
      one: '1 cena nesta semana',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReviewInsightsHeader => 'O “Hoje:” de cada cena';

  @override
  String get weeklyReviewIntro =>
      'Toque numa cena para reler o “Hoje:” e, no fim, responda 3 perguntas sobre elas.';

  @override
  String get weeklyReviewMissionIntro =>
      'Três perguntas das cenas desta semana.';

  @override
  String get weeklyReviewMissionTitle => 'Revisão da semana';

  @override
  String get weeklyReviewNoQuestions =>
      'Não achei as perguntas destas cenas no aparelho. Tente de novo com internet.';

  @override
  String get weeklyReviewPreparing => 'Preparando…';

  @override
  String weeklyReviewRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String weeklyReviewSceneLine(String trail, String scene) {
    return '$trail · $scene';
  }

  @override
  String get weeklyReviewSeePlus => 'Conhecer o Peregrino+';

  @override
  String get weeklyReviewStart => 'Responder 3 perguntas';

  @override
  String get weeklyReviewTitle => 'Revisão da semana';

  @override
  String weeklyReviewTodayInsight(String insight) {
    return 'Hoje: $insight';
  }

  @override
  String get weeklyReviewTodayNext => 'Próxima cena';

  @override
  String weeklyReviewTodayPage(int index, int total) {
    return '$index de $total';
  }

  @override
  String get weeklyReviewTodayPrev => 'Cena anterior';

  @override
  String get whatsNew112AtlasBody =>
      'Na aba Bíblia, veja quem é quem e onde fica, com mapa. Ou toque num versículo durante a leitura.';

  @override
  String get whatsNew112AtlasTitle => 'Atlas: pessoas e lugares';

  @override
  String get whatsNew112GesturesBody =>
      'Dois jeitos novos de responder: ligue as palavras na cena e carimbe os pares na Travessia.';

  @override
  String get whatsNew112GesturesTitle => 'Ponte de palavras e Ligar pares';

  @override
  String get whatsNew112JourneyBody =>
      'Cada parada da Jornada tem o capítulo onde aconteceu. Ler acende ele na aba Lidos.';

  @override
  String get whatsNew112JourneyTitle => 'Jornada: leia onde aconteceu';

  @override
  String get whatsNew112MemoryBody =>
      'Monte o versículo peça por peça. Ele volta no dia certo para firmar, e cada revisão segura sua sequência.';

  @override
  String get whatsNew112MemoryTitle => 'Memorizar: até +160 passos por dia';

  @override
  String get whatsNew112MonthBody =>
      'Placares de passos, dias, leitura, Companhia e Desafio mostram quanto falta para alcançar quem vai na frente. No dia 2, o mês vira história: pódio, Constante e Guardião de cada livro.';

  @override
  String get whatsNew112MonthTitle => 'Caravana: placares e fim de mês';

  @override
  String get whatsNew112ReaderBody =>
      'Só o texto na tela. Toque num versículo para guardar, ouvir, comparar ou ver o original. O que você lê acende na aba Lidos.';

  @override
  String get whatsNew112ReaderTitle => 'Leitor da Bíblia mais limpo';

  @override
  String get whatsNew112ScenesBody =>
      'Sem meta e sem limite por dia. A 1ª cena do dia ainda soma +10 por dia seguido no mês.';

  @override
  String get whatsNew112ScenesTitle => 'Toda cena nova vale 100%';

  @override
  String get whatsNew114CodeBody =>
      'Ganhou um código? No Perfil, ele libera uma trilha ou o Peregrino+, sem cartão e sem renovação.';

  @override
  String get whatsNew114CodeTitle => 'Tenho um código';

  @override
  String get whatsNew114CompanionBody =>
      'Chame alguém para caminhar já depois da sua cena. No dia em que os dois fazem a cena, o cordão cresce e os dois ganham.';

  @override
  String whatsNew114CompanionTitle(int steps) {
    return 'Companhia: +$steps passos por dia';
  }

  @override
  String get whatsNewEyebrow => 'Novidades';

  @override
  String get whatsNewTitle => 'Olhe o que chegou no caminho';

  @override
  String get widgetBackToTrail => 'Volte para a trilha';

  @override
  String get widgetDayDone => 'Dia garantido';

  @override
  String get widgetKeepStreak => 'Mantenha sua sequência';

  @override
  String widgetScenesLeftToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count cenas hoje',
      one: 'Falta 1 cena hoje',
    );
    return '$_temp0';
  }

  @override
  String get widgetShortAway => 'Volte hoje';

  @override
  String get widgetShortSafe => 'Feito hoje';

  @override
  String get widgetStartStreak => 'Comece sua sequência';

  @override
  String get widgetStreakSafe => 'Sequência garantida hoje';

  @override
  String widgetTodayTitle(String title) {
    return 'Hoje: $title';
  }

  @override
  String widgetTomorrowTitle(String title) {
    return 'Amanhã: $title';
  }

  @override
  String get widgetWeekdayInitials => 'S,T,Q,Q,S,S,D';

  @override
  String get wordStatBooks => 'Livros';

  @override
  String get wordStatChapters => 'Capítulos';

  @override
  String get wordStatFavorites => 'Favoritos';

  @override
  String get wordStatNotes => 'Anotações';

  @override
  String yearReviewAdventWord(int total) {
    return 'de $total dias do Advento';
  }

  @override
  String yearReviewAnanBook(String book) {
    return '$book foi a sua casa este ano.';
  }

  @override
  String get yearReviewAnanDays =>
      'Cada quadradinho aceso foi um dia em que você voltou.';

  @override
  String get yearReviewAnanFeats =>
      'Isso é caminho de quem leva a Palavra a sério.';

  @override
  String get yearReviewAnanGrowth =>
      'Isso não é sorte. É leitura que ficou em você.';

  @override
  String get yearReviewAnanMap =>
      'Cada luz é um livro que você abriu este ano.';

  @override
  String get yearReviewAnanMode => 'É aqui que o seu olhar está mais afiado.';

  @override
  String get yearReviewAnanStanding =>
      'Não é sobre vencer ninguém. É sobre não parar.';

  @override
  String get yearReviewAnanTogether =>
      'Caminhar junto deixa o caminho mais leve.';

  @override
  String get yearReviewBookEyebrow => 'O livro onde você mais esteve';

  @override
  String yearReviewBooksFinishedWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'livros concluídos',
      one: 'livro concluído',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewCardDays => 'dias no caminho';

  @override
  String get yearReviewCardPostcards => 'postais';

  @override
  String get yearReviewCardStreak => 'dias seguidos';

  @override
  String yearReviewChaptersWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'capítulos lidos na Bíblia',
      one: 'capítulo lido na Bíblia',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewCollectionEyebrow => 'Sua coleção';

  @override
  String yearReviewCollectionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas viraram postais',
      one: '1 cena virou postal',
    );
    return '$_temp0';
  }

  @override
  String yearReviewCompanionWord(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias lado a lado com $name',
      one: 'dia lado a lado com $name',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewDaypartAfternoon => 'Caminha à tarde';

  @override
  String get yearReviewDaypartDawn => 'Caminha de madrugada';

  @override
  String get yearReviewDaypartMorning => 'Caminha de manhã';

  @override
  String get yearReviewDaypartNight => 'Caminha à noite';

  @override
  String yearReviewDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return 'em $_temp0 de caminhada';
  }

  @override
  String get yearReviewDaysEyebrow => 'Seu ano, dia a dia';

  @override
  String yearReviewDaysWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias no caminho',
      one: 'dia no caminho',
    );
    return '$_temp0';
  }

  @override
  String yearReviewEndBody(String next) {
    return 'Cada postal guarda um trecho que você leu. Que venha $next!';
  }

  @override
  String get yearReviewEyebrow => 'Retrospectiva';

  @override
  String get yearReviewFeatsEyebrow => 'Marcos do ano';

  @override
  String get yearReviewFirst => 'O primeiro';

  @override
  String yearReviewGroupLine(String name) {
    return 'Caminhando com o grupo $name';
  }

  @override
  String get yearReviewGrowthEyebrow => 'Você cresceu';

  @override
  String yearReviewGrowthLine(String mode, int from, int to) {
    return 'Acerto de primeira em $mode: de $from% para $to%';
  }

  @override
  String get yearReviewGrowthWord => 'pontos a mais de acerto';

  @override
  String get yearReviewLatest => 'O mais recente';

  @override
  String get yearReviewMapEyebrow => 'Sua Bíblia acesa';

  @override
  String get yearReviewMapFinished => 'concluído';

  @override
  String get yearReviewMapPostcard => 'com postal';

  @override
  String get yearReviewMapRead => 'lido na Bíblia';

  @override
  String yearReviewMapTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livros acesos de 66',
      one: '1 livro aceso de 66',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewModeEyebrow => 'Onde você mais acerta';

  @override
  String get yearReviewModeWord => 'de acerto de primeira';

  @override
  String get yearReviewOpen => 'Ver a retrospectiva';

  @override
  String yearReviewPerfectWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cenas sem errar nada',
      one: 'cena sem errar nada',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewPersonaAdvent => 'Peregrino do Advento';

  @override
  String get yearReviewPersonaAdventLine =>
      'Você esperou o Natal caminhando, dia após dia.';

  @override
  String get yearReviewPersonaConstant => 'Peregrino constante';

  @override
  String get yearReviewPersonaConstantLine =>
      'Você voltou dia após dia. É assim que se caminha.';

  @override
  String get yearReviewPersonaExplorer => 'Explorador das Escrituras';

  @override
  String get yearReviewPersonaExplorerLine =>
      'Você atravessou a Bíblia de ponta a ponta.';

  @override
  String yearReviewPersonaEyebrow(String year) {
    return 'Quem você foi em $year';
  }

  @override
  String get yearReviewPersonaGroup => 'Constante no grupo';

  @override
  String get yearReviewPersonaGroupLine =>
      'Você fez o caminho com outros e não largou ninguém.';

  @override
  String get yearReviewPersonaGrower => 'Aprendiz que cresce';

  @override
  String get yearReviewPersonaGrowerLine =>
      'Hoje você entende o que não entendia no começo do ano.';

  @override
  String get yearReviewPersonaPilgrim => 'Peregrino a caminho';

  @override
  String get yearReviewPersonaPilgrimLine =>
      'Todo caminho começa com os primeiros passos. Os seus foram dados.';

  @override
  String get yearReviewPersonaReader => 'Leitor da Palavra';

  @override
  String get yearReviewPersonaReaderLine =>
      'Você leu capítulo por capítulo, sem pressa.';

  @override
  String get yearReviewPhraseEyebrow => 'A frase que ficou';

  @override
  String yearReviewPostcards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count postais',
      one: '1 postal',
    );
    return '$_temp0';
  }

  @override
  String yearReviewPostcardsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'postais no caminho',
      one: 'postal no caminho',
    );
    return '$_temp0';
  }

  @override
  String yearReviewRecognitionsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vezes que alguém reconheceu sua caminhada',
      one: 'vez que alguém reconheceu sua caminhada',
    );
    return '$_temp0';
  }

  @override
  String yearReviewSealsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'selos Constante no grupo',
      one: 'selo Constante no grupo',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewShareCta => 'Compartilhar meu ano';

  @override
  String get yearReviewShareEyebrow => 'Seu ano em um card';

  @override
  String get yearReviewShareSlide => 'Compartilhar';

  @override
  String yearReviewShareText(String year, String link) {
    return 'Minha caminhada na Bíblia em $year, cena a cena, no STWAY: $link';
  }

  @override
  String get yearReviewStandingEyebrow => 'Na Caravana';

  @override
  String yearReviewStandingLine(String month, int pct, int total) {
    return 'Em $month, você ficou entre os $pct% que mais caminharam, de $total peregrinos.';
  }

  @override
  String yearReviewStandingTop(int pct) {
    return 'Top $pct%';
  }

  @override
  String get yearReviewTap => 'Toque para continuar';

  @override
  String yearReviewTitle(String year) {
    return 'Sua caminhada em $year';
  }

  @override
  String get yearReviewTogetherEyebrow => 'Você não caminhou sozinho';

  @override
  String yearReviewTopMonthLine(String month) {
    return 'Mês mais forte: $month';
  }

  @override
  String yearReviewTrailsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trilhas completas',
      one: 'trilha completa',
    );
    return '$_temp0';
  }

  @override
  String yearReviewVersesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'versículos guardados de cor',
      one: 'versículo guardado de cor',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewVideoCta => 'Compartilhar em vídeo';

  @override
  String get yearReviewVideoRendering => 'Montando o vídeo do seu ano…';

  @override
  String yearReviewYearStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias seguidos',
      one: '1 dia',
    );
    return 'Maior sequência: $_temp0';
  }
}
