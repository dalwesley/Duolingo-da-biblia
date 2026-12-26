import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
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
/// import 'gen/app_localizations.dart';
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
    Locale('pt'),
  ];

  /// No description provided for @adventPrizeClosed.
  ///
  /// In pt, this message translates to:
  /// **'O prazo do presente terminou. A caminhada segue aberta.'**
  String get adventPrizeClosed;

  /// No description provided for @adventPrizeConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} cenas confirmadas'**
  String adventPrizeConfirmed(int done, int total);

  /// No description provided for @adventPrizeEarnedGroup.
  ///
  /// In pt, this message translates to:
  /// **'Seu grupo chegou junto ao Natal.'**
  String get adventPrizeEarnedGroup;

  /// No description provided for @adventPrizeEarnedPair.
  ///
  /// In pt, this message translates to:
  /// **'Você e sua dupla chegaram juntos ao Natal.'**
  String get adventPrizeEarnedPair;

  /// No description provided for @adventPrizeEarnedSolo.
  ///
  /// In pt, this message translates to:
  /// **'Você caminhou o Advento inteiro, um passo por dia.'**
  String get adventPrizeEarnedSolo;

  /// No description provided for @adventPrizeEarnedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você ganhou {months, plural, =1{1 mês} other{{months} meses}} de Peregrino+'**
  String adventPrizeEarnedTitle(int months);

  /// No description provided for @adventPrizeKept.
  ///
  /// In pt, this message translates to:
  /// **'Seus meses ficam guardados e entram quando sua assinatura terminar.'**
  String get adventPrizeKept;

  /// No description provided for @adventPrizeKicker.
  ///
  /// In pt, this message translates to:
  /// **'Presente do Advento'**
  String get adventPrizeKicker;

  /// No description provided for @adventPrizeMonths.
  ///
  /// In pt, this message translates to:
  /// **'{months, plural, =1{1 mês} other{{months} meses}}'**
  String adventPrizeMonths(int months);

  /// No description provided for @adventPrizeNeedsLogin.
  ///
  /// In pt, this message translates to:
  /// **'Entre com sua conta para o presente valer.'**
  String get adventPrizeNeedsLogin;

  /// No description provided for @adventPrizePlusUntil.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+ até {date}'**
  String adventPrizePlusUntil(String date);

  /// No description provided for @adventPrizePromise.
  ///
  /// In pt, this message translates to:
  /// **'Caminhe os {days} dias do Advento e ganhe até {months, plural, =1{1 mês} other{{months} meses}} de Peregrino+.'**
  String adventPrizePromise(int days, int months);

  /// No description provided for @adventPrizeRosterBefore.
  ///
  /// In pt, this message translates to:
  /// **'Dupla e grupo valem se estiverem formados até o fim do 1º dia ({date}).'**
  String adventPrizeRosterBefore(String date);

  /// No description provided for @adventPrizeRosterGroup.
  ///
  /// In pt, this message translates to:
  /// **'Você caminha em grupo. Com {count} do grupo concluindo, cada um que concluir ganha 3 meses.'**
  String adventPrizeRosterGroup(int count);

  /// No description provided for @adventPrizeRosterPair.
  ///
  /// In pt, this message translates to:
  /// **'Você caminha em dupla. Se os dois concluírem, cada um ganha 2 meses.'**
  String get adventPrizeRosterPair;

  /// No description provided for @adventPrizeRosterSolo.
  ///
  /// In pt, this message translates to:
  /// **'Nesta estação você caminha sozinho. Ao concluir, ganha 1 mês.'**
  String get adventPrizeRosterSolo;

  /// No description provided for @adventPrizeShareLine.
  ///
  /// In pt, this message translates to:
  /// **'Quem caminha os {days} dias ganha até {months, plural, =1{1 mês} other{{months} meses}} de Peregrino+. Em dupla ou em grupo, ganha mais.'**
  String adventPrizeShareLine(int days, int months);

  /// No description provided for @adventPrizeStepADay.
  ///
  /// In pt, this message translates to:
  /// **'Um passo por dia; cada cena vale a partir do dia dela. Perdeu um dia? Dá para fazer depois, até {max} cenas por dia, até {date}.'**
  String adventPrizeStepADay(String date, int max);

  /// No description provided for @adventPrizeTierGroup.
  ///
  /// In pt, this message translates to:
  /// **'Concluir com {count}+ do seu grupo'**
  String adventPrizeTierGroup(int count);

  /// No description provided for @adventPrizeTierPair.
  ///
  /// In pt, this message translates to:
  /// **'Concluir com sua dupla da Companhia'**
  String get adventPrizeTierPair;

  /// No description provided for @adventPrizeTierSolo.
  ///
  /// In pt, this message translates to:
  /// **'Concluir sozinho'**
  String get adventPrizeTierSolo;

  /// No description provided for @adventPrizeUnconfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Alguns dias não foram confirmados (sem internet, rápido demais ou além das cenas do dia). Refaça a cena com conexão para ela valer no presente.'**
  String get adventPrizeUnconfirmed;

  /// No description provided for @adventPrizeWaitingOthers.
  ///
  /// In pt, this message translates to:
  /// **'Quando sua dupla ou seu grupo concluir, seu presente sobe.'**
  String get adventPrizeWaitingOthers;

  /// No description provided for @appReportCategoryAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta e progresso'**
  String get appReportCategoryAccount;

  /// No description provided for @appReportCategoryBug.
  ///
  /// In pt, this message translates to:
  /// **'Algo não funciona'**
  String get appReportCategoryBug;

  /// No description provided for @appReportCategoryOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get appReportCategoryOther;

  /// No description provided for @appReportCategorySubscription.
  ///
  /// In pt, this message translates to:
  /// **'Assinatura e compras'**
  String get appReportCategorySubscription;

  /// No description provided for @appReportCategorySuggestion.
  ///
  /// In pt, this message translates to:
  /// **'Sugestão'**
  String get appReportCategorySuggestion;

  /// No description provided for @appReportCommentHint.
  ///
  /// In pt, this message translates to:
  /// **'O que você estava fazendo e o que deu errado…'**
  String get appReportCommentHint;

  /// No description provided for @appReportHintAccount.
  ///
  /// In pt, this message translates to:
  /// **'Login, sincronização ou progresso perdido'**
  String get appReportHintAccount;

  /// No description provided for @appReportHintBug.
  ///
  /// In pt, this message translates to:
  /// **'Tela travou, botão não responde, algo some ou fecha'**
  String get appReportHintBug;

  /// No description provided for @appReportHintOther.
  ///
  /// In pt, this message translates to:
  /// **'Algo mais que não se encaixa acima'**
  String get appReportHintOther;

  /// No description provided for @appReportHintSubscription.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+, cobrança ou restaurar compra'**
  String get appReportHintSubscription;

  /// No description provided for @appReportHintSuggestion.
  ///
  /// In pt, this message translates to:
  /// **'Uma ideia para o Stway ficar melhor'**
  String get appReportHintSuggestion;

  /// No description provided for @appReportIntro.
  ///
  /// In pt, this message translates to:
  /// **'Conte o que aconteceu. A versão do app e o aparelho vão junto, para a gente conseguir reproduzir.'**
  String get appReportIntro;

  /// No description provided for @appReportSent.
  ///
  /// In pt, this message translates to:
  /// **'Relato enviado. Obrigado.'**
  String get appReportSent;

  /// No description provided for @appReportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Relatar um problema'**
  String get appReportTitle;

  /// No description provided for @atlasAlsoCalled.
  ///
  /// In pt, this message translates to:
  /// **'Também: {names}'**
  String atlasAlsoCalled(String names);

  /// No description provided for @atlasAppears.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Aparece em 1 versículo} other{Aparece em {count} versículos}}'**
  String atlasAppears(int count);

  /// No description provided for @atlasAttribution.
  ///
  /// In pt, this message translates to:
  /// **'Dados: STEPBible (Tyndale House) e OpenBible.info, CC BY 4.0. Mapa: Natural Earth.'**
  String get atlasAttribution;

  /// No description provided for @atlasChild.
  ///
  /// In pt, this message translates to:
  /// **'filho ou filha'**
  String get atlasChild;

  /// No description provided for @atlasFamily.
  ///
  /// In pt, this message translates to:
  /// **'Família'**
  String get atlasFamily;

  /// No description provided for @atlasFather.
  ///
  /// In pt, this message translates to:
  /// **'pai'**
  String get atlasFather;

  /// No description provided for @atlasFirstMention.
  ///
  /// In pt, this message translates to:
  /// **'Primeira menção'**
  String get atlasFirstMention;

  /// No description provided for @atlasFound.
  ///
  /// In pt, this message translates to:
  /// **'Você já encontrou nas cenas'**
  String get atlasFound;

  /// Ficha de lugar: quem fundou ou morou ali
  ///
  /// In pt, this message translates to:
  /// **'Ligados a este lugar'**
  String get atlasLinkedPeople;

  /// No description provided for @atlasMoreRefs.
  ///
  /// In pt, this message translates to:
  /// **'+{count}'**
  String atlasMoreRefs(int count);

  /// No description provided for @atlasMostCited.
  ///
  /// In pt, this message translates to:
  /// **'Mais citados'**
  String get atlasMostCited;

  /// No description provided for @atlasMother.
  ///
  /// In pt, this message translates to:
  /// **'mãe'**
  String get atlasMother;

  /// No description provided for @atlasNoResults.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum nome encontrado.'**
  String get atlasNoResults;

  /// No description provided for @atlasOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o Atlas'**
  String get atlasOpen;

  /// No description provided for @atlasPartner.
  ///
  /// In pt, this message translates to:
  /// **'cônjuge'**
  String get atlasPartner;

  /// No description provided for @atlasPassageEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Este trecho não cita pessoas nem lugares pelo nome.'**
  String get atlasPassageEmpty;

  /// Folha do trecho: pessoas, lugares e época. Também é o botão na ajuda da cena
  ///
  /// In pt, this message translates to:
  /// **'Quem, onde e quando'**
  String get atlasPassageTitle;

  /// No description provided for @atlasPeople.
  ///
  /// In pt, this message translates to:
  /// **'Personagens'**
  String get atlasPeople;

  /// No description provided for @atlasPerson.
  ///
  /// In pt, this message translates to:
  /// **'Pessoa'**
  String get atlasPerson;

  /// No description provided for @atlasPlace.
  ///
  /// In pt, this message translates to:
  /// **'Lugar'**
  String get atlasPlace;

  /// No description provided for @atlasPlaces.
  ///
  /// In pt, this message translates to:
  /// **'Lugares'**
  String get atlasPlaces;

  /// Ficha de pessoa: mini mapa dos lugares mais ligados a ela
  ///
  /// In pt, this message translates to:
  /// **'Por onde passou'**
  String get atlasPlacesOf;

  /// No description provided for @atlasReadLess.
  ///
  /// In pt, this message translates to:
  /// **'Ler menos'**
  String get atlasReadLess;

  /// No description provided for @atlasReadMore.
  ///
  /// In pt, this message translates to:
  /// **'Ler mais'**
  String get atlasReadMore;

  /// No description provided for @atlasSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar nome'**
  String get atlasSearchHint;

  /// No description provided for @atlasSibling.
  ///
  /// In pt, this message translates to:
  /// **'irmão ou irmã'**
  String get atlasSibling;

  /// Última linha da tela Atlas; abre o aviso e a votação
  ///
  /// In pt, this message translates to:
  /// **'Linha do tempo e mapas: em breve'**
  String get atlasSoonRow;

  /// No description provided for @atlasSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Pessoas e lugares da Bíblia'**
  String get atlasSubtitle;

  /// Atlas da Bíblia: pessoas e lugares
  ///
  /// In pt, this message translates to:
  /// **'Atlas'**
  String get atlasTitle;

  /// Ficha: quem e onde aparece nos mesmos versículos
  ///
  /// In pt, this message translates to:
  /// **'Aparece junto com'**
  String get atlasTogether;

  /// Estudo do versículo: quem e onde o versículo nomeia (Atlas)
  ///
  /// In pt, this message translates to:
  /// **'Pessoas e lugares'**
  String get atlasVerseSection;

  /// No description provided for @atlasVersesShort.
  ///
  /// In pt, this message translates to:
  /// **'{count} vers.'**
  String atlasVersesShort(int count);

  /// No description provided for @atlasWhen.
  ///
  /// In pt, this message translates to:
  /// **'Quando'**
  String get atlasWhen;

  /// No description provided for @atlasWhere.
  ///
  /// In pt, this message translates to:
  /// **'Onde'**
  String get atlasWhere;

  /// No description provided for @atlasWho.
  ///
  /// In pt, this message translates to:
  /// **'Quem'**
  String get atlasWho;

  /// No description provided for @atlasYearsAd.
  ///
  /// In pt, this message translates to:
  /// **'c. {from}–{to} d.C.'**
  String atlasYearsAd(int from, int to);

  /// No description provided for @atlasYearsBc.
  ///
  /// In pt, this message translates to:
  /// **'c. {from}–{to} a.C.'**
  String atlasYearsBc(int from, int to);

  /// No description provided for @atlasYearsCross.
  ///
  /// In pt, this message translates to:
  /// **'c. {from} a.C.–{to} d.C.'**
  String atlasYearsCross(int from, int to);

  /// No description provided for @authAccountDisabled.
  ///
  /// In pt, this message translates to:
  /// **'Esta conta está suspensa ou inativa. Se acha que é um engano, fale com a equipe pelo site stway.com.br.'**
  String get authAccountDisabled;

  /// No description provided for @authAccountExists.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma conta com este e-mail usando outro método de login.'**
  String get authAccountExists;

  /// No description provided for @authEnableProviders.
  ///
  /// In pt, this message translates to:
  /// **'Ative os provedores no Firebase Console: Authentication → Sign-in method → Anonymous e/ou Google.'**
  String get authEnableProviders;

  /// No description provided for @authFirebaseNotReady.
  ///
  /// In pt, this message translates to:
  /// **'Firebase ainda não está pronto.'**
  String get authFirebaseNotReady;

  /// No description provided for @authGenericError.
  ///
  /// In pt, this message translates to:
  /// **'Erro de Auth ({code}): {message}'**
  String authGenericError(String code, String message);

  /// No description provided for @authInvalidCredential.
  ///
  /// In pt, this message translates to:
  /// **'Credencial Google inválida. Cadastre o SHA-1 do app no Firebase e baixe o google-services.json de novo.'**
  String get authInvalidCredential;

  /// No description provided for @authLoginInProgress.
  ///
  /// In pt, this message translates to:
  /// **'Login em andamento.'**
  String get authLoginInProgress;

  /// No description provided for @authMissingIdToken.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar com o Google. Tente de novo.'**
  String get authMissingIdToken;

  /// No description provided for @authNetworkReset.
  ///
  /// In pt, this message translates to:
  /// **'Falha de rede ao falar com o Firebase Auth (conexão resetada). Tente de novo em Wi‑Fi estável ou dados móveis.'**
  String get authNetworkReset;

  /// No description provided for @authNoInternet.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com a internet. Verifique o Wi‑Fi/dados do aparelho.'**
  String get authNoInternet;

  /// No description provided for @authTooManyRequests.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas. Aguarde um pouco e tente de novo.'**
  String get authTooManyRequests;

  /// No description provided for @avatarChangePortrait.
  ///
  /// In pt, this message translates to:
  /// **'Alterar retrato'**
  String get avatarChangePortrait;

  /// No description provided for @avatarOpenProfile.
  ///
  /// In pt, this message translates to:
  /// **'Abrir perfil'**
  String get avatarOpenProfile;

  /// No description provided for @bibleBookCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 livro} other{{count} livros}}'**
  String bibleBookCount(int count);

  /// No description provided for @bibleBookFallback.
  ///
  /// In pt, this message translates to:
  /// **'Livro {number}'**
  String bibleBookFallback(int number);

  /// Selo do livro concluído
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get bibleBookFinished;

  /// Selo do livro concluído
  ///
  /// In pt, this message translates to:
  /// **'Concluído em {date}'**
  String bibleBookFinishedOn(String date);

  /// No description provided for @bibleBookReadSemantics.
  ///
  /// In pt, this message translates to:
  /// **'{book}, {read} de {total} capítulos lidos'**
  String bibleBookReadSemantics(String book, int read, int total);

  /// No description provided for @bibleChapterCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 capítulo} other{{count} capítulos}}'**
  String bibleChapterCount(int count);

  /// No description provided for @bibleChapterCountShort.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cap.} other{{count} caps.}}'**
  String bibleChapterCountShort(int count);

  /// No description provided for @bibleChapterLabel.
  ///
  /// In pt, this message translates to:
  /// **'Capítulo {chapter}'**
  String bibleChapterLabel(int chapter);

  /// No description provided for @bibleChapterReadSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Capítulo {chapter}, lido'**
  String bibleChapterReadSemantics(int chapter);

  /// No description provided for @bibleChaptersReadOf.
  ///
  /// In pt, this message translates to:
  /// **'{read} de {total} lidos'**
  String bibleChaptersReadOf(int read, int total);

  /// No description provided for @bibleCompareCopiedAll.
  ///
  /// In pt, this message translates to:
  /// **'Comparação copiada'**
  String get bibleCompareCopiedAll;

  /// No description provided for @bibleCompareCopyAll.
  ///
  /// In pt, this message translates to:
  /// **'Copiar tudo'**
  String get bibleCompareCopyAll;

  /// No description provided for @bibleCompareGreek.
  ///
  /// In pt, this message translates to:
  /// **'Grego'**
  String get bibleCompareGreek;

  /// No description provided for @bibleCompareHebrew.
  ///
  /// In pt, this message translates to:
  /// **'Hebraico'**
  String get bibleCompareHebrew;

  /// No description provided for @bibleCompareLiteral.
  ///
  /// In pt, this message translates to:
  /// **'Literal'**
  String get bibleCompareLiteral;

  /// No description provided for @bibleCompareLoading.
  ///
  /// In pt, this message translates to:
  /// **'Buscando este versículo em cada versão…'**
  String get bibleCompareLoading;

  /// No description provided for @bibleCompareMissing.
  ///
  /// In pt, this message translates to:
  /// **'Esta versão não traz este versículo.'**
  String get bibleCompareMissing;

  /// No description provided for @bibleCompareNextVerse.
  ///
  /// In pt, this message translates to:
  /// **'Próximo versículo'**
  String get bibleCompareNextVerse;

  /// No description provided for @bibleCompareOriginalMissing.
  ///
  /// In pt, this message translates to:
  /// **'O original deste versículo ainda não está no app.'**
  String get bibleCompareOriginalMissing;

  /// No description provided for @bibleComparePrevVerse.
  ///
  /// In pt, this message translates to:
  /// **'Versículo anterior'**
  String get bibleComparePrevVerse;

  /// No description provided for @bibleCompareReading.
  ///
  /// In pt, this message translates to:
  /// **'em leitura'**
  String get bibleCompareReading;

  /// No description provided for @bibleCompareRtlHint.
  ///
  /// In pt, this message translates to:
  /// **'lê-se da direita para a esquerda ←'**
  String get bibleCompareRtlHint;

  /// No description provided for @bibleCompareStudyCta.
  ///
  /// In pt, this message translates to:
  /// **'Palavra por palavra no original'**
  String get bibleCompareStudyCta;

  /// No description provided for @bibleCompareVerseOf.
  ///
  /// In pt, this message translates to:
  /// **'Versículo {verse} de {total}'**
  String bibleCompareVerseOf(int verse, int total);

  /// No description provided for @bibleDonate.
  ///
  /// In pt, this message translates to:
  /// **'Doar'**
  String get bibleDonate;

  /// No description provided for @bibleHeroContinueReading.
  ///
  /// In pt, this message translates to:
  /// **'Continuar leitura'**
  String get bibleHeroContinueReading;

  /// No description provided for @bibleHeroFreshBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Jesus, a Palavra que se fez carne — um bom começo.'**
  String get bibleHeroFreshBlurb;

  /// Link sob o botão do plano no topo da aba Bíblia: retoma a leitura livre
  ///
  /// In pt, this message translates to:
  /// **'ou continuar {reference}'**
  String bibleHeroOrContinue(String reference);

  /// Linha no card Continuar leitura quando a leitura do plano de hoje já foi feita
  ///
  /// In pt, this message translates to:
  /// **'Plano: leitura de hoje feita'**
  String get bibleHeroPlanDoneToday;

  /// Rótulo do card do topo da aba Bíblia quando mostra o capítulo do plano de hoje
  ///
  /// In pt, this message translates to:
  /// **'Leitura do plano'**
  String get bibleHeroPlanReading;

  /// Rodapé do card do plano na aba Bíblia: a porção de hoje e o tempo
  ///
  /// In pt, this message translates to:
  /// **'Hoje: {portion} · ~{minutes} min'**
  String bibleHeroPlanTodayLine(String portion, int minutes);

  /// No description provided for @bibleHeroStartHere.
  ///
  /// In pt, this message translates to:
  /// **'Continuar leitura'**
  String get bibleHeroStartHere;

  /// No description provided for @bibleIntroAudience.
  ///
  /// In pt, this message translates to:
  /// **'Para quem'**
  String get bibleIntroAudience;

  /// No description provided for @bibleIntroAuthorByTradition.
  ///
  /// In pt, this message translates to:
  /// **'{author} · tradição'**
  String bibleIntroAuthorByTradition(String author);

  /// No description provided for @bibleIntroWhen.
  ///
  /// In pt, this message translates to:
  /// **'Quando'**
  String get bibleIntroWhen;

  /// No description provided for @bibleIntroWho.
  ///
  /// In pt, this message translates to:
  /// **'Quem'**
  String get bibleIntroWho;

  /// No description provided for @bibleListenVoiceMissing.
  ///
  /// In pt, this message translates to:
  /// **'Seu aparelho não tem a voz em {language}. Instale nas configurações de voz (texto para fala) do aparelho para ouvir esta versão.'**
  String bibleListenVoiceMissing(String language);

  /// No description provided for @bibleLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir a Bíblia.'**
  String get bibleLoadError;

  /// No description provided for @bibleNewTestament.
  ///
  /// In pt, this message translates to:
  /// **'Novo Testamento'**
  String get bibleNewTestament;

  /// No description provided for @bibleNoteDelete.
  ///
  /// In pt, this message translates to:
  /// **'Apagar anotação'**
  String get bibleNoteDelete;

  /// No description provided for @bibleNoteHint.
  ///
  /// In pt, this message translates to:
  /// **'O que este versículo fala com você? (opcional)'**
  String get bibleNoteHint;

  /// No description provided for @bibleNoteSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar anotação'**
  String get bibleNoteSave;

  /// No description provided for @bibleNoteSaved.
  ///
  /// In pt, this message translates to:
  /// **'Anotação salva'**
  String get bibleNoteSaved;

  /// No description provided for @bibleNoteShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar anotação'**
  String get bibleNoteShare;

  /// No description provided for @bibleNoteTagDeus.
  ///
  /// In pt, this message translates to:
  /// **'Deus falando'**
  String get bibleNoteTagDeus;

  /// No description provided for @bibleNoteTagFamilia.
  ///
  /// In pt, this message translates to:
  /// **'Família'**
  String get bibleNoteTagFamilia;

  /// No description provided for @bibleNoteTagJesus.
  ///
  /// In pt, this message translates to:
  /// **'Jesus falando'**
  String get bibleNoteTagJesus;

  /// No description provided for @bibleNoteTagMandamento.
  ///
  /// In pt, this message translates to:
  /// **'Mandamento'**
  String get bibleNoteTagMandamento;

  /// No description provided for @bibleNoteTagOracao.
  ///
  /// In pt, this message translates to:
  /// **'Oração'**
  String get bibleNoteTagOracao;

  /// No description provided for @bibleNoteTagPessoal.
  ///
  /// In pt, this message translates to:
  /// **'Pessoal'**
  String get bibleNoteTagPessoal;

  /// No description provided for @bibleNoteTagProfecia.
  ///
  /// In pt, this message translates to:
  /// **'Profecia'**
  String get bibleNoteTagProfecia;

  /// No description provided for @bibleNoteTagPromessa.
  ///
  /// In pt, this message translates to:
  /// **'Promessa'**
  String get bibleNoteTagPromessa;

  /// No description provided for @bibleNoteTheme.
  ///
  /// In pt, this message translates to:
  /// **'Tema'**
  String get bibleNoteTheme;

  /// No description provided for @bibleOldTestament.
  ///
  /// In pt, this message translates to:
  /// **'Antigo Testamento'**
  String get bibleOldTestament;

  /// No description provided for @biblePaperAuto.
  ///
  /// In pt, this message translates to:
  /// **'Automático'**
  String get biblePaperAuto;

  /// No description provided for @biblePaperLight.
  ///
  /// In pt, this message translates to:
  /// **'Clara'**
  String get biblePaperLight;

  /// No description provided for @biblePaperNight.
  ///
  /// In pt, this message translates to:
  /// **'Noite'**
  String get biblePaperNight;

  /// No description provided for @biblePaperSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Papel {paper}'**
  String biblePaperSemantics(String paper);

  /// No description provided for @biblePaperSepia.
  ///
  /// In pt, this message translates to:
  /// **'Sépia'**
  String get biblePaperSepia;

  /// No description provided for @biblePickerBackToBooks.
  ///
  /// In pt, this message translates to:
  /// **'Voltar aos livros'**
  String get biblePickerBackToBooks;

  /// No description provided for @biblePickerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ir para'**
  String get biblePickerTitle;

  /// No description provided for @bibleReadOf.
  ///
  /// In pt, this message translates to:
  /// **'{read} de {total}'**
  String bibleReadOf(int read, int total);

  /// No description provided for @bibleReaderChapterDone.
  ///
  /// In pt, this message translates to:
  /// **'Capítulo lido'**
  String get bibleReaderChapterDone;

  /// No description provided for @bibleReaderChapterEnd.
  ///
  /// In pt, this message translates to:
  /// **'Fim de {book} {chapter}'**
  String bibleReaderChapterEnd(String book, int chapter);

  /// No description provided for @bibleReaderChapterReadToast.
  ///
  /// In pt, this message translates to:
  /// **'{book} {chapter} lido'**
  String bibleReaderChapterReadToast(String book, int chapter);

  /// No description provided for @bibleReaderCompleteChapter.
  ///
  /// In pt, this message translates to:
  /// **'Concluir capítulo'**
  String get bibleReaderCompleteChapter;

  /// No description provided for @bibleReaderListen.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir'**
  String get bibleReaderListen;

  /// No description provided for @bibleReaderNextChapter.
  ///
  /// In pt, this message translates to:
  /// **'Próximo capítulo'**
  String get bibleReaderNextChapter;

  /// No description provided for @bibleReaderOpenFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir {reference}.'**
  String bibleReaderOpenFailed(String reference);

  /// No description provided for @bibleReaderPaper.
  ///
  /// In pt, this message translates to:
  /// **'Papel'**
  String get bibleReaderPaper;

  /// No description provided for @bibleReaderPrevChapter.
  ///
  /// In pt, this message translates to:
  /// **'Capítulo anterior'**
  String get bibleReaderPrevChapter;

  /// No description provided for @bibleReaderPreviewRef.
  ///
  /// In pt, this message translates to:
  /// **'Salmos 119:105'**
  String get bibleReaderPreviewRef;

  /// No description provided for @bibleReaderPreviewVerse.
  ///
  /// In pt, this message translates to:
  /// **'A tua palavra é lâmpada para os meus pés e luz para o meu caminho.'**
  String get bibleReaderPreviewVerse;

  /// No description provided for @bibleReaderReadTag.
  ///
  /// In pt, this message translates to:
  /// **'lido'**
  String get bibleReaderReadTag;

  /// No description provided for @bibleReaderSettings.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes de leitura'**
  String get bibleReaderSettings;

  /// No description provided for @bibleReaderStop.
  ///
  /// In pt, this message translates to:
  /// **'Parar'**
  String get bibleReaderStop;

  /// No description provided for @bibleReaderSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Capítulo {chapter} · {translation}'**
  String bibleReaderSubtitle(int chapter, String translation);

  /// No description provided for @bibleReaderTextSize.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho do texto'**
  String get bibleReaderTextSize;

  /// No description provided for @bibleReaderTooFastToast.
  ///
  /// In pt, this message translates to:
  /// **'{book} {chapter} marcado. Para contar na Leitura da Caravana, fique uns {minutes} min no capítulo ou ouça o áudio, e conclua de novo.'**
  String bibleReaderTooFastToast(String book, int chapter, int minutes);

  /// No description provided for @bibleReaderUpNext.
  ///
  /// In pt, this message translates to:
  /// **'A seguir'**
  String get bibleReaderUpNext;

  /// No description provided for @bibleReaderVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get bibleReaderVersion;

  /// Sobrancelha do card no fim do capítulo, quando há uma cena ligada ao trecho.
  ///
  /// In pt, this message translates to:
  /// **'Cena neste capítulo'**
  String get bibleSceneHookChapter;

  /// Outras cenas ainda abertas no mesmo capítulo, além da que o card mostra.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Mais 1 neste capítulo} other{Mais {count} neste capítulo}}'**
  String bibleSceneHookMore(int count);

  /// Botão do card da cena na Bíblia: abre a cena para jogar.
  ///
  /// In pt, this message translates to:
  /// **'Entrar na cena'**
  String get bibleSceneHookPlay;

  /// Ação na folha do versículo, quando uma cena cobre aquele versículo.
  ///
  /// In pt, this message translates to:
  /// **'Cena neste trecho'**
  String get bibleSceneHookVerse;

  /// No description provided for @bibleSearchBookHit.
  ///
  /// In pt, this message translates to:
  /// **'Livro'**
  String get bibleSearchBookHit;

  /// No description provided for @bibleSearchButtonHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar livro, versículo ou palavra…'**
  String get bibleSearchButtonHint;

  /// No description provided for @bibleSearchButtonSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Buscar livro ou versículo'**
  String get bibleSearchButtonSemantics;

  /// No description provided for @bibleSearchEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum resultado encontrado'**
  String get bibleSearchEmpty;

  /// Os exemplos ficam em português: a busca é no texto bíblico em português.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Apocalipse, amor, fé…'**
  String get bibleSearchFieldHint;

  /// No description provided for @bibleSearchSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Livros e versículos'**
  String get bibleSearchSubtitle;

  /// No description provided for @bibleSearchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Buscar'**
  String get bibleSearchTitle;

  /// No description provided for @bibleSectionBooksSemantics.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{{title}, 1 livro} other{{title}, {count} livros}}'**
  String bibleSectionBooksSemantics(String title, int count);

  /// No description provided for @bibleShareAsText.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar como texto'**
  String get bibleShareAsText;

  /// No description provided for @bibleShareImage.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar imagem'**
  String get bibleShareImage;

  /// No description provided for @bibleShareIncludeNote.
  ///
  /// In pt, this message translates to:
  /// **'Incluir minha anotação'**
  String get bibleShareIncludeNote;

  /// No description provided for @bibleShareNoteBy.
  ///
  /// In pt, this message translates to:
  /// **'Anotação de {name}'**
  String bibleShareNoteBy(String name);

  /// No description provided for @bibleShareNoteMine.
  ///
  /// In pt, this message translates to:
  /// **'Minha anotação'**
  String get bibleShareNoteMine;

  /// No description provided for @bibleSharePreparing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando…'**
  String get bibleSharePreparing;

  /// No description provided for @bibleShareTextFooter.
  ///
  /// In pt, this message translates to:
  /// **'Via Stway'**
  String get bibleShareTextFooter;

  /// No description provided for @bibleShareTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar versículo'**
  String get bibleShareTitle;

  /// Assinatura em textos compartilhados do versículo
  ///
  /// In pt, this message translates to:
  /// **'{ref} — via Stway'**
  String bibleShareVia(String ref);

  /// No description provided for @bibleShelfChapters.
  ///
  /// In pt, this message translates to:
  /// **'{read} de {total} capítulos'**
  String bibleShelfChapters(int read, int total);

  /// No description provided for @bibleTabRead.
  ///
  /// In pt, this message translates to:
  /// **'Lidos'**
  String get bibleTabRead;

  /// No description provided for @bibleTabReading.
  ///
  /// In pt, this message translates to:
  /// **'Planos'**
  String get bibleTabReading;

  /// No description provided for @bibleTapToClose.
  ///
  /// In pt, this message translates to:
  /// **'Toque para fechar'**
  String get bibleTapToClose;

  /// No description provided for @bibleTapToOpen.
  ///
  /// In pt, this message translates to:
  /// **'Toque para abrir'**
  String get bibleTapToOpen;

  /// No description provided for @bibleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bíblia'**
  String get bibleTitle;

  /// No description provided for @bibleTranslationSoonBody.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não temos {name}. Em breve essa tradução entra no app. Você pode contribuir com o projeto para ajudar a trazer mais versões.'**
  String bibleTranslationSoonBody(String name);

  /// No description provided for @bibleTranslationSoonTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tradução em breve'**
  String get bibleTranslationSoonTitle;

  /// No description provided for @bibleVerseCompare.
  ///
  /// In pt, this message translates to:
  /// **'Comparar versões'**
  String get bibleVerseCompare;

  /// No description provided for @bibleVerseCompareShort.
  ///
  /// In pt, this message translates to:
  /// **'Comparar'**
  String get bibleVerseCompareShort;

  /// No description provided for @bibleVerseCompareShortDetail.
  ///
  /// In pt, this message translates to:
  /// **'o versículo em outras versões'**
  String get bibleVerseCompareShortDetail;

  /// No description provided for @bibleVerseCopied.
  ///
  /// In pt, this message translates to:
  /// **'Versículo copiado'**
  String get bibleVerseCopied;

  /// No description provided for @bibleVerseCopy.
  ///
  /// In pt, this message translates to:
  /// **'Copiar'**
  String get bibleVerseCopy;

  /// No description provided for @bibleVerseCopyDetail.
  ///
  /// In pt, this message translates to:
  /// **'texto com a referência'**
  String get bibleVerseCopyDetail;

  /// No description provided for @bibleVerseCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 versículo} other{{count} versículos}}'**
  String bibleVerseCount(int count);

  /// No description provided for @bibleVerseDeepBody.
  ///
  /// In pt, this message translates to:
  /// **'O que está por trás destas palavras.'**
  String get bibleVerseDeepBody;

  /// Folha do versículo: grupo Original/Pessoas e lugares/Referências
  ///
  /// In pt, this message translates to:
  /// **'Vá mais fundo'**
  String get bibleVerseDeepTitle;

  /// No description provided for @bibleVerseKeepBody.
  ///
  /// In pt, this message translates to:
  /// **'Guarde, anote ou copie este versículo.'**
  String get bibleVerseKeepBody;

  /// Folha do versículo: grupo Guardar/Anotar/Copiar
  ///
  /// In pt, this message translates to:
  /// **'Fica com você'**
  String get bibleVerseKeepTitle;

  /// No description provided for @bibleVerseListenDetail.
  ///
  /// In pt, this message translates to:
  /// **'a voz lê daqui em diante'**
  String get bibleVerseListenDetail;

  /// No description provided for @bibleVerseListenFromHere.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir daqui em diante'**
  String get bibleVerseListenFromHere;

  /// No description provided for @bibleVerseListenShort.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir'**
  String get bibleVerseListenShort;

  /// No description provided for @bibleVerseNote.
  ///
  /// In pt, this message translates to:
  /// **'Anotar'**
  String get bibleVerseNote;

  /// No description provided for @bibleVerseNoteDetail.
  ///
  /// In pt, this message translates to:
  /// **'um tema e o que te falou'**
  String get bibleVerseNoteDetail;

  /// No description provided for @bibleVerseNoted.
  ///
  /// In pt, this message translates to:
  /// **'Anotado'**
  String get bibleVerseNoted;

  /// No description provided for @bibleVerseNotedDetail.
  ///
  /// In pt, this message translates to:
  /// **'toque para ver a nota'**
  String get bibleVerseNotedDetail;

  /// Folha do versículo: palavras do versículo ligadas ao hebraico/grego
  ///
  /// In pt, this message translates to:
  /// **'No original'**
  String get bibleVerseOriginal;

  /// Folha do versículo: abre o original completo do versículo
  ///
  /// In pt, this message translates to:
  /// **'Ver tudo'**
  String get bibleVerseOriginalAll;

  /// No description provided for @bibleVerseOriginalDetail.
  ///
  /// In pt, this message translates to:
  /// **'hebraico e grego, palavra a palavra'**
  String get bibleVerseOriginalDetail;

  /// No description provided for @bibleVersePeopleCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{ninguém nomeado aqui} =1{1 nome neste versículo} other{{count} nomes neste versículo}}'**
  String bibleVersePeopleCount(int count);

  /// No description provided for @bibleVersePeopleDetail.
  ///
  /// In pt, this message translates to:
  /// **'quem e onde o texto nomeia'**
  String get bibleVersePeopleDetail;

  /// No description provided for @bibleVerseRefsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{nenhuma ligada} =1{1 passagem ligada} other{{count} passagens ligadas}}'**
  String bibleVerseRefsCount(int count);

  /// No description provided for @bibleVerseRefsDetail.
  ///
  /// In pt, this message translates to:
  /// **'outras passagens ligadas'**
  String get bibleVerseRefsDetail;

  /// No description provided for @bibleVerseRefsShort.
  ///
  /// In pt, this message translates to:
  /// **'Referências'**
  String get bibleVerseRefsShort;

  /// No description provided for @bibleVerseSave.
  ///
  /// In pt, this message translates to:
  /// **'Guardar'**
  String get bibleVerseSave;

  /// No description provided for @bibleVerseSaveDetail.
  ///
  /// In pt, this message translates to:
  /// **'volta nos seus guardados'**
  String get bibleVerseSaveDetail;

  /// No description provided for @bibleVerseSaved.
  ///
  /// In pt, this message translates to:
  /// **'Guardado'**
  String get bibleVerseSaved;

  /// No description provided for @bibleVerseSavedDetail.
  ///
  /// In pt, this message translates to:
  /// **'está nos seus guardados'**
  String get bibleVerseSavedDetail;

  /// No description provided for @bibleVerseSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Versículo {number}. {text}'**
  String bibleVerseSemantics(int number, String text);

  /// No description provided for @bibleVerseShareDetail.
  ///
  /// In pt, this message translates to:
  /// **'um card para enviar'**
  String get bibleVerseShareDetail;

  /// No description provided for @bibleVerseStudy.
  ///
  /// In pt, this message translates to:
  /// **'Ver no original'**
  String get bibleVerseStudy;

  /// No description provided for @bibleVerseVoiceBody.
  ///
  /// In pt, this message translates to:
  /// **'Em voz alta, em outra versão ou num card.'**
  String get bibleVerseVoiceBody;

  /// Folha do versículo: grupo Ouvir/Comparar/Compartilhar
  ///
  /// In pt, this message translates to:
  /// **'Ouça e leve adiante'**
  String get bibleVerseVoiceTitle;

  /// No description provided for @bibleVoiceEnglish.
  ///
  /// In pt, this message translates to:
  /// **'inglês'**
  String get bibleVoiceEnglish;

  /// No description provided for @bibleVoicePortuguese.
  ///
  /// In pt, this message translates to:
  /// **'português'**
  String get bibleVoicePortuguese;

  /// No description provided for @bibleVoiceSpanish.
  ///
  /// In pt, this message translates to:
  /// **'espanhol'**
  String get bibleVoiceSpanish;

  /// No description provided for @bonusEarnedLabel.
  ///
  /// In pt, this message translates to:
  /// **'Bônus da cena'**
  String get bonusEarnedLabel;

  /// Chip da tela da bônus: uma lacuna errada paga metade
  ///
  /// In pt, this message translates to:
  /// **'Errou 1 palavra: +{steps}'**
  String bonusIntroAlmost(int steps);

  /// No description provided for @bonusIntroFirstTry.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 acerto de primeira} other{{n} acertos de primeira}}'**
  String bonusIntroFirstTry(int n);

  /// Conta da bônus: base por acerto de primeira vezes acertos
  ///
  /// In pt, this message translates to:
  /// **'{base} passos × {n}'**
  String bonusIntroMath(int base, int n);

  /// No description provided for @bonusIntroPerfect.
  ///
  /// In pt, this message translates to:
  /// **'Cena perfeita! Tudo de primeira.'**
  String get bonusIntroPerfect;

  /// No description provided for @bonusIntroRight.
  ///
  /// In pt, this message translates to:
  /// **'Tudo certo: +{steps}'**
  String bonusIntroRight(int steps);

  /// No description provided for @bonusIntroRule.
  ///
  /// In pt, this message translates to:
  /// **'Tudo certo vale tudo. Um erro, metade. Mais, nada.'**
  String get bonusIntroRule;

  /// Selo da tela da bônus: quanto a pergunta vale cheia
  ///
  /// In pt, this message translates to:
  /// **'Valendo {steps} passos'**
  String bonusIntroStake(int steps);

  /// No description provided for @bonusIntroTapToStart.
  ///
  /// In pt, this message translates to:
  /// **'Toque para começar'**
  String get bonusIntroTapToStart;

  /// No description provided for @bonusIntroTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta bônus!'**
  String get bonusIntroTitle;

  /// Chip da tela da bônus: duas ou mais lacunas erradas não pagam
  ///
  /// In pt, this message translates to:
  /// **'Errou 2 ou mais: 0 passos'**
  String get bonusIntroWrong;

  /// No description provided for @bonusStepsUnit.
  ///
  /// In pt, this message translates to:
  /// **'passos'**
  String get bonusStepsUnit;

  /// No description provided for @bonusWrongTitle.
  ///
  /// In pt, this message translates to:
  /// **'Errou'**
  String get bonusWrongTitle;

  /// Selo do livro concluído
  ///
  /// In pt, this message translates to:
  /// **'Capítulo por capítulo, até o fim. O selo fica na sua Bíblia com a data de hoje.'**
  String get bookFinishedBody;

  /// Selo do livro concluído
  ///
  /// In pt, this message translates to:
  /// **'Livro concluído'**
  String get bookFinishedEyebrow;

  /// Selo do livro concluído
  ///
  /// In pt, this message translates to:
  /// **'Você concluiu {book}'**
  String bookFinishedTitle(String book);

  /// No description provided for @broughtCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 pessoa chegou pelo seu convite} other{{count} pessoas chegaram pelo seu convite}}'**
  String broughtCount(int count);

  /// No description provided for @broughtInvite.
  ///
  /// In pt, this message translates to:
  /// **'Convidar alguém'**
  String get broughtInvite;

  /// No description provided for @broughtMonthsEarned.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Você já ganhou 1 mês de Peregrino+ por convites.} other{Você já ganhou {count} meses de Peregrino+ por convites.}}'**
  String broughtMonthsEarned(int count);

  /// No description provided for @broughtNextMedal.
  ///
  /// In pt, this message translates to:
  /// **'{current} de {target} para a medalha {medal}'**
  String broughtNextMedal(int current, int target, String medal);

  /// No description provided for @broughtPitch.
  ///
  /// In pt, this message translates to:
  /// **'Chame alguém para caminhar na Palavra com você. Quem entrar pelo seu link aparece aqui.'**
  String get broughtPitch;

  /// No description provided for @broughtPitchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém caminha sozinho'**
  String get broughtPitchTitle;

  /// No description provided for @broughtPlusBadge.
  ///
  /// In pt, this message translates to:
  /// **'Assinou'**
  String get broughtPlusBadge;

  /// No description provided for @broughtSeeAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos ({count})'**
  String broughtSeeAll(int count);

  /// No description provided for @broughtTileMedalDetail.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Medalha ao trazer 1 pessoa} other{Medalha ao trazer {count} pessoas}}'**
  String broughtTileMedalDetail(int count);

  /// No description provided for @broughtTilePlusDetail.
  ///
  /// In pt, this message translates to:
  /// **'1 mês grátis se a pessoa assinar'**
  String get broughtTilePlusDetail;

  /// No description provided for @broughtTilePlusTitle.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+'**
  String get broughtTilePlusTitle;

  /// No description provided for @broughtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem você trouxe'**
  String get broughtTitle;

  /// No description provided for @broughtViaCompanion.
  ///
  /// In pt, this message translates to:
  /// **'pela Companhia'**
  String get broughtViaCompanion;

  /// No description provided for @broughtViaGift.
  ///
  /// In pt, this message translates to:
  /// **'pelo passe de trilha'**
  String get broughtViaGift;

  /// No description provided for @broughtViaGroup.
  ///
  /// In pt, this message translates to:
  /// **'pelo grupo'**
  String get broughtViaGroup;

  /// No description provided for @broughtViaLink.
  ///
  /// In pt, this message translates to:
  /// **'pelo seu link'**
  String get broughtViaLink;

  /// No description provided for @canonEvangelhosBlurb.
  ///
  /// In pt, this message translates to:
  /// **'A vida de Jesus'**
  String get canonEvangelhosBlurb;

  /// No description provided for @canonEvangelhosTitle.
  ///
  /// In pt, this message translates to:
  /// **'Evangelhos'**
  String get canonEvangelhosTitle;

  /// No description provided for @canonGeraisBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Hebreus a Judas'**
  String get canonGeraisBlurb;

  /// No description provided for @canonGeraisTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cartas gerais'**
  String get canonGeraisTitle;

  /// No description provided for @canonHistoriaNtBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Atos dos Apóstolos'**
  String get canonHistoriaNtBlurb;

  /// No description provided for @canonHistoriaNtTitle.
  ///
  /// In pt, this message translates to:
  /// **'História'**
  String get canonHistoriaNtTitle;

  /// No description provided for @canonHistoricosBlurb.
  ///
  /// In pt, this message translates to:
  /// **'A história de Israel'**
  String get canonHistoricosBlurb;

  /// No description provided for @canonHistoricosTitle.
  ///
  /// In pt, this message translates to:
  /// **'Históricos'**
  String get canonHistoricosTitle;

  /// No description provided for @canonPaulinasBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Romanos a Filemom'**
  String get canonPaulinasBlurb;

  /// No description provided for @canonPaulinasTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cartas paulinas'**
  String get canonPaulinasTitle;

  /// No description provided for @canonPentateucoBlurb.
  ///
  /// In pt, this message translates to:
  /// **'A Lei'**
  String get canonPentateucoBlurb;

  /// No description provided for @canonPentateucoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pentateuco'**
  String get canonPentateucoTitle;

  /// No description provided for @canonPoeticosBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Jó a Cantares'**
  String get canonPoeticosBlurb;

  /// No description provided for @canonPoeticosTitle.
  ///
  /// In pt, this message translates to:
  /// **'Poéticos e sabedoria'**
  String get canonPoeticosTitle;

  /// No description provided for @canonProfeciaBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Apocalipse'**
  String get canonProfeciaBlurb;

  /// No description provided for @canonProfeciaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Profecia'**
  String get canonProfeciaTitle;

  /// No description provided for @canonProfetasMaioresBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Isaías a Daniel'**
  String get canonProfetasMaioresBlurb;

  /// No description provided for @canonProfetasMaioresTitle.
  ///
  /// In pt, this message translates to:
  /// **'Profetas maiores'**
  String get canonProfetasMaioresTitle;

  /// No description provided for @canonProfetasMenoresBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Oséias a Malaquias'**
  String get canonProfetasMenoresBlurb;

  /// No description provided for @canonProfetasMenoresTitle.
  ///
  /// In pt, this message translates to:
  /// **'Profetas menores'**
  String get canonProfetasMenoresTitle;

  /// No description provided for @caravanAlbumOnTheWay.
  ///
  /// In pt, this message translates to:
  /// **'A caminho'**
  String get caravanAlbumOnTheWay;

  /// No description provided for @caravanAnanArrived.
  ///
  /// In pt, this message translates to:
  /// **'Chegamos! O postal de {month} é seu.'**
  String caravanAnanArrived(String month);

  /// No description provided for @caravanAnanArrivedNeed.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Chegamos! Mais 1 cena sua e o postal é seu.} other{Chegamos! Mais {count} cenas suas e o postal é seu.}}'**
  String caravanAnanArrivedNeed(int count);

  /// No description provided for @caravanAnanFast.
  ///
  /// In pt, this message translates to:
  /// **'Que passo! Nesse ritmo, chegamos no dia {day}, bem antes do fim do mês.'**
  String caravanAnanFast(int day);

  /// No description provided for @caravanAnanFinal.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{Último dia!} other{Últimos {days} dias!}} {left, plural, =1{Falta 1 cena} other{Faltam {left} cenas}} para a chegada — vamos juntos.'**
  String caravanAnanFinal(int days, int left);

  /// No description provided for @caravanAnanNeedYou.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Mais 1 cena e o postal de {month} também é seu.} other{Mais {count} cenas e o postal de {month} também é seu.}}'**
  String caravanAnanNeedYou(int count, String month);

  /// No description provided for @caravanAnanSaying1.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém caminha sozinho por aqui.'**
  String get caravanAnanSaying1;

  /// No description provided for @caravanAnanSaying2.
  ///
  /// In pt, this message translates to:
  /// **'Um passo de cada vez também é caminho.'**
  String get caravanAnanSaying2;

  /// No description provided for @caravanAnanSaying3.
  ///
  /// In pt, this message translates to:
  /// **'Eu vou na frente — é só seguir a nuvem.'**
  String get caravanAnanSaying3;

  /// No description provided for @caravanAnanSaying4.
  ///
  /// In pt, this message translates to:
  /// **'Cada cena sua é um pedaço do caminho de todos.'**
  String get caravanAnanSaying4;

  /// No description provided for @caravanAnanSaying5.
  ///
  /// In pt, this message translates to:
  /// **'Quem caminha junto chega mais longe.'**
  String get caravanAnanSaying5;

  /// No description provided for @caravanAnanStalled.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{A caravana parou ontem.} other{A caravana está parada há {days} dias.}} Uma cena sua põe todo mundo em marcha de novo.'**
  String caravanAnanStalled(int days);

  /// No description provided for @caravanAnanStart.
  ///
  /// In pt, this message translates to:
  /// **'A etapa começou! Cada cena sua acende um pedaço do caminho.'**
  String get caravanAnanStart;

  /// No description provided for @caravanArrival.
  ///
  /// In pt, this message translates to:
  /// **'Chegada'**
  String get caravanArrival;

  /// No description provided for @caravanBoardBibleHidden.
  ///
  /// In pt, this message translates to:
  /// **'Leitura reservada'**
  String get caravanBoardBibleHidden;

  /// No description provided for @caravanBoardChallenge.
  ///
  /// In pt, this message translates to:
  /// **'Desafio'**
  String get caravanBoardChallenge;

  /// No description provided for @caravanBoardChallengeCta.
  ///
  /// In pt, this message translates to:
  /// **'Desafiar alguém'**
  String get caravanBoardChallengeCta;

  /// No description provided for @caravanBoardChallenges.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 desafio} other{{count} desafios}}'**
  String caravanBoardChallenges(int count);

  /// No description provided for @caravanBoardChapters.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 capítulo} other{{count} capítulos}}'**
  String caravanBoardChapters(int count);

  /// No description provided for @caravanBoardChaseChallenges.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 desafio até {name}} other{{count} desafios até {name}}}'**
  String caravanBoardChaseChallenges(int count, String name);

  /// No description provided for @caravanBoardChaseChapters.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 capítulo até {name}} other{{count} capítulos até {name}}}'**
  String caravanBoardChaseChapters(int count, String name);

  /// No description provided for @caravanBoardChaseDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia até {name}} other{{count} dias até {name}}}'**
  String caravanBoardChaseDays(int count, String name);

  /// No description provided for @caravanBoardChaseSteps.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 passo até {name}} other{{count} passos até {name}}}'**
  String caravanBoardChaseSteps(int count, String name);

  /// No description provided for @caravanBoardChaseTogether.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia juntos até {name}} other{{count} dias juntos até {name}}}'**
  String caravanBoardChaseTogether(int count, String name);

  /// No description provided for @caravanBoardCompanion.
  ///
  /// In pt, this message translates to:
  /// **'Companhia'**
  String get caravanBoardCompanion;

  /// No description provided for @caravanBoardCompanionCta.
  ///
  /// In pt, this message translates to:
  /// **'Chamar para a Companhia'**
  String get caravanBoardCompanionCta;

  /// No description provided for @caravanBoardDays.
  ///
  /// In pt, this message translates to:
  /// **'Dias'**
  String get caravanBoardDays;

  /// No description provided for @caravanBoardEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém entrou neste placar ainda. O mês está aberto.'**
  String get caravanBoardEmpty;

  /// No description provided for @caravanBoardEmptyChallenge.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém concluiu um Desafio ainda este mês. Chame alguém.'**
  String get caravanBoardEmptyChallenge;

  /// No description provided for @caravanBoardEmptyCompanion.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma dupla caminhou junta ainda este mês. Chame alguém para a Companhia.'**
  String get caravanBoardEmptyCompanion;

  /// No description provided for @caravanBoardEmptyReading.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém leu um capítulo ainda este mês.'**
  String get caravanBoardEmptyReading;

  /// No description provided for @caravanBoardError.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para carregar este placar.'**
  String get caravanBoardError;

  /// No description provided for @caravanBoardLeading.
  ///
  /// In pt, this message translates to:
  /// **'Você vai na frente'**
  String get caravanBoardLeading;

  /// No description provided for @caravanBoardPairAnd.
  ///
  /// In pt, this message translates to:
  /// **'{a} e {b}'**
  String caravanBoardPairAnd(String a, String b);

  /// No description provided for @caravanBoardPrizePodium.
  ///
  /// In pt, this message translates to:
  /// **'No fechamento do mês, os 3 primeiros de cada modo sobem ao pódio.'**
  String get caravanBoardPrizePodium;

  /// No description provided for @caravanBoardPrizeTitle.
  ///
  /// In pt, this message translates to:
  /// **'No fechamento do mês, quem estiver na frente leva o título {title}.'**
  String caravanBoardPrizeTitle(String title);

  /// No description provided for @caravanBoardReading.
  ///
  /// In pt, this message translates to:
  /// **'Leitura'**
  String get caravanBoardReading;

  /// No description provided for @caravanBoardReadingCta.
  ///
  /// In pt, this message translates to:
  /// **'Abrir a Bíblia'**
  String get caravanBoardReadingCta;

  /// No description provided for @caravanBoardSteps.
  ///
  /// In pt, this message translates to:
  /// **'Passos'**
  String get caravanBoardSteps;

  /// No description provided for @caravanBoardTiedLead.
  ///
  /// In pt, this message translates to:
  /// **'Empate na frente: um dia a mais decide'**
  String get caravanBoardTiedLead;

  /// No description provided for @caravanBoardTogether.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia juntos} other{{count} dias juntos}}'**
  String caravanBoardTogether(int count);

  /// No description provided for @caravanBoardYouOut.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não está neste placar.'**
  String get caravanBoardYouOut;

  /// No description provided for @caravanClaimedAnan.
  ///
  /// In pt, this message translates to:
  /// **'Até aqui nos ajudou o Senhor.'**
  String get caravanClaimedAnan;

  /// No description provided for @caravanGoalClaim.
  ///
  /// In pt, this message translates to:
  /// **'Revelar o postal'**
  String get caravanGoalClaim;

  /// No description provided for @caravanGoalCount.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {goal} cenas · {mine, plural, =0{nenhuma sua ainda} =1{1 é sua} other{{mine} são suas}}'**
  String caravanGoalCount(int done, int goal, int mine);

  /// No description provided for @caravanGoalHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Juntos até o postal de {month}'**
  String caravanGoalHeadline(String month);

  /// No description provided for @caravanGoalHeadlineShort.
  ///
  /// In pt, this message translates to:
  /// **'Meta Coletiva: Postal de {month}'**
  String caravanGoalHeadlineShort(String month);

  /// No description provided for @caravanGoalProgress.
  ///
  /// In pt, this message translates to:
  /// **'Avanço total: {done} / {goal} cenas · {mine, plural, =0{nenhuma sua ainda} =1{1 é sua} other{{mine} são suas}}'**
  String caravanGoalProgress(int done, int goal, int mine);

  /// No description provided for @caravanGoalTitle.
  ///
  /// In pt, this message translates to:
  /// **'Etapa de {month}'**
  String caravanGoalTitle(String month);

  /// No description provided for @caravanHereToday.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 passou hoje} other{{count} passaram hoje}}'**
  String caravanHereToday(int count);

  /// No description provided for @caravanHiddenRanks.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 peregrino ({from}º)} other{{count} peregrinos ({from}º ao {to}º)}}'**
  String caravanHiddenRanks(int count, int from, int to);

  /// No description provided for @caravanLeading.
  ///
  /// In pt, this message translates to:
  /// **'Você vai na frente da caravana'**
  String get caravanLeading;

  /// No description provided for @caravanNextToPass.
  ///
  /// In pt, this message translates to:
  /// **'{steps, plural, =1{1 passo até {name}} other{{steps} passos até {name}}}'**
  String caravanNextToPass(int steps, String name);

  /// No description provided for @caravanPostcardArrived.
  ///
  /// In pt, this message translates to:
  /// **'Até aqui nos ajudou o Senhor'**
  String get caravanPostcardArrived;

  /// No description provided for @caravanPostcardInsight.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém caminha sozinho: a caravana fez {count} cenas juntos.'**
  String caravanPostcardInsight(int count);

  /// No description provided for @caravanPostcardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Caravana de {month}'**
  String caravanPostcardTitle(String month);

  /// No description provided for @caravanPostcardsSection.
  ///
  /// In pt, this message translates to:
  /// **'Caravana'**
  String get caravanPostcardsSection;

  /// No description provided for @caravanPreviewBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque no olho de cada card para mostrar ou esconder. O que fica apagado só você vê.'**
  String get caravanPreviewBody;

  /// No description provided for @caravanPreviewCardCaption.
  ///
  /// In pt, this message translates to:
  /// **'Veja seu perfil como os outros veem e escolha o que aparece.'**
  String get caravanPreviewCardCaption;

  /// No description provided for @caravanPreviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como a caravana te vê'**
  String get caravanPreviewTitle;

  /// No description provided for @caravanSeeAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver a caravana toda'**
  String get caravanSeeAll;

  /// No description provided for @caravanSeePostcard.
  ///
  /// In pt, this message translates to:
  /// **'Ver o postal'**
  String get caravanSeePostcard;

  /// No description provided for @caravanStop1.
  ///
  /// In pt, this message translates to:
  /// **'1º pouso'**
  String get caravanStop1;

  /// No description provided for @caravanStop2.
  ///
  /// In pt, this message translates to:
  /// **'2º pouso'**
  String get caravanStop2;

  /// No description provided for @caravanStopToast.
  ///
  /// In pt, this message translates to:
  /// **'{stop}! Um pedaço do postal apareceu.'**
  String caravanStopToast(String stop);

  /// No description provided for @caravanWholeEnd.
  ///
  /// In pt, this message translates to:
  /// **'Fim da caravana'**
  String get caravanWholeEnd;

  /// No description provided for @caravanWholeTitle.
  ///
  /// In pt, this message translates to:
  /// **'A caravana do mês'**
  String get caravanWholeTitle;

  /// No description provided for @categoryApocalipseBlurb.
  ///
  /// In pt, this message translates to:
  /// **'O livro de Apocalipse, escrito por João Evangelista.'**
  String get categoryApocalipseBlurb;

  /// No description provided for @categoryApocalipseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apocalipse ou Revelação'**
  String get categoryApocalipseTitle;

  /// No description provided for @categoryConhecerADeusBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Deus vem antes de tudo: o Criador, o nome EU SOU, a santidade, o pastor e o Verbo feito carne. Cinco cenas para se aproximar dele.'**
  String get categoryConhecerADeusBlurb;

  /// No description provided for @categoryConhecerADeusTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer a Deus'**
  String get categoryConhecerADeusTitle;

  /// No description provided for @categoryCristologiaBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Quem é Jesus: Deus e homem, profeta, sacerdote e rei. A trilha percorre a pessoa e a obra dele — encarnação, cruz, ressurreição e senhorio.'**
  String get categoryCristologiaBlurb;

  /// No description provided for @categoryCristologiaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cristologia'**
  String get categoryCristologiaTitle;

  /// No description provided for @categoryDiscipuladoBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Seguir Jesus no dia a dia: o Sermão do Monte, a família, a missão e o recomeço. Fé que vira caminho.'**
  String get categoryDiscipuladoBlurb;

  /// No description provided for @categoryDiscipuladoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Discipulado'**
  String get categoryDiscipuladoTitle;

  /// No description provided for @categoryEntenderABibliaBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Um panorama da história bíblica: criação, queda, promessa, libertação, o Servo, a ressurreição e a nova criação — sete cenas do arco inteiro.'**
  String get categoryEntenderABibliaBlurb;

  /// No description provided for @categoryEntenderABibliaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entender a Bíblia'**
  String get categoryEntenderABibliaTitle;

  /// No description provided for @categoryEpistolasBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Vinte e uma cartas às primeiras igrejas — treze de Paulo e oito de outros autores.'**
  String get categoryEpistolasBlurb;

  /// No description provided for @categoryEpistolasTitle.
  ///
  /// In pt, this message translates to:
  /// **'Epístolas ou cartas apostólicas'**
  String get categoryEpistolasTitle;

  /// No description provided for @categoryEvangelhosBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Nascimento, ministério, morte, ressurreição e ascensão de Jesus — Mateus a João.'**
  String get categoryEvangelhosBlurb;

  /// No description provided for @categoryEvangelhosTitle.
  ///
  /// In pt, this message translates to:
  /// **'Evangelhos'**
  String get categoryEvangelhosTitle;

  /// No description provided for @categoryHermeneuticaBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Como ler a Bíblia com atenção e fidelidade. O texto no seu contexto, o tipo de livro e o lugar de Cristo na história toda, sem forçar um versículo isolado.'**
  String get categoryHermeneuticaBlurb;

  /// No description provided for @categoryHermeneuticaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Hermenêutica'**
  String get categoryHermeneuticaTitle;

  /// No description provided for @categoryHistoriaIgrejaBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Como a fé chegou até nós: a vida comum em Atos, a perseguição, os concílios e credos, e a Reforma que voltou ao Evangelho.'**
  String get categoryHistoriaIgrejaBlurb;

  /// No description provided for @categoryHistoriaIgrejaTitle.
  ///
  /// In pt, this message translates to:
  /// **'História da Igreja'**
  String get categoryHistoriaIgrejaTitle;

  /// No description provided for @categoryHistoricosAtBlurb.
  ///
  /// In pt, this message translates to:
  /// **'A história de Israel da conquista da Terra Prometida até o exílio babilônico.'**
  String get categoryHistoricosAtBlurb;

  /// No description provided for @categoryHistoricosAtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Livros históricos'**
  String get categoryHistoricosAtTitle;

  /// No description provided for @categoryHistoricosNtBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Atos dos Apóstolos — o derramar do Espírito e a expansão do Evangelho.'**
  String get categoryHistoricosNtBlurb;

  /// No description provided for @categoryHistoricosNtTitle.
  ///
  /// In pt, this message translates to:
  /// **'História da Igreja primitiva'**
  String get categoryHistoricosNtTitle;

  /// No description provided for @categoryIntertestamentarioBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Os cerca de 400 anos de silêncio entre o Antigo e o Novo Testamento.'**
  String get categoryIntertestamentarioBlurb;

  /// No description provided for @categoryIntertestamentarioTitle.
  ///
  /// In pt, this message translates to:
  /// **'Período intertestamentário'**
  String get categoryIntertestamentarioTitle;

  /// No description provided for @categoryLinguasBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Um primeiro caminho no hebraico e no grego da Bíblia: alfabeto, raízes e como uma tradução nasce. O objetivo é ler com mais cuidado, sem substituir a Bíblia em português.'**
  String get categoryLinguasBlurb;

  /// No description provided for @categoryLinguasTitle.
  ///
  /// In pt, this message translates to:
  /// **'Línguas originais'**
  String get categoryLinguasTitle;

  /// No description provided for @categoryOracaoBlurb.
  ///
  /// In pt, this message translates to:
  /// **'O Pai Nosso como escola de oração, a perseverança e a ajuda do Espírito. E o jejum como forma de render o desejo diante do Pai.'**
  String get categoryOracaoBlurb;

  /// No description provided for @categoryOracaoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Oração'**
  String get categoryOracaoTitle;

  /// No description provided for @categoryPanoramaBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Os pontos altos de cada livro em poucas cenas. Para conhecer o livro inteiro antes de ir capítulo a capítulo.'**
  String get categoryPanoramaBlurb;

  /// No description provided for @categoryPanoramaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Panorama'**
  String get categoryPanoramaTitle;

  /// No description provided for @categoryParabolasMilagresBlurb.
  ///
  /// In pt, this message translates to:
  /// **'O ensino e os sinais de Jesus. As parábolas mostram como é o Reino; os milagres revelam quem ele é — pão, vista, tempestade, vida — em eco com o Antigo Testamento.'**
  String get categoryParabolasMilagresBlurb;

  /// No description provided for @categoryParabolasMilagresTitle.
  ///
  /// In pt, this message translates to:
  /// **'Parábolas e milagres'**
  String get categoryParabolasMilagresTitle;

  /// No description provided for @categoryPazNoDiaBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Um respiro no meio do dia: lance a ansiedade no Pai e siga com confiança. Cinco cenas curtas para o coração inquieto.'**
  String get categoryPazNoDiaBlurb;

  /// No description provided for @categoryPazNoDiaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Paz no dia'**
  String get categoryPazNoDiaTitle;

  /// No description provided for @categoryPentateucoBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Os cinco primeiros livros da Bíblia — a Torá, o Livro da Lei, em ordem cronológica.'**
  String get categoryPentateucoBlurb;

  /// No description provided for @categoryPentateucoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pentateuco'**
  String get categoryPentateucoTitle;

  /// No description provided for @categoryPersonagensBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Vidas que carregam a história: Abraão, Moisés, Davi, os profetas, Maria, Pedro, Paulo. Cada trilha segue uma pessoa por vários livros, com suas falhas, e o modo como essa vida aponta para Cristo.'**
  String get categoryPersonagensBlurb;

  /// No description provided for @categoryPersonagensTitle.
  ///
  /// In pt, this message translates to:
  /// **'Personagens'**
  String get categoryPersonagensTitle;

  /// No description provided for @categoryPoeticosBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Poesia, sabedoria, provérbios e cânticos — organizados por relevância.'**
  String get categoryPoeticosBlurb;

  /// No description provided for @categoryPoeticosTitle.
  ///
  /// In pt, this message translates to:
  /// **'Livros poéticos'**
  String get categoryPoeticosTitle;

  /// No description provided for @categoryProfetasMaioresBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Isaías a Daniel — obras mais extensas entre os registros proféticos.'**
  String get categoryProfetasMaioresBlurb;

  /// No description provided for @categoryProfetasMaioresTitle.
  ///
  /// In pt, this message translates to:
  /// **'Profetas maiores'**
  String get categoryProfetasMaioresTitle;

  /// No description provided for @categoryProfetasMenoresBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Oséias a Malaquias — doze livros; o nome refere-se à extensão, não à importância.'**
  String get categoryProfetasMenoresBlurb;

  /// No description provided for @categoryProfetasMenoresTitle.
  ///
  /// In pt, this message translates to:
  /// **'Profetas menores'**
  String get categoryProfetasMenoresTitle;

  /// No description provided for @categoryPromessaCumprimentoBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Promessas que Deus faz no Antigo Testamento e o modo como Jesus as cumpre. Descendência, páscoa, rei davídico, servo sofredor e a nova aliança, lidos ao lado do Evangelho.'**
  String get categoryPromessaCumprimentoBlurb;

  /// No description provided for @categoryPromessaCumprimentoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Promessa e cumprimento'**
  String get categoryPromessaCumprimentoTitle;

  /// No description provided for @categorySistematicaBlurb.
  ///
  /// In pt, this message translates to:
  /// **'A doutrina reunida a partir da Bíblia inteira: Deus, o ser humano, a salvação, o Espírito, a igreja e o fim da história — e o fio que liga tudo, da criação à nova criação.'**
  String get categorySistematicaBlurb;

  /// No description provided for @categorySistematicaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sistemática e dogmática'**
  String get categorySistematicaTitle;

  /// No description provided for @categoryTemasBiblicosBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Fios que atravessam a Escritura inteira: aliança, reino, presença de Deus, santidade, justiça, exílio e volta. Cada trilha acompanha um tema, de Gênesis ao Apocalipse.'**
  String get categoryTemasBiblicosBlurb;

  /// No description provided for @categoryTemasBiblicosTitle.
  ///
  /// In pt, this message translates to:
  /// **'Temas bíblicos'**
  String get categoryTemasBiblicosTitle;

  /// No description provided for @celebrationBackHome.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao início'**
  String get celebrationBackHome;

  /// No description provided for @celebrationBackToMap.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao mapa'**
  String get celebrationBackToMap;

  /// Festa da primeira cena nova do dia: prêmio de constância
  ///
  /// In pt, this message translates to:
  /// **'Dia garantido · {days, plural, =1{1º dia com cena no mês} other{{days} dias seguidos no mês}} · +{steps} passos'**
  String celebrationConstancy(int days, int steps);

  /// No description provided for @celebrationEchoKicker.
  ///
  /// In pt, this message translates to:
  /// **'Hoje você viu'**
  String get celebrationEchoKicker;

  /// Link para a página de doação
  ///
  /// In pt, this message translates to:
  /// **'Ajude a continuar'**
  String get celebrationHelpContinue;

  /// No description provided for @celebrationInviteSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Um companheiro. Sem ranking — só presença.'**
  String get celebrationInviteSubtitle;

  /// No description provided for @celebrationInviteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Uma companhia na trilha'**
  String get celebrationInviteTitle;

  /// mode = Observação / Compreensão / Interpretação
  ///
  /// In pt, this message translates to:
  /// **'Modo {mode} concluído'**
  String celebrationModeDone(String mode);

  /// No description provided for @celebrationModeRetryPrompt.
  ///
  /// In pt, this message translates to:
  /// **'Que tal responder de novo em {mode}? {subtitle}'**
  String celebrationModeRetryPrompt(String mode, String subtitle);

  /// No description provided for @celebrationModeReviewCta.
  ///
  /// In pt, this message translates to:
  /// **'Revisar uma cena em {mode}'**
  String celebrationModeReviewCta(String mode);

  /// No description provided for @celebrationModeSwitchCta.
  ///
  /// In pt, this message translates to:
  /// **'Mudar para {mode}'**
  String celebrationModeSwitchCta(String mode);

  /// No description provided for @celebrationModeTryCta.
  ///
  /// In pt, this message translates to:
  /// **'Tentar em {mode}'**
  String celebrationModeTryCta(String mode);

  /// No description provided for @celebrationModeTryPrompt.
  ///
  /// In pt, this message translates to:
  /// **'Quer tentar as perguntas desta cena em {mode}?'**
  String celebrationModeTryPrompt(String mode);

  /// Festa da cena depois do ritmo: volta à Home, que puxa Fornalha, Desafio...
  ///
  /// In pt, this message translates to:
  /// **'Outros caminhos'**
  String get celebrationOtherPaths;

  /// Festa da cena, ao chegar ao ritmo do dia (2–3 cenas)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena hoje} other{{count} cenas hoje}}. Que tal mudar de caminho?'**
  String celebrationRhythmLine(int count);

  /// No description provided for @celebrationSceneDoneIn.
  ///
  /// In pt, this message translates to:
  /// **'Cena concluída em {mode}'**
  String celebrationSceneDoneIn(String mode);

  /// Rótulo acima do nome do personagem quando o aluno encontra um novo selo
  ///
  /// In pt, this message translates to:
  /// **'Encontro'**
  String get celebrationSealKicker;

  /// Compromisso emocional pós-cena com o horário do lembrete
  ///
  /// In pt, this message translates to:
  /// **'Te vejo amanhã às {hour}h'**
  String celebrationSeeYouTomorrow(int hour);

  /// No description provided for @celebrationStatAccuracy.
  ///
  /// In pt, this message translates to:
  /// **'Acertos'**
  String get celebrationStatAccuracy;

  /// No description provided for @celebrationStatSteps.
  ///
  /// In pt, this message translates to:
  /// **'Passos'**
  String get celebrationStatSteps;

  /// Rótulo do card de passos quando a cena foi refeita (paga 35%)
  ///
  /// In pt, this message translates to:
  /// **'Refeita · 35%'**
  String get celebrationStatStepsReplay;

  /// Rótulo do card de passos: a refeita passou das 3 pagas no dia
  ///
  /// In pt, this message translates to:
  /// **'Refeitas de hoje já pagaram'**
  String get celebrationStatStepsReplayDone;

  /// Rótulo do card de passos depois de revisar erros
  ///
  /// In pt, this message translates to:
  /// **'Revisar erros'**
  String get celebrationStatStepsReview;

  /// Rótulo sob o número de dias do card de sequência
  ///
  /// In pt, this message translates to:
  /// **'Sequência'**
  String get celebrationStatStreak;

  /// Número do card de sequência na festa da cena, com a palavra dia
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{1 dia} other{{days} dias}}'**
  String celebrationStatStreakValue(int days);

  /// No description provided for @celebrationTomorrowKicker.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã'**
  String get celebrationTomorrowKicker;

  /// No description provided for @challengeSoonBody.
  ///
  /// In pt, this message translates to:
  /// **'Estamos preparando o desafio: você chama alguém e os dois fazem a mesma cena até domingo. Aguarde: quando abrir, você fica sabendo aqui.'**
  String get challengeSoonBody;

  /// No description provided for @challengeSoonItemCall.
  ///
  /// In pt, this message translates to:
  /// **'Chame alguém da Caravana'**
  String get challengeSoonItemCall;

  /// No description provided for @challengeSoonItemScene.
  ///
  /// In pt, this message translates to:
  /// **'A mesma cena para os dois, até domingo'**
  String get challengeSoonItemScene;

  /// No description provided for @challengeSoonItemWin.
  ///
  /// In pt, this message translates to:
  /// **'Ganha quem acertar mais'**
  String get challengeSoonItemWin;

  /// No description provided for @challengeSoonJoined.
  ///
  /// In pt, this message translates to:
  /// **'Combinado! Avisaremos você quando o desafio abrir.'**
  String get challengeSoonJoined;

  /// No description provided for @challengeSoonTitle.
  ///
  /// In pt, this message translates to:
  /// **'O desafio está chegando'**
  String get challengeSoonTitle;

  /// No description provided for @chestBencaoMessage.
  ///
  /// In pt, this message translates to:
  /// **'\"O Senhor te abençoe e te guarde\" — Números 6:24.'**
  String get chestBencaoMessage;

  /// No description provided for @chestBencaoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bênção rara'**
  String get chestBencaoTitle;

  /// No description provided for @chestDailyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Baú do dia'**
  String get chestDailyTitle;

  /// No description provided for @chestGraoMessage.
  ///
  /// In pt, this message translates to:
  /// **'Pequeno hoje, semente de algo maior amanhã.'**
  String get chestGraoMessage;

  /// No description provided for @chestGraoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Grão de trigo'**
  String get chestGraoTitle;

  /// No description provided for @chestGuardadaMessage.
  ///
  /// In pt, this message translates to:
  /// **'Este momento vale um versículo guardado no coração hoje.'**
  String get chestGuardadaMessage;

  /// No description provided for @chestGuardadaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Palavra guardada'**
  String get chestGuardadaTitle;

  /// No description provided for @chestLampadaMessage.
  ///
  /// In pt, this message translates to:
  /// **'\"Lâmpada para os meus pés é a tua palavra\" — Salmos 119:105.'**
  String get chestLampadaMessage;

  /// No description provided for @chestLampadaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lâmpada acesa'**
  String get chestLampadaTitle;

  /// No description provided for @chestLockedShort.
  ///
  /// In pt, this message translates to:
  /// **'Trancado'**
  String get chestLockedShort;

  /// No description provided for @chestMapaMessage.
  ///
  /// In pt, this message translates to:
  /// **'Uma curiosidade guardada: cada capítulo lido soma na sua trilha.'**
  String get chestMapaMessage;

  /// No description provided for @chestMapaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mapa do dia'**
  String get chestMapaTitle;

  /// No description provided for @chestOfferBody.
  ///
  /// In pt, this message translates to:
  /// **'Você terminou a cena de hoje. Abra e veja o que o caminho guardou.'**
  String get chestOfferBody;

  /// No description provided for @chestOfferTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu baú do dia chegou'**
  String get chestOfferTitle;

  /// No description provided for @chestOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o baú'**
  String get chestOpen;

  /// No description provided for @chestOpenShort.
  ///
  /// In pt, this message translates to:
  /// **'Abrir'**
  String get chestOpenShort;

  /// No description provided for @chestOpened.
  ///
  /// In pt, this message translates to:
  /// **'Aberto'**
  String get chestOpened;

  /// No description provided for @chestPassoMessage.
  ///
  /// In pt, this message translates to:
  /// **'Mais um dia caminhando — é isso que forma um peregrino.'**
  String get chestPassoMessage;

  /// No description provided for @chestPassoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Passo firme'**
  String get chestPassoTitle;

  /// No description provided for @chestRarityCommon.
  ///
  /// In pt, this message translates to:
  /// **'Comum'**
  String get chestRarityCommon;

  /// No description provided for @chestRarityRare.
  ///
  /// In pt, this message translates to:
  /// **'Rara'**
  String get chestRarityRare;

  /// No description provided for @chestRarityUltra.
  ///
  /// In pt, this message translates to:
  /// **'Raríssima'**
  String get chestRarityUltra;

  /// No description provided for @chestRarityUncommon.
  ///
  /// In pt, this message translates to:
  /// **'Incomum'**
  String get chestRarityUncommon;

  /// No description provided for @chestRarityVeryRare.
  ///
  /// In pt, this message translates to:
  /// **'Muito rara'**
  String get chestRarityVeryRare;

  /// No description provided for @chestReadyShort.
  ///
  /// In pt, this message translates to:
  /// **'Pronto para abrir'**
  String get chestReadyShort;

  /// No description provided for @chestRewards.
  ///
  /// In pt, this message translates to:
  /// **'Recompensas'**
  String get chestRewards;

  /// No description provided for @chestTapHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque várias vezes seguidas até a barra encher e o baú abrir'**
  String get chestTapHint;

  /// No description provided for @chestVozMessage.
  ///
  /// In pt, this message translates to:
  /// **'Sua sequência já fala mais alto que qualquer palavra.'**
  String get chestVozMessage;

  /// No description provided for @chestVozTitle.
  ///
  /// In pt, this message translates to:
  /// **'Voz da caravana'**
  String get chestVozTitle;

  /// No description provided for @comebackEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'O peregrino'**
  String get comebackEyebrow;

  /// No description provided for @comebackSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'{name}, a trilha espera você. Uma cena retoma a sequência.'**
  String comebackSubtitle(String name);

  /// No description provided for @comebackSubtitleGap.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{{name}, faz 1 dia sem uma cena. Uma só basta para retomar o caminho.} other{{name}, faz {count} dias sem uma cena. Uma só basta para retomar o caminho.}}'**
  String comebackSubtitleGap(String name, int count);

  /// No description provided for @comebackTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua sequência te espera'**
  String get comebackTitle;

  /// No description provided for @comingSoonComingHeader.
  ///
  /// In pt, this message translates to:
  /// **'O que vem por aí'**
  String get comingSoonComingHeader;

  /// No description provided for @comingSoonEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get comingSoonEyebrow;

  /// No description provided for @comingSoonMeanwhileCaravan.
  ///
  /// In pt, this message translates to:
  /// **'Enquanto isso, siga na Caravana: cada cena conta passos na semana.'**
  String get comingSoonMeanwhileCaravan;

  /// No description provided for @comingSoonMeanwhileCompanion.
  ///
  /// In pt, this message translates to:
  /// **'Enquanto isso, chame alguém para caminhar com você na Companhia e siga na Caravana.'**
  String get comingSoonMeanwhileCompanion;

  /// No description provided for @comingSoonNotifyMe.
  ///
  /// In pt, this message translates to:
  /// **'Quero ser avisado'**
  String get comingSoonNotifyMe;

  /// No description provided for @comingSoonSaving.
  ///
  /// In pt, this message translates to:
  /// **'Guardando…'**
  String get comingSoonSaving;

  /// No description provided for @commonActive.
  ///
  /// In pt, this message translates to:
  /// **'Ativo'**
  String get commonActive;

  /// No description provided for @commonBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get commonClose;

  /// No description provided for @commonCollect.
  ///
  /// In pt, this message translates to:
  /// **'Coletar'**
  String get commonCollect;

  /// No description provided for @commonComingSoon.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get commonComingSoon;

  /// No description provided for @commonContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get commonContinue;

  /// No description provided for @commonDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 dias} =1{1 dia} other{{count} dias}}'**
  String commonDays(int count);

  /// No description provided for @commonGotIt.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get commonGotIt;

  /// No description provided for @commonModule.
  ///
  /// In pt, this message translates to:
  /// **'Módulo'**
  String get commonModule;

  /// No description provided for @commonNextScene.
  ///
  /// In pt, this message translates to:
  /// **'Próxima cena'**
  String get commonNextScene;

  /// No description provided for @commonNotNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get commonNotNow;

  /// No description provided for @commonOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado'**
  String get commonOff;

  /// No description provided for @commonPlusSteps.
  ///
  /// In pt, this message translates to:
  /// **'+{count} passos'**
  String commonPlusSteps(int count);

  /// No description provided for @commonSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get commonSave;

  /// No description provided for @commonScene.
  ///
  /// In pt, this message translates to:
  /// **'Cena'**
  String get commonScene;

  /// No description provided for @commonScenes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena} other{{count} cenas}}'**
  String commonScenes(int count);

  /// No description provided for @commonSendWhatsApp.
  ///
  /// In pt, this message translates to:
  /// **'Mandar no WhatsApp'**
  String get commonSendWhatsApp;

  /// No description provided for @commonShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get commonShare;

  /// No description provided for @commonSkip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get commonSkip;

  /// No description provided for @commonStart.
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get commonStart;

  /// No description provided for @commonToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get commonToday;

  /// No description provided for @commonTrail.
  ///
  /// In pt, this message translates to:
  /// **'Trilha'**
  String get commonTrail;

  /// No description provided for @commonTryAgain.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get commonTryAgain;

  /// No description provided for @commonYou.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get commonYou;

  /// No description provided for @companionAwaitingCode.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando alguém entrar com o código'**
  String get companionAwaitingCode;

  /// No description provided for @companionCallSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Uma vaga só: chamar outra pessoa desfaz o convite anterior.'**
  String get companionCallSubtitle;

  /// No description provided for @companionCallTitle.
  ///
  /// In pt, this message translates to:
  /// **'Chamar para caminhar junto'**
  String get companionCallTitle;

  /// No description provided for @companionDaysTogether.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia caminhando juntos} other{{count} dias caminhando juntos}}'**
  String companionDaysTogether(int count);

  /// No description provided for @companionDaysWithoutStudy.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia atrás na jornada} other{{count} dias atrás na jornada}}'**
  String companionDaysWithoutStudy(int count);

  /// No description provided for @companionDelayDustyHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Sua falta na trilha'**
  String get companionDelayDustyHeadline;

  /// No description provided for @companionDelayDustyInsight.
  ///
  /// In pt, this message translates to:
  /// **'A poeira já cobriu o caminho'**
  String get companionDelayDustyInsight;

  /// No description provided for @companionDelayFreshHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Ficando para trás'**
  String get companionDelayFreshHeadline;

  /// No description provided for @companionDelayFreshInsight.
  ///
  /// In pt, this message translates to:
  /// **'Está ficando para trás na nossa companhia'**
  String get companionDelayFreshInsight;

  /// No description provided for @companionDelayLostHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Ainda tem lugar ao meu lado'**
  String get companionDelayLostHeadline;

  /// No description provided for @companionDelayLostInsight.
  ///
  /// In pt, this message translates to:
  /// **'Mas dá para continuar juntos'**
  String get companionDelayLostInsight;

  /// No description provided for @companionErrorAlreadyHave.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem uma companhia.'**
  String get companionErrorAlreadyHave;

  /// No description provided for @companionErrorCreateInvite.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível criar o convite.'**
  String get companionErrorCreateInvite;

  /// No description provided for @companionErrorInvalidCode.
  ///
  /// In pt, this message translates to:
  /// **'Código inválido ou companhia já está completa.'**
  String get companionErrorInvalidCode;

  /// No description provided for @companionErrorLeave.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível sair da companhia. Confira a internet.'**
  String get companionErrorLeave;

  /// No description provided for @companionErrorLoad.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível atualizar sua companhia. Confira a internet.'**
  String get companionErrorLoad;

  /// No description provided for @companionErrorSignInCreate.
  ///
  /// In pt, this message translates to:
  /// **'Entre com Google para criar uma companhia.'**
  String get companionErrorSignInCreate;

  /// No description provided for @companionErrorSignInJoin.
  ///
  /// In pt, this message translates to:
  /// **'Entre com Google para entrar numa companhia.'**
  String get companionErrorSignInJoin;

  /// No description provided for @companionErrorSignInWave.
  ///
  /// In pt, this message translates to:
  /// **'Entre na conta para acenar no app.'**
  String get companionErrorSignInWave;

  /// No description provided for @companionErrorWave.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível enviar o aceno.'**
  String get companionErrorWave;

  /// No description provided for @companionFallbackName.
  ///
  /// In pt, this message translates to:
  /// **'Companheiro'**
  String get companionFallbackName;

  /// No description provided for @companionInviteBody.
  ///
  /// In pt, this message translates to:
  /// **'{name} te chamou para caminhar junto'**
  String companionInviteBody(String name);

  /// No description provided for @companionInviteCalled.
  ///
  /// In pt, this message translates to:
  /// **'Você chamou {name}. Quando aceitar, a companhia começa.'**
  String companionInviteCalled(String name);

  /// No description provided for @companionInviteGone.
  ///
  /// In pt, this message translates to:
  /// **'Esse convite não está mais aberto.'**
  String get companionInviteGone;

  /// No description provided for @companionInviteLabel.
  ///
  /// In pt, this message translates to:
  /// **'Convite de companhia'**
  String get companionInviteLabel;

  /// No description provided for @companionNextStepTogether.
  ///
  /// In pt, this message translates to:
  /// **'Vamos dar o próximo passo juntos?'**
  String get companionNextStepTogether;

  /// No description provided for @companionPartnerAway.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{Faz 1 dia sem caminhar — a trilha sente falta de {name}} other{Faz {days} dias sem caminhar — a trilha sente falta de {name}}}'**
  String companionPartnerAway(String name, int days);

  /// No description provided for @companionPartnerAwayAfterStep.
  ///
  /// In pt, this message translates to:
  /// **'Você já deu o passo — {name} está a {days, plural, =1{1 dia} other{{days} dias}} atrás'**
  String companionPartnerAwayAfterStep(String name, int days);

  /// No description provided for @companionPartnerNotYet.
  ///
  /// In pt, this message translates to:
  /// **'Você já deu o passo — {name} ainda não apareceu'**
  String companionPartnerNotYet(String name);

  /// No description provided for @companionPresetComeBack.
  ///
  /// In pt, this message translates to:
  /// **'Tô te esperando pra limpar a trilha'**
  String get companionPresetComeBack;

  /// No description provided for @companionPresetMissed.
  ///
  /// In pt, this message translates to:
  /// **'Senti sua falta na trilha'**
  String get companionPresetMissed;

  /// No description provided for @companionPresetOnTrail.
  ///
  /// In pt, this message translates to:
  /// **'Tô te esperando na trilha'**
  String get companionPresetOnTrail;

  /// No description provided for @companionPresetResume.
  ///
  /// In pt, this message translates to:
  /// **'Dá pra retomar — tô aqui'**
  String get companionPresetResume;

  /// No description provided for @companionPresetStepCome.
  ///
  /// In pt, this message translates to:
  /// **'Dei meu passo hoje. Vem?'**
  String get companionPresetStepCome;

  /// No description provided for @companionPresetWalkToday.
  ///
  /// In pt, this message translates to:
  /// **'Vamos caminhar juntos hoje'**
  String get companionPresetWalkToday;

  /// No description provided for @companionPresetYoursNext.
  ///
  /// In pt, this message translates to:
  /// **'Já dei meu passo — falta o seu'**
  String get companionPresetYoursNext;

  /// No description provided for @companionShareDefault.
  ///
  /// In pt, this message translates to:
  /// **'Oi {name} 👋\nJá dei meus passos de hoje no Stway — tô te esperando!\nVem?'**
  String companionShareDefault(String name);

  /// No description provided for @companionShareDusty.
  ///
  /// In pt, this message translates to:
  /// **'Oi {name} 👋\nFaz {days} dias que a gente não caminha juntos no Stway.\nO caminho continua aberto — tô te esperando!\nVem?'**
  String companionShareDusty(String name, int days);

  /// No description provided for @companionShareFallbackName.
  ///
  /// In pt, this message translates to:
  /// **'você'**
  String get companionShareFallbackName;

  /// No description provided for @companionShareFresh.
  ///
  /// In pt, this message translates to:
  /// **'Oi {name} 👋\nSenti sua falta na nossa caminhada no Stway.\nJá dei meus passos de hoje e tô te esperando!\nVem?'**
  String companionShareFresh(String name);

  /// No description provided for @companionShareLost.
  ///
  /// In pt, this message translates to:
  /// **'Oi {name} 👋\nAinda tem lugar ao meu lado!\nFaz {days} dias que a gente não caminha juntos no Stway.\n\nMas dá pra retomar — já dei meus passos de hoje.\nVem?'**
  String companionShareLost(String name, int days);

  /// No description provided for @companionSheetEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Companhia'**
  String get companionSheetEyebrow;

  /// No description provided for @companionSheetFormedBody.
  ///
  /// In pt, this message translates to:
  /// **'Vocês caminham juntos agora.\nCada dia em que os dois fazem a cena, o cordão cresce e os dois ganham passos: +{steps} por dia, com bônus todo mês.'**
  String companionSheetFormedBody(int steps);

  /// No description provided for @companionSheetFormedBodyNamed.
  ///
  /// In pt, this message translates to:
  /// **'Agora você e {name} caminham juntos.\nCada dia em que os dois fazem a cena, o cordão cresce e os dois ganham passos: +{steps} por dia, com bônus todo mês.'**
  String companionSheetFormedBodyNamed(String name, int steps);

  /// No description provided for @companionSheetFormedCta.
  ///
  /// In pt, this message translates to:
  /// **'Caminhar juntos'**
  String get companionSheetFormedCta;

  /// No description provided for @companionSheetFormedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Companhia formada'**
  String get companionSheetFormedTitle;

  /// No description provided for @companionSheetInviteConfirmSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Alguém te chamou para caminhar junto.\nUm toque — sem digitar código.'**
  String get companionSheetInviteConfirmSubtitle;

  /// No description provided for @companionSheetInviteConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Convite de companhia'**
  String get companionSheetInviteConfirmTitle;

  /// No description provided for @companionSheetInviteCta.
  ///
  /// In pt, this message translates to:
  /// **'Chamar um companheiro'**
  String get companionSheetInviteCta;

  /// No description provided for @companionSheetPromptBody.
  ///
  /// In pt, this message translates to:
  /// **'Um companheiro. Cada dia em que os dois fazem a cena, o cordão cresce — e os passos também: +{steps} por dia, com bônus todo mês.'**
  String companionSheetPromptBody(int steps);

  /// No description provided for @companionSheetPromptBodyDay2.
  ///
  /// In pt, this message translates to:
  /// **'Dois dias de sequência. Caminhe com uma pessoa — não com trezentos. Cada dia juntos o cordão cresce: +{steps} passos por dia para os dois, com bônus todo mês.'**
  String companionSheetPromptBodyDay2(int steps);

  /// No description provided for @companionSheetPromptTitle.
  ///
  /// In pt, this message translates to:
  /// **'Chame alguém para caminhar'**
  String get companionSheetPromptTitle;

  /// No description provided for @companionSheetPromptTitleDay2.
  ///
  /// In pt, this message translates to:
  /// **'Caminha com alguém'**
  String get companionSheetPromptTitleDay2;

  /// No description provided for @companionSoonBody.
  ///
  /// In pt, this message translates to:
  /// **'Estamos preparando a companhia: alguém para caminhar com você, um dia de cada vez. Aguarde: quando abrir, você fica sabendo aqui.'**
  String get companionSoonBody;

  /// No description provided for @companionSoonItemNudge.
  ///
  /// In pt, this message translates to:
  /// **'Um aceno lembra quem ainda não caminhou'**
  String get companionSoonItemNudge;

  /// No description provided for @companionSoonItemPair.
  ///
  /// In pt, this message translates to:
  /// **'Uma pessoa caminha com você'**
  String get companionSoonItemPair;

  /// No description provided for @companionSoonItemToday.
  ///
  /// In pt, this message translates to:
  /// **'Vocês veem quem já caminhou hoje'**
  String get companionSoonItemToday;

  /// No description provided for @companionSoonJoined.
  ///
  /// In pt, this message translates to:
  /// **'Combinado! Avisaremos você quando a companhia abrir.'**
  String get companionSoonJoined;

  /// No description provided for @companionSoonTitle.
  ///
  /// In pt, this message translates to:
  /// **'A companhia está chegando'**
  String get companionSoonTitle;

  /// No description provided for @companionWalkedTogetherToday.
  ///
  /// In pt, this message translates to:
  /// **'Vocês caminharam juntos hoje'**
  String get companionWalkedTogetherToday;

  /// No description provided for @companionWaveFor.
  ///
  /// In pt, this message translates to:
  /// **'Você já deu o passo — acene para {name}'**
  String companionWaveFor(String name);

  /// No description provided for @companionWeekClosed.
  ///
  /// In pt, this message translates to:
  /// **'Semana fechada juntos'**
  String get companionWeekClosed;

  /// No description provided for @companionWeekDays.
  ///
  /// In pt, this message translates to:
  /// **'{count} de 7 dias juntos nesta semana'**
  String companionWeekDays(int count);

  /// No description provided for @companionYourTurn.
  ///
  /// In pt, this message translates to:
  /// **'{name} já caminhou — sua vez'**
  String companionYourTurn(String name);

  /// No description provided for @contentNameNotAllowed.
  ///
  /// In pt, this message translates to:
  /// **'Esse nome não pode ser usado. Escolha outro.'**
  String get contentNameNotAllowed;

  /// No description provided for @contentTextNotAllowed.
  ///
  /// In pt, this message translates to:
  /// **'Esse recado tem palavras que não podem ser usadas.'**
  String get contentTextNotAllowed;

  /// No description provided for @cordDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String cordDays(int count);

  /// No description provided for @cordLookGoldCord.
  ///
  /// In pt, this message translates to:
  /// **'Cordão de ouro'**
  String get cordLookGoldCord;

  /// No description provided for @cordLookGoldThread.
  ///
  /// In pt, this message translates to:
  /// **'Uma semana'**
  String get cordLookGoldThread;

  /// No description provided for @cordLookRadiant.
  ///
  /// In pt, this message translates to:
  /// **'Cordão que brilha'**
  String get cordLookRadiant;

  /// No description provided for @cordLookTwo.
  ///
  /// In pt, this message translates to:
  /// **'Cordão novo'**
  String get cordLookTwo;

  /// No description provided for @cordNextGoldCord.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 dia para o cordão de ouro: + {steps} passos} other{Faltam {count} dias para o cordão de ouro: + {steps} passos}}'**
  String cordNextGoldCord(int count, int steps);

  /// No description provided for @cordNextGoldThread.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 dia para uma semana de cordão: + {steps} passos} other{Faltam {count} dias para uma semana de cordão: + {steps} passos}}'**
  String cordNextGoldThread(int count, int steps);

  /// No description provided for @cordNextRadiant.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 dia para o cordão que brilha: + {steps} passos} other{Faltam {count} dias para o cordão que brilha: + {steps} passos}}'**
  String cordNextRadiant(int count, int steps);

  /// No description provided for @cordNextYear.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 dia para um ano de cordão: + {steps} passos} other{Faltam {count} dias para um ano de cordão: + {steps} passos}}'**
  String cordNextYear(int count, int steps);

  /// No description provided for @cordPayout.
  ///
  /// In pt, this message translates to:
  /// **'Cordão de {days} dias: + {steps} passos'**
  String cordPayout(int days, int steps);

  /// No description provided for @cordPayoutMilestone.
  ///
  /// In pt, this message translates to:
  /// **'Cordão de {days} dias: + {steps} passos e + {bonus} do marco'**
  String cordPayoutMilestone(int days, int steps, int bonus);

  /// No description provided for @cordStateBroken.
  ///
  /// In pt, this message translates to:
  /// **'O cordão arrebentou. O próximo dia juntos recomeça: + {steps} passos para cada um.'**
  String cordStateBroken(int steps);

  /// No description provided for @cordStateFirm.
  ///
  /// In pt, this message translates to:
  /// **'Cordão firme hoje. Vocês dois ganharam + {steps} passos.'**
  String cordStateFirm(int steps);

  /// No description provided for @cordStateFraying.
  ///
  /// In pt, this message translates to:
  /// **'O cordão está desfiando. Ainda dá tempo hoje: + {steps} passos para cada um.'**
  String cordStateFraying(int steps);

  /// No description provided for @cordStateNone.
  ///
  /// In pt, this message translates to:
  /// **'Façam a cena no mesmo dia para começar o cordão: + {steps} passos para cada um.'**
  String cordStateNone(int steps);

  /// No description provided for @cordStateRepairable.
  ///
  /// In pt, this message translates to:
  /// **'O cordão arrebentou ontem. Se os dois fizerem a cena hoje, ele volta com {days} dias (1 reatar por mês): + {steps} passos para cada um.'**
  String cordStateRepairable(int days, int steps);

  /// No description provided for @cordStateWaitingBoth.
  ///
  /// In pt, this message translates to:
  /// **'Hoje ainda falta a cena de vocês dois. Juntos, o cordão cresce: + {steps} passos para cada um.'**
  String cordStateWaitingBoth(int steps);

  /// No description provided for @cordStateWaitingMe.
  ///
  /// In pt, this message translates to:
  /// **'Falta você. Faça a cena e o cordão cresce: + {steps} passos para cada um.'**
  String cordStateWaitingMe(int steps);

  /// No description provided for @cordStateWaitingThem.
  ///
  /// In pt, this message translates to:
  /// **'Falta {name}. Quando {name} fizer a cena, o cordão cresce: + {steps} passos para cada um.'**
  String cordStateWaitingThem(String name, int steps);

  /// No description provided for @cordTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cordão'**
  String get cordTitle;

  /// No description provided for @cordVerse.
  ///
  /// In pt, this message translates to:
  /// **'O cordão de três dobras não se rompe com facilidade. (Ec 4:12)'**
  String get cordVerse;

  /// No description provided for @cornerAcceptedBy.
  ///
  /// In pt, this message translates to:
  /// **'{name} aceitou o desafio'**
  String cornerAcceptedBy(String name);

  /// No description provided for @cornerActionFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível concluir. Tente de novo.'**
  String get cornerActionFailed;

  /// No description provided for @cornerArrivedMark.
  ///
  /// In pt, this message translates to:
  /// **'Já jogou'**
  String get cornerArrivedMark;

  /// No description provided for @cornerAskRevenge.
  ///
  /// In pt, this message translates to:
  /// **'Pedir revanche'**
  String get cornerAskRevenge;

  /// No description provided for @cornerBoardEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha alguém da caravana no mesmo modo e chame para o desafio. Cada um faz a próxima cena da sua trilha; quem chega até domingo dobra os passos da cena (1 vez por semana).'**
  String get cornerBoardEmptyBody;

  /// No description provided for @cornerBoardEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum desafio ainda'**
  String get cornerBoardEmptyTitle;

  /// No description provided for @cornerBoardFilterEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum ainda'**
  String get cornerBoardFilterEmpty;

  /// No description provided for @cornerBoardIdle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum desafio nesta semana. Chame alguém da caravana.'**
  String get cornerBoardIdle;

  /// No description provided for @cornerBoardPickCta.
  ///
  /// In pt, this message translates to:
  /// **'Escolher quem desafiar'**
  String get cornerBoardPickCta;

  /// No description provided for @cornerBurstAccepted.
  ///
  /// In pt, this message translates to:
  /// **'Desafio aceito'**
  String get cornerBurstAccepted;

  /// No description provided for @cornerBurstLeft.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu do desafio'**
  String get cornerBurstLeft;

  /// No description provided for @cornerBurstSent.
  ///
  /// In pt, this message translates to:
  /// **'Convite enviado'**
  String get cornerBurstSent;

  /// No description provided for @cornerBusyAccept.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem um desafio. Chegue ou saia dele para aceitar.'**
  String get cornerBusyAccept;

  /// No description provided for @cornerBusyWeek.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem um desafio nesta semana.'**
  String get cornerBusyWeek;

  /// No description provided for @cornerCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Desafio cancelado'**
  String get cornerCancelled;

  /// No description provided for @cornerChallengeWith.
  ///
  /// In pt, this message translates to:
  /// **'Desafio com {name}'**
  String cornerChallengeWith(String name);

  /// No description provided for @cornerClosesToday.
  ///
  /// In pt, this message translates to:
  /// **'Fecha hoje'**
  String get cornerClosesToday;

  /// No description provided for @cornerCtaInvite.
  ///
  /// In pt, this message translates to:
  /// **'Chamar para o desafio'**
  String get cornerCtaInvite;

  /// No description provided for @cornerDaysLeft.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 dia} other{Faltam {count} dias}}'**
  String cornerDaysLeft(int count);

  /// No description provided for @cornerDeadline.
  ///
  /// In pt, this message translates to:
  /// **'Até domingo.'**
  String get cornerDeadline;

  /// No description provided for @cornerDeclinedAnon.
  ///
  /// In pt, this message translates to:
  /// **'O convite não foi aceito.'**
  String get cornerDeclinedAnon;

  /// No description provided for @cornerDeclinedBy.
  ///
  /// In pt, this message translates to:
  /// **'{name} não aceitou desta vez.'**
  String cornerDeclinedBy(String name);

  /// No description provided for @cornerDidNotPlay.
  ///
  /// In pt, this message translates to:
  /// **'Não jogou'**
  String get cornerDidNotPlay;

  /// No description provided for @cornerDifferentMode.
  ///
  /// In pt, this message translates to:
  /// **'Vocês não estão no mesmo modo.'**
  String get cornerDifferentMode;

  /// No description provided for @cornerFornalhaBusy.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem um desafio na Fornalha esperando.'**
  String get cornerFornalhaBusy;

  /// No description provided for @cornerFornalhaInvite.
  ///
  /// In pt, this message translates to:
  /// **'Fornalha de amanhã: quem acerta mais dobra, quem perde devolve metade'**
  String get cornerFornalhaInvite;

  /// No description provided for @cornerFornalhaNeedsUpdate.
  ///
  /// In pt, this message translates to:
  /// **'Precisa atualizar o app para a Fornalha'**
  String get cornerFornalhaNeedsUpdate;

  /// No description provided for @cornerFornalhaPlay.
  ///
  /// In pt, this message translates to:
  /// **'Entrar na Fornalha'**
  String get cornerFornalhaPlay;

  /// No description provided for @cornerFornalhaPlayedAccept.
  ///
  /// In pt, this message translates to:
  /// **'Você já jogou a Fornalha desse dia. O desafio vale só para quem aceita antes de jogar.'**
  String get cornerFornalhaPlayedAccept;

  /// No description provided for @cornerFornalhaScore.
  ///
  /// In pt, this message translates to:
  /// **'Você {mine} × {theirs}'**
  String cornerFornalhaScore(int mine, int theirs);

  /// No description provided for @cornerFornalhaStakeRule.
  ///
  /// In pt, this message translates to:
  /// **'Aposta: quem acertar mais dobra os passos do dia. Quem perder devolve metade. Empate, +{tie} cada. Não jogou, perde por W.O.'**
  String cornerFornalhaStakeRule(int tie);

  /// No description provided for @cornerFornalhaTheyWon.
  ///
  /// In pt, this message translates to:
  /// **'{name} venceu na Fornalha'**
  String cornerFornalhaTheyWon(String name);

  /// No description provided for @cornerFornalhaTie.
  ///
  /// In pt, this message translates to:
  /// **'Empate na Fornalha'**
  String get cornerFornalhaTie;

  /// No description provided for @cornerFornalhaToday.
  ///
  /// In pt, this message translates to:
  /// **'Fornalha de hoje'**
  String get cornerFornalhaToday;

  /// No description provided for @cornerFornalhaTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'Fornalha de amanhã'**
  String get cornerFornalhaTomorrow;

  /// No description provided for @cornerFornalhaYouWon.
  ///
  /// In pt, this message translates to:
  /// **'Você venceu na Fornalha'**
  String get cornerFornalhaYouWon;

  /// No description provided for @cornerHoldAccept.
  ///
  /// In pt, this message translates to:
  /// **'Segure para aceitar'**
  String get cornerHoldAccept;

  /// No description provided for @cornerHoldInvite.
  ///
  /// In pt, this message translates to:
  /// **'Segure para chamar'**
  String get cornerHoldInvite;

  /// No description provided for @cornerIncomingFrom.
  ///
  /// In pt, this message translates to:
  /// **'{name} te chamou para um desafio.'**
  String cornerIncomingFrom(String name);

  /// No description provided for @cornerIncomingFromAnon.
  ///
  /// In pt, this message translates to:
  /// **'Alguém te chamou para um desafio.'**
  String get cornerIncomingFromAnon;

  /// No description provided for @cornerIncomingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Convite de desafio'**
  String get cornerIncomingTitle;

  /// No description provided for @cornerInviteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desafio: {mission}'**
  String cornerInviteTitle(String mission);

  /// No description provided for @cornerKicker.
  ///
  /// In pt, this message translates to:
  /// **'Desafio'**
  String get cornerKicker;

  /// No description provided for @cornerKindFornalha.
  ///
  /// In pt, this message translates to:
  /// **'Fornalha'**
  String get cornerKindFornalha;

  /// No description provided for @cornerKindScenes.
  ///
  /// In pt, this message translates to:
  /// **'Cenas'**
  String get cornerKindScenes;

  /// No description provided for @cornerLeftMark.
  ///
  /// In pt, this message translates to:
  /// **'Saiu'**
  String get cornerLeftMark;

  /// No description provided for @cornerMinusSteps.
  ///
  /// In pt, this message translates to:
  /// **'−{count} passos'**
  String cornerMinusSteps(int count);

  /// No description provided for @cornerNeedsCloud.
  ///
  /// In pt, this message translates to:
  /// **'Entre com Google para chamar alguém.'**
  String get cornerNeedsCloud;

  /// No description provided for @cornerNoCorner.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma trilha em andamento para o desafio.'**
  String get cornerNoCorner;

  /// No description provided for @cornerNoneHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém chegou desta vez'**
  String get cornerNoneHeadline;

  /// No description provided for @cornerNoneLine.
  ///
  /// In pt, this message translates to:
  /// **'O desafio fechou no domingo.'**
  String get cornerNoneLine;

  /// No description provided for @cornerOnTheWay.
  ///
  /// In pt, this message translates to:
  /// **'Falta jogar'**
  String get cornerOnTheWay;

  /// No description provided for @cornerOtherPerson.
  ///
  /// In pt, this message translates to:
  /// **'A outra pessoa'**
  String get cornerOtherPerson;

  /// No description provided for @cornerOtherPersonLower.
  ///
  /// In pt, this message translates to:
  /// **'a outra pessoa'**
  String get cornerOtherPersonLower;

  /// No description provided for @cornerPickBlockedOpen.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem um desafio aberto. Termine ou saia dele para chamar outra pessoa.'**
  String get cornerPickBlockedOpen;

  /// No description provided for @cornerPickCta.
  ///
  /// In pt, this message translates to:
  /// **'Desafiar'**
  String get cornerPickCta;

  /// No description provided for @cornerPickEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém na caravana ainda.'**
  String get cornerPickEmpty;

  /// No description provided for @cornerPickSearching.
  ///
  /// In pt, this message translates to:
  /// **'Vendo a cena…'**
  String get cornerPickSearching;

  /// No description provided for @cornerPickSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Só dá para desafiar quem está no mesmo modo que você. Cada um faz a sua próxima cena.'**
  String get cornerPickSubtitle;

  /// No description provided for @cornerPickTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem você vai desafiar?'**
  String get cornerPickTitle;

  /// No description provided for @cornerPlayNow.
  ///
  /// In pt, this message translates to:
  /// **'Jogar agora'**
  String get cornerPlayNow;

  /// No description provided for @cornerRecordArrived.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 completa} other{{count} completas}}'**
  String cornerRecordArrived(int count);

  /// No description provided for @cornerRecordChapter.
  ///
  /// In pt, this message translates to:
  /// **'Desafios'**
  String get cornerRecordChapter;

  /// No description provided for @cornerRecordTogether.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 junto} other{{count} juntos}}'**
  String cornerRecordTogether(int count);

  /// No description provided for @cornerResultLeft.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu · sem o prêmio da cena'**
  String get cornerResultLeft;

  /// No description provided for @cornerResultNone.
  ///
  /// In pt, this message translates to:
  /// **'Com {name} · ninguém chegou'**
  String cornerResultNone(String name);

  /// No description provided for @cornerResultTheyArrived.
  ///
  /// In pt, this message translates to:
  /// **'{name} chegou · você não chegou'**
  String cornerResultTheyArrived(String name);

  /// No description provided for @cornerResultTheyLeftMissed.
  ///
  /// In pt, this message translates to:
  /// **'{name} saiu · você não chegou'**
  String cornerResultTheyLeftMissed(String name);

  /// No description provided for @cornerResultTogether.
  ///
  /// In pt, this message translates to:
  /// **'Com {name} · os dois chegaram'**
  String cornerResultTogether(String name);

  /// No description provided for @cornerResultWon.
  ///
  /// In pt, this message translates to:
  /// **'Com {name} · +{count} passos'**
  String cornerResultWon(String name, int count);

  /// No description provided for @cornerRevenge.
  ///
  /// In pt, this message translates to:
  /// **'Revanche'**
  String get cornerRevenge;

  /// No description provided for @cornerRevengeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Revanche: {title}'**
  String cornerRevengeTitle(String title);

  /// No description provided for @cornerRivalry.
  ///
  /// In pt, this message translates to:
  /// **'Confronto {mine} × {theirs}'**
  String cornerRivalry(int mine, int theirs);

  /// No description provided for @cornerSameStretch.
  ///
  /// In pt, this message translates to:
  /// **'Cada um na sua próxima cena até domingo. Quem chegar dobra os passos da cena (1 vez por semana).'**
  String get cornerSameStretch;

  /// No description provided for @cornerScoreMine.
  ///
  /// In pt, this message translates to:
  /// **'Seus desafios'**
  String get cornerScoreMine;

  /// No description provided for @cornerSendFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível enviar o convite. Tente de novo.'**
  String get cornerSendFailed;

  /// No description provided for @cornerSomeone.
  ///
  /// In pt, this message translates to:
  /// **'Alguém'**
  String get cornerSomeone;

  /// No description provided for @cornerStripIdle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum nesta semana'**
  String get cornerStripIdle;

  /// No description provided for @cornerStripInvitedYou.
  ///
  /// In pt, this message translates to:
  /// **'{name} te chamou'**
  String cornerStripInvitedYou(String name);

  /// No description provided for @cornerStripLost.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, other{{count} perdeu}}'**
  String cornerStripLost(int count);

  /// No description provided for @cornerStripWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Esperando {name}'**
  String cornerStripWaiting(String name);

  /// No description provided for @cornerStripWon.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, other{{count} ganhou}}'**
  String cornerStripWon(int count);

  /// No description provided for @cornerTallyLost.
  ///
  /// In pt, this message translates to:
  /// **'Perdeu'**
  String get cornerTallyLost;

  /// No description provided for @cornerTallyTogether.
  ///
  /// In pt, this message translates to:
  /// **'Juntos'**
  String get cornerTallyTogether;

  /// No description provided for @cornerTallyWon.
  ///
  /// In pt, this message translates to:
  /// **'Ganhou'**
  String get cornerTallyWon;

  /// No description provided for @cornerTheyAhead.
  ///
  /// In pt, this message translates to:
  /// **'{name} já jogou. Falta você.'**
  String cornerTheyAhead(String name);

  /// No description provided for @cornerTheyArrived.
  ///
  /// In pt, this message translates to:
  /// **'{name} chegou'**
  String cornerTheyArrived(String name);

  /// No description provided for @cornerTheyLeft.
  ///
  /// In pt, this message translates to:
  /// **'{name} saiu. Você ainda pode chegar.'**
  String cornerTheyLeft(String name);

  /// No description provided for @cornerTheyLeftClosed.
  ///
  /// In pt, this message translates to:
  /// **'{name} saiu do desafio.'**
  String cornerTheyLeftClosed(String name);

  /// No description provided for @cornerTogether.
  ///
  /// In pt, this message translates to:
  /// **'Chegaram juntos'**
  String get cornerTogether;

  /// No description provided for @cornerTogetherLine.
  ///
  /// In pt, this message translates to:
  /// **'Os dois fizeram a cena a tempo.'**
  String get cornerTogetherLine;

  /// No description provided for @cornerWaitingArrival.
  ///
  /// In pt, this message translates to:
  /// **'Você jogou · esperando {name}.'**
  String cornerWaitingArrival(String name);

  /// No description provided for @cornerWaitingOn.
  ///
  /// In pt, this message translates to:
  /// **'Esperando {name} aceitar.'**
  String cornerWaitingOn(String name);

  /// No description provided for @cornerWaitingOnAnon.
  ///
  /// In pt, this message translates to:
  /// **'Esperando o aceite.'**
  String get cornerWaitingOnAnon;

  /// No description provided for @cornerWalk.
  ///
  /// In pt, this message translates to:
  /// **'Fazer a cena'**
  String get cornerWalk;

  /// No description provided for @cornerWhisperEach.
  ///
  /// In pt, this message translates to:
  /// **'Cada cena feita conta.'**
  String get cornerWhisperEach;

  /// No description provided for @cornerWhisperTogether.
  ///
  /// In pt, this message translates to:
  /// **'Cenas feitas lado a lado.'**
  String get cornerWhisperTogether;

  /// No description provided for @cornerWithPeer.
  ///
  /// In pt, this message translates to:
  /// **'Com {name} · até domingo'**
  String cornerWithPeer(String name);

  /// No description provided for @cornerWithdraw.
  ///
  /// In pt, this message translates to:
  /// **'Sair do desafio'**
  String get cornerWithdraw;

  /// No description provided for @cornerWithdrawBody.
  ///
  /// In pt, this message translates to:
  /// **'{name} continua e ainda pode chegar. Você fica sem o prêmio da cena.'**
  String cornerWithdrawBody(String name);

  /// No description provided for @cornerWithdrawConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get cornerWithdrawConfirm;

  /// No description provided for @cornerWithdrawPending.
  ///
  /// In pt, this message translates to:
  /// **'O convite some para {name}.'**
  String cornerWithdrawPending(String name);

  /// No description provided for @cornerWithdrawTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair do desafio?'**
  String get cornerWithdrawTitle;

  /// No description provided for @cornerYouArrived.
  ///
  /// In pt, this message translates to:
  /// **'Você chegou'**
  String get cornerYouArrived;

  /// No description provided for @cornerYouLeft.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu do desafio.'**
  String get cornerYouLeft;

  /// No description provided for @cornerYourTurn.
  ///
  /// In pt, this message translates to:
  /// **'Sua vez'**
  String get cornerYourTurn;

  /// Selo da cena-chefe (boss) na celebração
  ///
  /// In pt, this message translates to:
  /// **'Travessia'**
  String get crossingChip;

  /// No description provided for @deleteAccountAwareness.
  ///
  /// In pt, this message translates to:
  /// **'Estou ciente de que a conta e os dados serão apagados'**
  String get deleteAccountAwareness;

  /// No description provided for @deleteAccountBody.
  ///
  /// In pt, this message translates to:
  /// **'Sua conta, o progresso salvo na nuvem, seu lugar nos rankings, grupos e companhias serão apagados. O app pode pedir para você entrar de novo, para confirmar que é você. Não dá para desfazer.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountDone.
  ///
  /// In pt, this message translates to:
  /// **'Conta excluída'**
  String get deleteAccountDone;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível excluir a conta. Tente de novo.'**
  String get deleteAccountFailed;

  /// No description provided for @deleteAccountSubscriptionNote.
  ///
  /// In pt, this message translates to:
  /// **'Excluir a conta não cancela a assinatura do Peregrino+. Cancele na App Store ou no Google Play.'**
  String get deleteAccountSubscriptionNote;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir conta'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWrongUser.
  ///
  /// In pt, this message translates to:
  /// **'Entre com a mesma conta que você quer excluir.'**
  String get deleteAccountWrongUser;

  /// No description provided for @dustHeroGapFreeze.
  ///
  /// In pt, this message translates to:
  /// **'Que bom te ver de volta. Faça a cena hoje e o gelo cobre ontem.'**
  String get dustHeroGapFreeze;

  /// No description provided for @dustHeroGapNoFreeze.
  ///
  /// In pt, this message translates to:
  /// **'Que bom te ver de volta. A cena de hoje segue de onde você parou.'**
  String get dustHeroGapNoFreeze;

  /// No description provided for @dustHeroRiskFreeze.
  ///
  /// In pt, this message translates to:
  /// **'{streak, plural, =0{Faltam {countdown} para a sequência cair. O gelo ainda salva 1 dia.} =1{Faltam {countdown} para a sequência cair. O gelo ainda salva 1 dia.} other{Faltam {countdown} para a sequência de {streak} dias cair. O gelo ainda salva 1 dia.}}'**
  String dustHeroRiskFreeze(int streak, String countdown);

  /// No description provided for @dustHeroRiskNoFreeze.
  ///
  /// In pt, this message translates to:
  /// **'{streak, plural, =0{Faltam {countdown} para a sequência cair.} =1{Faltam {countdown} para a sequência cair.} other{Faltam {countdown} para a sequência de {streak} dias cair.}}'**
  String dustHeroRiskNoFreeze(int streak, String countdown);

  /// No description provided for @dustUiFreeze1.
  ///
  /// In pt, this message translates to:
  /// **'Sequência em risco · gelo ainda cobre 1 dia'**
  String get dustUiFreeze1;

  /// No description provided for @dustUiFreeze2.
  ///
  /// In pt, this message translates to:
  /// **'Ainda dá tempo · gelo a postos'**
  String get dustUiFreeze2;

  /// No description provided for @dustUiFreeze3.
  ///
  /// In pt, this message translates to:
  /// **'Caminhe hoje · gelo cobre 1 falta'**
  String get dustUiFreeze3;

  /// No description provided for @dustUiNoFreeze1.
  ///
  /// In pt, this message translates to:
  /// **'Sequência em risco · caminhe agora'**
  String get dustUiNoFreeze1;

  /// No description provided for @dustUiNoFreeze2.
  ///
  /// In pt, this message translates to:
  /// **'Sem gelo · uma cena protege'**
  String get dustUiNoFreeze2;

  /// No description provided for @dustUiNoFreeze3.
  ///
  /// In pt, this message translates to:
  /// **'A sequência espera · uma cena alcança'**
  String get dustUiNoFreeze3;

  /// No description provided for @entryForkFree.
  ///
  /// In pt, this message translates to:
  /// **'Seguir de graça por {trail}'**
  String entryForkFree(String trail);

  /// No description provided for @entryMissionDorAnsia01CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'O tesouro puxa o coração'**
  String get entryMissionDorAnsia01CentralInsight;

  /// No description provided for @entryMissionDorAnsia01HookNote.
  ///
  /// In pt, this message translates to:
  /// **'O cuidado do Pai é o argumento contra a ansiedade — não a ausência de necessidade.'**
  String get entryMissionDorAnsia01HookNote;

  /// No description provided for @entryMissionDorAnsia01Intro.
  ///
  /// In pt, this message translates to:
  /// **'Onde está o tesouro, está o coração. Jesus une Mamom e o amanhã.'**
  String get entryMissionDorAnsia01Intro;

  /// No description provided for @entryMissionDorAnsia01Objective.
  ///
  /// In pt, this message translates to:
  /// **'Ver como Jesus liga tesouro, senhorio e ansiedade.'**
  String get entryMissionDorAnsia01Objective;

  /// No description provided for @entryMissionDorAnsia01Title.
  ///
  /// In pt, this message translates to:
  /// **'Tesouros e ansiedade'**
  String get entryMissionDorAnsia01Title;

  /// No description provided for @entryMissionDorAnsia02CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'Cristo basta na fome e na fartura'**
  String get entryMissionDorAnsia02CentralInsight;

  /// No description provided for @entryMissionDorAnsia02HookNote.
  ///
  /// In pt, this message translates to:
  /// **'O contentamento de Paulo não é estoicismo: é Cristo na fome e na fartura.'**
  String get entryMissionDorAnsia02HookNote;

  /// No description provided for @entryMissionDorAnsia02Intro.
  ///
  /// In pt, this message translates to:
  /// **'Paulo aprendeu a estar contente em toda a sorte — em Cristo.'**
  String get entryMissionDorAnsia02Intro;

  /// No description provided for @entryMissionDorAnsia02Objective.
  ///
  /// In pt, this message translates to:
  /// **'Trocar a ansiedade do ter pelo contentamento em Cristo.'**
  String get entryMissionDorAnsia02Objective;

  /// No description provided for @entryMissionDorAnsia02Title.
  ///
  /// In pt, this message translates to:
  /// **'Contentamento'**
  String get entryMissionDorAnsia02Title;

  /// No description provided for @entryMissionDorAnsia03CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'Há pastor no vale'**
  String get entryMissionDorAnsia03CentralInsight;

  /// No description provided for @entryMissionDorAnsia03HookNote.
  ///
  /// In pt, this message translates to:
  /// **'O pastor guia — inclusive no vale. O que some não é a luta; é o medo e a sensação de solidão.'**
  String get entryMissionDorAnsia03HookNote;

  /// No description provided for @entryMissionDorAnsia03Intro.
  ///
  /// In pt, this message translates to:
  /// **'Nada me faltará — o Salmo 23 é confiança, não magia.'**
  String get entryMissionDorAnsia03Intro;

  /// No description provided for @entryMissionDorAnsia03Objective.
  ///
  /// In pt, this message translates to:
  /// **'Ler o Salmo 23 como cuidado, não como amuleto.'**
  String get entryMissionDorAnsia03Objective;

  /// No description provided for @entryMissionDorAnsia03Title.
  ///
  /// In pt, this message translates to:
  /// **'O Senhor é o meu pastor'**
  String get entryMissionDorAnsia03Title;

  /// No description provided for @entryMissionDorAnsia04CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'O pão é de hoje'**
  String get entryMissionDorAnsia04CentralInsight;

  /// No description provided for @entryMissionDorAnsia04HookNote.
  ///
  /// In pt, this message translates to:
  /// **'Jesus ensina a pedir o dia — não o estoque. O Reino vem antes do pão.'**
  String get entryMissionDorAnsia04HookNote;

  /// No description provided for @entryMissionDorAnsia04Intro.
  ///
  /// In pt, this message translates to:
  /// **'Pedir o pão de cada dia é o contrário de antecipar o mês inteiro.'**
  String get entryMissionDorAnsia04Intro;

  /// No description provided for @entryMissionDorAnsia04Objective.
  ///
  /// In pt, this message translates to:
  /// **'Orar o dia, não o censo do medo.'**
  String get entryMissionDorAnsia04Objective;

  /// No description provided for @entryMissionDorAnsia04Title.
  ///
  /// In pt, this message translates to:
  /// **'Pai nosso'**
  String get entryMissionDorAnsia04Title;

  /// No description provided for @entryMissionDorAnsia05CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'A herança está guardada'**
  String get entryMissionDorAnsia05CentralInsight;

  /// No description provided for @entryMissionDorAnsia05HookNote.
  ///
  /// In pt, this message translates to:
  /// **'A esperança não nega o sofrimento. Ela o ancora na ressurreição. Continue no Sermão do Monte.'**
  String get entryMissionDorAnsia05HookNote;

  /// No description provided for @entryMissionDorAnsia05Intro.
  ///
  /// In pt, this message translates to:
  /// **'Pedro ancora sofredores numa herança guardada — depois, o cânon.'**
  String get entryMissionDorAnsia05Intro;

  /// No description provided for @entryMissionDorAnsia05Objective.
  ///
  /// In pt, this message translates to:
  /// **'Sair da trilha de dor para o currículo: Sermão do Monte.'**
  String get entryMissionDorAnsia05Objective;

  /// No description provided for @entryMissionDorAnsia05Title.
  ///
  /// In pt, this message translates to:
  /// **'Esperança viva'**
  String get entryMissionDorAnsia05Title;

  /// No description provided for @entryMissionEntradaBiblia01CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'A história começa em Deus'**
  String get entryMissionEntradaBiblia01CentralInsight;

  /// No description provided for @entryMissionEntradaBiblia01HookNote.
  ///
  /// In pt, this message translates to:
  /// **'Toda a Bíblia parte daqui: um só Deus, um mundo feito por ele.'**
  String get entryMissionEntradaBiblia01HookNote;

  /// No description provided for @entryMissionEntradaBiblia01Intro.
  ///
  /// In pt, this message translates to:
  /// **'A história começa com Deus fazendo um mundo bom.'**
  String get entryMissionEntradaBiblia01Intro;

  /// No description provided for @entryMissionEntradaBiblia01Objective.
  ///
  /// In pt, this message translates to:
  /// **'Ver a criação como o ponto de partida de toda a Bíblia.'**
  String get entryMissionEntradaBiblia01Objective;

  /// No description provided for @entryMissionEntradaBiblia01Title.
  ///
  /// In pt, this message translates to:
  /// **'Criação'**
  String get entryMissionEntradaBiblia01Title;

  /// No description provided for @entryMissionEntradaBiblia02CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'A ruptura começa na desconfiança'**
  String get entryMissionEntradaBiblia02CentralInsight;

  /// No description provided for @entryMissionEntradaBiblia02HookNote.
  ///
  /// In pt, this message translates to:
  /// **'O problema da Bíblia começa com desconfiar da palavra de Deus.'**
  String get entryMissionEntradaBiblia02HookNote;

  /// No description provided for @entryMissionEntradaBiblia02Intro.
  ///
  /// In pt, this message translates to:
  /// **'Uma pergunta da serpente, e tudo se quebra.'**
  String get entryMissionEntradaBiblia02Intro;

  /// No description provided for @entryMissionEntradaBiblia02Objective.
  ///
  /// In pt, this message translates to:
  /// **'Entender a queda como o problema que o resto da Bíblia resolve.'**
  String get entryMissionEntradaBiblia02Objective;

  /// No description provided for @entryMissionEntradaBiblia02Title.
  ///
  /// In pt, this message translates to:
  /// **'Queda'**
  String get entryMissionEntradaBiblia02Title;

  /// No description provided for @entryMissionEntradaBiblia03CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'Deus responde com uma promessa'**
  String get entryMissionEntradaBiblia03CentralInsight;

  /// No description provided for @entryMissionEntradaBiblia03HookNote.
  ///
  /// In pt, this message translates to:
  /// **'Depois da queda, Deus não desiste: começa a resposta por uma família.'**
  String get entryMissionEntradaBiblia03HookNote;

  /// No description provided for @entryMissionEntradaBiblia03Intro.
  ///
  /// In pt, this message translates to:
  /// **'Deus chama um homem para abençoar todas as famílias.'**
  String get entryMissionEntradaBiblia03Intro;

  /// No description provided for @entryMissionEntradaBiblia03Objective.
  ///
  /// In pt, this message translates to:
  /// **'Ver em Abraão o começo do plano de Deus para todos os povos.'**
  String get entryMissionEntradaBiblia03Objective;

  /// No description provided for @entryMissionEntradaBiblia03Title.
  ///
  /// In pt, this message translates to:
  /// **'Promessa'**
  String get entryMissionEntradaBiblia03Title;

  /// No description provided for @entryMissionEntradaBiblia04CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'A salvação vem do Senhor'**
  String get entryMissionEntradaBiblia04CentralInsight;

  /// No description provided for @entryMissionEntradaBiblia04HookNote.
  ///
  /// In pt, this message translates to:
  /// **'O êxodo vira o molde da salvação na Bíblia: Deus liberta quem não pode se salvar.'**
  String get entryMissionEntradaBiblia04HookNote;

  /// No description provided for @entryMissionEntradaBiblia04Intro.
  ///
  /// In pt, this message translates to:
  /// **'Entre o exército e o mar, Deus abre um caminho.'**
  String get entryMissionEntradaBiblia04Intro;

  /// No description provided for @entryMissionEntradaBiblia04Objective.
  ///
  /// In pt, this message translates to:
  /// **'Entender o êxodo como o retrato da salvação que a Bíblia repete.'**
  String get entryMissionEntradaBiblia04Objective;

  /// No description provided for @entryMissionEntradaBiblia04Title.
  ///
  /// In pt, this message translates to:
  /// **'Libertação'**
  String get entryMissionEntradaBiblia04Title;

  /// No description provided for @entryMissionEntradaBiblia05CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'Alguém leva a culpa no nosso lugar'**
  String get entryMissionEntradaBiblia05CentralInsight;

  /// No description provided for @entryMissionEntradaBiblia05HookNote.
  ///
  /// In pt, this message translates to:
  /// **'Séculos antes de Jesus, Isaías descreve um Servo que leva a culpa do povo.'**
  String get entryMissionEntradaBiblia05HookNote;

  /// No description provided for @entryMissionEntradaBiblia05Intro.
  ///
  /// In pt, this message translates to:
  /// **'Um profeta vê alguém ferido no lugar dos outros.'**
  String get entryMissionEntradaBiblia05Intro;

  /// No description provided for @entryMissionEntradaBiblia05Objective.
  ///
  /// In pt, this message translates to:
  /// **'Ver como os profetas apontam para um Salvador que sofre.'**
  String get entryMissionEntradaBiblia05Objective;

  /// No description provided for @entryMissionEntradaBiblia05Title.
  ///
  /// In pt, this message translates to:
  /// **'O Servo'**
  String get entryMissionEntradaBiblia05Title;

  /// No description provided for @entryMissionEntradaBiblia06CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'A morte não tem a última palavra'**
  String get entryMissionEntradaBiblia06CentralInsight;

  /// No description provided for @entryMissionEntradaBiblia06HookNote.
  ///
  /// In pt, this message translates to:
  /// **'Tudo o que veio antes converge aqui: Jesus vence a morte que entrou na queda.'**
  String get entryMissionEntradaBiblia06HookNote;

  /// No description provided for @entryMissionEntradaBiblia06Intro.
  ///
  /// In pt, this message translates to:
  /// **'O túmulo está vazio. A história vira.'**
  String get entryMissionEntradaBiblia06Intro;

  /// No description provided for @entryMissionEntradaBiblia06Objective.
  ///
  /// In pt, this message translates to:
  /// **'Entender a ressurreição como o centro da história bíblica.'**
  String get entryMissionEntradaBiblia06Objective;

  /// No description provided for @entryMissionEntradaBiblia06Title.
  ///
  /// In pt, this message translates to:
  /// **'Ressurreição'**
  String get entryMissionEntradaBiblia06Title;

  /// No description provided for @entryMissionEntradaBiblia07CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'Deus faz novas todas as coisas'**
  String get entryMissionEntradaBiblia07CentralInsight;

  /// No description provided for @entryMissionEntradaBiblia07HookNote.
  ///
  /// In pt, this message translates to:
  /// **'A Bíblia abre com um jardim e fecha com uma cidade. Deus refaz o que a queda quebrou.'**
  String get entryMissionEntradaBiblia07HookNote;

  /// No description provided for @entryMissionEntradaBiblia07Intro.
  ///
  /// In pt, this message translates to:
  /// **'A história termina onde começou: Deus com o seu povo.'**
  String get entryMissionEntradaBiblia07Intro;

  /// No description provided for @entryMissionEntradaBiblia07Objective.
  ///
  /// In pt, this message translates to:
  /// **'Ver o fim da Bíblia como a restauração do começo.'**
  String get entryMissionEntradaBiblia07Objective;

  /// No description provided for @entryMissionEntradaBiblia07Title.
  ///
  /// In pt, this message translates to:
  /// **'Nova criação'**
  String get entryMissionEntradaBiblia07Title;

  /// No description provided for @entryMissionEntradaDeus01CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'Deus vem antes de tudo'**
  String get entryMissionEntradaDeus01CentralInsight;

  /// No description provided for @entryMissionEntradaDeus01HookNote.
  ///
  /// In pt, this message translates to:
  /// **'A primeira frase da Bíblia não fala de nós: fala de Deus, que cria.'**
  String get entryMissionEntradaDeus01HookNote;

  /// No description provided for @entryMissionEntradaDeus01Intro.
  ///
  /// In pt, this message translates to:
  /// **'Antes de tudo, Deus. A Bíblia começa por quem ele é.'**
  String get entryMissionEntradaDeus01Intro;

  /// No description provided for @entryMissionEntradaDeus01Objective.
  ///
  /// In pt, this message translates to:
  /// **'Ver que conhecer a Deus começa por ele, não por nós.'**
  String get entryMissionEntradaDeus01Objective;

  /// No description provided for @entryMissionEntradaDeus01Title.
  ///
  /// In pt, this message translates to:
  /// **'No princípio, Deus'**
  String get entryMissionEntradaDeus01Title;

  /// No description provided for @entryMissionEntradaDeus02CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'Deus se dá a conhecer pelo nome'**
  String get entryMissionEntradaDeus02CentralInsight;

  /// No description provided for @entryMissionEntradaDeus02HookNote.
  ///
  /// In pt, this message translates to:
  /// **'Moisés pergunta quem o envia. Deus responde com um nome que não depende de ninguém.'**
  String get entryMissionEntradaDeus02HookNote;

  /// No description provided for @entryMissionEntradaDeus02Intro.
  ///
  /// In pt, this message translates to:
  /// **'Na sarça, Deus diz o seu nome a um fugitivo.'**
  String get entryMissionEntradaDeus02Intro;

  /// No description provided for @entryMissionEntradaDeus02Objective.
  ///
  /// In pt, this message translates to:
  /// **'Entender o que o nome EU SOU revela sobre Deus.'**
  String get entryMissionEntradaDeus02Objective;

  /// No description provided for @entryMissionEntradaDeus02Title.
  ///
  /// In pt, this message translates to:
  /// **'EU SOU'**
  String get entryMissionEntradaDeus02Title;

  /// No description provided for @entryMissionEntradaDeus03CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'Deus é santo'**
  String get entryMissionEntradaDeus03CentralInsight;

  /// No description provided for @entryMissionEntradaDeus03HookNote.
  ///
  /// In pt, this message translates to:
  /// **'Deus não é uma versão maior de nós. A santidade é o que o separa de tudo.'**
  String get entryMissionEntradaDeus03HookNote;

  /// No description provided for @entryMissionEntradaDeus03Intro.
  ///
  /// In pt, this message translates to:
  /// **'Isaías vê o Senhor no trono, e o templo treme.'**
  String get entryMissionEntradaDeus03Intro;

  /// No description provided for @entryMissionEntradaDeus03Objective.
  ///
  /// In pt, this message translates to:
  /// **'Ver por que a santidade de Deus muda quem se aproxima dele.'**
  String get entryMissionEntradaDeus03Objective;

  /// No description provided for @entryMissionEntradaDeus03Title.
  ///
  /// In pt, this message translates to:
  /// **'Santo, santo, santo'**
  String get entryMissionEntradaDeus03Title;

  /// No description provided for @entryMissionEntradaDeus04CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'O santo cuida de perto'**
  String get entryMissionEntradaDeus04CentralInsight;

  /// No description provided for @entryMissionEntradaDeus04HookNote.
  ///
  /// In pt, this message translates to:
  /// **'Davi chama o Deus do trono de pastor. O santo não fica longe.'**
  String get entryMissionEntradaDeus04HookNote;

  /// No description provided for @entryMissionEntradaDeus04Intro.
  ///
  /// In pt, this message translates to:
  /// **'O Deus santo também cuida de perto.'**
  String get entryMissionEntradaDeus04Intro;

  /// No description provided for @entryMissionEntradaDeus04Objective.
  ///
  /// In pt, this message translates to:
  /// **'Ligar a santidade de Deus ao cuidado dele no dia a dia.'**
  String get entryMissionEntradaDeus04Objective;

  /// No description provided for @entryMissionEntradaDeus04Title.
  ///
  /// In pt, this message translates to:
  /// **'O Senhor é o meu pastor'**
  String get entryMissionEntradaDeus04Title;

  /// No description provided for @entryMissionEntradaDeus05CentralInsight.
  ///
  /// In pt, this message translates to:
  /// **'Em Jesus, Deus se aproximou'**
  String get entryMissionEntradaDeus05CentralInsight;

  /// No description provided for @entryMissionEntradaDeus05HookNote.
  ///
  /// In pt, this message translates to:
  /// **'João começa como Gênesis: “No princípio”. Agora o Criador vem morar entre nós.'**
  String get entryMissionEntradaDeus05HookNote;

  /// No description provided for @entryMissionEntradaDeus05Intro.
  ///
  /// In pt, this message translates to:
  /// **'Em Jesus, Deus chega mais perto do que nunca.'**
  String get entryMissionEntradaDeus05Intro;

  /// No description provided for @entryMissionEntradaDeus05Objective.
  ///
  /// In pt, this message translates to:
  /// **'Ver em Jesus a forma mais clara de conhecer a Deus.'**
  String get entryMissionEntradaDeus05Objective;

  /// No description provided for @entryMissionEntradaDeus05Title.
  ///
  /// In pt, this message translates to:
  /// **'O Verbo se fez carne'**
  String get entryMissionEntradaDeus05Title;

  /// No description provided for @entryTrailAnsiedadeDescription.
  ///
  /// In pt, this message translates to:
  /// **'Cinco cenas para lançar o amanhã no Pai — e seguir no cânon.'**
  String get entryTrailAnsiedadeDescription;

  /// No description provided for @entryTrailAnsiedadeModuleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lançar a ansiedade'**
  String get entryTrailAnsiedadeModuleTitle;

  /// No description provided for @entryTrailAnsiedadeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ansiedade'**
  String get entryTrailAnsiedadeTitle;

  /// No description provided for @entryTrailConhecerADeusDescription.
  ///
  /// In pt, this message translates to:
  /// **'Cinco cenas do Criador ao Verbo feito carne — e seguir nos Evangelhos.'**
  String get entryTrailConhecerADeusDescription;

  /// No description provided for @entryTrailConhecerADeusModuleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Deus se aproxima'**
  String get entryTrailConhecerADeusModuleTitle;

  /// No description provided for @entryTrailConhecerADeusTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer a Deus'**
  String get entryTrailConhecerADeusTitle;

  /// No description provided for @entryTrailEntenderABibliaDescription.
  ///
  /// In pt, this message translates to:
  /// **'Sete cenas da criação à nova criação — e de volta a Gênesis 1–11.'**
  String get entryTrailEntenderABibliaDescription;

  /// No description provided for @entryTrailEntenderABibliaModuleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Uma só história'**
  String get entryTrailEntenderABibliaModuleTitle;

  /// No description provided for @entryTrailEntenderABibliaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entender a Bíblia'**
  String get entryTrailEntenderABibliaTitle;

  /// No description provided for @eraChurchBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Atos, epístolas e a consumação'**
  String get eraChurchBlurb;

  /// No description provided for @eraChurchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Igreja e cartas'**
  String get eraChurchTitle;

  /// No description provided for @eraConquestBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Terra prometida e ciclo dos juízes'**
  String get eraConquestBlurb;

  /// No description provided for @eraConquestTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conquista e juízes'**
  String get eraConquestTitle;

  /// No description provided for @eraDividedBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Israel, Judá e a voz dos profetas'**
  String get eraDividedBlurb;

  /// No description provided for @eraDividedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Reinos e profetas'**
  String get eraDividedTitle;

  /// No description provided for @eraExileBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Babilônia e a esperança do retorno'**
  String get eraExileBlurb;

  /// No description provided for @eraExileTitle.
  ///
  /// In pt, this message translates to:
  /// **'Exílio'**
  String get eraExileTitle;

  /// No description provided for @eraExodusBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Saída do Egito, Sinai e o deserto'**
  String get eraExodusBlurb;

  /// No description provided for @eraExodusTitle.
  ///
  /// In pt, this message translates to:
  /// **'Êxodo e Lei'**
  String get eraExodusTitle;

  /// No description provided for @eraGospelsBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Os quatro Evangelhos'**
  String get eraGospelsBlurb;

  /// No description provided for @eraGospelsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vida de Jesus'**
  String get eraGospelsTitle;

  /// No description provided for @eraOriginsBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Criação, Dilúvio e a família de Abraão'**
  String get eraOriginsBlurb;

  /// No description provided for @eraOriginsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Origens e patriarcas'**
  String get eraOriginsTitle;

  /// No description provided for @eraReturnBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Templo, muros e o último dos profetas'**
  String get eraReturnBlurb;

  /// No description provided for @eraReturnTitle.
  ///
  /// In pt, this message translates to:
  /// **'Retorno e restauração'**
  String get eraReturnTitle;

  /// No description provided for @eraUnitedBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Saul, Davi e Salomão'**
  String get eraUnitedBlurb;

  /// No description provided for @eraUnitedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Monarquia unida'**
  String get eraUnitedTitle;

  /// No description provided for @exerciseBridgeContextCue.
  ///
  /// In pt, this message translates to:
  /// **'Diante disso, o que {ref} mostra?'**
  String exerciseBridgeContextCue(String ref);

  /// No description provided for @exerciseBridgeLink.
  ///
  /// In pt, this message translates to:
  /// **'O que liga os dois'**
  String get exerciseBridgeLink;

  /// No description provided for @exerciseCheck.
  ///
  /// In pt, this message translates to:
  /// **'Verificar'**
  String get exerciseCheck;

  /// No description provided for @exerciseCueMatch.
  ///
  /// In pt, this message translates to:
  /// **'Ligue cada par.'**
  String get exerciseCueMatch;

  /// No description provided for @exerciseCueOrder.
  ///
  /// In pt, this message translates to:
  /// **'Monte a sequência.'**
  String get exerciseCueOrder;

  /// No description provided for @exerciseCueTap.
  ///
  /// In pt, this message translates to:
  /// **'Toque o trecho que responde.'**
  String get exerciseCueTap;

  /// No description provided for @exerciseFalse.
  ///
  /// In pt, this message translates to:
  /// **'Falso'**
  String get exerciseFalse;

  /// No description provided for @exerciseHint.
  ///
  /// In pt, this message translates to:
  /// **'Dica'**
  String get exerciseHint;

  /// No description provided for @exerciseHintShowHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver a dica'**
  String get exerciseHintShowHint;

  /// No description provided for @exerciseHintShowQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver a pergunta'**
  String get exerciseHintShowQuestion;

  /// No description provided for @exerciseLabelBridge.
  ///
  /// In pt, this message translates to:
  /// **'Ponte'**
  String get exerciseLabelBridge;

  /// No description provided for @exerciseLabelClaim.
  ///
  /// In pt, this message translates to:
  /// **'Afirmação'**
  String get exerciseLabelClaim;

  /// No description provided for @exerciseLabelPairs.
  ///
  /// In pt, this message translates to:
  /// **'Pares'**
  String get exerciseLabelPairs;

  /// No description provided for @exerciseLabelQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta'**
  String get exerciseLabelQuestion;

  /// Ordem dos fatos (não é a sequência de dias)
  ///
  /// In pt, this message translates to:
  /// **'Sequência'**
  String get exerciseLabelSequence;

  /// No description provided for @exerciseLabelWord.
  ///
  /// In pt, this message translates to:
  /// **'Palavra'**
  String get exerciseLabelWord;

  /// Passo 2 do gesto de parear
  ///
  /// In pt, this message translates to:
  /// **'Pareie'**
  String get exerciseMatchPair;

  /// Passo 1 do gesto de parear
  ///
  /// In pt, this message translates to:
  /// **'Escolha'**
  String get exerciseMatchPick;

  /// No description provided for @exerciseNoteLabel.
  ///
  /// In pt, this message translates to:
  /// **'Contexto'**
  String get exerciseNoteLabel;

  /// Ligar pares (selos): instrução no balão do Anan
  ///
  /// In pt, this message translates to:
  /// **'Carimbe cada nome na frase certa'**
  String get exercisePairsCue;

  /// Ligar pares: dica embaixo dos itens
  ///
  /// In pt, this message translates to:
  /// **'Toque num par para desfazer'**
  String get exercisePairsUndo;

  /// No description provided for @exerciseTitleChoose.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a resposta'**
  String get exerciseTitleChoose;

  /// No description provided for @exerciseTitleComplete.
  ///
  /// In pt, this message translates to:
  /// **'Complete o versículo'**
  String get exerciseTitleComplete;

  /// No description provided for @exerciseTitleConnect.
  ///
  /// In pt, this message translates to:
  /// **'Conecte os trechos'**
  String get exerciseTitleConnect;

  /// No description provided for @exerciseTitleOrder.
  ///
  /// In pt, this message translates to:
  /// **'Ordene os fatos'**
  String get exerciseTitleOrder;

  /// No description provided for @exerciseTitleTap.
  ///
  /// In pt, this message translates to:
  /// **'Toque a palavra'**
  String get exerciseTitleTap;

  /// No description provided for @exerciseTitleTrueFalse.
  ///
  /// In pt, this message translates to:
  /// **'Julgue o versículo'**
  String get exerciseTitleTrueFalse;

  /// No description provided for @exerciseTrue.
  ///
  /// In pt, this message translates to:
  /// **'Verdadeiro'**
  String get exerciseTrue;

  /// Tipo de pergunta (não o modo)
  ///
  /// In pt, this message translates to:
  /// **'Interpretação'**
  String get exerciseTypeBestInterpretation;

  /// Gesto (imperativo)
  ///
  /// In pt, this message translates to:
  /// **'Escolha'**
  String get exerciseTypeChoice;

  /// No description provided for @exerciseTypeClassify.
  ///
  /// In pt, this message translates to:
  /// **'Classifique'**
  String get exerciseTypeClassify;

  /// Gesto (imperativo)
  ///
  /// In pt, this message translates to:
  /// **'Complete'**
  String get exerciseTypeComplete;

  /// Gesto (imperativo)
  ///
  /// In pt, this message translates to:
  /// **'Conecte'**
  String get exerciseTypeConnect;

  /// No description provided for @exerciseTypeExplain.
  ///
  /// In pt, this message translates to:
  /// **'Explique'**
  String get exerciseTypeExplain;

  /// No description provided for @exerciseTypeFindInText.
  ///
  /// In pt, this message translates to:
  /// **'No texto'**
  String get exerciseTypeFindInText;

  /// No description provided for @exerciseTypeInsight.
  ///
  /// In pt, this message translates to:
  /// **'Insight'**
  String get exerciseTypeInsight;

  /// No description provided for @exerciseTypeMatch.
  ///
  /// In pt, this message translates to:
  /// **'Emparelhe'**
  String get exerciseTypeMatch;

  /// Gesto (imperativo)
  ///
  /// In pt, this message translates to:
  /// **'Ordene'**
  String get exerciseTypeOrder;

  /// No description provided for @exerciseTypeReview.
  ///
  /// In pt, this message translates to:
  /// **'Revisão'**
  String get exerciseTypeReview;

  /// Gesto (imperativo)
  ///
  /// In pt, this message translates to:
  /// **'Toque'**
  String get exerciseTypeTap;

  /// No description provided for @exerciseTypeTextSupported.
  ///
  /// In pt, this message translates to:
  /// **'O texto diz'**
  String get exerciseTypeTextSupported;

  /// No description provided for @exerciseTypeTrueFalse.
  ///
  /// In pt, this message translates to:
  /// **'Verdadeiro / Falso'**
  String get exerciseTypeTrueFalse;

  /// No description provided for @exerciseVerbAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Responda'**
  String get exerciseVerbAnswer;

  /// No description provided for @exerciseVerbJudge.
  ///
  /// In pt, this message translates to:
  /// **'Julgue'**
  String get exerciseVerbJudge;

  /// Ponte de palavras, Interpretação: passo 2 depois de ligar
  ///
  /// In pt, this message translates to:
  /// **'O que essa ponte mostra?'**
  String get exerciseWordBridgeAsk;

  /// Ponte de palavras: convite na tábua vazia
  ///
  /// In pt, this message translates to:
  /// **'Toque uma palavra em cada texto'**
  String get exerciseWordBridgeCue;

  /// No description provided for @exerciseZoomLarger.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar letra'**
  String get exerciseZoomLarger;

  /// No description provided for @exerciseZoomSmaller.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir letra'**
  String get exerciseZoomSmaller;

  /// No description provided for @exerciseZoomStage.
  ///
  /// In pt, this message translates to:
  /// **'Ampliar texto'**
  String get exerciseZoomStage;

  /// No description provided for @explainAnswerLabel.
  ///
  /// In pt, this message translates to:
  /// **'Resposta certa'**
  String get explainAnswerLabel;

  /// No description provided for @explainErrorsEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'Quando você errar uma pergunta, ela aparece aqui com a resposta certa e o porquê.'**
  String get explainErrorsEmptyBody;

  /// No description provided for @explainErrorsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum erro guardado'**
  String get explainErrorsEmptyTitle;

  /// No description provided for @explainErrorsEntry.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 erro guardado, com a explicação} other{{count} erros guardados, com as explicações}}'**
  String explainErrorsEntry(int count);

  /// No description provided for @explainErrorsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Erros explicados'**
  String get explainErrorsTitle;

  /// No description provided for @explainYourAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Sua resposta: {text}'**
  String explainYourAnswer(String text);

  /// No description provided for @exploreSoonBody.
  ///
  /// In pt, this message translates to:
  /// **'Pessoas e lugares já estão no Atlas. Agora vêm a linha do tempo e os mapas. Marque o que você mais quer usar: isso decide o que vem primeiro.'**
  String get exploreSoonBody;

  /// No description provided for @exploreSoonItemAtlas.
  ///
  /// In pt, this message translates to:
  /// **'Mapas e lugares: cidades, viagens e onde cada cena aconteceu'**
  String get exploreSoonItemAtlas;

  /// No description provided for @exploreSoonItemTimeline.
  ///
  /// In pt, this message translates to:
  /// **'Linha do tempo: reis, profetas e impérios lado a lado'**
  String get exploreSoonItemTimeline;

  /// No description provided for @exploreSoonJoined.
  ///
  /// In pt, this message translates to:
  /// **'Combinado! Avisaremos você quando abrir.'**
  String get exploreSoonJoined;

  /// No description provided for @exploreSoonMeanwhile.
  ///
  /// In pt, this message translates to:
  /// **'Enquanto isso, na Bíblia, toque num versículo e veja quem e onde ele cita, ou abra o Atlas para buscar um nome.'**
  String get exploreSoonMeanwhile;

  /// No description provided for @exploreSoonPickHeader.
  ///
  /// In pt, this message translates to:
  /// **'O que você quer usar?'**
  String get exploreSoonPickHeader;

  /// No description provided for @exploreSoonTitle.
  ///
  /// In pt, this message translates to:
  /// **'Linha do tempo e mapas estão chegando'**
  String get exploreSoonTitle;

  /// No description provided for @familyAllWalkedToday.
  ///
  /// In pt, this message translates to:
  /// **'A casa inteira caminhou hoje!'**
  String get familyAllWalkedToday;

  /// No description provided for @familyAlreadyIn.
  ///
  /// In pt, this message translates to:
  /// **'Você já está neste plano.'**
  String get familyAlreadyIn;

  /// No description provided for @familyEmptySeat.
  ///
  /// In pt, this message translates to:
  /// **'Vaga livre'**
  String get familyEmptySeat;

  /// No description provided for @familyErrorFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu certo agora. Tente de novo.'**
  String get familyErrorFailed;

  /// No description provided for @familyErrorFull.
  ///
  /// In pt, this message translates to:
  /// **'As vagas deste plano já foram usadas.'**
  String get familyErrorFull;

  /// No description provided for @familyErrorHasPlus.
  ///
  /// In pt, this message translates to:
  /// **'Você já assina o Peregrino+. Cancele a sua assinatura na loja antes de entrar, para não pagar duas vezes.'**
  String get familyErrorHasPlus;

  /// No description provided for @familyErrorInactive.
  ///
  /// In pt, this message translates to:
  /// **'Este plano da família está pausado.'**
  String get familyErrorInactive;

  /// No description provided for @familyErrorInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Este convite não vale mais. Peça um link novo.'**
  String get familyErrorInvalid;

  /// No description provided for @familyErrorNeedsAccount.
  ///
  /// In pt, this message translates to:
  /// **'Entre na sua conta para aceitar o convite. Ele espera por você.'**
  String get familyErrorNeedsAccount;

  /// No description provided for @familyErrorOther.
  ///
  /// In pt, this message translates to:
  /// **'Você já está em outro plano de família. Saia dele no Perfil antes.'**
  String get familyErrorOther;

  /// No description provided for @familyErrorOwn.
  ///
  /// In pt, this message translates to:
  /// **'Este é o seu próprio plano.'**
  String get familyErrorOwn;

  /// No description provided for @familyInvite.
  ///
  /// In pt, this message translates to:
  /// **'Convidar pelo link'**
  String get familyInvite;

  /// Share text sent from the user's own phone: first person, Bible gotcha hook first, no sender name.
  ///
  /// In pt, this message translates to:
  /// **'Sem pesquisar: quem era o irmão mais velho, Moisés ou Arão?\n\nSe disse Moisés… errou. Arão era 3 anos mais velho. 😏 (Êxodo 7:7)\n\nColoquei você no meu plano família do Stway 🎁 Todas as trilhas liberadas, sem você pagar nada.\n\nToca aqui pra entrar: {link}'**
  String familyInviteMessage(String link);

  /// No description provided for @familyInviteShort.
  ///
  /// In pt, this message translates to:
  /// **'Convidar'**
  String get familyInviteShort;

  /// No description provided for @familyJoinBody.
  ///
  /// In pt, this message translates to:
  /// **'{name} chamou você para o plano da família. Você ganha o Peregrino+ enquanto o plano estiver ativo, com a sua conta e o seu caminho.'**
  String familyJoinBody(String name);

  /// No description provided for @familyJoinCta.
  ///
  /// In pt, this message translates to:
  /// **'Entrar no plano'**
  String get familyJoinCta;

  /// No description provided for @familyJoinDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronto! Você está na família de {name}.'**
  String familyJoinDone(String name);

  /// No description provided for @familyJoinTitle.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+ da família'**
  String get familyJoinTitle;

  /// No description provided for @familyLeave.
  ///
  /// In pt, this message translates to:
  /// **'Sair do plano'**
  String get familyLeave;

  /// No description provided for @familyLeaveConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Sair do plano da família? Você perde o Peregrino+ que vem dele.'**
  String get familyLeaveConfirm;

  /// No description provided for @familyLeft.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu do plano da família.'**
  String get familyLeft;

  /// No description provided for @familyManage.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar'**
  String get familyManage;

  /// No description provided for @familyManageDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronto'**
  String get familyManageDone;

  /// No description provided for @familyMemberYou.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get familyMemberYou;

  /// No description provided for @familyMissingToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje ainda falta: {names}'**
  String familyMissingToday(String names);

  /// No description provided for @familyNewLink.
  ///
  /// In pt, this message translates to:
  /// **'Gerar link novo'**
  String get familyNewLink;

  /// No description provided for @familyNewLinkDone.
  ///
  /// In pt, this message translates to:
  /// **'Link novo pronto. O anterior parou de funcionar.'**
  String get familyNewLinkDone;

  /// No description provided for @familyNoStreak.
  ///
  /// In pt, this message translates to:
  /// **'Sem sequência agora'**
  String get familyNoStreak;

  /// No description provided for @familyOwnerNamed.
  ///
  /// In pt, this message translates to:
  /// **'{name} · titular'**
  String familyOwnerNamed(String name);

  /// No description provided for @familyOwnerYou.
  ///
  /// In pt, this message translates to:
  /// **'Você · titular'**
  String get familyOwnerYou;

  /// No description provided for @familyPaused.
  ///
  /// In pt, this message translates to:
  /// **'Plano pausado: a assinatura de quem paga não está ativa. Quando ela voltar, todos recebem o Peregrino+ de novo.'**
  String get familyPaused;

  /// No description provided for @familyPlanOf.
  ///
  /// In pt, this message translates to:
  /// **'Família de {name}'**
  String familyPlanOf(String name);

  /// No description provided for @familyPreparing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando o seu plano. Leva alguns segundos depois da compra.'**
  String get familyPreparing;

  /// No description provided for @familyRemove.
  ///
  /// In pt, this message translates to:
  /// **'Tirar do plano'**
  String get familyRemove;

  /// No description provided for @familyRemoveConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Tirar {name} do plano? A pessoa perde o Peregrino+ da família na hora e a vaga fica livre.'**
  String familyRemoveConfirm(String name);

  /// No description provided for @familyRemoved.
  ///
  /// In pt, this message translates to:
  /// **'{name} saiu do plano.'**
  String familyRemoved(String name);

  /// No description provided for @familySeatsLeft.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Todas as vagas estão em uso} =1{1 vaga livre} other{{count} vagas livres}}'**
  String familySeatsLeft(int count);

  /// No description provided for @familySomeone.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino'**
  String get familySomeone;

  /// No description provided for @familyStatToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get familyStatToday;

  /// No description provided for @familyStatTogether.
  ///
  /// In pt, this message translates to:
  /// **'Dias juntos'**
  String get familyStatTogether;

  /// No description provided for @familyStatWalks.
  ///
  /// In pt, this message translates to:
  /// **'Caminhadas'**
  String get familyStatWalks;

  /// No description provided for @familyStreak.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia seguido} other{{count} dias seguidos}}'**
  String familyStreak(int count);

  /// No description provided for @familyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Minha família'**
  String get familyTitle;

  /// No description provided for @familyTogetherHint.
  ///
  /// In pt, this message translates to:
  /// **'Quando todos caminharem no mesmo dia, a coluna acende em dourado.'**
  String get familyTogetherHint;

  /// No description provided for @familyWalkPrivate.
  ///
  /// In pt, this message translates to:
  /// **'Semana guardada'**
  String get familyWalkPrivate;

  /// No description provided for @feedbackAlmost.
  ///
  /// In pt, this message translates to:
  /// **'Quase'**
  String get feedbackAlmost;

  /// No description provided for @feedbackAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Resposta'**
  String get feedbackAnswer;

  /// No description provided for @feedbackAutoAdvance.
  ///
  /// In pt, this message translates to:
  /// **'Avançar sozinho'**
  String get feedbackAutoAdvance;

  /// No description provided for @feedbackCheer1.
  ///
  /// In pt, this message translates to:
  /// **'Isso.'**
  String get feedbackCheer1;

  /// No description provided for @feedbackCheer2.
  ///
  /// In pt, this message translates to:
  /// **'Acertou.'**
  String get feedbackCheer2;

  /// No description provided for @feedbackCheer3.
  ///
  /// In pt, this message translates to:
  /// **'Muito bem.'**
  String get feedbackCheer3;

  /// No description provided for @feedbackCheer4.
  ///
  /// In pt, this message translates to:
  /// **'Certo.'**
  String get feedbackCheer4;

  /// No description provided for @feedbackCorrect.
  ///
  /// In pt, this message translates to:
  /// **'Acertou'**
  String get feedbackCorrect;

  /// Palavra certa, não a escolhida
  ///
  /// In pt, this message translates to:
  /// **'{expected}, não {got}'**
  String feedbackCorrection(String expected, String got);

  /// No description provided for @feedbackEndPartial.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar com passos parciais'**
  String get feedbackEndPartial;

  /// No description provided for @feedbackFollow.
  ///
  /// In pt, this message translates to:
  /// **'Seguir.'**
  String get feedbackFollow;

  /// No description provided for @feedbackNotYet.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não'**
  String get feedbackNotYet;

  /// No description provided for @feedbackOutOfLamps.
  ///
  /// In pt, this message translates to:
  /// **'Sem lâmpadas'**
  String get feedbackOutOfLamps;

  /// No description provided for @feedbackReadPassage.
  ///
  /// In pt, this message translates to:
  /// **'Ler o texto da cena'**
  String get feedbackReadPassage;

  /// No description provided for @feedbackReportLabel.
  ///
  /// In pt, this message translates to:
  /// **'Reportar'**
  String get feedbackReportLabel;

  /// No description provided for @feedbackReportSent.
  ///
  /// In pt, this message translates to:
  /// **'Relato enviado. Obrigado.'**
  String get feedbackReportSent;

  /// No description provided for @feedbackReportTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Relatar problema nesta pergunta'**
  String get feedbackReportTooltip;

  /// No description provided for @feedbackRequeueHint.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo ou deixe para o fim da cena.'**
  String get feedbackRequeueHint;

  /// No description provided for @feedbackRereadHint.
  ///
  /// In pt, this message translates to:
  /// **'Releia o texto e tente de novo.'**
  String get feedbackRereadHint;

  /// No description provided for @feedbackSeeRightWord.
  ///
  /// In pt, this message translates to:
  /// **'Veja a palavra certa'**
  String get feedbackSeeRightWord;

  /// No description provided for @feedbackSeeText.
  ///
  /// In pt, this message translates to:
  /// **'Veja no texto'**
  String get feedbackSeeText;

  /// No description provided for @feedbackSkipToEnd.
  ///
  /// In pt, this message translates to:
  /// **'Pular e tentar no fim'**
  String get feedbackSkipToEnd;

  /// No description provided for @feedbackTryAgain.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo.'**
  String get feedbackTryAgain;

  /// No description provided for @fornalhaAct2Line.
  ///
  /// In pt, this message translates to:
  /// **'{ref} · {count} perguntas, uma chance cada'**
  String fornalhaAct2Line(String ref, int count);

  /// No description provided for @fornalhaAct2LineNoRef.
  ///
  /// In pt, this message translates to:
  /// **'{count} perguntas, uma chance cada'**
  String fornalhaAct2LineNoRef(int count);

  /// No description provided for @fornalhaBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao início'**
  String get fornalhaBack;

  /// No description provided for @fornalhaBodyBack.
  ///
  /// In pt, this message translates to:
  /// **'Ontem seu multiplicador de domingo desceu para {heat}×. Acerte {goal} e ele volta a {next}×.'**
  String fornalhaBodyBack(int heat, int goal, int next);

  /// No description provided for @fornalhaBodyStart.
  ///
  /// In pt, this message translates to:
  /// **'Acerte {goal} das {total} e ganhe 1× de multiplicador de domingo.'**
  String fornalhaBodyStart(int goal, int total);

  /// No description provided for @fornalhaBodyUp.
  ///
  /// In pt, this message translates to:
  /// **'Seu multiplicador de domingo está em {heat}×. Acerte {goal} e ele sobe para {next}×.'**
  String fornalhaBodyUp(int heat, int goal, int next);

  /// No description provided for @fornalhaBonus.
  ///
  /// In pt, this message translates to:
  /// **'🔥 Pergunta de fogo: +{bonus} passos'**
  String fornalhaBonus(int bonus);

  /// No description provided for @fornalhaCardBody.
  ///
  /// In pt, this message translates to:
  /// **'Desafio universal'**
  String get fornalhaCardBody;

  /// No description provided for @fornalhaCardCta.
  ///
  /// In pt, this message translates to:
  /// **'Entre na Fornalha no STWAY'**
  String get fornalhaCardCta;

  /// No description provided for @fornalhaCardFirst.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém entrou ainda. Seja o primeiro.'**
  String get fornalhaCardFirst;

  /// No description provided for @fornalhaCardGoal.
  ///
  /// In pt, this message translates to:
  /// **'Acerte {goal}+'**
  String fornalhaCardGoal(int goal);

  /// No description provided for @fornalhaCardGoalDetail.
  ///
  /// In pt, this message translates to:
  /// **'Acende o dia e sobe seu multiplicador *(+1×)*.'**
  String get fornalhaCardGoalDetail;

  /// No description provided for @fornalhaCardKicker.
  ///
  /// In pt, this message translates to:
  /// **'Fornalha · uma chance por dia'**
  String get fornalhaCardKicker;

  /// No description provided for @fornalhaCardNext.
  ///
  /// In pt, this message translates to:
  /// **'A próxima acende em {time}'**
  String fornalhaCardNext(String time);

  /// No description provided for @fornalhaCardPlayers.
  ///
  /// In pt, this message translates to:
  /// **'{count} pessoas já entraram hoje'**
  String fornalhaCardPlayers(int count);

  /// No description provided for @fornalhaCardQuestions.
  ///
  /// In pt, this message translates to:
  /// **'{count} Perguntas'**
  String fornalhaCardQuestions(int count);

  /// No description provided for @fornalhaCardQuestionsDetail.
  ///
  /// In pt, this message translates to:
  /// **'*1 tentativa* em cada. Trecho diário igual para todos.'**
  String get fornalhaCardQuestionsDetail;

  /// No description provided for @fornalhaCardRewards.
  ///
  /// In pt, this message translates to:
  /// **'Prêmios'**
  String get fornalhaCardRewards;

  /// No description provided for @fornalhaCardRewardsDetail.
  ///
  /// In pt, this message translates to:
  /// **'*+{steps} passos* por acerto. Domingo vale *{fire}×*.'**
  String fornalhaCardRewardsDetail(int steps, int fire);

  /// No description provided for @fornalhaCardRewardsDetailHot.
  ///
  /// In pt, this message translates to:
  /// **'*+{steps} passos* por acerto. Hoje a pergunta de fogo vale *{fire}×*.'**
  String fornalhaCardRewardsDetailHot(int steps, int fire);

  /// No description provided for @fornalhaCardRule.
  ///
  /// In pt, this message translates to:
  /// **'7 dias de prova · {total} perguntas · 1 chance · fecha à meia-noite'**
  String fornalhaCardRule(int total);

  /// No description provided for @fornalhaCardTeaser.
  ///
  /// In pt, this message translates to:
  /// **'Hoje: {ref}. As mesmas perguntas para todo mundo.'**
  String fornalhaCardTeaser(String ref);

  /// No description provided for @fornalhaCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fornalha de hoje'**
  String get fornalhaCardTitle;

  /// No description provided for @fornalhaChallengeCta.
  ///
  /// In pt, this message translates to:
  /// **'Desafiar alguém'**
  String get fornalhaChallengeCta;

  /// No description provided for @fornalhaDayLine.
  ///
  /// In pt, this message translates to:
  /// **'{ref} · acerte 2 de 3'**
  String fornalhaDayLine(String ref);

  /// No description provided for @fornalhaDoneLit.
  ///
  /// In pt, this message translates to:
  /// **'Dia aceso'**
  String get fornalhaDoneLit;

  /// No description provided for @fornalhaDoneMarks.
  ///
  /// In pt, this message translates to:
  /// **'{score} de {total} acertos.'**
  String fornalhaDoneMarks(int score, int total);

  /// No description provided for @fornalhaDoneNext.
  ///
  /// In pt, this message translates to:
  /// **'A próxima fornalha abre em {time}'**
  String fornalhaDoneNext(String time);

  /// No description provided for @fornalhaDoneOut.
  ///
  /// In pt, this message translates to:
  /// **'Hoje não acendeu'**
  String get fornalhaDoneOut;

  /// No description provided for @fornalhaDoneSteps.
  ///
  /// In pt, this message translates to:
  /// **'+{steps} passos'**
  String fornalhaDoneSteps(int steps);

  /// No description provided for @fornalhaEshHello.
  ///
  /// In pt, this message translates to:
  /// **'Sou o Esh: em hebraico, fogo, como o fogo em que Deus iluminava o povo à noite. Aqui não tem lâmpada nem segunda chance.'**
  String get fornalhaEshHello;

  /// No description provided for @fornalhaFireAt.
  ///
  /// In pt, this message translates to:
  /// **'Com {next}×, a pergunta de fogo vale +{steps} passos.'**
  String fornalhaFireAt(int next, int steps);

  /// No description provided for @fornalhaFireEach.
  ///
  /// In pt, this message translates to:
  /// **'Cada multiplicador vale +{steps} passos na pergunta de fogo.'**
  String fornalhaFireEach(int steps);

  /// No description provided for @fornalhaFireHalf.
  ///
  /// In pt, this message translates to:
  /// **'Errou? Leva metade.'**
  String get fornalhaFireHalf;

  /// No description provided for @fornalhaFireKicker.
  ///
  /// In pt, this message translates to:
  /// **'PERGUNTA DE FOGO'**
  String get fornalhaFireKicker;

  /// No description provided for @fornalhaFireValue.
  ///
  /// In pt, this message translates to:
  /// **'Valendo {x}× · {steps} passos'**
  String fornalhaFireValue(int x, int steps);

  /// No description provided for @fornalhaFriendsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua gente na fornalha'**
  String get fornalhaFriendsTitle;

  /// No description provided for @fornalhaFriendsWaiting.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 pessoa da sua gente ainda não entrou hoje} other{{count} pessoas da sua gente ainda não entraram hoje}}'**
  String fornalhaFriendsWaiting(int count);

  /// No description provided for @fornalhaHeatHint.
  ///
  /// In pt, this message translates to:
  /// **'Acerte 2 de 3 para acender o dia.'**
  String get fornalhaHeatHint;

  /// No description provided for @fornalhaHoldEnter.
  ///
  /// In pt, this message translates to:
  /// **'Segure para entrar na fornalha'**
  String get fornalhaHoldEnter;

  /// No description provided for @fornalhaHotBody.
  ///
  /// In pt, this message translates to:
  /// **'Você chegou com {heat}×. São 6 perguntas a 20 passos; acerte 4 e suba mais 1×. Depois vem a pergunta de fogo: vale 20 × o seu multiplicador. Errou? Leva metade.'**
  String fornalhaHotBody(int heat);

  /// No description provided for @fornalhaHotKicker.
  ///
  /// In pt, this message translates to:
  /// **'Domingo · a fornalha mais quente'**
  String get fornalhaHotKicker;

  /// No description provided for @fornalhaHotSundays.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {total} domingos seguidos a 7×'**
  String fornalhaHotSundays(int count, int total);

  /// No description provided for @fornalhaHotTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fornalha de domingo'**
  String get fornalhaHotTitle;

  /// No description provided for @fornalhaIntroBody.
  ///
  /// In pt, this message translates to:
  /// **'As mesmas perguntas para todo mundo hoje. Uma chance por pergunta, sem lâmpadas. Cada acerto vale {steps} passos. Acerte 2 de 3 e o dia acende: seu multiplicador sobe 1×. Domingo vale dobro.'**
  String fornalhaIntroBody(int steps);

  /// No description provided for @fornalhaIntroHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Você aguenta o calor?'**
  String get fornalhaIntroHeadline;

  /// No description provided for @fornalhaIntroHeadlineHot.
  ///
  /// In pt, this message translates to:
  /// **'Aguenta a mais quente?'**
  String get fornalhaIntroHeadlineHot;

  /// No description provided for @fornalhaIntroLead.
  ///
  /// In pt, this message translates to:
  /// **'Todo dia, um trecho novo e as mesmas perguntas para todo mundo.'**
  String get fornalhaIntroLead;

  /// No description provided for @fornalhaIntroLeadHot.
  ///
  /// In pt, this message translates to:
  /// **'Domingo vale dobro: 6 perguntas e a pergunta de fogo, as mesmas para todo mundo.'**
  String get fornalhaIntroLeadHot;

  /// No description provided for @fornalhaIntroShort.
  ///
  /// In pt, this message translates to:
  /// **'3 perguntas por dia. Acerte 2 e o dia acende: +1×.'**
  String get fornalhaIntroShort;

  /// No description provided for @fornalhaIntroTitle.
  ///
  /// In pt, this message translates to:
  /// **'Leia antes de entrar'**
  String get fornalhaIntroTitle;

  /// No description provided for @fornalhaLightSunday.
  ///
  /// In pt, this message translates to:
  /// **'Acender o domingo'**
  String get fornalhaLightSunday;

  /// No description provided for @fornalhaLightToday.
  ///
  /// In pt, this message translates to:
  /// **'Acender hoje'**
  String get fornalhaLightToday;

  /// No description provided for @fornalhaMedalBody.
  ///
  /// In pt, this message translates to:
  /// **'7 domingos seguidos com a fornalha a 7×. \"Nem cheiro de fogo havia neles.\" (Daniel 3:27)'**
  String get fornalhaMedalBody;

  /// No description provided for @fornalhaMedalTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem cheiro de fumaça'**
  String get fornalhaMedalTitle;

  /// No description provided for @fornalhaNewBadge.
  ///
  /// In pt, this message translates to:
  /// **'Novo'**
  String get fornalhaNewBadge;

  /// No description provided for @fornalhaNewKicker.
  ///
  /// In pt, this message translates to:
  /// **'A Fornalha acendeu'**
  String get fornalhaNewKicker;

  /// No description provided for @fornalhaNotifyBody.
  ///
  /// In pt, this message translates to:
  /// **'Um aviso por dia, junto do lembrete da sua cena.'**
  String get fornalhaNotifyBody;

  /// No description provided for @fornalhaNotifyCta.
  ///
  /// In pt, this message translates to:
  /// **'Me avisar'**
  String get fornalhaNotifyCta;

  /// No description provided for @fornalhaNotifyDone.
  ///
  /// In pt, this message translates to:
  /// **'Combinado. A gente te avisa.'**
  String get fornalhaNotifyDone;

  /// No description provided for @fornalhaNotifyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quer saber quando a próxima acender?'**
  String get fornalhaNotifyTitle;

  /// No description provided for @fornalhaPending.
  ///
  /// In pt, this message translates to:
  /// **'Sem internet agora: o resultado sobe assim que der.'**
  String get fornalhaPending;

  /// No description provided for @fornalhaPlayers.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 pessoa encarou a fornalha hoje} other{{count} pessoas encararam a fornalha hoje}}'**
  String fornalhaPlayers(int count);

  /// No description provided for @fornalhaRefused.
  ///
  /// In pt, this message translates to:
  /// **'Esta Fornalha fechou antes de o resultado chegar. Ele fica aqui, mas não conta passos nem dia.'**
  String get fornalhaRefused;

  /// No description provided for @fornalhaRefusedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não conferido'**
  String get fornalhaRefusedTitle;

  /// No description provided for @fornalhaResultGood.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu da fornalha. Amanhã tem outra.'**
  String get fornalhaResultGood;

  /// No description provided for @fornalhaResultLow.
  ///
  /// In pt, this message translates to:
  /// **'A fornalha esquentou hoje. Releia o trecho e volte amanhã.'**
  String get fornalhaResultLow;

  /// No description provided for @fornalhaResultPerfect.
  ///
  /// In pt, this message translates to:
  /// **'Saiu da fornalha sem nenhuma queimadura.'**
  String get fornalhaResultPerfect;

  /// No description provided for @fornalhaRowMarks.
  ///
  /// In pt, this message translates to:
  /// **'{score} acertos de {total}'**
  String fornalhaRowMarks(int score, int total);

  /// No description provided for @fornalhaRowTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'Outra acende amanhã'**
  String get fornalhaRowTomorrow;

  /// No description provided for @fornalhaScore.
  ///
  /// In pt, this message translates to:
  /// **'{score} de {total}'**
  String fornalhaScore(int score, int total);

  /// No description provided for @fornalhaSeeResult.
  ///
  /// In pt, this message translates to:
  /// **'Ver resultado'**
  String get fornalhaSeeResult;

  /// No description provided for @fornalhaShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar resultado'**
  String get fornalhaShare;

  /// No description provided for @fornalhaShareBragGood.
  ///
  /// In pt, this message translates to:
  /// **'Passei no teste da fornalha.'**
  String get fornalhaShareBragGood;

  /// No description provided for @fornalhaShareBragLow.
  ///
  /// In pt, this message translates to:
  /// **'O fogo de hoje me pegou.'**
  String get fornalhaShareBragLow;

  /// No description provided for @fornalhaShareBragPerfect.
  ///
  /// In pt, this message translates to:
  /// **'Saí sem cheiro de fumaça.'**
  String get fornalhaShareBragPerfect;

  /// No description provided for @fornalhaShareCloses.
  ///
  /// In pt, this message translates to:
  /// **'⏳ Fecha à meia-noite'**
  String get fornalhaShareCloses;

  /// No description provided for @fornalhaShareDareGood.
  ///
  /// In pt, this message translates to:
  /// **'Vem encarar a de hoje também.'**
  String get fornalhaShareDareGood;

  /// No description provided for @fornalhaShareDareLow.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã tem outra. Vamos juntos?'**
  String get fornalhaShareDareLow;

  /// No description provided for @fornalhaShareDarePerfect.
  ///
  /// In pt, this message translates to:
  /// **'Entra comigo na de hoje.'**
  String get fornalhaShareDarePerfect;

  /// No description provided for @fornalhaShareDays.
  ///
  /// In pt, this message translates to:
  /// **'📅 7 dias de prova'**
  String get fornalhaShareDays;

  /// No description provided for @fornalhaShareHeader.
  ///
  /// In pt, this message translates to:
  /// **'🔥 FORNALHA · {date}'**
  String fornalhaShareHeader(String date);

  /// No description provided for @fornalhaShareHeat.
  ///
  /// In pt, this message translates to:
  /// **'E você, aguenta o calor?'**
  String get fornalhaShareHeat;

  /// No description provided for @fornalhaShareOneShot.
  ///
  /// In pt, this message translates to:
  /// **'🎯 1 chance'**
  String get fornalhaShareOneShot;

  /// No description provided for @fornalhaShareQuestions.
  ///
  /// In pt, this message translates to:
  /// **'❓ {total} perguntas'**
  String fornalhaShareQuestions(int total);

  /// No description provided for @fornalhaShareWeek.
  ///
  /// In pt, this message translates to:
  /// **'Domingo ela fica 7× mais quente e vale mais pontos.'**
  String get fornalhaShareWeek;

  /// No description provided for @fornalhaShareWeekHot.
  ///
  /// In pt, this message translates to:
  /// **'Hoje é domingo: 7× mais quente e vale mais pontos.'**
  String get fornalhaShareWeekHot;

  /// No description provided for @fornalhaStakesLabel.
  ///
  /// In pt, this message translates to:
  /// **'O que está em jogo'**
  String get fornalhaStakesLabel;

  /// No description provided for @fornalhaStart.
  ///
  /// In pt, this message translates to:
  /// **'Entrar na fornalha'**
  String get fornalhaStart;

  /// No description provided for @fornalhaStoryKicker.
  ///
  /// In pt, this message translates to:
  /// **'FORNALHA · {date}'**
  String fornalhaStoryKicker(String date);

  /// No description provided for @fornalhaStoryKickerHot.
  ///
  /// In pt, this message translates to:
  /// **'7× MAIS QUENTE · {date}'**
  String fornalhaStoryKickerHot(String date);

  /// No description provided for @fornalhaSundayBodyBack.
  ///
  /// In pt, this message translates to:
  /// **'Ontem seu multiplicador desceu para {heat}×. Acerte {goal} das {total} e ele volta a {next}×.'**
  String fornalhaSundayBodyBack(int heat, int goal, int total, int next);

  /// No description provided for @fornalhaSundayBodyStart.
  ///
  /// In pt, this message translates to:
  /// **'Você chega sem multiplicador. Acerte {goal} das {total} e ganhe 1×.'**
  String fornalhaSundayBodyStart(int goal, int total);

  /// No description provided for @fornalhaSundayBodyUp.
  ///
  /// In pt, this message translates to:
  /// **'Você chega com {heat}×. Acerte {goal} das {total} e ele sobe para {next}×.'**
  String fornalhaSundayBodyUp(int heat, int goal, int total, int next);

  /// No description provided for @fornalhaSundayLabelHot.
  ///
  /// In pt, this message translates to:
  /// **'Seu multiplicador da semana'**
  String get fornalhaSundayLabelHot;

  /// No description provided for @fornalhaSundayLine.
  ///
  /// In pt, this message translates to:
  /// **'6 perguntas e a pergunta de fogo. Domingo vale dobro.'**
  String get fornalhaSundayLine;

  /// No description provided for @fornalhaSundayTotal.
  ///
  /// In pt, this message translates to:
  /// **'Hoje: até +{steps} passos'**
  String fornalhaSundayTotal(int steps);

  /// No description provided for @fornalhaTileFire.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta de fogo'**
  String get fornalhaTileFire;

  /// No description provided for @fornalhaTileFireDetail.
  ///
  /// In pt, this message translates to:
  /// **'{fire} passos × seu multiplicador. Errou? Metade.'**
  String fornalhaTileFireDetail(int fire);

  /// No description provided for @fornalhaTileGoal.
  ///
  /// In pt, this message translates to:
  /// **'Acerte {goal}'**
  String fornalhaTileGoal(int goal);

  /// No description provided for @fornalhaTileGoalDetail.
  ///
  /// In pt, this message translates to:
  /// **'e o dia acende'**
  String get fornalhaTileGoalDetail;

  /// No description provided for @fornalhaTileGoalLine.
  ///
  /// In pt, this message translates to:
  /// **'Acerte {goal} e o dia acende'**
  String fornalhaTileGoalLine(int goal);

  /// No description provided for @fornalhaTileQuestions.
  ///
  /// In pt, this message translates to:
  /// **'{count} perguntas'**
  String fornalhaTileQuestions(int count);

  /// No description provided for @fornalhaTileQuestionsDetail.
  ///
  /// In pt, this message translates to:
  /// **'Uma tentativa em cada'**
  String get fornalhaTileQuestionsDetail;

  /// No description provided for @fornalhaTileSteps.
  ///
  /// In pt, this message translates to:
  /// **'Passos'**
  String get fornalhaTileSteps;

  /// No description provided for @fornalhaTileStepsDetail.
  ///
  /// In pt, this message translates to:
  /// **'+{steps} passos por acerto'**
  String fornalhaTileStepsDetail(int steps);

  /// No description provided for @fornalhaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fornalha'**
  String get fornalhaTitle;

  /// No description provided for @fornalhaTitleFriday.
  ///
  /// In pt, this message translates to:
  /// **'O domingo já esquenta'**
  String get fornalhaTitleFriday;

  /// No description provided for @fornalhaTitleMonday.
  ///
  /// In pt, this message translates to:
  /// **'A semana começa no fogo'**
  String get fornalhaTitleMonday;

  /// No description provided for @fornalhaTitleSaturday.
  ///
  /// In pt, this message translates to:
  /// **'Última chance antes do domingo'**
  String get fornalhaTitleSaturday;

  /// No description provided for @fornalhaTitleSunday.
  ///
  /// In pt, this message translates to:
  /// **'Dia da pergunta de fogo'**
  String get fornalhaTitleSunday;

  /// No description provided for @fornalhaTitleThursday.
  ///
  /// In pt, this message translates to:
  /// **'Mais lenha na fornalha'**
  String get fornalhaTitleThursday;

  /// No description provided for @fornalhaTitleTuesday.
  ///
  /// In pt, this message translates to:
  /// **'O calor está subindo'**
  String get fornalhaTitleTuesday;

  /// No description provided for @fornalhaTitleWednesday.
  ///
  /// In pt, this message translates to:
  /// **'Metade do caminho até domingo'**
  String get fornalhaTitleWednesday;

  /// No description provided for @fornalhaUnavailableBody.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para carregar a de hoje. Confira a internet e tente de novo.'**
  String get fornalhaUnavailableBody;

  /// No description provided for @fornalhaUnavailableTitle.
  ///
  /// In pt, this message translates to:
  /// **'A Fornalha ainda está acendendo'**
  String get fornalhaUnavailableTitle;

  /// No description provided for @fornalhaWeekDemoFull.
  ///
  /// In pt, this message translates to:
  /// **'Semana toda: +{max} passos'**
  String fornalhaWeekDemoFull(int max);

  /// No description provided for @fornalhaWeekDemoLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sua semana na fornalha'**
  String get fornalhaWeekDemoLabel;

  /// No description provided for @fornalhaWeekTileFull.
  ///
  /// In pt, this message translates to:
  /// **'Semana toda'**
  String get fornalhaWeekTileFull;

  /// No description provided for @fornalhaWeekTileFullDetail.
  ///
  /// In pt, this message translates to:
  /// **'7 dias acesos: +{max} passos'**
  String fornalhaWeekTileFullDetail(int max);

  /// No description provided for @fornalhaWeekTileLit.
  ///
  /// In pt, this message translates to:
  /// **'Dia aceso'**
  String get fornalhaWeekTileLit;

  /// No description provided for @fornalhaWeekTileLitDetail.
  ///
  /// In pt, this message translates to:
  /// **'multiplicador sobe 1×. Errou as 3? Desce 1×.'**
  String get fornalhaWeekTileLitDetail;

  /// No description provided for @fornalhaWeekTileSunday.
  ///
  /// In pt, this message translates to:
  /// **'Domingo'**
  String get fornalhaWeekTileSunday;

  /// No description provided for @fornalhaWeekTileSundayDetail.
  ///
  /// In pt, this message translates to:
  /// **'a pergunta de fogo vale {fire} passos × multiplicador'**
  String fornalhaWeekTileSundayDetail(int fire);

  /// No description provided for @fornalhaYou.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get fornalhaYou;

  /// No description provided for @groupCallEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém da caravana para chamar agora.'**
  String get groupCallEmpty;

  /// No description provided for @groupCallFull.
  ///
  /// In pt, this message translates to:
  /// **'Este grupo já tem {count} pessoas.'**
  String groupCallFull(int count);

  /// No description provided for @groupCallSearchEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém com esse nome na caravana.'**
  String get groupCallSearchEmpty;

  /// No description provided for @groupCallSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar pelo nome'**
  String get groupCallSearchHint;

  /// No description provided for @groupCallShareCta.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar · QR code e código'**
  String get groupCallShareCta;

  /// No description provided for @groupCallSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O convite aparece no app. Ou compartilhe o QR code e o código.'**
  String get groupCallSubtitle;

  /// No description provided for @groupCallTitle.
  ///
  /// In pt, this message translates to:
  /// **'Chamar pessoas'**
  String get groupCallTitle;

  /// No description provided for @groupCreateCta.
  ///
  /// In pt, this message translates to:
  /// **'Criar grupo'**
  String get groupCreateCta;

  /// No description provided for @groupDaysAway.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{caminhou ontem} other{caminhou há {count} dias}}'**
  String groupDaysAway(int count);

  /// No description provided for @groupEmptyLeaderBody.
  ///
  /// In pt, this message translates to:
  /// **'Todos recebem a mesma cena — mesmo quem ainda não chegou nela na trilha.'**
  String get groupEmptyLeaderBody;

  /// No description provided for @groupEmptyLeaderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Qual cena o grupo vai fazer nesta semana?'**
  String get groupEmptyLeaderTitle;

  /// No description provided for @groupEmptyMemberBody.
  ///
  /// In pt, this message translates to:
  /// **'{leader} escolhe a cena que o grupo faz junto.'**
  String groupEmptyMemberBody(String leader);

  /// No description provided for @groupEmptyMemberTitle.
  ///
  /// In pt, this message translates to:
  /// **'O texto da semana ainda não chegou.'**
  String get groupEmptyMemberTitle;

  /// No description provided for @groupInviteAccept.
  ///
  /// In pt, this message translates to:
  /// **'Aceitar'**
  String get groupInviteAccept;

  /// No description provided for @groupInviteBody.
  ///
  /// In pt, this message translates to:
  /// **'{name} te chamou para o grupo · {kind}.'**
  String groupInviteBody(String name, String kind);

  /// No description provided for @groupInviteCta.
  ///
  /// In pt, this message translates to:
  /// **'Chamar'**
  String get groupInviteCta;

  /// No description provided for @groupInviteLabel.
  ///
  /// In pt, this message translates to:
  /// **'Convite'**
  String get groupInviteLabel;

  /// No description provided for @groupInviteSendFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível enviar o convite. Tente de novo.'**
  String get groupInviteSendFailed;

  /// No description provided for @groupInviteSending.
  ///
  /// In pt, this message translates to:
  /// **'Enviando…'**
  String get groupInviteSending;

  /// No description provided for @groupInviteSent.
  ///
  /// In pt, this message translates to:
  /// **'Convite enviado'**
  String get groupInviteSent;

  /// No description provided for @groupInviteUndo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get groupInviteUndo;

  /// No description provided for @groupInviteUndoFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível desfazer o convite. Tente de novo.'**
  String get groupInviteUndoFailed;

  /// Leader role title followed by first name, e.g. 'Líder Ana'.
  ///
  /// In pt, this message translates to:
  /// **'{title} {name}'**
  String groupLeaderNoteTitle(String title, String name);

  /// No description provided for @groupMemberDidStudy.
  ///
  /// In pt, this message translates to:
  /// **'Fez a cena da semana'**
  String get groupMemberDidStudy;

  /// No description provided for @groupMenuClearStudy.
  ///
  /// In pt, this message translates to:
  /// **'Tirar cena da semana'**
  String get groupMenuClearStudy;

  /// No description provided for @groupMenuClose.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar o grupo'**
  String get groupMenuClose;

  /// No description provided for @groupMenuEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar nome e tipo'**
  String get groupMenuEdit;

  /// No description provided for @groupMenuGoal.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Meta da semana · 1 passo} other{Meta da semana · {count} passos}}'**
  String groupMenuGoal(int count);

  /// No description provided for @groupMenuLeadSection.
  ///
  /// In pt, this message translates to:
  /// **'Conduzir o grupo'**
  String get groupMenuLeadSection;

  /// No description provided for @groupMenuLeave.
  ///
  /// In pt, this message translates to:
  /// **'Sair do grupo'**
  String get groupMenuLeave;

  /// No description provided for @groupMenuPickStudy.
  ///
  /// In pt, this message translates to:
  /// **'Escolher cena da semana'**
  String get groupMenuPickStudy;

  /// No description provided for @groupMenuSetGoal.
  ///
  /// In pt, this message translates to:
  /// **'Definir meta da semana'**
  String get groupMenuSetGoal;

  /// No description provided for @groupMenuSwapStudy.
  ///
  /// In pt, this message translates to:
  /// **'Trocar cena da semana'**
  String get groupMenuSwapStudy;

  /// No description provided for @groupMenuTransfer.
  ///
  /// In pt, this message translates to:
  /// **'Passar a liderança'**
  String get groupMenuTransfer;

  /// No description provided for @groupNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo grupo'**
  String get groupNewTitle;

  /// No description provided for @groupPickStudyCta.
  ///
  /// In pt, this message translates to:
  /// **'Escolher a cena'**
  String get groupPickStudyCta;

  /// No description provided for @groupPickerConfirmCta.
  ///
  /// In pt, this message translates to:
  /// **'Marcar para o grupo'**
  String get groupPickerConfirmCta;

  /// No description provided for @groupPickerIntro.
  ///
  /// In pt, this message translates to:
  /// **'Todos do grupo recebem a mesma cena, mesmo quem ainda não chegou nela.'**
  String get groupPickerIntro;

  /// No description provided for @groupPickerMarkScene.
  ///
  /// In pt, this message translates to:
  /// **'Marcar a cena'**
  String get groupPickerMarkScene;

  /// No description provided for @groupPickerNoteHint.
  ///
  /// In pt, this message translates to:
  /// **'Opcional. Ex.: Leiam até quarta, conversamos na quinta.'**
  String get groupPickerNoteHint;

  /// No description provided for @groupPickerNoteLabel.
  ///
  /// In pt, this message translates to:
  /// **'Recado para o grupo'**
  String get groupPickerNoteLabel;

  /// No description provided for @groupPickerPreviewLabel.
  ///
  /// In pt, this message translates to:
  /// **'O grupo vai ver'**
  String get groupPickerPreviewLabel;

  /// No description provided for @groupPickerSearchEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma trilha com esse nome.'**
  String get groupPickerSearchEmpty;

  /// No description provided for @groupPickerSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar trilha ou livro'**
  String get groupPickerSearchHint;

  /// No description provided for @groupPickerTabMine.
  ///
  /// In pt, this message translates to:
  /// **'Suas trilhas'**
  String get groupPickerTabMine;

  /// No description provided for @groupRosterSemantics.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{{name}, 1 dia nesta semana} other{{name}, {count} dias nesta semana}}'**
  String groupRosterSemantics(String name, int count);

  /// No description provided for @groupSeatAlreadyWaved.
  ///
  /// In pt, this message translates to:
  /// **'Você já acenou para {name} hoje.'**
  String groupSeatAlreadyWaved(String name);

  /// No description provided for @groupSeatDaysInWeek.
  ///
  /// In pt, this message translates to:
  /// **'Dias na semana'**
  String get groupSeatDaysInWeek;

  /// No description provided for @groupSeatIdle.
  ///
  /// In pt, this message translates to:
  /// **'ainda não caminhou nesta semana'**
  String get groupSeatIdle;

  /// No description provided for @groupSeatMakeLeader.
  ///
  /// In pt, this message translates to:
  /// **'Passar a liderança para {name}'**
  String groupSeatMakeLeader(String name);

  /// No description provided for @groupSeatMakeLeaderBody.
  ///
  /// In pt, this message translates to:
  /// **'{name} passa a marcar a cena, a meta e acenar para o grupo. Você continua na lista.'**
  String groupSeatMakeLeaderBody(String name);

  /// No description provided for @groupSeatNever.
  ///
  /// In pt, this message translates to:
  /// **'ainda não caminhou'**
  String get groupSeatNever;

  /// No description provided for @groupSeatSteps.
  ///
  /// In pt, this message translates to:
  /// **'Passos'**
  String get groupSeatSteps;

  /// No description provided for @groupSeatStudyDone.
  ///
  /// In pt, this message translates to:
  /// **'Feito'**
  String get groupSeatStudyDone;

  /// No description provided for @groupSeatStudyNotYet.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não'**
  String get groupSeatStudyNotYet;

  /// No description provided for @groupSeatToday.
  ///
  /// In pt, this message translates to:
  /// **'caminhou hoje'**
  String get groupSeatToday;

  /// No description provided for @groupSeatViewProfile.
  ///
  /// In pt, this message translates to:
  /// **'Ver perfil'**
  String get groupSeatViewProfile;

  /// No description provided for @groupSeatWeek.
  ///
  /// In pt, this message translates to:
  /// **'caminhou nesta semana'**
  String get groupSeatWeek;

  /// No description provided for @groupSetupKindLabel.
  ///
  /// In pt, this message translates to:
  /// **'Para que é o grupo'**
  String get groupSetupKindLabel;

  /// No description provided for @groupSetupLimitHint.
  ///
  /// In pt, this message translates to:
  /// **'Até {limit} pessoas. Grupo grande? Abra outro — discipulado acontece em grupo pequeno.'**
  String groupSetupLimitHint(int limit);

  /// No description provided for @groupSetupNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get groupSetupNameLabel;

  /// No description provided for @groupSetupRoleLine.
  ///
  /// In pt, this message translates to:
  /// **'No grupo, você aparece como {title}.'**
  String groupSetupRoleLine(String title);

  /// No description provided for @groupStudyDoneTapAgain.
  ///
  /// In pt, this message translates to:
  /// **'Você já fez · toque para rever'**
  String get groupStudyDoneTapAgain;

  /// No description provided for @groupStudySwap.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get groupStudySwap;

  /// No description provided for @groupStudyTapToOpen.
  ///
  /// In pt, this message translates to:
  /// **'Toque para fazer a cena'**
  String get groupStudyTapToOpen;

  /// No description provided for @groupStudyTrailLine.
  ///
  /// In pt, this message translates to:
  /// **'{trail} · cena {n} de {total}'**
  String groupStudyTrailLine(String trail, int n, int total);

  /// No description provided for @groupWeekStudy.
  ///
  /// In pt, this message translates to:
  /// **'Cena da semana'**
  String get groupWeekStudy;

  /// No description provided for @groupsSoonBody.
  ///
  /// In pt, this message translates to:
  /// **'Estamos preparando os grupos para células, discipulado e EBD. Aguarde: quando abrirem, você fica sabendo aqui.'**
  String get groupsSoonBody;

  /// No description provided for @groupsSoonItemLeader.
  ///
  /// In pt, this message translates to:
  /// **'O líder acompanha quem já fez'**
  String get groupsSoonItemLeader;

  /// No description provided for @groupsSoonItemStudy.
  ///
  /// In pt, this message translates to:
  /// **'Uma cena por semana para o grupo'**
  String get groupsSoonItemStudy;

  /// No description provided for @groupsSoonItemTogether.
  ///
  /// In pt, this message translates to:
  /// **'Todos caminham juntos, com meta semanal'**
  String get groupsSoonItemTogether;

  /// No description provided for @groupsSoonJoined.
  ///
  /// In pt, this message translates to:
  /// **'Combinado! Avisaremos você quando os grupos abrirem.'**
  String get groupsSoonJoined;

  /// No description provided for @groupsSoonTitle.
  ///
  /// In pt, this message translates to:
  /// **'Os grupos estão chegando'**
  String get groupsSoonTitle;

  /// Unit shown under the streak number. Trailing space only dodges the merge validator; code trims it.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{dia } other{dias }}'**
  String growthDayUnit(int count);

  /// No description provided for @growthDaysToStage.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 dia de sequência para {stage}} other{Faltam {count} dias de sequência para {stage}}}'**
  String growthDaysToStage(int count, String stage);

  /// No description provided for @growthFreezeUsed.
  ///
  /// In pt, this message translates to:
  /// **'{subtitle} · gelo já usado nesta semana'**
  String growthFreezeUsed(String subtitle);

  /// No description provided for @growthFruitSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia de sequência · deu fruto} other{{count} dias de sequência · deu fruto}}'**
  String growthFruitSubtitle(int count);

  /// No description provided for @growthHintDayZero.
  ///
  /// In pt, this message translates to:
  /// **'dia 0'**
  String get growthHintDayZero;

  /// No description provided for @growthNextIn.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Próximo: {stage} · falta 1 dia na sequência} other{Próximo: {stage} · faltam {count} dias na sequência}}'**
  String growthNextIn(String stage, int count);

  /// No description provided for @growthNextMilestone.
  ///
  /// In pt, this message translates to:
  /// **'Próximo marco: {stage}'**
  String growthNextMilestone(String stage);

  /// No description provided for @growthPerfect.
  ///
  /// In pt, this message translates to:
  /// **'Cena perfeita'**
  String get growthPerfect;

  /// No description provided for @growthPerfectWith.
  ///
  /// In pt, this message translates to:
  /// **'Cena perfeita · {subtitle}'**
  String growthPerfectWith(String subtitle);

  /// No description provided for @growthSeedSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Faça 1 cena hoje para virar Broto'**
  String get growthSeedSubtitle;

  /// No description provided for @growthStageBranch.
  ///
  /// In pt, this message translates to:
  /// **'Ramo'**
  String get growthStageBranch;

  /// No description provided for @growthStageFruit.
  ///
  /// In pt, this message translates to:
  /// **'Fruto'**
  String get growthStageFruit;

  /// No description provided for @growthStageSeed.
  ///
  /// In pt, this message translates to:
  /// **'Semente'**
  String get growthStageSeed;

  /// No description provided for @growthStageSprout.
  ///
  /// In pt, this message translates to:
  /// **'Broto'**
  String get growthStageSprout;

  /// No description provided for @growthStageTree.
  ///
  /// In pt, this message translates to:
  /// **'Árvore'**
  String get growthStageTree;

  /// No description provided for @growthWhisper.
  ///
  /// In pt, this message translates to:
  /// **'Cada dia da sequência sobe um marco: Semente, Broto, Ramo, Árvore e Fruto.'**
  String get growthWhisper;

  /// No description provided for @guidedPlanActsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'A igreja nasce, um capítulo por dia'**
  String get guidedPlanActsSubtitle;

  /// No description provided for @guidedPlanActsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atos em 28 dias'**
  String get guidedPlanActsTitle;

  /// No description provided for @guidedPlanComfortSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'7 capítulos para luto e perda'**
  String get guidedPlanComfortSubtitle;

  /// No description provided for @guidedPlanComfortTitle.
  ///
  /// In pt, this message translates to:
  /// **'Consolo na dor'**
  String get guidedPlanComfortTitle;

  /// No description provided for @guidedPlanDayOf.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day} de {total}'**
  String guidedPlanDayOf(int day, int total);

  /// No description provided for @guidedPlanFinished.
  ///
  /// In pt, this message translates to:
  /// **'Você concluiu «{plan}».'**
  String guidedPlanFinished(String plan);

  /// No description provided for @guidedPlanFreeNote.
  ///
  /// In pt, this message translates to:
  /// **'Os primeiros {count} dias são grátis; depois, Peregrino+.'**
  String guidedPlanFreeNote(int count);

  /// No description provided for @guidedPlanFreshStartSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'7 capítulos sobre voltar'**
  String get guidedPlanFreshStartSubtitle;

  /// No description provided for @guidedPlanFreshStartTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recomeço'**
  String get guidedPlanFreshStartTitle;

  /// No description provided for @guidedPlanGenesisSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Da criação a José, dois capítulos por dia'**
  String get guidedPlanGenesisSubtitle;

  /// No description provided for @guidedPlanGenesisTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gênesis em 25 dias'**
  String get guidedPlanGenesisTitle;

  /// No description provided for @guidedPlanGospelsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Mateus, Marcos, Lucas e João'**
  String get guidedPlanGospelsSubtitle;

  /// No description provided for @guidedPlanGospelsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Evangelhos em 30 dias'**
  String get guidedPlanGospelsTitle;

  /// No description provided for @guidedPlanJohnSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Um capítulo por dia, para conhecer Jesus'**
  String get guidedPlanJohnSubtitle;

  /// No description provided for @guidedPlanJohnTitle.
  ///
  /// In pt, this message translates to:
  /// **'João em 21 dias'**
  String get guidedPlanJohnTitle;

  /// No description provided for @guidedPlanNewTestamentSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'De Mateus a Apocalipse, cerca de 3 capítulos por dia'**
  String get guidedPlanNewTestamentSubtitle;

  /// No description provided for @guidedPlanNewTestamentTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo Testamento em 90 dias'**
  String get guidedPlanNewTestamentTitle;

  /// No description provided for @guidedPlanPeaceSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'7 capítulos para dias pesados'**
  String get guidedPlanPeaceSubtitle;

  /// No description provided for @guidedPlanPeaceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Paz na ansiedade'**
  String get guidedPlanPeaceTitle;

  /// No description provided for @guidedPlanPerDay.
  ///
  /// In pt, this message translates to:
  /// **'~{minutes} min/dia'**
  String guidedPlanPerDay(int minutes);

  /// No description provided for @guidedPlanProverbsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Um capítulo por dia do mês'**
  String get guidedPlanProverbsSubtitle;

  /// No description provided for @guidedPlanProverbsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Provérbios em 31 dias'**
  String get guidedPlanProverbsTitle;

  /// No description provided for @guidedPlanPsalmsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Um capítulo de Provérbios e alguns Salmos por dia'**
  String get guidedPlanPsalmsSubtitle;

  /// No description provided for @guidedPlanPsalmsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Salmos e Provérbios em 31 dias'**
  String get guidedPlanPsalmsTitle;

  /// No description provided for @guidedPlanRomansSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O evangelho explicado, carta por carta'**
  String get guidedPlanRomansSubtitle;

  /// No description provided for @guidedPlanRomansTitle.
  ///
  /// In pt, this message translates to:
  /// **'Romanos em 16 dias'**
  String get guidedPlanRomansTitle;

  /// No description provided for @guidedPlanYearSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Gênesis a Apocalipse, uns 3 capítulos por dia'**
  String get guidedPlanYearSubtitle;

  /// No description provided for @guidedPlanYearTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bíblia em 1 ano'**
  String get guidedPlanYearTitle;

  /// No description provided for @heroEndAllBody.
  ///
  /// In pt, this message translates to:
  /// **'Novas trilhas chegam em breve. Enquanto isso, revise o que ficou ou leia a Bíblia.'**
  String get heroEndAllBody;

  /// No description provided for @heroEndAllTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você caminhou todas as trilhas'**
  String get heroEndAllTitle;

  /// No description provided for @heroEndPlusBody.
  ///
  /// In pt, this message translates to:
  /// **'As próximas trilhas são do Peregrino+. A Bíblia continua aberta para ler.'**
  String get heroEndPlusBody;

  /// No description provided for @heroEndPlusCta.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer o Peregrino+'**
  String get heroEndPlusCta;

  /// No description provided for @heroEndPlusTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você caminhou todas as trilhas abertas'**
  String get heroEndPlusTitle;

  /// Home greeting: shown instead of a placeholder name; opens the name sheet.
  ///
  /// In pt, this message translates to:
  /// **'Pôr seu nome'**
  String get homeAddName;

  /// Home: segunda lista, o cuidado do dia (leitura, baú, revisões)
  ///
  /// In pt, this message translates to:
  /// **'Também para hoje'**
  String get homeAlsoToday;

  /// No description provided for @homeBibleOfflineSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Leia sem internet'**
  String get homeBibleOfflineSubtitle;

  /// No description provided for @homeCarouselPosition.
  ///
  /// In pt, this message translates to:
  /// **'{index} de {total}'**
  String homeCarouselPosition(int index, int total);

  /// No description provided for @homeCatalogDownloading.
  ///
  /// In pt, this message translates to:
  /// **'Baixando…'**
  String get homeCatalogDownloading;

  /// No description provided for @homeCatalogEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'As cenas baixam na primeira abertura. Se a conexão falhar, toque para tentar de novo.'**
  String get homeCatalogEmptyBody;

  /// No description provided for @homeCatalogEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'As cenas ainda não chegaram'**
  String get homeCatalogEmptyTitle;

  /// No description provided for @homeCompanionSteps.
  ///
  /// In pt, this message translates to:
  /// **'+{steps} passos se os dois caminharem hoje'**
  String homeCompanionSteps(int steps);

  /// No description provided for @homeCompanionWith.
  ///
  /// In pt, this message translates to:
  /// **'Você e {name}'**
  String homeCompanionWith(String name);

  /// Fallback name when the user has no name.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino'**
  String get homeDefaultName;

  /// No description provided for @homeFreezeSheetBody.
  ///
  /// In pt, this message translates to:
  /// **'Você perdeu um dia, mas a sequência continua. O gelo salva uma falta por semana — caminhe hoje para seguir.'**
  String get homeFreezeSheetBody;

  /// No description provided for @homeFreezeSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'O gelo cobriu ontem'**
  String get homeFreezeSheetTitle;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In pt, this message translates to:
  /// **'Boa tarde'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In pt, this message translates to:
  /// **'Boa noite'**
  String get homeGreetingEvening;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In pt, this message translates to:
  /// **'Bom dia'**
  String get homeGreetingMorning;

  /// No description provided for @homeGroupWalkedToday.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} já caminharam hoje'**
  String homeGroupWalkedToday(int done, int total);

  /// No description provided for @homeGroupWeek.
  ///
  /// In pt, this message translates to:
  /// **'Nesta semana'**
  String get homeGroupWeek;

  /// No description provided for @homeGroupYours.
  ///
  /// In pt, this message translates to:
  /// **'Seu grupo'**
  String get homeGroupYours;

  /// No description provided for @homeHeroEcho.
  ///
  /// In pt, this message translates to:
  /// **'Eco de ontem'**
  String get homeHeroEcho;

  /// No description provided for @homeHeroFrozenLine.
  ///
  /// In pt, this message translates to:
  /// **'O gelo cobriu ontem · sequência preservada'**
  String get homeHeroFrozenLine;

  /// No description provided for @homeHeroMinutes.
  ///
  /// In pt, this message translates to:
  /// **'~3 min'**
  String get homeHeroMinutes;

  /// No description provided for @homeHeroPlusLine.
  ///
  /// In pt, this message translates to:
  /// **'Esta trilha segue no Peregrino+'**
  String get homeHeroPlusLine;

  /// No description provided for @homeHeroProtect.
  ///
  /// In pt, this message translates to:
  /// **'Protege a sequência · ~3 min'**
  String get homeHeroProtect;

  /// No description provided for @homeHeroReady.
  ///
  /// In pt, this message translates to:
  /// **'Cena pronta'**
  String get homeHeroReady;

  /// No description provided for @homeHeroSceneLeft.
  ///
  /// In pt, this message translates to:
  /// **'Falta a cena de hoje'**
  String get homeHeroSceneLeft;

  /// No description provided for @homeHeroSceneOf.
  ///
  /// In pt, this message translates to:
  /// **'Cena {number} de {total}'**
  String homeHeroSceneOf(int number, int total);

  /// No description provided for @homeHeroScenesToday.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena hoje} other{{count} cenas hoje}} · dia garantido'**
  String homeHeroScenesToday(int count);

  /// No description provided for @homeHeroSteps.
  ///
  /// In pt, this message translates to:
  /// **'até +{count} passos'**
  String homeHeroSteps(int count);

  /// No description provided for @homeHeroTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã'**
  String get homeHeroTomorrow;

  /// No description provided for @homeLampsHint.
  ///
  /// In pt, this message translates to:
  /// **'Erro apaga uma · zerar encerra'**
  String get homeLampsHint;

  /// No description provided for @homeLampsSemantics.
  ///
  /// In pt, this message translates to:
  /// **'{current} de {max} lâmpadas. Cada erro apaga uma.'**
  String homeLampsSemantics(int current, int max);

  /// No description provided for @homeLampsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lâmpadas'**
  String get homeLampsTitle;

  /// No description provided for @homeLiturgyReadCaption.
  ///
  /// In pt, this message translates to:
  /// **'Ler {ref}'**
  String homeLiturgyReadCaption(String ref);

  /// No description provided for @homeMoodAlive.
  ///
  /// In pt, this message translates to:
  /// **'Em dia'**
  String get homeMoodAlive;

  /// No description provided for @homeMoodDusty.
  ///
  /// In pt, this message translates to:
  /// **'Sequência em risco'**
  String get homeMoodDusty;

  /// No description provided for @homeMoodFrozen.
  ///
  /// In pt, this message translates to:
  /// **'Protegido pelo gelo'**
  String get homeMoodFrozen;

  /// No description provided for @homeMoreSeeLess.
  ///
  /// In pt, this message translates to:
  /// **'Ver menos'**
  String get homeMoreSeeLess;

  /// No description provided for @homeMoreSeeMore.
  ///
  /// In pt, this message translates to:
  /// **'Ver mais · {count}'**
  String homeMoreSeeMore(int count);

  /// No description provided for @homeMoreToday.
  ///
  /// In pt, this message translates to:
  /// **'Ainda pelo caminho'**
  String get homeMoreToday;

  /// No description provided for @homeOpenProfile.
  ///
  /// In pt, this message translates to:
  /// **'Abrir perfil de {name}'**
  String homeOpenProfile(String name);

  /// No description provided for @homePathAllDone.
  ///
  /// In pt, this message translates to:
  /// **'Tudo feito por hoje'**
  String get homePathAllDone;

  /// No description provided for @homePathLanterns.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} caminhos feitos hoje'**
  String homePathLanterns(int done, int total);

  /// No description provided for @homePathNext.
  ///
  /// In pt, this message translates to:
  /// **'A seguir'**
  String get homePathNext;

  /// No description provided for @homePlanKind.
  ///
  /// In pt, this message translates to:
  /// **'Leitura'**
  String get homePlanKind;

  /// No description provided for @homePlanPick.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um plano no seu ritmo'**
  String get homePlanPick;

  /// No description provided for @homeReviewMistakesCaption.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 pergunta para refazer} other{{count} perguntas para refazer}}'**
  String homeReviewMistakesCaption(int count);

  /// No description provided for @homeReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Revisar erros'**
  String get homeReviewTitle;

  /// No description provided for @homeSeeTrails.
  ///
  /// In pt, this message translates to:
  /// **'Ver trilhas'**
  String get homeSeeTrails;

  /// No description provided for @homeStatAtRisk.
  ///
  /// In pt, this message translates to:
  /// **'em risco'**
  String get homeStatAtRisk;

  /// No description provided for @homeStatFreeze.
  ///
  /// In pt, this message translates to:
  /// **'gelo'**
  String get homeStatFreeze;

  /// No description provided for @homeStatFreezeUsed.
  ///
  /// In pt, this message translates to:
  /// **'gelo usado'**
  String get homeStatFreezeUsed;

  /// No description provided for @homeSupportAgainBody.
  ///
  /// In pt, this message translates to:
  /// **'Seu selo continua. Um novo apoio ajuda a manter o Stway grátis.'**
  String get homeSupportAgainBody;

  /// No description provided for @homeSupportAgainCta.
  ///
  /// In pt, this message translates to:
  /// **'Apoiar de novo'**
  String get homeSupportAgainCta;

  /// No description provided for @homeSupportAgainTitle.
  ///
  /// In pt, this message translates to:
  /// **'Volte a apoiar'**
  String get homeSupportAgainTitle;

  /// No description provided for @homeSupportBody.
  ///
  /// In pt, this message translates to:
  /// **'Seu apoio mantém o Stway grátis para quem não pode pagar.'**
  String get homeSupportBody;

  /// No description provided for @homeSupportCta.
  ///
  /// In pt, this message translates to:
  /// **'Apoiar o Stway'**
  String get homeSupportCta;

  /// No description provided for @homeSupportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ajude a continuar'**
  String get homeSupportTitle;

  /// No description provided for @homeTrailDoneBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a próxima e continue aprendendo.'**
  String get homeTrailDoneBody;

  /// No description provided for @homeTrailDoneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trilha concluída'**
  String get homeTrailDoneTitle;

  /// No description provided for @homeWeeklyReviewCaption.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena para rever} other{{count} cenas para rever}}'**
  String homeWeeklyReviewCaption(int count);

  /// No description provided for @homeWordInScene.
  ///
  /// In pt, this message translates to:
  /// **'Nesta cena'**
  String get homeWordInScene;

  /// No description provided for @homeWordRead.
  ///
  /// In pt, this message translates to:
  /// **'Ler {reference}'**
  String homeWordRead(String reference);

  /// No description provided for @homeWordWord.
  ///
  /// In pt, this message translates to:
  /// **'Palavra'**
  String get homeWordWord;

  /// No description provided for @intentBadgeHere.
  ///
  /// In pt, this message translates to:
  /// **'Você está aqui'**
  String get intentBadgeHere;

  /// No description provided for @intentBannerHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque para trocar de motivo'**
  String get intentBannerHint;

  /// No description provided for @intentBannerSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Seu motivo: {name}. {tagline}.'**
  String intentBannerSemantics(String name, String tagline);

  /// No description provided for @intentCtaChoose.
  ///
  /// In pt, this message translates to:
  /// **'Escolher {name}'**
  String intentCtaChoose(String name);

  /// No description provided for @intentCtaContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com {name}'**
  String intentCtaContinue(String name);

  /// No description provided for @intentHabitBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Uma cena por dia: a sequência nasce de voltar amanhã.'**
  String get intentHabitBlurb;

  /// No description provided for @intentHabitSkill1.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get intentHabitSkill1;

  /// No description provided for @intentHabitSkill2.
  ///
  /// In pt, this message translates to:
  /// **'Persistir'**
  String get intentHabitSkill2;

  /// No description provided for @intentHabitSkill3.
  ///
  /// In pt, this message translates to:
  /// **'Crescer'**
  String get intentHabitSkill3;

  /// No description provided for @intentKnowBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Aproxime-se: quem Ele é, e o que isso muda em você.'**
  String get intentKnowBlurb;

  /// No description provided for @intentKnowSkill1.
  ///
  /// In pt, this message translates to:
  /// **'Aproximar'**
  String get intentKnowSkill1;

  /// No description provided for @intentKnowSkill2.
  ///
  /// In pt, this message translates to:
  /// **'Adorar'**
  String get intentKnowSkill2;

  /// No description provided for @intentKnowSkill3.
  ///
  /// In pt, this message translates to:
  /// **'Confiar'**
  String get intentKnowSkill3;

  /// No description provided for @intentNoneTagline.
  ///
  /// In pt, this message translates to:
  /// **'Toque para escolher'**
  String get intentNoneTagline;

  /// No description provided for @intentNoneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não escolhido'**
  String get intentNoneTitle;

  /// No description provided for @intentOpensTrail.
  ///
  /// In pt, this message translates to:
  /// **'Abre: {trail}'**
  String intentOpensTrail(String trail);

  /// No description provided for @intentOrdinal.
  ///
  /// In pt, this message translates to:
  /// **'Motivo {ordinal}'**
  String intentOrdinal(String ordinal);

  /// No description provided for @intentOrdinalBadge.
  ///
  /// In pt, this message translates to:
  /// **'Motivo {ordinal} · {badge}'**
  String intentOrdinalBadge(String ordinal, String badge);

  /// No description provided for @intentPeaceBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Um respiro no meio do dia: lance a ansiedade e siga.'**
  String get intentPeaceBlurb;

  /// No description provided for @intentPeaceSkill1.
  ///
  /// In pt, this message translates to:
  /// **'Respirar'**
  String get intentPeaceSkill1;

  /// No description provided for @intentPeaceSkill2.
  ///
  /// In pt, this message translates to:
  /// **'Lançar'**
  String get intentPeaceSkill2;

  /// No description provided for @intentPeaceSkill3.
  ///
  /// In pt, this message translates to:
  /// **'Descansar'**
  String get intentPeaceSkill3;

  /// No description provided for @intentRuleFootnote.
  ///
  /// In pt, this message translates to:
  /// **'Define a trilha de entrada · depois o app segue a última que você andou'**
  String get intentRuleFootnote;

  /// No description provided for @intentSheetEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Seu motivo'**
  String get intentSheetEyebrow;

  /// No description provided for @intentSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que te traz aqui?'**
  String get intentSheetTitle;

  /// No description provided for @intentSwitch.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get intentSwitch;

  /// No description provided for @intentUnderstandBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Uma história só: do começo ao fio que une a Bíblia.'**
  String get intentUnderstandBlurb;

  /// No description provided for @intentUnderstandSkill1.
  ///
  /// In pt, this message translates to:
  /// **'Ler'**
  String get intentUnderstandSkill1;

  /// No description provided for @intentUnderstandSkill2.
  ///
  /// In pt, this message translates to:
  /// **'Ligar'**
  String get intentUnderstandSkill2;

  /// No description provided for @intentUnderstandSkill3.
  ///
  /// In pt, this message translates to:
  /// **'Guardar'**
  String get intentUnderstandSkill3;

  /// No description provided for @introDontShowAgain.
  ///
  /// In pt, this message translates to:
  /// **'Não mostrar de novo'**
  String get introDontShowAgain;

  /// No description provided for @introSettingsHint.
  ///
  /// In pt, this message translates to:
  /// **'Você pode mudar isso em Ajustes › Preferências › Telas de apresentação.'**
  String get introSettingsHint;

  /// No description provided for @inviteAcceptCta.
  ///
  /// In pt, this message translates to:
  /// **'Aceitar convite'**
  String get inviteAcceptCta;

  /// No description provided for @inviteCalledYou.
  ///
  /// In pt, this message translates to:
  /// **'{name} te chamou'**
  String inviteCalledYou(String name);

  /// No description provided for @inviteCardBody.
  ///
  /// In pt, this message translates to:
  /// **'{name} te chamou para caminhar junto — sem disputa, só presença.'**
  String inviteCardBody(String name);

  /// No description provided for @inviteCardHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Caminhem juntos'**
  String get inviteCardHeadline;

  /// No description provided for @inviteCardInstallHint.
  ///
  /// In pt, this message translates to:
  /// **'Já tem o app? Toque no link do convite.\nAinda não? Baixe o Stway e toque de novo.'**
  String get inviteCardInstallHint;

  /// No description provided for @inviteCodeCopied.
  ///
  /// In pt, this message translates to:
  /// **'Código copiado'**
  String get inviteCodeCopied;

  /// No description provided for @inviteCodeHint.
  ///
  /// In pt, this message translates to:
  /// **'Código'**
  String get inviteCodeHint;

  /// Share text sent from the user's own phone: first person, Bible gotcha hook first, no sender name.
  ///
  /// In pt, this message translates to:
  /// **'Sem pesquisar: quem disse \"aonde quer que tu fores, eu irei\"?\n\nSe pensou num casal… errou. Foi Rute pra sogra, Noemi. 😏 (Rute 1:16)\n\nNo Stway você lê a cena e o quiz te pega nesses detalhes.\n\nQuer caminhar comigo? Sem ranking: um só anima o outro a não parar. 🤝\n\nAceita aqui (se não tiver o app, o link leva pra baixar): {link}'**
  String inviteCompanionShareText(String link);

  /// No description provided for @inviteCreateFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível criar o convite. Tente de novo.'**
  String get inviteCreateFailed;

  /// No description provided for @inviteHaveCodeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Se você copiou o código no WhatsApp, ele já aparece aqui'**
  String get inviteHaveCodeSubtitle;

  /// No description provided for @inviteHaveCodeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tenho um código'**
  String get inviteHaveCodeTitle;

  /// No description provided for @inviteJoinCta.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get inviteJoinCta;

  /// No description provided for @inviteLinkHint.
  ///
  /// In pt, this message translates to:
  /// **'O link abre o app e aceita sem digitar o código'**
  String get inviteLinkHint;

  /// No description provided for @inviteLinkJoined.
  ///
  /// In pt, this message translates to:
  /// **'Você entrou pelo convite de {name}'**
  String inviteLinkJoined(String name);

  /// No description provided for @invitePreparing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando…'**
  String get invitePreparing;

  /// No description provided for @inviteReadyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu convite está pronto'**
  String get inviteReadyTitle;

  /// Share text sent from the user's own phone: first person, Bible gotcha hook first, no sender name.
  ///
  /// In pt, this message translates to:
  /// **'Sem pesquisar: Jonas foi engolido por uma baleia?\n\nSe disse sim… errou. Foi um \"grande peixe\". 😏 (Jonas 1:17)\n\nÉ isso o Stway: você lê a cena e o quiz te pega no detalhe.\n\nVem comigo? Meu código: {code}\n{installUrl}'**
  String inviteRoomShareText(String code, String installUrl);

  /// No description provided for @inviteScanHint.
  ///
  /// In pt, this message translates to:
  /// **'Aponte para o QR do convite'**
  String get inviteScanHint;

  /// No description provided for @inviteScanQr.
  ///
  /// In pt, this message translates to:
  /// **'Escanear QR'**
  String get inviteScanQr;

  /// No description provided for @inviteShareCta.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar convite'**
  String get inviteShareCta;

  /// No description provided for @inviteShareSubject.
  ///
  /// In pt, this message translates to:
  /// **'Convite Stway — caminhem juntos'**
  String get inviteShareSubject;

  /// No description provided for @inviteSheetSubtitleCompanion.
  ///
  /// In pt, this message translates to:
  /// **'Toque no link, mostre o QR ou envie o card'**
  String get inviteSheetSubtitleCompanion;

  /// No description provided for @inviteSomeone.
  ///
  /// In pt, this message translates to:
  /// **'Alguém'**
  String get inviteSomeone;

  /// No description provided for @inviteTrailGiftLine.
  ///
  /// In pt, this message translates to:
  /// **'Quem aceitar escolhe uma trilha do Peregrino+ e caminha nela inteira, sem pagar. É o seu passe deste mês.'**
  String get inviteTrailGiftLine;

  /// No description provided for @inviteTrailGiftShareLine.
  ///
  /// In pt, this message translates to:
  /// **'🎁 Aceitando, você ganha uma trilha do Peregrino+ por minha conta. Você escolhe qual.'**
  String get inviteTrailGiftShareLine;

  /// No description provided for @inviteTrailGiftTitle.
  ///
  /// In pt, this message translates to:
  /// **'Uma trilha de presente'**
  String get inviteTrailGiftTitle;

  /// No description provided for @journeyAntigoTestamentoBody.
  ///
  /// In pt, this message translates to:
  /// **'De Gênesis a Malaquias: a criação, os patriarcas, a Lei, a conquista, os reis, os salmos, a sabedoria e os profetas. Cada livro é uma trilha, do Pentateuco ao silêncio entre os Testamentos.'**
  String get journeyAntigoTestamentoBody;

  /// No description provided for @journeyAt.
  ///
  /// In pt, this message translates to:
  /// **'aos {count} passos'**
  String journeyAt(String count);

  /// Locked trail on the area path
  ///
  /// In pt, this message translates to:
  /// **'Ainda além do horizonte'**
  String get journeyBeyondHorizon;

  /// No description provided for @journeyEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Jornada'**
  String get journeyEyebrow;

  /// No description provided for @journeyHere.
  ///
  /// In pt, this message translates to:
  /// **'Você está aqui'**
  String get journeyHere;

  /// No description provided for @journeyLineAntioch.
  ///
  /// In pt, this message translates to:
  /// **'Onde os discípulos foram chamados cristãos.'**
  String get journeyLineAntioch;

  /// No description provided for @journeyLineBabylon.
  ///
  /// In pt, this message translates to:
  /// **'Onde Daniel orou de janela aberta.'**
  String get journeyLineBabylon;

  /// No description provided for @journeyLineBeersheba.
  ///
  /// In pt, this message translates to:
  /// **'Onde Abraão invocou o Deus eterno.'**
  String get journeyLineBeersheba;

  /// No description provided for @journeyLineBethel.
  ///
  /// In pt, this message translates to:
  /// **'Onde Jacó sonhou com a escada.'**
  String get journeyLineBethel;

  /// No description provided for @journeyLineBethlehem.
  ///
  /// In pt, this message translates to:
  /// **'Onde o Menino nasceu.'**
  String get journeyLineBethlehem;

  /// No description provided for @journeyLineCapernaum.
  ///
  /// In pt, this message translates to:
  /// **'Onde Jesus morou e ensinou.'**
  String get journeyLineCapernaum;

  /// No description provided for @journeyLineCarmel.
  ///
  /// In pt, this message translates to:
  /// **'Onde o fogo desceu sobre o altar.'**
  String get journeyLineCarmel;

  /// No description provided for @journeyLineEden.
  ///
  /// In pt, this message translates to:
  /// **'Onde tudo começou.'**
  String get journeyLineEden;

  /// No description provided for @journeyLineEgypt.
  ///
  /// In pt, this message translates to:
  /// **'Onde José guardou pão para a fome.'**
  String get journeyLineEgypt;

  /// No description provided for @journeyLineElah.
  ///
  /// In pt, this message translates to:
  /// **'Onde Davi enfrentou o gigante.'**
  String get journeyLineElah;

  /// No description provided for @journeyLineGethsemane.
  ///
  /// In pt, this message translates to:
  /// **'Onde Jesus orou: seja feita a tua vontade.'**
  String get journeyLineGethsemane;

  /// No description provided for @journeyLineHaran.
  ///
  /// In pt, this message translates to:
  /// **'Onde Abraão ouviu: sai da tua terra.'**
  String get journeyLineHaran;

  /// No description provided for @journeyLineHebron.
  ///
  /// In pt, this message translates to:
  /// **'Onde Abraão armou suas tendas.'**
  String get journeyLineHebron;

  /// No description provided for @journeyLineJericho.
  ///
  /// In pt, this message translates to:
  /// **'Onde as muralhas caíram.'**
  String get journeyLineJericho;

  /// No description provided for @journeyLineJerusalem.
  ///
  /// In pt, this message translates to:
  /// **'Onde o túmulo ficou vazio.'**
  String get journeyLineJerusalem;

  /// No description provided for @journeyLineJordan.
  ///
  /// In pt, this message translates to:
  /// **'Onde o povo atravessou a seco.'**
  String get journeyLineJordan;

  /// No description provided for @journeyLineNazareth.
  ///
  /// In pt, this message translates to:
  /// **'Onde Jesus cresceu.'**
  String get journeyLineNazareth;

  /// No description provided for @journeyLineNewJerusalem.
  ///
  /// In pt, this message translates to:
  /// **'Onde Deus enxuga toda lágrima.'**
  String get journeyLineNewJerusalem;

  /// No description provided for @journeyLineNineveh.
  ///
  /// In pt, this message translates to:
  /// **'Onde Jonas pregou e a cidade ouviu.'**
  String get journeyLineNineveh;

  /// No description provided for @journeyLinePatmos.
  ///
  /// In pt, this message translates to:
  /// **'Onde João viu as visões do fim.'**
  String get journeyLinePatmos;

  /// No description provided for @journeyLineRedSea.
  ///
  /// In pt, this message translates to:
  /// **'Onde o mar se abriu.'**
  String get journeyLineRedSea;

  /// No description provided for @journeyLineRome.
  ///
  /// In pt, this message translates to:
  /// **'Onde Paulo pregou até o fim.'**
  String get journeyLineRome;

  /// No description provided for @journeyLineShechem.
  ///
  /// In pt, this message translates to:
  /// **'Onde Deus prometeu a terra a Abraão.'**
  String get journeyLineShechem;

  /// No description provided for @journeyLineShiloh.
  ///
  /// In pt, this message translates to:
  /// **'Onde Ana orou por um filho.'**
  String get journeyLineShiloh;

  /// No description provided for @journeyLineSinai.
  ///
  /// In pt, this message translates to:
  /// **'Onde a Lei foi dada.'**
  String get journeyLineSinai;

  /// No description provided for @journeyLineUr.
  ///
  /// In pt, this message translates to:
  /// **'De onde Abraão partiu.'**
  String get journeyLineUr;

  /// No description provided for @journeyLockedFinish.
  ///
  /// In pt, this message translates to:
  /// **'Termine {trail} para abrir'**
  String journeyLockedFinish(String trail);

  /// No description provided for @journeyLockedHint.
  ///
  /// In pt, this message translates to:
  /// **'Conclua a trilha anterior para liberar esta.'**
  String get journeyLockedHint;

  /// No description provided for @journeyModeAhead.
  ///
  /// In pt, this message translates to:
  /// **'{mode} à frente'**
  String journeyModeAhead(String mode);

  /// No description provided for @journeyModeInProgress.
  ///
  /// In pt, this message translates to:
  /// **'{mode} em curso'**
  String journeyModeInProgress(String mode);

  /// No description provided for @journeyNext.
  ///
  /// In pt, this message translates to:
  /// **'Próxima: {place} · faltam {count} passos'**
  String journeyNext(String place, int count);

  /// No description provided for @journeyNextShort.
  ///
  /// In pt, this message translates to:
  /// **'{count} até {place}'**
  String journeyNextShort(int count, String place);

  /// No description provided for @journeyNovoTestamentoBody.
  ///
  /// In pt, this message translates to:
  /// **'De Mateus ao Apocalipse: a vida de Jesus nos Evangelhos, o nascimento da igreja em Atos, as cartas às primeiras comunidades e a esperança da volta de Cristo.'**
  String get journeyNovoTestamentoBody;

  /// No description provided for @journeyNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora'**
  String get journeyNow;

  /// No description provided for @journeyOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir a jornada'**
  String get journeyOpen;

  /// Rótulo do marco de fase no mapa da área
  ///
  /// In pt, this message translates to:
  /// **'Fase {nn}'**
  String journeyPhase(String nn);

  /// No description provided for @journeyPlaceAntioch.
  ///
  /// In pt, this message translates to:
  /// **'Antioquia'**
  String get journeyPlaceAntioch;

  /// No description provided for @journeyPlaceBabylon.
  ///
  /// In pt, this message translates to:
  /// **'Babilônia'**
  String get journeyPlaceBabylon;

  /// No description provided for @journeyPlaceBeersheba.
  ///
  /// In pt, this message translates to:
  /// **'Berseba'**
  String get journeyPlaceBeersheba;

  /// No description provided for @journeyPlaceBethel.
  ///
  /// In pt, this message translates to:
  /// **'Betel'**
  String get journeyPlaceBethel;

  /// No description provided for @journeyPlaceBethlehem.
  ///
  /// In pt, this message translates to:
  /// **'Belém'**
  String get journeyPlaceBethlehem;

  /// No description provided for @journeyPlaceCapernaum.
  ///
  /// In pt, this message translates to:
  /// **'Cafarnaum'**
  String get journeyPlaceCapernaum;

  /// No description provided for @journeyPlaceCarmel.
  ///
  /// In pt, this message translates to:
  /// **'Carmelo'**
  String get journeyPlaceCarmel;

  /// No description provided for @journeyPlaceEden.
  ///
  /// In pt, this message translates to:
  /// **'Éden'**
  String get journeyPlaceEden;

  /// No description provided for @journeyPlaceEgypt.
  ///
  /// In pt, this message translates to:
  /// **'Egito'**
  String get journeyPlaceEgypt;

  /// No description provided for @journeyPlaceElah.
  ///
  /// In pt, this message translates to:
  /// **'Vale de Elá'**
  String get journeyPlaceElah;

  /// No description provided for @journeyPlaceGethsemane.
  ///
  /// In pt, this message translates to:
  /// **'Getsêmani'**
  String get journeyPlaceGethsemane;

  /// No description provided for @journeyPlaceHaran.
  ///
  /// In pt, this message translates to:
  /// **'Harã'**
  String get journeyPlaceHaran;

  /// No description provided for @journeyPlaceHebron.
  ///
  /// In pt, this message translates to:
  /// **'Hebrom'**
  String get journeyPlaceHebron;

  /// No description provided for @journeyPlaceJericho.
  ///
  /// In pt, this message translates to:
  /// **'Jericó'**
  String get journeyPlaceJericho;

  /// No description provided for @journeyPlaceJerusalem.
  ///
  /// In pt, this message translates to:
  /// **'Jerusalém'**
  String get journeyPlaceJerusalem;

  /// No description provided for @journeyPlaceJordan.
  ///
  /// In pt, this message translates to:
  /// **'Jordão'**
  String get journeyPlaceJordan;

  /// No description provided for @journeyPlaceNazareth.
  ///
  /// In pt, this message translates to:
  /// **'Nazaré'**
  String get journeyPlaceNazareth;

  /// No description provided for @journeyPlaceNewJerusalem.
  ///
  /// In pt, this message translates to:
  /// **'Nova Jerusalém'**
  String get journeyPlaceNewJerusalem;

  /// No description provided for @journeyPlaceNineveh.
  ///
  /// In pt, this message translates to:
  /// **'Nínive'**
  String get journeyPlaceNineveh;

  /// No description provided for @journeyPlacePatmos.
  ///
  /// In pt, this message translates to:
  /// **'Patmos'**
  String get journeyPlacePatmos;

  /// No description provided for @journeyPlaceRedSea.
  ///
  /// In pt, this message translates to:
  /// **'Mar Vermelho'**
  String get journeyPlaceRedSea;

  /// No description provided for @journeyPlaceRome.
  ///
  /// In pt, this message translates to:
  /// **'Roma'**
  String get journeyPlaceRome;

  /// No description provided for @journeyPlaceShechem.
  ///
  /// In pt, this message translates to:
  /// **'Siquém'**
  String get journeyPlaceShechem;

  /// No description provided for @journeyPlaceShiloh.
  ///
  /// In pt, this message translates to:
  /// **'Siló'**
  String get journeyPlaceShiloh;

  /// No description provided for @journeyPlaceSinai.
  ///
  /// In pt, this message translates to:
  /// **'Sinai'**
  String get journeyPlaceSinai;

  /// No description provided for @journeyPlaceUr.
  ///
  /// In pt, this message translates to:
  /// **'Ur'**
  String get journeyPlaceUr;

  /// Segunda linha do botão da estação atual quando a cena pede o Peregrino+. A primeira é commonContinue.
  ///
  /// In pt, this message translates to:
  /// **'com o Peregrino+'**
  String get journeyPlusCtaDetail;

  /// No description provided for @journeyReadDone.
  ///
  /// In pt, this message translates to:
  /// **'Você já leu {ref}'**
  String journeyReadDone(String ref);

  /// No description provided for @journeyReadLead.
  ///
  /// In pt, this message translates to:
  /// **'Cada lugar tem o capítulo onde aconteceu. Ler acende ele na aba Lidos.'**
  String get journeyReadLead;

  /// No description provided for @journeyReadRef.
  ///
  /// In pt, this message translates to:
  /// **'Ler {ref}'**
  String journeyReadRef(String ref);

  /// No description provided for @journeyScenesLeft.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 cena} other{Faltam {count} cenas}}'**
  String journeyScenesLeft(int count);

  /// No description provided for @journeySetPieceEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Nova parada da jornada'**
  String get journeySetPieceEyebrow;

  /// No description provided for @journeySheetLead.
  ///
  /// In pt, this message translates to:
  /// **'Cada passo leva você por um lugar da Bíblia, do Éden à Nova Jerusalém.'**
  String get journeySheetLead;

  /// No description provided for @journeySheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua jornada'**
  String get journeySheetTitle;

  /// No description provided for @journeySoonHint.
  ///
  /// In pt, this message translates to:
  /// **'Em breve · esta trilha ainda está sendo escrita.'**
  String get journeySoonHint;

  /// No description provided for @journeyStopNumber.
  ///
  /// In pt, this message translates to:
  /// **'Parada {number}'**
  String journeyStopNumber(int number);

  /// No description provided for @juntosAccept.
  ///
  /// In pt, this message translates to:
  /// **'Aceitar'**
  String get juntosAccept;

  /// No description provided for @juntosBeforeLeaveBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha quem vai conduzir o grupo depois de você.'**
  String get juntosBeforeLeaveBody;

  /// No description provided for @juntosBeforeLeaveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Antes de sair'**
  String get juntosBeforeLeaveTitle;

  /// No description provided for @juntosBondNotStudying.
  ///
  /// In pt, this message translates to:
  /// **'Sem caminhar'**
  String get juntosBondNotStudying;

  /// No description provided for @juntosBondNotYet.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não'**
  String get juntosBondNotYet;

  /// No description provided for @juntosBondYourTurn.
  ///
  /// In pt, this message translates to:
  /// **'Sua vez'**
  String get juntosBondYourTurn;

  /// No description provided for @juntosCallFromCaravan.
  ///
  /// In pt, this message translates to:
  /// **'Chamar alguém da Caravana'**
  String get juntosCallFromCaravan;

  /// No description provided for @juntosCancelInvite.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar convite'**
  String get juntosCancelInvite;

  /// No description provided for @juntosCancelInviteError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível cancelar o convite. Tente de novo.'**
  String get juntosCancelInviteError;

  /// No description provided for @juntosCaravanEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'O ranking aparece com pelo menos mais uma pessoa caminhando. Chame alguém para a caravana — ou comece por uma companhia.'**
  String get juntosCaravanEmptyBody;

  /// No description provided for @juntosCaravanEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'A caravana ainda é pequena'**
  String get juntosCaravanEmptyTitle;

  /// No description provided for @juntosCaravanInviteCta.
  ///
  /// In pt, this message translates to:
  /// **'Chamar para a caravana'**
  String get juntosCaravanInviteCta;

  /// No description provided for @juntosCaravanLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar a caravana. Puxe para atualizar.'**
  String get juntosCaravanLoadError;

  /// No description provided for @juntosCaravanMonthBody.
  ///
  /// In pt, this message translates to:
  /// **'Cada cena soma. Dia 1 zera tudo.'**
  String get juntosCaravanMonthBody;

  /// No description provided for @juntosCaravanMonthCloses.
  ///
  /// In pt, this message translates to:
  /// **'Fecha em'**
  String get juntosCaravanMonthCloses;

  /// No description provided for @juntosCaravanMonthTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem lidera o mês?'**
  String get juntosCaravanMonthTitle;

  /// No description provided for @juntosCaravanPilgrimsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 peregrino da caravana} other{{count} peregrinos da caravana}}'**
  String juntosCaravanPilgrimsCount(int count);

  /// No description provided for @juntosCaravanShareSubject.
  ///
  /// In pt, this message translates to:
  /// **'Te desafio no Stway'**
  String get juntosCaravanShareSubject;

  /// Share text the user sends from their own phone; first person, casual friend voice. No sender name (the recipient already sees who sent it).
  ///
  /// In pt, this message translates to:
  /// **'Sem pesquisar: quantos animais de cada espécie Noé levou na arca?\n\nSe respondeu um casal… errou. Dos animais puros foram sete casais. 😏 (Gênesis 7:2)\n\nÉ isso o Stway: você lê a cena e o quiz te pega no detalhe que você nunca reparou.\n\nTe desafio: uma semana caminhando comigo, todo dia. Topa?\n{url}'**
  String juntosCaravanShareText(String url);

  /// No description provided for @juntosCaravanSignInLive.
  ///
  /// In pt, this message translates to:
  /// **'Entre com Google para ver a caravana ao vivo.'**
  String get juntosCaravanSignInLive;

  /// No description provided for @juntosCaravanTimeout.
  ///
  /// In pt, this message translates to:
  /// **'A caravana demorou para responder. Puxe para atualizar.'**
  String get juntosCaravanTimeout;

  /// No description provided for @juntosChallengeCtaFornalha.
  ///
  /// In pt, this message translates to:
  /// **'Desafiar na Fornalha'**
  String get juntosChallengeCtaFornalha;

  /// No description provided for @juntosChallengeCtaScenes.
  ///
  /// In pt, this message translates to:
  /// **'Desafiar nas Cenas'**
  String get juntosChallengeCtaScenes;

  /// No description provided for @juntosChallengeExplainerBody.
  ///
  /// In pt, this message translates to:
  /// **'Mesmo modo, cada um na sua próxima cena, até domingo. Quem chegar ganha {reward} — se os dois chegarem, os dois ganham.'**
  String juntosChallengeExplainerBody(String reward);

  /// No description provided for @juntosChallengeExplainerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem chega até domingo?'**
  String get juntosChallengeExplainerTitle;

  /// No description provided for @juntosChallengeFornalhaCardBody.
  ///
  /// In pt, this message translates to:
  /// **'Fornalha de amanhã. Quem acertar mais dobra os passos do dia. Quem perder devolve metade.'**
  String get juntosChallengeFornalhaCardBody;

  /// No description provided for @juntosChallengeFornalhaStepOne.
  ///
  /// In pt, this message translates to:
  /// **'Mesma Fornalha'**
  String get juntosChallengeFornalhaStepOne;

  /// No description provided for @juntosChallengeFornalhaStepOneDetail.
  ///
  /// In pt, this message translates to:
  /// **'a de amanhã, para os dois'**
  String get juntosChallengeFornalhaStepOneDetail;

  /// No description provided for @juntosChallengeFornalhaStepThree.
  ///
  /// In pt, this message translates to:
  /// **'Perdeu'**
  String get juntosChallengeFornalhaStepThree;

  /// No description provided for @juntosChallengeFornalhaStepThreeDetail.
  ///
  /// In pt, this message translates to:
  /// **'devolve metade dos passos do dia'**
  String get juntosChallengeFornalhaStepThreeDetail;

  /// No description provided for @juntosChallengeFornalhaStepTwo.
  ///
  /// In pt, this message translates to:
  /// **'dobra o dia: até + {steps} passos'**
  String juntosChallengeFornalhaStepTwo(int steps);

  /// No description provided for @juntosChallengeFornalhaStepTwoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acertou mais'**
  String get juntosChallengeFornalhaStepTwoTitle;

  /// No description provided for @juntosChallengePickBody.
  ///
  /// In pt, this message translates to:
  /// **'Um contra um. Escolha a arena.'**
  String get juntosChallengePickBody;

  /// No description provided for @juntosChallengePickTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem você encara?'**
  String get juntosChallengePickTitle;

  /// No description provided for @juntosChallengeScenesCardBody.
  ///
  /// In pt, this message translates to:
  /// **'Os dois têm até domingo para fazer a próxima cena. Quem chegar dobra os passos da cena.'**
  String get juntosChallengeScenesCardBody;

  /// No description provided for @juntosChallengeScenesCardBodyUsed.
  ///
  /// In pt, this message translates to:
  /// **'Próxima cena até domingo. O dobro desta semana já foi; chegou, +{steps} passos. Segunda tem dobro de novo.'**
  String juntosChallengeScenesCardBodyUsed(int steps);

  /// No description provided for @juntosChallengeScenesStepOne.
  ///
  /// In pt, this message translates to:
  /// **'Mesmo modo'**
  String get juntosChallengeScenesStepOne;

  /// No description provided for @juntosChallengeScenesStepOneDetail.
  ///
  /// In pt, this message translates to:
  /// **'cada um faz a sua próxima cena'**
  String get juntosChallengeScenesStepOneDetail;

  /// No description provided for @juntosChallengeScenesStepThree.
  ///
  /// In pt, this message translates to:
  /// **'dobra a cena: até + {steps} passos'**
  String juntosChallengeScenesStepThree(int steps);

  /// No description provided for @juntosChallengeScenesStepThreeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem chegar'**
  String get juntosChallengeScenesStepThreeTitle;

  /// No description provided for @juntosChallengeScenesStepThreeUsed.
  ///
  /// In pt, this message translates to:
  /// **'dobro da semana já usado: + {steps} passos'**
  String juntosChallengeScenesStepThreeUsed(int steps);

  /// No description provided for @juntosChallengeScenesStepTwo.
  ///
  /// In pt, this message translates to:
  /// **'Até domingo'**
  String get juntosChallengeScenesStepTwo;

  /// No description provided for @juntosChallengeScenesStepTwoDetail.
  ///
  /// In pt, this message translates to:
  /// **'para fazer a próxima cena'**
  String get juntosChallengeScenesStepTwoDetail;

  /// No description provided for @juntosChallengeStepOne.
  ///
  /// In pt, this message translates to:
  /// **'Um contra um'**
  String get juntosChallengeStepOne;

  /// No description provided for @juntosChallengeStepOneDetail.
  ///
  /// In pt, this message translates to:
  /// **'você e quem você chamar, no mesmo modo'**
  String get juntosChallengeStepOneDetail;

  /// No description provided for @juntosChallengeStepThree.
  ///
  /// In pt, this message translates to:
  /// **'Quem vence'**
  String get juntosChallengeStepThree;

  /// No description provided for @juntosChallengeStepThreeDetail.
  ///
  /// In pt, this message translates to:
  /// **'ganha passos na cena ou na Fornalha'**
  String get juntosChallengeStepThreeDetail;

  /// No description provided for @juntosChallengeStepTwo.
  ///
  /// In pt, this message translates to:
  /// **'Um por vez'**
  String get juntosChallengeStepTwo;

  /// No description provided for @juntosChallengeStepTwoDetail.
  ///
  /// In pt, this message translates to:
  /// **'termine este para abrir outro'**
  String get juntosChallengeStepTwoDetail;

  /// No description provided for @juntosChoose.
  ///
  /// In pt, this message translates to:
  /// **'Escolher'**
  String get juntosChoose;

  /// Screen reader label for a tab with news.
  ///
  /// In pt, this message translates to:
  /// **'{label}, novidade'**
  String juntosChromeTabAlert(String label);

  /// No description provided for @juntosCloseConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar'**
  String get juntosCloseConfirm;

  /// No description provided for @juntosCloseRoomBody.
  ///
  /// In pt, this message translates to:
  /// **'O grupo fica inativo para todos: o código para de funcionar e ninguém registra mais nada. Membros, propósito e respostas continuam guardados, e você pode reabrir depois.'**
  String get juntosCloseRoomBody;

  /// No description provided for @juntosCloseRoomTitle.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar o grupo?'**
  String get juntosCloseRoomTitle;

  /// No description provided for @juntosCompanionEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'Chame alguém para caminhar com você. No dia em que os dois fazem a cena, o cordão cresce.'**
  String get juntosCompanionEmptyBody;

  /// No description provided for @juntosCompanionEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma companhia ainda'**
  String get juntosCompanionEmptyTitle;

  /// No description provided for @juntosCompanionExplainerRule.
  ///
  /// In pt, this message translates to:
  /// **'Os dois fazem a cena todo dia. Se um falta, o cordão arrebenta para os dois.'**
  String get juntosCompanionExplainerRule;

  /// No description provided for @juntosCompanionExplainerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem caminha com você?'**
  String get juntosCompanionExplainerTitle;

  /// No description provided for @juntosCompanionFallback.
  ///
  /// In pt, this message translates to:
  /// **'Companheiro'**
  String get juntosCompanionFallback;

  /// No description provided for @juntosCompanionTileCordDetail.
  ///
  /// In pt, this message translates to:
  /// **'+ {count} passos por dia juntos, e mais com 7, 30 e 100 dias'**
  String juntosCompanionTileCordDetail(int count);

  /// No description provided for @juntosCompanionTileCordTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cordão'**
  String get juntosCompanionTileCordTitle;

  /// No description provided for @juntosCompanionTilePlusDetail.
  ///
  /// In pt, this message translates to:
  /// **'1 mês grátis de Peregrino+ para você'**
  String get juntosCompanionTilePlusDetail;

  /// No description provided for @juntosCompanionTilePlusTitle.
  ///
  /// In pt, this message translates to:
  /// **'Assinou o Plus'**
  String get juntosCompanionTilePlusTitle;

  /// No description provided for @juntosCompanionTileSceneDetail.
  ///
  /// In pt, this message translates to:
  /// **'de quem você chamar: + {count} passos para você'**
  String juntosCompanionTileSceneDetail(int count);

  /// No description provided for @juntosCompanionTileSceneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Primeira cena'**
  String get juntosCompanionTileSceneTitle;

  /// No description provided for @juntosCompanionYourTurn.
  ///
  /// In pt, this message translates to:
  /// **'{name} já fez a cena. Falta você.'**
  String juntosCompanionYourTurn(String name);

  /// No description provided for @juntosCompanionYourTurnCta.
  ///
  /// In pt, this message translates to:
  /// **'Fazer a cena agora'**
  String get juntosCompanionYourTurnCta;

  /// No description provided for @juntosCompanionsOfflineBody.
  ///
  /// In pt, this message translates to:
  /// **'Entre com Google para caminhar com alguém de verdade.'**
  String get juntosCompanionsOfflineBody;

  /// No description provided for @juntosCompanionsOfflineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Companhia precisa da nuvem'**
  String get juntosCompanionsOfflineTitle;

  /// No description provided for @juntosConnecting.
  ///
  /// In pt, this message translates to:
  /// **'Conectando…'**
  String get juntosConnecting;

  /// No description provided for @juntosCreateInviteError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível criar o convite. Tente de novo.'**
  String get juntosCreateInviteError;

  /// No description provided for @juntosCreateRoom.
  ///
  /// In pt, this message translates to:
  /// **'Criar grupo'**
  String get juntosCreateRoom;

  /// No description provided for @juntosDeclineInviteError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível recusar o convite. Tente de novo.'**
  String get juntosDeclineInviteError;

  /// No description provided for @juntosEditRoomTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar grupo'**
  String get juntosEditRoomTitle;

  /// No description provided for @juntosFirstMilestone.
  ///
  /// In pt, this message translates to:
  /// **'Primeiro marco: {count} dias juntos'**
  String juntosFirstMilestone(int count);

  /// Corpo do card de Juntos para visitante
  ///
  /// In pt, this message translates to:
  /// **'A Caravana, a companhia e os grupos ficam na sua conta. Entre para ver quem está no caminho com você.'**
  String get juntosGuestBody;

  /// Botão do card de Juntos para visitante
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get juntosGuestCta;

  /// Juntos para visitante (sem conta)
  ///
  /// In pt, this message translates to:
  /// **'Caminhe junto'**
  String get juntosGuestTitle;

  /// No description provided for @juntosHaveCode.
  ///
  /// In pt, this message translates to:
  /// **'Tenho um código'**
  String get juntosHaveCode;

  /// No description provided for @juntosInboxNews.
  ///
  /// In pt, this message translates to:
  /// **'Novidades · {count}'**
  String juntosInboxNews(int count);

  /// No description provided for @juntosIntroCaravanDemoLabel.
  ///
  /// In pt, this message translates to:
  /// **'A etapa do mês'**
  String get juntosIntroCaravanDemoLabel;

  /// No description provided for @juntosIntroCaravanHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém caminha sozinho'**
  String get juntosIntroCaravanHeadline;

  /// No description provided for @juntosIntroCaravanLead.
  ///
  /// In pt, this message translates to:
  /// **'A caravana é todo mundo que caminha no Stway neste mês. Cada cena sua conta para você e empurra o grupo todo até o postal do mês.'**
  String get juntosIntroCaravanLead;

  /// No description provided for @juntosIntroCaravanTileLevel.
  ///
  /// In pt, this message translates to:
  /// **'Seu nível'**
  String get juntosIntroCaravanTileLevel;

  /// No description provided for @juntosIntroCaravanTileLevelDetail.
  ///
  /// In pt, this message translates to:
  /// **'{scenes} cenas novas na semana é semana firme; {weeks} firmes e você sobe'**
  String juntosIntroCaravanTileLevelDetail(int scenes, int weeks);

  /// No description provided for @juntosIntroCaravanTilePostcard.
  ///
  /// In pt, this message translates to:
  /// **'Postal do mês'**
  String get juntosIntroCaravanTilePostcard;

  /// No description provided for @juntosIntroCaravanTilePostcardDetail.
  ///
  /// In pt, this message translates to:
  /// **'a caravana bate a meta e quem fez {count} cenas no mês ganha o postal'**
  String juntosIntroCaravanTilePostcardDetail(int count);

  /// No description provided for @juntosIntroCaravanTileRank.
  ///
  /// In pt, this message translates to:
  /// **'Ranking do mês'**
  String get juntosIntroCaravanTileRank;

  /// No description provided for @juntosIntroCaravanTileRankDetail.
  ///
  /// In pt, this message translates to:
  /// **'seus passos do mês; no dia 1 todo mundo volta ao zero'**
  String get juntosIntroCaravanTileRankDetail;

  /// No description provided for @juntosIntroChallengeAnan.
  ///
  /// In pt, this message translates to:
  /// **'Você chama, escolhe a arena e a gente vê quem vence.'**
  String get juntosIntroChallengeAnan;

  /// No description provided for @juntosIntroChallengeDemoLabel.
  ///
  /// In pt, this message translates to:
  /// **'Cenas · até domingo'**
  String get juntosIntroChallengeDemoLabel;

  /// No description provided for @juntosIntroChallengeHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Um contra um'**
  String get juntosIntroChallengeHeadline;

  /// No description provided for @juntosIntroChallengeLead.
  ///
  /// In pt, this message translates to:
  /// **'Chame alguém que joga no mesmo modo que você e escolha a arena: Cenas, até domingo, ou a Fornalha de amanhã.'**
  String get juntosIntroChallengeLead;

  /// No description provided for @juntosIntroChallengeTileFornalha.
  ///
  /// In pt, this message translates to:
  /// **'Fornalha'**
  String get juntosIntroChallengeTileFornalha;

  /// No description provided for @juntosIntroChallengeTileFornalhaDetail.
  ///
  /// In pt, this message translates to:
  /// **'a de amanhã: quem acertar mais dobra os passos (até + {steps} passos); quem perder devolve metade'**
  String juntosIntroChallengeTileFornalhaDetail(int steps);

  /// No description provided for @juntosIntroChallengeTileScenes.
  ///
  /// In pt, this message translates to:
  /// **'Cenas'**
  String get juntosIntroChallengeTileScenes;

  /// No description provided for @juntosIntroChallengeTileScenesDetail.
  ///
  /// In pt, this message translates to:
  /// **'próxima cena até domingo; chegou, dobra os passos: até + {steps} passos (1x por semana)'**
  String juntosIntroChallengeTileScenesDetail(int steps);

  /// No description provided for @juntosIntroChallengeTileWho.
  ///
  /// In pt, this message translates to:
  /// **'Com quem'**
  String get juntosIntroChallengeTileWho;

  /// No description provided for @juntosIntroChallengeTileWhoDetail.
  ///
  /// In pt, this message translates to:
  /// **'alguém da Caravana que joga no seu modo'**
  String get juntosIntroChallengeTileWhoDetail;

  /// No description provided for @juntosIntroCompanionAnan.
  ///
  /// In pt, this message translates to:
  /// **'“O cordão de três dobras não se rompe com facilidade.” Eclesiastes 4:12'**
  String get juntosIntroCompanionAnan;

  /// No description provided for @juntosIntroCompanionDemoLabel.
  ///
  /// In pt, this message translates to:
  /// **'Dias seguidos juntos · passos a mais'**
  String get juntosIntroCompanionDemoLabel;

  /// No description provided for @juntosIntroCompanionHeadline.
  ///
  /// In pt, this message translates to:
  /// **'O cordão de três dobras'**
  String get juntosIntroCompanionHeadline;

  /// No description provided for @juntosIntroCompanionLead.
  ///
  /// In pt, this message translates to:
  /// **'Chame alguém para caminhar com você. Os dois fazem a cena todo dia e o cordão cresce. Se um falta, ele arrebenta para os dois. Voltaram os dois no dia seguinte? O cordão é reatado (1 vez por mês).'**
  String get juntosIntroCompanionLead;

  /// No description provided for @juntosIntroCompanionTileDay.
  ///
  /// In pt, this message translates to:
  /// **'Todo dia'**
  String get juntosIntroCompanionTileDay;

  /// No description provided for @juntosIntroCompanionTileDayDetail.
  ///
  /// In pt, this message translates to:
  /// **'os dois fizeram a cena: + {count} passos para cada um'**
  String juntosIntroCompanionTileDayDetail(int count);

  /// No description provided for @juntosIntroCompanionTileLong.
  ///
  /// In pt, this message translates to:
  /// **'Dias juntos'**
  String get juntosIntroCompanionTileLong;

  /// No description provided for @juntosIntroCompanionTileLongDetail.
  ///
  /// In pt, this message translates to:
  /// **'com 7, 30, 100 e 365 dias seguidos: até + {max} passos'**
  String juntosIntroCompanionTileLongDetail(int max);

  /// No description provided for @juntosIntroCompanionTileMonth.
  ///
  /// In pt, this message translates to:
  /// **'Todo mês'**
  String get juntosIntroCompanionTileMonth;

  /// No description provided for @juntosIntroCompanionTileMonthDetail.
  ///
  /// In pt, this message translates to:
  /// **'um bônus que cresce: + {first}, + {second}… até + {max} passos'**
  String juntosIntroCompanionTileMonthDetail(int first, int second, int max);

  /// No description provided for @juntosIntroCta.
  ///
  /// In pt, this message translates to:
  /// **'Vamos juntos'**
  String get juntosIntroCta;

  /// No description provided for @juntosIntroDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String juntosIntroDays(int count);

  /// No description provided for @juntosIntroGroupsAnan.
  ///
  /// In pt, this message translates to:
  /// **'Célula, discipulado, EBD ou família: caminhando junto, ninguém fica para trás.'**
  String get juntosIntroGroupsAnan;

  /// No description provided for @juntosIntroGroupsDemoLabel.
  ///
  /// In pt, this message translates to:
  /// **'Metade fez a cena, o baú abre'**
  String get juntosIntroGroupsDemoLabel;

  /// No description provided for @juntosIntroGroupsLead.
  ///
  /// In pt, this message translates to:
  /// **'Um grupo fechado, com líder que marca a cena e a leitura da semana; cada um vai no seu ritmo e o grupo vê quem já chegou.'**
  String get juntosIntroGroupsLead;

  /// No description provided for @juntosIntroGroupsTileSeal.
  ///
  /// In pt, this message translates to:
  /// **'Selo de constância'**
  String get juntosIntroGroupsTileSeal;

  /// No description provided for @juntosIntroGroupsTileSealDetail.
  ///
  /// In pt, this message translates to:
  /// **'quem fez tudo o que o líder marcou ganha o selo da semana'**
  String get juntosIntroGroupsTileSealDetail;

  /// No description provided for @juntosIntroGroupsTileWeek.
  ///
  /// In pt, this message translates to:
  /// **'Semana do grupo'**
  String get juntosIntroGroupsTileWeek;

  /// No description provided for @juntosIntroGroupsTileWeekDetail.
  ///
  /// In pt, this message translates to:
  /// **'o líder marca a cena e a leitura até a reunião'**
  String get juntosIntroGroupsTileWeekDetail;

  /// No description provided for @juntosIntroStepsShort.
  ///
  /// In pt, this message translates to:
  /// **'+ {count}'**
  String juntosIntroStepsShort(int count);

  /// No description provided for @juntosInviteAdventBody.
  ///
  /// In pt, this message translates to:
  /// **'Juntos, o presente sobe. Quem conclui as cenas ganha Peregrino+:'**
  String get juntosInviteAdventBody;

  /// No description provided for @juntosInviteAdventTitle.
  ///
  /// In pt, this message translates to:
  /// **'Chame alguém para o Advento'**
  String get juntosInviteAdventTitle;

  /// No description provided for @juntosInviteCompanion.
  ///
  /// In pt, this message translates to:
  /// **'Chamar um companheiro'**
  String get juntosInviteCompanion;

  /// No description provided for @juntosInviteReferralCap.
  ///
  /// In pt, this message translates to:
  /// **'Cada pessoa que assinar é 1 mês a mais, até 12 meses por ano.'**
  String get juntosInviteReferralCap;

  /// No description provided for @juntosInviteReferralEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Convite que vira presente'**
  String get juntosInviteReferralEyebrow;

  /// No description provided for @juntosInviteReferralHow.
  ///
  /// In pt, this message translates to:
  /// **'Vale o convite da Companhia e do grupo.'**
  String get juntosInviteReferralHow;

  /// No description provided for @juntosInviteReferralTitle.
  ///
  /// In pt, this message translates to:
  /// **'Convide alguém para caminhar com você'**
  String get juntosInviteReferralTitle;

  /// No description provided for @juntosInviteShort.
  ///
  /// In pt, this message translates to:
  /// **'Chamar'**
  String get juntosInviteShort;

  /// No description provided for @juntosJoin.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get juntosJoin;

  /// No description provided for @juntosJoinError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar. Tente de novo.'**
  String get juntosJoinError;

  /// No description provided for @juntosJoinRoomHint.
  ///
  /// In pt, this message translates to:
  /// **'Código que você recebeu'**
  String get juntosJoinRoomHint;

  /// No description provided for @juntosJoinRoomTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entrar no grupo'**
  String get juntosJoinRoomTitle;

  /// No description provided for @juntosLeader.
  ///
  /// In pt, this message translates to:
  /// **'Líder'**
  String get juntosLeader;

  /// No description provided for @juntosLeaveAllCompanionsBody.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{A companhia termina. Você fica sem companheiro.} other{As {count} companhias terminam. Você fica sem companheiro.}}'**
  String juntosLeaveAllCompanionsBody(int count);

  /// No description provided for @juntosLeaveAllCompanionsCta.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar todas as companhias'**
  String get juntosLeaveAllCompanionsCta;

  /// No description provided for @juntosLeaveAllCompanionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar todas as companhias?'**
  String get juntosLeaveAllCompanionsTitle;

  /// No description provided for @juntosLeaveAllConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar todas'**
  String get juntosLeaveAllConfirm;

  /// No description provided for @juntosLeaveCompanionBody.
  ///
  /// In pt, this message translates to:
  /// **'A companhia com esta pessoa termina. A caravana continua.'**
  String get juntosLeaveCompanionBody;

  /// No description provided for @juntosLeaveCompanionCta.
  ///
  /// In pt, this message translates to:
  /// **'Sair da companhia'**
  String get juntosLeaveCompanionCta;

  /// No description provided for @juntosLeaveCompanionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair da companhia?'**
  String get juntosLeaveCompanionTitle;

  /// No description provided for @juntosLeaveConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get juntosLeaveConfirm;

  /// No description provided for @juntosLeaveRoomBody.
  ///
  /// In pt, this message translates to:
  /// **'Você sai da lista. Para voltar, use o código de novo.'**
  String get juntosLeaveRoomBody;

  /// No description provided for @juntosLeaveRoomTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair do grupo?'**
  String get juntosLeaveRoomTitle;

  /// No description provided for @juntosLevelSteady.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {total} semanas firmes para {next}'**
  String juntosLevelSteady(int count, int total, String next);

  /// No description provided for @juntosLevelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu nível · {tier}'**
  String juntosLevelTitle(String tier);

  /// No description provided for @juntosLevelTop.
  ///
  /// In pt, this message translates to:
  /// **'Você chegou ao nível mais alto'**
  String get juntosLevelTop;

  /// No description provided for @juntosLevelWeek.
  ///
  /// In pt, this message translates to:
  /// **'Esta semana: {count} de {goal} cenas novas'**
  String juntosLevelWeek(int count, int goal);

  /// No description provided for @juntosLevelWeekDone.
  ///
  /// In pt, this message translates to:
  /// **'Semana firme garantida'**
  String get juntosLevelWeekDone;

  /// No description provided for @juntosMilestoneLeft.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 para o marco de {next}} other{Faltam {count} para o marco de {next}}}'**
  String juntosMilestoneLeft(int count, int next);

  /// No description provided for @juntosNextMilestone.
  ///
  /// In pt, this message translates to:
  /// **'Próximo marco: {count} dias'**
  String juntosNextMilestone(int count);

  /// No description provided for @juntosOnlineSemantics.
  ///
  /// In pt, this message translates to:
  /// **'{countLabel}. Ver quem está por aqui'**
  String juntosOnlineSemantics(String countLabel);

  /// No description provided for @juntosOpenInvite.
  ///
  /// In pt, this message translates to:
  /// **'Convite aberto'**
  String get juntosOpenInvite;

  /// No description provided for @juntosOpenInviteMissing.
  ///
  /// In pt, this message translates to:
  /// **'Falta uma pessoa do outro lado'**
  String get juntosOpenInviteMissing;

  /// No description provided for @juntosOrInviteCompanion.
  ///
  /// In pt, this message translates to:
  /// **'Ou chamar um companheiro'**
  String get juntosOrInviteCompanion;

  /// No description provided for @juntosRoomBenefitChest.
  ///
  /// In pt, this message translates to:
  /// **'Baú do grupo'**
  String get juntosRoomBenefitChest;

  /// No description provided for @juntosRoomBenefitChestDetail.
  ///
  /// In pt, this message translates to:
  /// **'metade do grupo fez a cena: + {count} passos para você'**
  String juntosRoomBenefitChestDetail(int count);

  /// No description provided for @juntosRoomBenefitList.
  ///
  /// In pt, this message translates to:
  /// **'Lista'**
  String get juntosRoomBenefitList;

  /// No description provided for @juntosRoomBenefitListDetail.
  ///
  /// In pt, this message translates to:
  /// **'quem já fez a cena e, para quem sumiu, você acena'**
  String get juntosRoomBenefitListDetail;

  /// No description provided for @juntosRoomBenefitStudy.
  ///
  /// In pt, this message translates to:
  /// **'Mesma cena'**
  String get juntosRoomBenefitStudy;

  /// No description provided for @juntosRoomBenefitStudyDetail.
  ///
  /// In pt, this message translates to:
  /// **'a mesma cena da semana para o grupo todo'**
  String get juntosRoomBenefitStudyDetail;

  /// No description provided for @juntosRoomChestAlready.
  ///
  /// In pt, this message translates to:
  /// **'Baú já coletado nesta semana'**
  String get juntosRoomChestAlready;

  /// No description provided for @juntosRoomChestClaimed.
  ///
  /// In pt, this message translates to:
  /// **'Baú do grupo · +{count} passos'**
  String juntosRoomChestClaimed(int count);

  /// No description provided for @juntosRoomChestOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o baú do grupo · +{count} passos'**
  String juntosRoomChestOpen(int count);

  /// No description provided for @juntosRoomFull.
  ///
  /// In pt, this message translates to:
  /// **'Grupo cheio. Para mais gente, abra outro grupo.'**
  String get juntosRoomFull;

  /// No description provided for @juntosRoomGoalHint.
  ///
  /// In pt, this message translates to:
  /// **'Soma da semana. Em branco, tira a meta.'**
  String get juntosRoomGoalHint;

  /// No description provided for @juntosRoomGoalLabel.
  ///
  /// In pt, this message translates to:
  /// **'Meta do grupo'**
  String get juntosRoomGoalLabel;

  /// No description provided for @juntosRoomGoalProgress.
  ///
  /// In pt, this message translates to:
  /// **'{sum} / {goal} passos'**
  String juntosRoomGoalProgress(int sum, int goal);

  /// No description provided for @juntosRoomGoalTitle.
  ///
  /// In pt, this message translates to:
  /// **'Meta de passos do grupo'**
  String get juntosRoomGoalTitle;

  /// No description provided for @juntosRoomJoinError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar no grupo. Tente de novo.'**
  String get juntosRoomJoinError;

  /// No description provided for @juntosRoomJoined.
  ///
  /// In pt, this message translates to:
  /// **'Você entrou em {name}.'**
  String juntosRoomJoined(String name);

  /// No description provided for @juntosRoomJoinedGeneric.
  ///
  /// In pt, this message translates to:
  /// **'Você entrou no grupo.'**
  String get juntosRoomJoinedGeneric;

  /// No description provided for @juntosRoomOptions.
  ///
  /// In pt, this message translates to:
  /// **'Opções do grupo'**
  String get juntosRoomOptions;

  /// Share text sent from the user's own phone: first person, Bible gotcha hook first, no sender name.
  ///
  /// In pt, this message translates to:
  /// **'Sem pesquisar: qual fruta Eva comeu?\n\nSe respondeu maçã… a Bíblia não diz. 😏 (Gênesis 3:6)\n\nÉ isso o Stway: você lê a cena e o quiz te pega no detalhe.\n\nBora pro nosso grupo \"{name}\"? A gente vê quem não deixa a semana passar em branco 👀\n{url}\n(ou com o código {code})\n\nAinda não tem o app? {storeUrl}'**
  String juntosRoomShareText(
    String name,
    String url,
    String code,
    String storeUrl,
  );

  /// No description provided for @juntosRoomStudySet.
  ///
  /// In pt, this message translates to:
  /// **'Cena marcada para o grupo'**
  String get juntosRoomStudySet;

  /// No description provided for @juntosRoomStudySetError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível marcar a cena. Tente de novo.'**
  String get juntosRoomStudySetError;

  /// No description provided for @juntosRoomTodayCount.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} fizeram a cena hoje'**
  String juntosRoomTodayCount(int done, int total);

  /// No description provided for @juntosRoomTodayMissingYou.
  ///
  /// In pt, this message translates to:
  /// **'Falta você'**
  String get juntosRoomTodayMissingYou;

  /// No description provided for @juntosRoomWeekLabel.
  ///
  /// In pt, this message translates to:
  /// **'Semana do grupo'**
  String get juntosRoomWeekLabel;

  /// No description provided for @juntosRoomsEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'Um grupo fechado: célula, discipulado ou EBD. Marque a cena da semana e veja quem já chegou — o convite vai no app ou no WhatsApp.'**
  String get juntosRoomsEmptyBody;

  /// No description provided for @juntosRoomsEmptyEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Célula · Discipulado · EBD'**
  String get juntosRoomsEmptyEyebrow;

  /// No description provided for @juntosRoomsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'O grupo no mesmo caminho'**
  String get juntosRoomsEmptyTitle;

  /// No description provided for @juntosRoomsOfflineBody.
  ///
  /// In pt, this message translates to:
  /// **'O grupo fica na sua conta. Entre com Google para criar ou usar um código.'**
  String get juntosRoomsOfflineBody;

  /// No description provided for @juntosRoomsOfflineFoot.
  ///
  /// In pt, this message translates to:
  /// **'Sem login, o código não funciona'**
  String get juntosRoomsOfflineFoot;

  /// No description provided for @juntosRoomsOfflineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre para criar o grupo'**
  String get juntosRoomsOfflineTitle;

  /// No description provided for @juntosSeenToday.
  ///
  /// In pt, this message translates to:
  /// **'Visto hoje'**
  String get juntosSeenToday;

  /// No description provided for @juntosShowQrShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get juntosShowQrShare;

  /// No description provided for @juntosSomeone.
  ///
  /// In pt, this message translates to:
  /// **'Alguém'**
  String get juntosSomeone;

  /// No description provided for @juntosStudyToday.
  ///
  /// In pt, this message translates to:
  /// **'Caminhar hoje'**
  String get juntosStudyToday;

  /// No description provided for @juntosStudyingNow.
  ///
  /// In pt, this message translates to:
  /// **'Por aqui hoje'**
  String get juntosStudyingNow;

  /// No description provided for @juntosSwitchRoomBody.
  ///
  /// In pt, this message translates to:
  /// **'Você sai do grupo em que está agora.'**
  String get juntosSwitchRoomBody;

  /// No description provided for @juntosSwitchRoomTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entrar em {name}?'**
  String juntosSwitchRoomTitle(String name);

  /// No description provided for @juntosTabCaravan.
  ///
  /// In pt, this message translates to:
  /// **'Caravana'**
  String get juntosTabCaravan;

  /// No description provided for @juntosTabChallenge.
  ///
  /// In pt, this message translates to:
  /// **'Desafio'**
  String get juntosTabChallenge;

  /// No description provided for @juntosTabCompanion.
  ///
  /// In pt, this message translates to:
  /// **'Companhia'**
  String get juntosTabCompanion;

  /// No description provided for @juntosTabGroups.
  ///
  /// In pt, this message translates to:
  /// **'Grupos'**
  String get juntosTabGroups;

  /// No description provided for @juntosThisWeek.
  ///
  /// In pt, this message translates to:
  /// **'Esta semana'**
  String get juntosThisWeek;

  /// No description provided for @juntosTogetherLegend.
  ///
  /// In pt, this message translates to:
  /// **'juntos'**
  String get juntosTogetherLegend;

  /// No description provided for @juntosTogetherOfSeven.
  ///
  /// In pt, this message translates to:
  /// **'{count} de 7 juntos'**
  String juntosTogetherOfSeven(int count);

  /// No description provided for @juntosTransferBody.
  ///
  /// In pt, this message translates to:
  /// **'Quem assumir marca a cena, a meta e acena para o grupo. Você continua na lista.'**
  String get juntosTransferBody;

  /// No description provided for @juntosTransferDone.
  ///
  /// In pt, this message translates to:
  /// **'{name} agora conduz o grupo'**
  String juntosTransferDone(String name);

  /// No description provided for @juntosTransferError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível passar a liderança. Tente de novo.'**
  String get juntosTransferError;

  /// No description provided for @juntosTransferTitle.
  ///
  /// In pt, this message translates to:
  /// **'Passar a liderança'**
  String get juntosTransferTitle;

  /// No description provided for @juntosWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando'**
  String get juntosWaiting;

  /// No description provided for @juntosWalkedToday.
  ///
  /// In pt, this message translates to:
  /// **'Caminhou hoje'**
  String get juntosWalkedToday;

  /// No description provided for @juntosWaveAt.
  ///
  /// In pt, this message translates to:
  /// **'Acenar para {name}'**
  String juntosWaveAt(String name);

  /// No description provided for @juntosWaveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível acenar. Tente de novo.'**
  String get juntosWaveError;

  /// No description provided for @juntosWavedAt.
  ///
  /// In pt, this message translates to:
  /// **'Você acenou para {name}'**
  String juntosWavedAt(String name);

  /// No description provided for @juntosWavedAtYou.
  ///
  /// In pt, this message translates to:
  /// **'{name} acenou para você'**
  String juntosWavedAtYou(String name);

  /// No description provided for @juntosWho.
  ///
  /// In pt, this message translates to:
  /// **'Quem?'**
  String get juntosWho;

  /// No description provided for @languageCaptionDevice.
  ///
  /// In pt, this message translates to:
  /// **'Usa o idioma do aparelho.'**
  String get languageCaptionDevice;

  /// No description provided for @languageCaptionEn.
  ///
  /// In pt, this message translates to:
  /// **'Inglês (Estados Unidos).'**
  String get languageCaptionEn;

  /// No description provided for @languageCaptionEs.
  ///
  /// In pt, this message translates to:
  /// **'Espanhol (Espanha).'**
  String get languageCaptionEs;

  /// No description provided for @languageCaptionPt.
  ///
  /// In pt, this message translates to:
  /// **'Português do Brasil.'**
  String get languageCaptionPt;

  /// No description provided for @languageDevice.
  ///
  /// In pt, this message translates to:
  /// **'Do aparelho'**
  String get languageDevice;

  /// No description provided for @languageHint.
  ///
  /// In pt, this message translates to:
  /// **'Os textos das trilhas e a Bíblia continuam em português por enquanto.'**
  String get languageHint;

  /// No description provided for @languageSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Em que língua a gente conversa?'**
  String get languageSheetTitle;

  /// No description provided for @languageShortDevice.
  ///
  /// In pt, this message translates to:
  /// **'Auto'**
  String get languageShortDevice;

  /// No description provided for @languageShortEn.
  ///
  /// In pt, this message translates to:
  /// **'EN'**
  String get languageShortEn;

  /// No description provided for @languageShortEs.
  ///
  /// In pt, this message translates to:
  /// **'ES'**
  String get languageShortEs;

  /// No description provided for @languageShortPt.
  ///
  /// In pt, this message translates to:
  /// **'PT'**
  String get languageShortPt;

  /// No description provided for @languageTitle.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get languageTitle;

  /// No description provided for @layerCount.
  ///
  /// In pt, this message translates to:
  /// **'{done} de 3 leituras'**
  String layerCount(int done);

  /// No description provided for @layerDeeperCta.
  ///
  /// In pt, this message translates to:
  /// **'Ir mais a fundo'**
  String get layerDeeperCta;

  /// No description provided for @layerDeeperHint.
  ///
  /// In pt, this message translates to:
  /// **'A mesma cena, agora em {name}'**
  String layerDeeperHint(String name);

  /// No description provided for @layerDescend.
  ///
  /// In pt, this message translates to:
  /// **'Continuar em {name}'**
  String layerDescend(String name);

  /// No description provided for @layerDone.
  ///
  /// In pt, this message translates to:
  /// **'Lida'**
  String get layerDone;

  /// No description provided for @layerEarnedSteps.
  ///
  /// In pt, this message translates to:
  /// **'Você ganhou {steps} passos nesta leitura.'**
  String layerEarnedSteps(int steps);

  /// No description provided for @layerLockedAfter.
  ///
  /// In pt, this message translates to:
  /// **'Abre depois de {name}'**
  String layerLockedAfter(String name);

  /// No description provided for @layerOpen.
  ///
  /// In pt, this message translates to:
  /// **'Aberta'**
  String get layerOpen;

  /// No description provided for @layerReplay.
  ///
  /// In pt, this message translates to:
  /// **'Continuar em {name}'**
  String layerReplay(String name);

  /// Folha de modos: camada já feita, quanto rende refazer (35%); ícone de refazer ao lado indica a releitura
  ///
  /// In pt, this message translates to:
  /// **'até {steps} passos'**
  String layerReplaySteps(int steps);

  /// No description provided for @layerSheetEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Leituras desta cena'**
  String get layerSheetEyebrow;

  /// Folha de modos da cena: teto de passos da cena naquele modo
  ///
  /// In pt, this message translates to:
  /// **'até {steps} passos'**
  String layerWorthSteps(int steps);

  /// No description provided for @leagueActiveToday.
  ///
  /// In pt, this message translates to:
  /// **'Caminhou · por aqui'**
  String get leagueActiveToday;

  /// No description provided for @leagueBonusEncourage.
  ///
  /// In pt, this message translates to:
  /// **'+{count} passos de encorajamento'**
  String leagueBonusEncourage(int count);

  /// No description provided for @leagueDriftUp.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Subiu 1 posição hoje} other{Subiu {count} posições hoje}}'**
  String leagueDriftUp(int count);

  /// No description provided for @leagueLevelUpBodyOnly.
  ///
  /// In pt, this message translates to:
  /// **'Agora você caminha no nível\n{tier}'**
  String leagueLevelUpBodyOnly(String tier);

  /// No description provided for @leagueLevelUpTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você subiu de nível'**
  String get leagueLevelUpTitle;

  /// No description provided for @leaguePromotedLevelOnly.
  ///
  /// In pt, this message translates to:
  /// **'Agora no nível {tier}'**
  String leaguePromotedLevelOnly(String tier);

  /// No description provided for @leaguePromotedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você subiu para {tier}'**
  String leaguePromotedTitle(String tier);

  /// No description provided for @leagueRoleLeader.
  ///
  /// In pt, this message translates to:
  /// **'Líder'**
  String get leagueRoleLeader;

  /// No description provided for @leagueRolePodium.
  ///
  /// In pt, this message translates to:
  /// **'Pódio'**
  String get leagueRolePodium;

  /// No description provided for @leagueRoleVice.
  ///
  /// In pt, this message translates to:
  /// **'Vice'**
  String get leagueRoleVice;

  /// No description provided for @leagueSeenDate.
  ///
  /// In pt, this message translates to:
  /// **'Visto {date}'**
  String leagueSeenDate(String date);

  /// No description provided for @leagueSeenOn.
  ///
  /// In pt, this message translates to:
  /// **'Visto em {date}'**
  String leagueSeenOn(String date);

  /// No description provided for @leagueSeenToday.
  ///
  /// In pt, this message translates to:
  /// **'Visto hoje'**
  String get leagueSeenToday;

  /// No description provided for @leagueSeenTodayWalked.
  ///
  /// In pt, this message translates to:
  /// **'Visto hoje · caminhou {date}'**
  String leagueSeenTodayWalked(String date);

  /// No description provided for @leagueStudying.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 por aqui} =1{1 por aqui} other{{count} por aqui}}'**
  String leagueStudying(int count);

  /// No description provided for @leagueTierCedro.
  ///
  /// In pt, this message translates to:
  /// **'Cedro'**
  String get leagueTierCedro;

  /// No description provided for @leagueTierEstrela.
  ///
  /// In pt, this message translates to:
  /// **'Estrela'**
  String get leagueTierEstrela;

  /// No description provided for @leagueTierOliveira.
  ///
  /// In pt, this message translates to:
  /// **'Oliveira'**
  String get leagueTierOliveira;

  /// No description provided for @leagueTierSemente.
  ///
  /// In pt, this message translates to:
  /// **'Semente'**
  String get leagueTierSemente;

  /// No description provided for @leagueTierVideira.
  ///
  /// In pt, this message translates to:
  /// **'Videira'**
  String get leagueTierVideira;

  /// No description provided for @leagueWalkedDate.
  ///
  /// In pt, this message translates to:
  /// **'Caminhou {date}'**
  String leagueWalkedDate(String date);

  /// No description provided for @leagueWalkedSeen.
  ///
  /// In pt, this message translates to:
  /// **'Caminhou {walk} · visto {seen}'**
  String leagueWalkedSeen(String walk, String seen);

  /// No description provided for @leagueWalkedToday.
  ///
  /// In pt, this message translates to:
  /// **'Caminhou hoje'**
  String get leagueWalkedToday;

  /// No description provided for @legalPrivacy.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get legalPrivacy;

  /// No description provided for @legalTerms.
  ///
  /// In pt, this message translates to:
  /// **'Termos de uso'**
  String get legalTerms;

  /// Rodapé do balão do Anan na pergunta, com seta para ele
  ///
  /// In pt, this message translates to:
  /// **'Toque em mim: tenho ajuda e muito mais'**
  String get lessonAnanBubbleInvite;

  /// Leitor de tela: o Anan da pergunta é um botão
  ///
  /// In pt, this message translates to:
  /// **'Pedir ajuda ao Anan'**
  String get lessonAnanHelpLabel;

  /// Selo acima do Anan na pergunta: ele atende ao toque
  ///
  /// In pt, this message translates to:
  /// **'Ajuda'**
  String get lessonAnanHelpSeal;

  /// Folha do Anan: primeiro item, vira o balão para a pista
  ///
  /// In pt, this message translates to:
  /// **'Ver a pista'**
  String get lessonAnanHintCta;

  /// Legenda sob o Anan depois de um erro ou de um tempo parado
  ///
  /// In pt, this message translates to:
  /// **'Ajuda?'**
  String get lessonAnanStuck;

  /// Legenda sob o Anan até a primeira vez que a pessoa toca nele
  ///
  /// In pt, this message translates to:
  /// **'Toque em mim'**
  String get lessonAnanTeach;

  /// No description provided for @lessonBackToQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Voltar à pergunta'**
  String get lessonBackToQuestion;

  /// No description provided for @lessonBonus.
  ///
  /// In pt, this message translates to:
  /// **'Bônus'**
  String get lessonBonus;

  /// Card de acerto de primeira: o multiplicador da bônus subiu
  ///
  /// In pt, this message translates to:
  /// **'Bônus ×{n}'**
  String lessonBonusMultiplierHint(int n);

  /// No description provided for @lessonBonusValue.
  ///
  /// In pt, this message translates to:
  /// **'Bônus · valendo {steps} passos'**
  String lessonBonusValue(int steps);

  /// Cena de revisão de etapa (boss)
  ///
  /// In pt, this message translates to:
  /// **'Travessia'**
  String get lessonBoss;

  /// Duração estimada da cena
  ///
  /// In pt, this message translates to:
  /// **'~3 min'**
  String get lessonDuration;

  /// No description provided for @lessonExitAnyway.
  ///
  /// In pt, this message translates to:
  /// **'Sair mesmo assim'**
  String get lessonExitAnyway;

  /// No description provided for @lessonExitBody.
  ///
  /// In pt, this message translates to:
  /// **'Você está na pergunta {act} de {total}. Ao voltar, a cena continua daqui. Os passos só contam quando você terminar.'**
  String lessonExitBody(int act, int total);

  /// No description provided for @lessonExitBodyFresh.
  ///
  /// In pt, this message translates to:
  /// **'Você está na pergunta {act} de {total}. Se sair agora, começa de novo na próxima vez.'**
  String lessonExitBodyFresh(int act, int total);

  /// No description provided for @lessonExitTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair da cena?'**
  String get lessonExitTitle;

  /// No description provided for @lessonFactsLabel.
  ///
  /// In pt, this message translates to:
  /// **'O que o texto diz'**
  String get lessonFactsLabel;

  /// Guia da cena, 1ª pergunta: as opções de resposta (múltipla escolha e demais)
  ///
  /// In pt, this message translates to:
  /// **'Aqui você responde. Nesta, escolha uma das opções e toque em Verificar.'**
  String get lessonGuideAnswersChoice;

  /// Guia da cena, 1ª pergunta: as opções de resposta (classificar)
  ///
  /// In pt, this message translates to:
  /// **'Aqui você responde. Nesta, coloque cada item no grupo certo e toque em Verificar.'**
  String get lessonGuideAnswersClassify;

  /// Guia da cena, 1ª pergunta: as opções de resposta (organizar na ordem)
  ///
  /// In pt, this message translates to:
  /// **'Aqui você responde. Nesta, arraste os itens até ficarem na ordem certa e toque em Verificar.'**
  String get lessonGuideAnswersOrder;

  /// Guia da cena, 1ª pergunta: as opções de resposta (pares / ponte)
  ///
  /// In pt, this message translates to:
  /// **'Aqui você responde. Nesta, ligue cada item ao seu par e toque em Verificar.'**
  String get lessonGuideAnswersPairs;

  /// Guia da cena, 1ª pergunta: as opções de resposta (verdadeiro ou falso)
  ///
  /// In pt, this message translates to:
  /// **'Aqui você responde. Nesta, a frase é Verdadeira ou Falsa? Escolha e toque em Verificar.'**
  String get lessonGuideAnswersTrueFalse;

  /// Guia da cena, 1ª pergunta: as opções de resposta (palavra / completar)
  ///
  /// In pt, this message translates to:
  /// **'Aqui você responde. Nesta, escolha a palavra certa e toque em Verificar.'**
  String get lessonGuideAnswersWord;

  /// Guia da cena, 1ª pergunta: barra com passos e lâmpadas
  ///
  /// In pt, this message translates to:
  /// **'Aqui em cima ficam seus passos na cena e suas lâmpadas. Cada erro apaga uma.'**
  String get lessonGuideBar;

  /// Guia da cena, 1ª pergunta: o palco
  ///
  /// In pt, this message translates to:
  /// **'O palco continua aqui. A resposta está sempre no texto: leia com calma antes de escolher.'**
  String get lessonGuideBoard;

  /// Guia da cena, fala 1: o Anan aceso na entrada
  ///
  /// In pt, this message translates to:
  /// **'Lembra de mim? Agora vou te mostrar como a cena funciona.'**
  String get lessonGuideHello;

  /// Guia da cena, 1ª pergunta: o Anan, última fala
  ///
  /// In pt, this message translates to:
  /// **'Se travar, me dê um toque. Tenho uma pista e outras opções. E pista não apaga lâmpada.'**
  String get lessonGuideHelp;

  /// Guia da cena: Ouvir o texto
  ///
  /// In pt, this message translates to:
  /// **'Prefere ouvir? Toque aqui e o trecho é lido para você.'**
  String get lessonGuideListen;

  /// Guia da cena: o palco do versículo
  ///
  /// In pt, this message translates to:
  /// **'Este é o palco: o trecho da Bíblia desta cena. As perguntas saem daqui. Toque nele e ele vira.'**
  String get lessonGuideStage;

  /// Guia da cena: o botão Começar, última fala da entrada
  ///
  /// In pt, this message translates to:
  /// **'Quando estiver pronto, toque em Começar. Lá dentro eu te mostro o resto.'**
  String get lessonGuideStart;

  /// Guia da cena: o chip Original do palco
  ///
  /// In pt, this message translates to:
  /// **'Em Original você vê as palavras deste versículo em hebraico ou grego, sem sair da cena.'**
  String get lessonGuideStudy;

  /// No description provided for @lessonInsightSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O que ficou'**
  String get lessonInsightSubtitle;

  /// No description provided for @lessonIntroBossPulse.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Travessia · 1 pergunta} other{Travessia · {count} perguntas}}'**
  String lessonIntroBossPulse(int count);

  /// Lâmpada = vida dentro da cena
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{As lâmpadas acabaram — cada erro apaga uma.} =1{Resta 1 lâmpada — cada erro apaga uma.} other{Restam {count} lâmpadas — cada erro apaga uma.}}'**
  String lessonLampsLeft(int count);

  /// Check-in da prática IRL
  ///
  /// In pt, this message translates to:
  /// **'Marquei'**
  String get lessonLifeDone;

  /// Fase IRL após o insight (dailyChallenge)
  ///
  /// In pt, this message translates to:
  /// **'Prática de hoje'**
  String get lessonLifeEyebrow;

  /// No description provided for @lessonLifeLater.
  ///
  /// In pt, this message translates to:
  /// **'Depois'**
  String get lessonLifeLater;

  /// No description provided for @lessonLifeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Viva o texto fora do app'**
  String get lessonLifeSubtitle;

  /// No description provided for @lessonListen.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir o texto'**
  String get lessonListen;

  /// No description provided for @lessonListenStop.
  ///
  /// In pt, this message translates to:
  /// **'Parar'**
  String get lessonListenStop;

  /// No description provided for @lessonLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as perguntas desta cena. Tente de novo.'**
  String get lessonLoadError;

  /// No description provided for @lessonLocked.
  ///
  /// In pt, this message translates to:
  /// **'Esta cena ainda está bloqueada.'**
  String get lessonLocked;

  /// No description provided for @lessonPassageTitle.
  ///
  /// In pt, this message translates to:
  /// **'Texto da cena'**
  String get lessonPassageTitle;

  /// No description provided for @lessonPlusGrantedBy.
  ///
  /// In pt, this message translates to:
  /// **'{name} liberou esta cena do Peregrino+ para você.'**
  String lessonPlusGrantedBy(String name);

  /// No description provided for @lessonPractice.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get lessonPractice;

  /// No description provided for @lessonQuestionProgress.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta {current} de {total}'**
  String lessonQuestionProgress(int current, int total);

  /// Entrada da 4ª à 6ª cena nova do dia: quanto ela paga
  ///
  /// In pt, this message translates to:
  /// **'Cena extra · até {steps} passos ({pct}%)'**
  String lessonRateExtra(int steps, int pct);

  /// Entrada da cena já feita neste modo: quanto ela paga
  ///
  /// In pt, this message translates to:
  /// **'Cena refeita · até {steps} passos ({pct}%)'**
  String lessonRateReplay(int steps, int pct);

  /// No description provided for @lessonRateReplayDone.
  ///
  /// In pt, this message translates to:
  /// **'Cena refeita · as {count} refeitas de hoje já pagaram. Amanhã vale de novo.'**
  String lessonRateReplayDone(int count);

  /// Entrada da revisão de erros: quanto paga e quantos acertos ainda pagam hoje
  ///
  /// In pt, this message translates to:
  /// **'Revisar erros · +{steps} por acerto · {left} pagos hoje'**
  String lessonRateReview(int steps, int left);

  /// No description provided for @lessonRateReviewDone.
  ///
  /// In pt, this message translates to:
  /// **'Revisar erros · os {count} acertos de hoje já pagaram. Amanhã vale de novo.'**
  String lessonRateReviewDone(int count);

  /// No description provided for @lessonResumeToast.
  ///
  /// In pt, this message translates to:
  /// **'Continuando da pergunta {act} de {total}.'**
  String lessonResumeToast(int act, int total);

  /// No description provided for @lessonStepsSoFar.
  ///
  /// In pt, this message translates to:
  /// **'+{steps} passos'**
  String lessonStepsSoFar(int steps);

  /// No description provided for @lessonStrongTeachBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Original no versículo do palco: a palavra em hebraico ou grego, sem sair da cena.'**
  String get lessonStrongTeachBody;

  /// No description provided for @lessonStrongTeachCta.
  ///
  /// In pt, this message translates to:
  /// **'Ver no original'**
  String get lessonStrongTeachCta;

  /// No description provided for @lessonStrongTeachTitle.
  ///
  /// In pt, this message translates to:
  /// **'Toque na referência'**
  String get lessonStrongTeachTitle;

  /// Chip na referência do palco → Strong
  ///
  /// In pt, this message translates to:
  /// **'Original'**
  String get lessonStudyRefCta;

  /// Referência quando o versículo não tem referência
  ///
  /// In pt, this message translates to:
  /// **'Versículo'**
  String get lessonVerseFallback;

  /// No description provided for @liturgyAdvent.
  ///
  /// In pt, this message translates to:
  /// **'Advento'**
  String get liturgyAdvent;

  /// No description provided for @liturgyAdventSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Tempo de espera e preparação'**
  String get liturgyAdventSubtitle;

  /// No description provided for @liturgyChristmas.
  ///
  /// In pt, this message translates to:
  /// **'Natal'**
  String get liturgyChristmas;

  /// No description provided for @liturgyChristmasSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O Verbo se fez carne'**
  String get liturgyChristmasSubtitle;

  /// No description provided for @liturgyEaster.
  ///
  /// In pt, this message translates to:
  /// **'Páscoa'**
  String get liturgyEaster;

  /// No description provided for @liturgyEasterSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Cristo ressuscitou'**
  String get liturgyEasterSubtitle;

  /// No description provided for @liturgyHolyWeek.
  ///
  /// In pt, this message translates to:
  /// **'Semana Santa'**
  String get liturgyHolyWeek;

  /// No description provided for @liturgyHolyWeekSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Da cruz à espera da ressurreição'**
  String get liturgyHolyWeekSubtitle;

  /// No description provided for @liturgyLent.
  ///
  /// In pt, this message translates to:
  /// **'Quaresma'**
  String get liturgyLent;

  /// No description provided for @liturgyLentSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Deserto, jejum e retorno'**
  String get liturgyLentSubtitle;

  /// No description provided for @liturgyOrdinary.
  ///
  /// In pt, this message translates to:
  /// **'Tempo comum'**
  String get liturgyOrdinary;

  /// No description provided for @liturgyOrdinarySubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Crescimento na Palavra, dia a dia'**
  String get liturgyOrdinarySubtitle;

  /// No description provided for @liturgyPentecost.
  ///
  /// In pt, this message translates to:
  /// **'Pentecostes'**
  String get liturgyPentecost;

  /// No description provided for @liturgyPentecostSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O Espírito é derramado'**
  String get liturgyPentecostSubtitle;

  /// No description provided for @loginAppleError.
  ///
  /// In pt, this message translates to:
  /// **'Falha no login com Apple'**
  String get loginAppleError;

  /// No description provided for @loginEntering.
  ///
  /// In pt, this message translates to:
  /// **'Entrando…'**
  String get loginEntering;

  /// No description provided for @loginGoogleError.
  ///
  /// In pt, this message translates to:
  /// **'Falha no login com Google'**
  String get loginGoogleError;

  /// Corpo do login depois da 1ª cena sem conta
  ///
  /// In pt, this message translates to:
  /// **'Sua primeira cena está feita. Entre para guardar seus passos e seguir para a próxima.'**
  String get loginGuestBody;

  /// Corpo do login aberto como porta do visitante antes da 1ª cena
  ///
  /// In pt, this message translates to:
  /// **'Com a conta, seus passos ficam guardados e você pode assinar e caminhar junto com outras pessoas.'**
  String get loginGuestGateBody;

  /// Login depois da 1ª cena feita sem conta
  ///
  /// In pt, this message translates to:
  /// **'Salve sua caminhada'**
  String get loginGuestTitle;

  /// No description provided for @loginHydrateError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar seu progresso. Verifique a conexão e tente de novo.'**
  String get loginHydrateError;

  /// No description provided for @loginLoadingBody.
  ///
  /// In pt, this message translates to:
  /// **'Carregando seus passos, sua sequência e suas cenas…'**
  String get loginLoadingBody;

  /// No description provided for @loginReconnect.
  ///
  /// In pt, this message translates to:
  /// **'Tentar reconectar'**
  String get loginReconnect;

  /// No description provided for @loginTermsNotice.
  ///
  /// In pt, this message translates to:
  /// **'Ao entrar, você aceita os termos de uso e a política de privacidade.'**
  String get loginTermsNotice;

  /// No description provided for @loginTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre para continuar'**
  String get loginTitle;

  /// No description provided for @loginWithApple.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com Apple'**
  String get loginWithApple;

  /// No description provided for @loginWithGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com Google'**
  String get loginWithGoogle;

  /// No description provided for @mascotAllClear.
  ///
  /// In pt, this message translates to:
  /// **'Tudo claro. Volte amanhã para continuar.'**
  String get mascotAllClear;

  /// No description provided for @mascotBossHigh.
  ///
  /// In pt, this message translates to:
  /// **'A travessia ficou para trás. Siga o mapa.'**
  String get mascotBossHigh;

  /// No description provided for @mascotBossLow.
  ///
  /// In pt, this message translates to:
  /// **'Travessia feita. Vale reforçar o que ainda tremeu.'**
  String get mascotBossLow;

  /// No description provided for @mascotCaravanDetailLead.
  ///
  /// In pt, this message translates to:
  /// **'Segure o 1º até o domingo e você avança de caravana.'**
  String get mascotCaravanDetailLead;

  /// No description provided for @mascotCaravanDetailOut.
  ///
  /// In pt, this message translates to:
  /// **'Cada cena move a caravana. Continue nesta semana.'**
  String get mascotCaravanDetailOut;

  /// No description provided for @mascotCaravanDetailZone.
  ///
  /// In pt, this message translates to:
  /// **'{rank}º agora · os primeiros sobem no domingo.'**
  String mascotCaravanDetailZone(int rank);

  /// No description provided for @mascotCaravanLead.
  ///
  /// In pt, this message translates to:
  /// **'Você lidera a caravana'**
  String get mascotCaravanLead;

  /// No description provided for @mascotCaravanRank.
  ///
  /// In pt, this message translates to:
  /// **'{rank}º na caravana'**
  String mascotCaravanRank(int rank);

  /// No description provided for @mascotCaravanZone.
  ///
  /// In pt, this message translates to:
  /// **'Zona de subida'**
  String get mascotCaravanZone;

  /// No description provided for @mascotFailedDetail.
  ///
  /// In pt, this message translates to:
  /// **'As lâmpadas acabaram antes do fim. A cena espera você — de novo, com calma.'**
  String get mascotFailedDetail;

  /// No description provided for @mascotFailedKicker.
  ///
  /// In pt, this message translates to:
  /// **'Faltou luz'**
  String get mascotFailedKicker;

  /// No description provided for @mascotGood.
  ///
  /// In pt, this message translates to:
  /// **'Boa cena. A trilha te espera amanhã.'**
  String get mascotGood;

  /// No description provided for @mascotHeadlineBoss.
  ///
  /// In pt, this message translates to:
  /// **'Travessia concluída'**
  String get mascotHeadlineBoss;

  /// No description provided for @mascotHeadlinePerfect.
  ///
  /// In pt, this message translates to:
  /// **'Tudo certo · bônus de passos'**
  String get mascotHeadlinePerfect;

  /// No description provided for @mascotHeadlineReplay.
  ///
  /// In pt, this message translates to:
  /// **'Você voltou ao texto'**
  String get mascotHeadlineReplay;

  /// No description provided for @mascotHeadlineScene.
  ///
  /// In pt, this message translates to:
  /// **'Cena concluída'**
  String get mascotHeadlineScene;

  /// No description provided for @mascotKickerBoss.
  ///
  /// In pt, this message translates to:
  /// **'Travessia final'**
  String get mascotKickerBoss;

  /// No description provided for @mascotKickerPerfect.
  ///
  /// In pt, this message translates to:
  /// **'Cena limpa'**
  String get mascotKickerPerfect;

  /// No description provided for @mascotKickerReplay.
  ///
  /// In pt, this message translates to:
  /// **'Revisão'**
  String get mascotKickerReplay;

  /// No description provided for @mascotKickerScene.
  ///
  /// In pt, this message translates to:
  /// **'Mais uma cena'**
  String get mascotKickerScene;

  /// Anan no fim da cena em Observação com 80%+ (até 3 vezes)
  ///
  /// In pt, this message translates to:
  /// **'Foi tranquilo? Esta é a Observação, a primeira leitura. Depois vêm Compreensão e Interpretação.'**
  String get mascotModeHint;

  /// Anan no fim da cena para quem já domina Observação (40+ respostas, 90%+)
  ///
  /// In pt, this message translates to:
  /// **'Você está lendo com atenção. Na próxima trilha, já pode começar em Compreensão.'**
  String get mascotModeHintMastered;

  /// No description provided for @mascotPerfect.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma lâmpada perdida. Isso fica.'**
  String get mascotPerfect;

  /// No description provided for @mascotReinforce.
  ///
  /// In pt, this message translates to:
  /// **'Cena feita. Reforce o que faltou — a memória agradece.'**
  String get mascotReinforce;

  /// No description provided for @mascotReplay.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao texto fortalece o que já caminhou.'**
  String get mascotReplay;

  /// No description provided for @medalAccuracyEliteHint.
  ///
  /// In pt, this message translates to:
  /// **'Manteve 95%+ de acertos em 150 questões ou mais'**
  String get medalAccuracyEliteHint;

  /// No description provided for @medalAccuracyEliteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mira certeira'**
  String get medalAccuracyEliteTitle;

  /// No description provided for @medalAdventDoorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Porta aberta'**
  String get medalAdventDoorTitle;

  /// No description provided for @medalAdventHalfHint.
  ///
  /// In pt, this message translates to:
  /// **'Caminhe metade dos dias do Advento'**
  String get medalAdventHalfHint;

  /// No description provided for @medalAdventHalfTitle.
  ///
  /// In pt, this message translates to:
  /// **'Meio do caminho'**
  String get medalAdventHalfTitle;

  /// No description provided for @medalAdventLivedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Estação vivida'**
  String get medalAdventLivedTitle;

  /// No description provided for @medalAdventSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Espera e preparação'**
  String get medalAdventSubtitle;

  /// No description provided for @medalAdventTitle.
  ///
  /// In pt, this message translates to:
  /// **'Advento'**
  String get medalAdventTitle;

  /// No description provided for @medalAdventTrackSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Espera e preparação — {year}'**
  String medalAdventTrackSubtitle(String year);

  /// No description provided for @medalAdventVaultTitle.
  ///
  /// In pt, this message translates to:
  /// **'Advento {year}'**
  String medalAdventVaultTitle(String year);

  /// No description provided for @medalAdventWeekHint.
  ///
  /// In pt, this message translates to:
  /// **'Sete dias de sequência no Advento'**
  String get medalAdventWeekHint;

  /// No description provided for @medalAdventWeekTitle.
  ///
  /// In pt, this message translates to:
  /// **'Semana de espera'**
  String get medalAdventWeekTitle;

  /// No description provided for @medalAllLevelsDone.
  ///
  /// In pt, this message translates to:
  /// **'Todos os níveis concluídos.'**
  String get medalAllLevelsDone;

  /// No description provided for @medalBibleBeforeHint.
  ///
  /// In pt, this message translates to:
  /// **'Leu um capítulo no mesmo dia, antes da cena'**
  String get medalBibleBeforeHint;

  /// No description provided for @medalBibleBeforeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Palavra antes'**
  String get medalBibleBeforeTitle;

  /// No description provided for @medalComebackHint.
  ///
  /// In pt, this message translates to:
  /// **'A porta estava aberta — voltou após 21 dias ou mais'**
  String get medalComebackHint;

  /// No description provided for @medalComebackTitle.
  ///
  /// In pt, this message translates to:
  /// **'Volta firme'**
  String get medalComebackTitle;

  /// No description provided for @medalFormationPerfect10Title.
  ///
  /// In pt, this message translates to:
  /// **'Olho firme'**
  String get medalFormationPerfect10Title;

  /// No description provided for @medalFormationPerfect25Hint.
  ///
  /// In pt, this message translates to:
  /// **'25 cenas com 100% de acertos'**
  String get medalFormationPerfect25Hint;

  /// No description provided for @medalFormationPerfect25Title.
  ///
  /// In pt, this message translates to:
  /// **'Tudo certo'**
  String get medalFormationPerfect25Title;

  /// No description provided for @medalFormationPerfect3Title.
  ///
  /// In pt, this message translates to:
  /// **'Passos nítidos'**
  String get medalFormationPerfect3Title;

  /// No description provided for @medalFornalhaFireHint.
  ///
  /// In pt, this message translates to:
  /// **'Chegou a 7× na Fornalha por 7 domingos seguidos (Dn 3:27)'**
  String get medalFornalhaFireHint;

  /// No description provided for @medalFornalhaFireTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem cheiro de fumaça'**
  String get medalFornalhaFireTitle;

  /// No description provided for @medalFounderHint.
  ///
  /// In pt, this message translates to:
  /// **'Testou o Stway antes do lançamento'**
  String get medalFounderHint;

  /// No description provided for @medalFounderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desbravador'**
  String get medalFounderTitle;

  /// No description provided for @medalHeadlineDiscovery.
  ///
  /// In pt, this message translates to:
  /// **'Descoberta'**
  String get medalHeadlineDiscovery;

  /// No description provided for @medalHeadlineJourney.
  ///
  /// In pt, this message translates to:
  /// **'Medalha da jornada'**
  String get medalHeadlineJourney;

  /// No description provided for @medalHeadlineLevelUp.
  ///
  /// In pt, this message translates to:
  /// **'Subiu de nível'**
  String get medalHeadlineLevelUp;

  /// No description provided for @medalHeadlineLit.
  ///
  /// In pt, this message translates to:
  /// **'Medalha acesa'**
  String get medalHeadlineLit;

  /// No description provided for @medalHeadlineLocked.
  ///
  /// In pt, this message translates to:
  /// **'A desbloquear'**
  String get medalHeadlineLocked;

  /// No description provided for @medalHeadlineNew.
  ///
  /// In pt, this message translates to:
  /// **'Nova medalha'**
  String get medalHeadlineNew;

  /// No description provided for @medalHeadlineRare.
  ///
  /// In pt, this message translates to:
  /// **'Rara'**
  String get medalHeadlineRare;

  /// No description provided for @medalHeadlineTrail.
  ///
  /// In pt, this message translates to:
  /// **'Medalha da trilha'**
  String get medalHeadlineTrail;

  /// No description provided for @medalHintAdventDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Caminhe 1 dia no Advento} other{Caminhe {count} dias no Advento}}'**
  String medalHintAdventDays(int count);

  /// No description provided for @medalHintBringPeople.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Traga 1 pessoa nova pelo seu convite} other{Traga {count} pessoas novas pelo seu convite}}'**
  String medalHintBringPeople(int count);

  /// No description provided for @medalHintLentDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Caminhe 1 dia na Quaresma} other{Caminhe {count} dias na Quaresma}}'**
  String medalHintLentDays(int count);

  /// No description provided for @medalHintMemorizeVerses.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Firme 1 versículo na memorização} other{Firme {count} versículos na memorização}}'**
  String medalHintMemorizeVerses(int count);

  /// No description provided for @medalHintPerfectScenes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Termine uma cena com 100% de acertos} other{Termine {count} cenas com 100% de acertos}}'**
  String medalHintPerfectScenes(int count);

  /// No description provided for @medalHintReadChapters.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Leia 1 capítulo na Bíblia} other{Leia {count} capítulos}}'**
  String medalHintReadChapters(int count);

  /// No description provided for @medalHintShareVerses.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Compartilhe 1 versículo} other{Compartilhe {count} versículos}}'**
  String medalHintShareVerses(int count);

  /// No description provided for @medalHintStreak.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Mantenha 1 dia de sequência} other{Mantenha {count} dias de sequência}}'**
  String medalHintStreak(int count);

  /// No description provided for @medalHowToEarn.
  ///
  /// In pt, this message translates to:
  /// **'Como ganhar: {hint}'**
  String medalHowToEarn(String hint);

  /// No description provided for @medalInvite100Title.
  ///
  /// In pt, this message translates to:
  /// **'Pescador de gente'**
  String get medalInvite100Title;

  /// No description provided for @medalInvite10Title.
  ///
  /// In pt, this message translates to:
  /// **'Casa cheia'**
  String get medalInvite10Title;

  /// No description provided for @medalInvite1Title.
  ///
  /// In pt, this message translates to:
  /// **'Porta aberta'**
  String get medalInvite1Title;

  /// No description provided for @medalJourneyVaultSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Faísca acende; medalha fica'**
  String get medalJourneyVaultSubtitle;

  /// No description provided for @medalJourneyVaultTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cofre da jornada'**
  String get medalJourneyVaultTitle;

  /// No description provided for @medalLeaderHint.
  ///
  /// In pt, this message translates to:
  /// **'Ficou em 1º no ranking geral por um dia'**
  String get medalLeaderHint;

  /// No description provided for @medalLeaderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Líder da caravana'**
  String get medalLeaderTitle;

  /// No description provided for @medalLentFirstStepTitle.
  ///
  /// In pt, this message translates to:
  /// **'Primeiro passo no deserto'**
  String get medalLentFirstStepTitle;

  /// No description provided for @medalLentHalfHint.
  ///
  /// In pt, this message translates to:
  /// **'Caminhe metade dos dias da Quaresma'**
  String get medalLentHalfHint;

  /// No description provided for @medalLentHalfTitle.
  ///
  /// In pt, this message translates to:
  /// **'Meio do deserto'**
  String get medalLentHalfTitle;

  /// No description provided for @medalLentLivedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quaresma vivida'**
  String get medalLentLivedTitle;

  /// No description provided for @medalLentSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Deserto, jejum e retorno'**
  String get medalLentSubtitle;

  /// No description provided for @medalLentTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quaresma'**
  String get medalLentTitle;

  /// No description provided for @medalLentTrackSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Deserto, jejum e retorno — {year}'**
  String medalLentTrackSubtitle(String year);

  /// No description provided for @medalLentVaultTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quaresma {year}'**
  String medalLentVaultTitle(String year);

  /// No description provided for @medalMemoryVerse15Title.
  ///
  /// In pt, this message translates to:
  /// **'Palavra guardada'**
  String get medalMemoryVerse15Title;

  /// No description provided for @medalMemoryVerse3Title.
  ///
  /// In pt, this message translates to:
  /// **'Versos no coração'**
  String get medalMemoryVerse3Title;

  /// No description provided for @medalMemoryVerse50Title.
  ///
  /// In pt, this message translates to:
  /// **'Escritura viva'**
  String get medalMemoryVerse50Title;

  /// No description provided for @medalMysteryHint.
  ///
  /// In pt, this message translates to:
  /// **'Revelam-se no caminho — sem dica no cofre.'**
  String get medalMysteryHint;

  /// No description provided for @medalMysteryTitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Uma descoberta} other{{count} descobertas}}'**
  String medalMysteryTitle(int count);

  /// No description provided for @medalNowTier.
  ///
  /// In pt, this message translates to:
  /// **'Agora em {tier}'**
  String medalNowTier(String tier);

  /// No description provided for @medalPathStreak14Title.
  ///
  /// In pt, this message translates to:
  /// **'Duas semanas'**
  String get medalPathStreak14Title;

  /// No description provided for @medalPathStreak30Title.
  ///
  /// In pt, this message translates to:
  /// **'Mês constante'**
  String get medalPathStreak30Title;

  /// No description provided for @medalPathStreak7Title.
  ///
  /// In pt, this message translates to:
  /// **'Semana firme'**
  String get medalPathStreak7Title;

  /// No description provided for @medalPerfectBossHint.
  ///
  /// In pt, this message translates to:
  /// **'Venceu uma travessia com 100% de acertos'**
  String get medalPerfectBossHint;

  /// No description provided for @medalPerfectBossTitle.
  ///
  /// In pt, this message translates to:
  /// **'Prova impecável'**
  String get medalPerfectBossTitle;

  /// No description provided for @medalProximityAction.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta {units} · {track}} other{Faltam {units} · {track}}}'**
  String medalProximityAction(int count, String units, String track);

  /// units = medalUnit* already counted (e.g. '3 capítulos'); count = remaining.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta {units} para {tier} em {track}} other{Faltam {units} para {tier} em {track}}}'**
  String medalProximityLeft(int count, String units, String tier, String track);

  /// No description provided for @medalProximityRemaining.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta {units}} other{Faltam {units}}}'**
  String medalProximityRemaining(int count, String units);

  /// No description provided for @medalProximityShortLeft.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 para {tier}} other{Faltam {count} para {tier}}}'**
  String medalProximityShortLeft(int count, String tier);

  /// No description provided for @medalProximityShortToward.
  ///
  /// In pt, this message translates to:
  /// **'{current}/{target} rumo a {tier}'**
  String medalProximityShortToward(int current, int target, String tier);

  /// No description provided for @medalProximityToward.
  ///
  /// In pt, this message translates to:
  /// **'{units} rumo a {tier} em {track}'**
  String medalProximityToward(String units, String tier, String track);

  /// No description provided for @medalRareVaultSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Medalhas excepcionais — só aparecem quando você ganha'**
  String get medalRareVaultSubtitle;

  /// No description provided for @medalRareVaultTitle.
  ///
  /// In pt, this message translates to:
  /// **'Raras'**
  String get medalRareVaultTitle;

  /// No description provided for @medalReflectionDeepHint.
  ///
  /// In pt, this message translates to:
  /// **'Registrou 40 reflexões no diário de cenas'**
  String get medalReflectionDeepHint;

  /// No description provided for @medalReflectionDeepTitle.
  ///
  /// In pt, this message translates to:
  /// **'Diário profundo'**
  String get medalReflectionDeepTitle;

  /// No description provided for @medalSeasonFirstWeekTitle.
  ///
  /// In pt, this message translates to:
  /// **'Primeira semana'**
  String get medalSeasonFirstWeekTitle;

  /// No description provided for @medalTierAurora.
  ///
  /// In pt, this message translates to:
  /// **'Ultra rara'**
  String get medalTierAurora;

  /// No description provided for @medalTierBronze.
  ///
  /// In pt, this message translates to:
  /// **'Bronze'**
  String get medalTierBronze;

  /// No description provided for @medalTierDiamond.
  ///
  /// In pt, this message translates to:
  /// **'Diamante'**
  String get medalTierDiamond;

  /// No description provided for @medalTierGold.
  ///
  /// In pt, this message translates to:
  /// **'Ouro'**
  String get medalTierGold;

  /// No description provided for @medalTierIron.
  ///
  /// In pt, this message translates to:
  /// **'Ferro'**
  String get medalTierIron;

  /// No description provided for @medalTierMirra.
  ///
  /// In pt, this message translates to:
  /// **'Mirra'**
  String get medalTierMirra;

  /// No description provided for @medalTierPlatinum.
  ///
  /// In pt, this message translates to:
  /// **'Platina'**
  String get medalTierPlatinum;

  /// No description provided for @medalTierSilver.
  ///
  /// In pt, this message translates to:
  /// **'Prata'**
  String get medalTierSilver;

  /// No description provided for @medalTrackComplete.
  ///
  /// In pt, this message translates to:
  /// **'Completa'**
  String get medalTrackComplete;

  /// No description provided for @medalTrackFormationSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Acertos e domínio nas cenas'**
  String get medalTrackFormationSubtitle;

  /// No description provided for @medalTrackFormationTitle.
  ///
  /// In pt, this message translates to:
  /// **'Formação'**
  String get medalTrackFormationTitle;

  /// No description provided for @medalTrackInviteSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Gente nova que chegou pelo seu convite'**
  String get medalTrackInviteSubtitle;

  /// No description provided for @medalTrackInviteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Convite'**
  String get medalTrackInviteTitle;

  /// No description provided for @medalTrackMemorySubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Versículos guardados no coração'**
  String get medalTrackMemorySubtitle;

  /// No description provided for @medalTrackMemoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Memória'**
  String get medalTrackMemoryTitle;

  /// No description provided for @medalTrackPathSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Sequência na jornada'**
  String get medalTrackPathSubtitle;

  /// No description provided for @medalTrackPathTitle.
  ///
  /// In pt, this message translates to:
  /// **'Caminho'**
  String get medalTrackPathTitle;

  /// No description provided for @medalTrackUnlit.
  ///
  /// In pt, this message translates to:
  /// **'A acender'**
  String get medalTrackUnlit;

  /// No description provided for @medalTrackWitnessSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar a Palavra'**
  String get medalTrackWitnessSubtitle;

  /// No description provided for @medalTrackWitnessTitle.
  ///
  /// In pt, this message translates to:
  /// **'Testemunho'**
  String get medalTrackWitnessTitle;

  /// No description provided for @medalTrackWordSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Leitura bíblica na jornada'**
  String get medalTrackWordSubtitle;

  /// No description provided for @medalTrackWordTitle.
  ///
  /// In pt, this message translates to:
  /// **'Palavra'**
  String get medalTrackWordTitle;

  /// No description provided for @medalTrailFinalModeHint.
  ///
  /// In pt, this message translates to:
  /// **'Conclua a trilha no modo {mode}'**
  String medalTrailFinalModeHint(String mode);

  /// No description provided for @medalTrailFirstSceneHint.
  ///
  /// In pt, this message translates to:
  /// **'Conclua 1 cena nesta trilha'**
  String get medalTrailFirstSceneHint;

  /// No description provided for @medalTrailFirstSceneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Primeira cena'**
  String get medalTrailFirstSceneTitle;

  /// No description provided for @medalTrailFlawlessHint.
  ///
  /// In pt, this message translates to:
  /// **'Concluiu uma trilha inteira com 100% em todas as cenas'**
  String get medalTrailFlawlessHint;

  /// No description provided for @medalTrailFlawlessTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trilha impecável'**
  String get medalTrailFlawlessTitle;

  /// No description provided for @medalTrailModeHint.
  ///
  /// In pt, this message translates to:
  /// **'Conclua o modo {mode}'**
  String medalTrailModeHint(String mode);

  /// No description provided for @medalTrailTrackSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Progresso nesta trilha'**
  String get medalTrailTrackSubtitle;

  /// No description provided for @medalUnitAdventDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia no Advento} other{{count} dias no Advento}}'**
  String medalUnitAdventDays(int count);

  /// No description provided for @medalUnitBroughtPeople.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 pessoa trazida} other{{count} pessoas trazidas}}'**
  String medalUnitBroughtPeople(int count);

  /// No description provided for @medalUnitChapters.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 capítulo} other{{count} capítulos}}'**
  String medalUnitChapters(int count);

  /// No description provided for @medalUnitLentDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia na Quaresma} other{{count} dias na Quaresma}}'**
  String medalUnitLentDays(int count);

  /// No description provided for @medalUnitMemorizedVerses.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 versículo memorizado} other{{count} versículos memorizados}}'**
  String medalUnitMemorizedVerses(int count);

  /// No description provided for @medalUnitPerfectScenes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena perfeita} other{{count} cenas perfeitas}}'**
  String medalUnitPerfectScenes(int count);

  /// No description provided for @medalUnitSharedVerses.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 versículo compartilhado} other{{count} versículos compartilhados}}'**
  String medalUnitSharedVerses(int count);

  /// No description provided for @medalUnitStreakDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia de sequência} other{{count} dias de sequência}}'**
  String medalUnitStreakDays(int count);

  /// No description provided for @medalVaultAllMedals.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 medalha} other{Todas as {count} medalhas}}'**
  String medalVaultAllMedals(int count);

  /// No description provided for @medalVaultCompleteBody.
  ///
  /// In pt, this message translates to:
  /// **'Você iluminou cada medalha deste cofre. Continue caminhando na Palavra.'**
  String get medalVaultCompleteBody;

  /// No description provided for @medalVaultCompleteLabel.
  ///
  /// In pt, this message translates to:
  /// **'Cofre completo'**
  String get medalVaultCompleteLabel;

  /// No description provided for @medalVaultDiscoveries.
  ///
  /// In pt, this message translates to:
  /// **'Descobertas'**
  String get medalVaultDiscoveries;

  /// No description provided for @medalVaultEmptyHint.
  ///
  /// In pt, this message translates to:
  /// **'Cada cena concluída aproxima você de uma medalha. A primeira está perto.'**
  String get medalVaultEmptyHint;

  /// No description provided for @medalVaultMysteryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Revelam-se no caminho — sem dica.'**
  String get medalVaultMysteryEmpty;

  /// No description provided for @medalVaultMysteryMore.
  ///
  /// In pt, this message translates to:
  /// **'Outras se revelam no caminho.'**
  String get medalVaultMysteryMore;

  /// No description provided for @medalVaultNextSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Próxima medalha: {message}'**
  String medalVaultNextSemantics(String message);

  /// No description provided for @medalVaultTitle.
  ///
  /// In pt, this message translates to:
  /// **'Medalhas'**
  String get medalVaultTitle;

  /// No description provided for @medalWalkingInLightHint.
  ///
  /// In pt, this message translates to:
  /// **'Manteve 85%+ de acertos (mín. 50 questões)'**
  String get medalWalkingInLightHint;

  /// No description provided for @medalWalkingInLightTitle.
  ///
  /// In pt, this message translates to:
  /// **'Andando na luz'**
  String get medalWalkingInLightTitle;

  /// No description provided for @medalWitnessShare10Title.
  ///
  /// In pt, this message translates to:
  /// **'Semeador'**
  String get medalWitnessShare10Title;

  /// No description provided for @medalWitnessShare3Title.
  ///
  /// In pt, this message translates to:
  /// **'Palavra levada'**
  String get medalWitnessShare3Title;

  /// No description provided for @medalWitnessShare50Title.
  ///
  /// In pt, this message translates to:
  /// **'Voz na caravana'**
  String get medalWitnessShare50Title;

  /// No description provided for @medalWordChapters100Title.
  ///
  /// In pt, this message translates to:
  /// **'Leitor constante'**
  String get medalWordChapters100Title;

  /// No description provided for @medalWordChapters25Title.
  ///
  /// In pt, this message translates to:
  /// **'Leitor atento'**
  String get medalWordChapters25Title;

  /// No description provided for @medalWordChapters3Title.
  ///
  /// In pt, this message translates to:
  /// **'Palavra aberta'**
  String get medalWordChapters3Title;

  /// No description provided for @memoryCard.
  ///
  /// In pt, this message translates to:
  /// **'Versículo'**
  String get memoryCard;

  /// No description provided for @memoryCaughtUpBody.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{Nenhum verso para revisar agora.} =1{Próxima revisão amanhã.} other{Próxima revisão em {days} dias.}}'**
  String memoryCaughtUpBody(int days);

  /// No description provided for @memoryCaughtUpTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tudo em dia'**
  String get memoryCaughtUpTitle;

  /// No description provided for @memoryDoneCapReached.
  ///
  /// In pt, this message translates to:
  /// **'Os passos do Memorizar de hoje já foram todos. Amanhã rende de novo.'**
  String get memoryDoneCapReached;

  /// No description provided for @memoryDoneHeld.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 versículo firmou} other{{count} versículos firmaram}}'**
  String memoryDoneHeld(int count);

  /// No description provided for @memoryDoneLearning.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 volta amanhã} other{{count} voltam amanhã}}'**
  String memoryDoneLearning(int count);

  /// No description provided for @memoryDoneNext.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Amanhã: nada para revisar} =1{Amanhã: 1 verso para revisar} other{Amanhã: {count} versos para revisar}}'**
  String memoryDoneNext(int count);

  /// No description provided for @memoryDoneStreak.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Sequência de 1 dia garantida} other{Sequência de {count} dias garantida}}'**
  String memoryDoneStreak(int count);

  /// No description provided for @memoryDoneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sessão concluída'**
  String get memoryDoneTitle;

  /// No description provided for @memoryEntryDoneToday.
  ///
  /// In pt, this message translates to:
  /// **'Feito hoje'**
  String get memoryEntryDoneToday;

  /// No description provided for @memoryEntryDue.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 verso para revisar hoje} other{{count} versos para revisar hoje}}'**
  String memoryEntryDue(int count);

  /// No description provided for @memoryEntryReward.
  ///
  /// In pt, this message translates to:
  /// **'até +{steps}'**
  String memoryEntryReward(int steps);

  /// No description provided for @memoryEntrySubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Versículos para guardar no coração'**
  String get memoryEntrySubtitle;

  /// No description provided for @memoryFinish.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get memoryFinish;

  /// No description provided for @memoryFrontHint.
  ///
  /// In pt, this message translates to:
  /// **'Recite de cabeça. Depois, revele.'**
  String get memoryFrontHint;

  /// No description provided for @memoryKnown.
  ///
  /// In pt, this message translates to:
  /// **'Já sei'**
  String get memoryKnown;

  /// No description provided for @memoryListen.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir'**
  String get memoryListen;

  /// No description provided for @memoryMore.
  ///
  /// In pt, this message translates to:
  /// **'Mais versículos'**
  String get memoryMore;

  /// No description provided for @memoryNotYet.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não'**
  String get memoryNotYet;

  /// No description provided for @memoryPractice.
  ///
  /// In pt, this message translates to:
  /// **'Treinar mesmo assim'**
  String get memoryPractice;

  /// No description provided for @memoryPracticeNote.
  ///
  /// In pt, this message translates to:
  /// **'Treino livre: não muda as revisões nem rende passos.'**
  String get memoryPracticeNote;

  /// No description provided for @memoryReveal.
  ///
  /// In pt, this message translates to:
  /// **'Revelar'**
  String get memoryReveal;

  /// No description provided for @memoryRungFew.
  ///
  /// In pt, this message translates to:
  /// **'Agora, quase sem ajuda'**
  String get memoryRungFew;

  /// No description provided for @memoryRungFill.
  ///
  /// In pt, this message translates to:
  /// **'Monte o versículo, palavra por palavra'**
  String get memoryRungFill;

  /// No description provided for @memoryRungInitials.
  ///
  /// In pt, this message translates to:
  /// **'Só as iniciais'**
  String get memoryRungInitials;

  /// No description provided for @memoryRungRead.
  ///
  /// In pt, this message translates to:
  /// **'Leia com calma'**
  String get memoryRungRead;

  /// No description provided for @memorySubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Fixe na memória'**
  String get memorySubtitle;

  /// No description provided for @memoryTagNew.
  ///
  /// In pt, this message translates to:
  /// **'Verso novo'**
  String get memoryTagNew;

  /// No description provided for @memoryTagPractice.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get memoryTagPractice;

  /// No description provided for @memoryTagReview.
  ///
  /// In pt, this message translates to:
  /// **'Revisão'**
  String get memoryTagReview;

  /// No description provided for @memoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Memorizar'**
  String get memoryTitle;

  /// No description provided for @modeBadgeCleared.
  ///
  /// In pt, this message translates to:
  /// **'Concluída'**
  String get modeBadgeCleared;

  /// No description provided for @modeBadgeCurrent.
  ///
  /// In pt, this message translates to:
  /// **'Atual'**
  String get modeBadgeCurrent;

  /// No description provided for @modeBadgeHere.
  ///
  /// In pt, this message translates to:
  /// **'Você está aqui'**
  String get modeBadgeHere;

  /// No description provided for @modeBadgeInProgress.
  ///
  /// In pt, this message translates to:
  /// **'Em andamento'**
  String get modeBadgeInProgress;

  /// No description provided for @modeBadgeLocked.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueada'**
  String get modeBadgeLocked;

  /// Selo no portal de Compreensão quando o leitor domina Observação
  ///
  /// In pt, this message translates to:
  /// **'Recomendado para você'**
  String get modeBadgeRecommended;

  /// No description provided for @modeBadgeReview.
  ///
  /// In pt, this message translates to:
  /// **'Revisão'**
  String get modeBadgeReview;

  /// No description provided for @modeBannerHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque para trocar de modo'**
  String get modeBannerHint;

  /// No description provided for @modeBannerSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Modo: {name}. {tagline}.'**
  String modeBannerSemantics(String name, String tagline);

  /// No description provided for @modeCaminhadaBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Ligue os fatos: causas, contexto e o fio da narrativa.'**
  String get modeCaminhadaBlurb;

  /// No description provided for @modeCaminhadaExample.
  ///
  /// In pt, this message translates to:
  /// **'Por que a luz vem antes do sol, que só aparece no quarto dia?'**
  String get modeCaminhadaExample;

  /// Nome do 2º modo (id interno caminhada)
  ///
  /// In pt, this message translates to:
  /// **'Compreensão'**
  String get modeCaminhadaLabel;

  /// No description provided for @modeCaminhadaShort.
  ///
  /// In pt, this message translates to:
  /// **'Causas, contexto e o fio da história'**
  String get modeCaminhadaShort;

  /// No description provided for @modeCaminhadaSkill1.
  ///
  /// In pt, this message translates to:
  /// **'Relacionar'**
  String get modeCaminhadaSkill1;

  /// No description provided for @modeCaminhadaSkill2.
  ///
  /// In pt, this message translates to:
  /// **'Comparar'**
  String get modeCaminhadaSkill2;

  /// No description provided for @modeCaminhadaSkill3.
  ///
  /// In pt, this message translates to:
  /// **'Encadear'**
  String get modeCaminhadaSkill3;

  /// No description provided for @modeCaminhadaTagline.
  ///
  /// In pt, this message translates to:
  /// **'O que o texto comunica'**
  String get modeCaminhadaTagline;

  /// Legenda sob o emblema do modo
  ///
  /// In pt, this message translates to:
  /// **'concluída'**
  String get modeCaptionCleared;

  /// No description provided for @modeCaptionCurrent.
  ///
  /// In pt, this message translates to:
  /// **'atual'**
  String get modeCaptionCurrent;

  /// No description provided for @modeCaptionLocked.
  ///
  /// In pt, this message translates to:
  /// **'bloqueada'**
  String get modeCaptionLocked;

  /// Modo concluído; name = nome do modo (Observação…)
  ///
  /// In pt, this message translates to:
  /// **'{name} concluída'**
  String modeCleared(String name);

  /// No description provided for @modeClearedReview.
  ///
  /// In pt, this message translates to:
  /// **'Concluída · revise quando quiser'**
  String get modeClearedReview;

  /// No description provided for @modeCtaContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar em {name}'**
  String modeCtaContinue(String name);

  /// No description provided for @modeCtaReview.
  ///
  /// In pt, this message translates to:
  /// **'Revisar {name}'**
  String modeCtaReview(String name);

  /// No description provided for @modeCtaStart.
  ///
  /// In pt, this message translates to:
  /// **'Começar em {name}'**
  String modeCtaStart(String name);

  /// No description provided for @modeCtaStudy.
  ///
  /// In pt, this message translates to:
  /// **'Caminhar em {name}'**
  String modeCtaStudy(String name);

  /// No description provided for @modeCurrent.
  ///
  /// In pt, this message translates to:
  /// **'{name} atual'**
  String modeCurrent(String name);

  /// No description provided for @modeDescentSemantics.
  ///
  /// In pt, this message translates to:
  /// **'{name}, modo {ordinal}. {tagline}. {status}'**
  String modeDescentSemantics(
    String name,
    String ordinal,
    String tagline,
    String status,
  );

  /// Rótulo do exemplo de pergunta na escolha de modo
  ///
  /// In pt, this message translates to:
  /// **'Exemplo · Gn 1:3'**
  String get modeExampleLabel;

  /// No description provided for @modeLockHint.
  ///
  /// In pt, this message translates to:
  /// **'Conclua {name} para liberar'**
  String modeLockHint(String name);

  /// No description provided for @modeLocked.
  ///
  /// In pt, this message translates to:
  /// **'{name} bloqueada'**
  String modeLocked(String name);

  /// No description provided for @modeNamed.
  ///
  /// In pt, this message translates to:
  /// **'Modo {name}'**
  String modeNamed(String name);

  /// ordinal = I, II, III
  ///
  /// In pt, this message translates to:
  /// **'Modo {ordinal}'**
  String modeOrdinal(String ordinal);

  /// No description provided for @modeOrdinalBadge.
  ///
  /// In pt, this message translates to:
  /// **'Modo {ordinal} · {badge}'**
  String modeOrdinalBadge(String ordinal, String badge);

  /// No description provided for @modePickerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como você quer\ncaminhar?'**
  String get modePickerTitle;

  /// No description provided for @modePickerTopBar.
  ///
  /// In pt, this message translates to:
  /// **'Antes de partir'**
  String get modePickerTopBar;

  /// Linha da tela de escolha de modo na oferta de Compreensão (40+ respostas, 90%+)
  ///
  /// In pt, this message translates to:
  /// **'Você acertou {pct}% de primeira em Observação. Nesta trilha, já pode começar em Compreensão.'**
  String modePlacementLine(int pct);

  /// No description provided for @modePrevAlmostDone.
  ///
  /// In pt, this message translates to:
  /// **'{name} quase concluída'**
  String modePrevAlmostDone(String name);

  /// No description provided for @modeProfundezasBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Busque o sentido: o que o texto revela de Deus e para você.'**
  String get modeProfundezasBlurb;

  /// No description provided for @modeProfundezasExample.
  ///
  /// In pt, this message translates to:
  /// **'O que a luz antes do sol revela sobre quem sustenta a criação?'**
  String get modeProfundezasExample;

  /// Nome do 3º modo (id interno profundezas)
  ///
  /// In pt, this message translates to:
  /// **'Interpretação'**
  String get modeProfundezasLabel;

  /// No description provided for @modeProfundezasShort.
  ///
  /// In pt, this message translates to:
  /// **'O que revela de Deus e para você'**
  String get modeProfundezasShort;

  /// No description provided for @modeProfundezasSkill1.
  ///
  /// In pt, this message translates to:
  /// **'Interpretar'**
  String get modeProfundezasSkill1;

  /// No description provided for @modeProfundezasSkill2.
  ///
  /// In pt, this message translates to:
  /// **'Sustentar'**
  String get modeProfundezasSkill2;

  /// No description provided for @modeProfundezasSkill3.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar'**
  String get modeProfundezasSkill3;

  /// No description provided for @modeProfundezasTagline.
  ///
  /// In pt, this message translates to:
  /// **'O que o texto significa'**
  String get modeProfundezasTagline;

  /// No description provided for @modeRuleFootnote.
  ///
  /// In pt, this message translates to:
  /// **'Três leituras do mesmo texto · conclua um modo para liberar o próximo'**
  String get modeRuleFootnote;

  /// No description provided for @modeRuleShort.
  ///
  /// In pt, this message translates to:
  /// **'Conclua um modo para liberar o próximo'**
  String get modeRuleShort;

  /// No description provided for @modeScenesLeft.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 cena de {name}} other{Faltam {count} cenas de {name}}}'**
  String modeScenesLeft(int count, String name);

  /// No description provided for @modeScenesProgress.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} cenas'**
  String modeScenesProgress(int done, int total);

  /// No description provided for @modeSementeBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Repare nas palavras, nos fatos e na ordem em que acontecem.'**
  String get modeSementeBlurb;

  /// No description provided for @modeSementeExample.
  ///
  /// In pt, this message translates to:
  /// **'O que Deus disse no primeiro dia?'**
  String get modeSementeExample;

  /// Nome do 1º modo (id interno semente)
  ///
  /// In pt, this message translates to:
  /// **'Observação'**
  String get modeSementeLabel;

  /// No description provided for @modeSementeShort.
  ///
  /// In pt, this message translates to:
  /// **'Palavras, fatos e a ordem deles'**
  String get modeSementeShort;

  /// No description provided for @modeSementeSkill1.
  ///
  /// In pt, this message translates to:
  /// **'Reconhecer'**
  String get modeSementeSkill1;

  /// No description provided for @modeSementeSkill2.
  ///
  /// In pt, this message translates to:
  /// **'Identificar'**
  String get modeSementeSkill2;

  /// No description provided for @modeSementeSkill3.
  ///
  /// In pt, this message translates to:
  /// **'Ordenar'**
  String get modeSementeSkill3;

  /// No description provided for @modeSementeTagline.
  ///
  /// In pt, this message translates to:
  /// **'O que o texto diz'**
  String get modeSementeTagline;

  /// No description provided for @modeSessionFootnote.
  ///
  /// In pt, this message translates to:
  /// **'Troca só nesta sessão · ao fechar o app, volta para {mode}'**
  String modeSessionFootnote(String mode);

  /// No description provided for @modeSheetEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Modo'**
  String get modeSheetEyebrow;

  /// No description provided for @modeSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como você quer caminhar?'**
  String get modeSheetTitle;

  /// No description provided for @modeStartFirstScene.
  ///
  /// In pt, this message translates to:
  /// **'Comece pela primeira cena'**
  String get modeStartFirstScene;

  /// No description provided for @modeSwitch.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get modeSwitch;

  /// No description provided for @moderationAlsoBlock.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear também'**
  String get moderationAlsoBlock;

  /// No description provided for @moderationBlock.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear'**
  String get moderationBlock;

  /// No description provided for @moderationBlockConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear {name}'**
  String moderationBlockConfirm(String name);

  /// No description provided for @moderationBlockFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível bloquear. Tente de novo.'**
  String get moderationBlockFailed;

  /// No description provided for @moderationBlockHint.
  ///
  /// In pt, this message translates to:
  /// **'{name} some dos rankings para você e não consegue mais te chamar, desafiar ou reconhecer.'**
  String moderationBlockHint(String name);

  /// No description provided for @moderationBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Você bloqueou {name}.'**
  String moderationBlocked(String name);

  /// No description provided for @moderationCommentHint.
  ///
  /// In pt, this message translates to:
  /// **'Conte o que aconteceu (opcional)'**
  String get moderationCommentHint;

  /// No description provided for @moderationMenuLabel.
  ///
  /// In pt, this message translates to:
  /// **'Denunciar ou bloquear'**
  String get moderationMenuLabel;

  /// No description provided for @moderationMenuSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O que você quer fazer?'**
  String get moderationMenuSubtitle;

  /// No description provided for @moderationReasonHarassment.
  ///
  /// In pt, this message translates to:
  /// **'Assédio ou ameaça'**
  String get moderationReasonHarassment;

  /// No description provided for @moderationReasonOffensiveName.
  ///
  /// In pt, this message translates to:
  /// **'Nome ofensivo'**
  String get moderationReasonOffensiveName;

  /// No description provided for @moderationReasonOffensivePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto imprópria'**
  String get moderationReasonOffensivePhoto;

  /// No description provided for @moderationReasonOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro motivo'**
  String get moderationReasonOther;

  /// No description provided for @moderationReasonSpam.
  ///
  /// In pt, this message translates to:
  /// **'Spam ou golpe'**
  String get moderationReasonSpam;

  /// No description provided for @moderationReport.
  ///
  /// In pt, this message translates to:
  /// **'Denunciar'**
  String get moderationReport;

  /// No description provided for @moderationReportFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível enviar. Tente de novo.'**
  String get moderationReportFailed;

  /// No description provided for @moderationReportHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome, foto ou atitude imprópria. A equipe analisa em até 24 horas.'**
  String get moderationReportHint;

  /// No description provided for @moderationReportSent.
  ///
  /// In pt, this message translates to:
  /// **'Denúncia enviada. Obrigado por cuidar da caravana.'**
  String get moderationReportSent;

  /// No description provided for @moderationReportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Denunciar {name}'**
  String moderationReportTitle(String name);

  /// No description provided for @moderationSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar denúncia'**
  String get moderationSend;

  /// No description provided for @moderationUnblock.
  ///
  /// In pt, this message translates to:
  /// **'Desbloquear'**
  String get moderationUnblock;

  /// No description provided for @moderationUnblockHint.
  ///
  /// In pt, this message translates to:
  /// **'{name} volta a aparecer para você.'**
  String moderationUnblockHint(String name);

  /// No description provided for @moderationUnblocked.
  ///
  /// In pt, this message translates to:
  /// **'Você desbloqueou {name}.'**
  String moderationUnblocked(String name);

  /// No description provided for @moderationUnknownName.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino'**
  String get moderationUnknownName;

  /// No description provided for @monthCloseCardCta.
  ///
  /// In pt, this message translates to:
  /// **'Ver'**
  String get monthCloseCardCta;

  /// No description provided for @monthCloseCompanheiro.
  ///
  /// In pt, this message translates to:
  /// **'Companheiros do mês'**
  String get monthCloseCompanheiro;

  /// No description provided for @monthCloseCompanheiroLine.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia caminhando juntos} other{{count} dias caminhando juntos}}'**
  String monthCloseCompanheiroLine(int count);

  /// No description provided for @monthCloseConstanteLine.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia com cena ou Fornalha} other{{count} dias com cena ou Fornalha}}'**
  String monthCloseConstanteLine(int count);

  /// No description provided for @monthCloseCoverScenes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{cena caminhada juntos} other{cenas caminhadas juntos}}'**
  String monthCloseCoverScenes(int count);

  /// No description provided for @monthCloseCoverTitle.
  ///
  /// In pt, this message translates to:
  /// **'O caminho de {month}'**
  String monthCloseCoverTitle(String month);

  /// No description provided for @monthCloseDesafianteLine.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 desafio concluído} other{{count} desafios concluídos}}'**
  String monthCloseDesafianteLine(int count);

  /// No description provided for @monthCloseEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Caravana'**
  String get monthCloseEyebrow;

  /// No description provided for @monthCloseGoalBeyond.
  ///
  /// In pt, this message translates to:
  /// **'E a Caravana seguiu caminhando: {percent}% da meta.'**
  String monthCloseGoalBeyond(int percent);

  /// No description provided for @monthCloseGoalEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'A meta da Caravana'**
  String get monthCloseGoalEyebrow;

  /// No description provided for @monthCloseGoalMet.
  ///
  /// In pt, this message translates to:
  /// **'Meta batida no dia {day}'**
  String monthCloseGoalMet(int day);

  /// No description provided for @monthCloseGoalMissed.
  ///
  /// In pt, this message translates to:
  /// **'Chegamos a {percent}% da meta'**
  String monthCloseGoalMissed(int percent);

  /// No description provided for @monthCloseGoalMissedLine.
  ///
  /// In pt, this message translates to:
  /// **'Cada cena contou. O próximo mês começa junto.'**
  String get monthCloseGoalMissedLine;

  /// No description provided for @monthCloseGoalOf.
  ///
  /// In pt, this message translates to:
  /// **'de {goal} cenas'**
  String monthCloseGoalOf(int goal);

  /// No description provided for @monthCloseGuardiao.
  ///
  /// In pt, this message translates to:
  /// **'Guardião de {book}'**
  String monthCloseGuardiao(String book);

  /// No description provided for @monthCloseGuardiaoLine.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 capítulo lido} other{{count} capítulos lidos}}'**
  String monthCloseGuardiaoLine(int count);

  /// No description provided for @monthCloseGuardiaoPlain.
  ///
  /// In pt, this message translates to:
  /// **'Guardião da Palavra'**
  String get monthCloseGuardiaoPlain;

  /// No description provided for @monthCloseNextCta.
  ///
  /// In pt, this message translates to:
  /// **'Caminhar em {month}'**
  String monthCloseNextCta(String month);

  /// No description provided for @monthCloseNextEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'{month} começou'**
  String monthCloseNextEyebrow(String month);

  /// No description provided for @monthCloseNextGoal.
  ///
  /// In pt, this message translates to:
  /// **'Nova meta da Caravana: {goal} cenas'**
  String monthCloseNextGoal(int goal);

  /// No description provided for @monthCloseNextLine.
  ///
  /// In pt, this message translates to:
  /// **'Pódio e títulos começam do zero. Todo mundo larga junto.'**
  String get monthCloseNextLine;

  /// No description provided for @monthClosePodium.
  ///
  /// In pt, this message translates to:
  /// **'Pódio'**
  String get monthClosePodium;

  /// No description provided for @monthClosePodiumMode.
  ///
  /// In pt, this message translates to:
  /// **'Pódio · {mode}'**
  String monthClosePodiumMode(String mode);

  /// No description provided for @monthClosePodiumYou.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get monthClosePodiumYou;

  /// No description provided for @monthClosePosterCaravan.
  ///
  /// In pt, this message translates to:
  /// **'{scenes} cenas · {walkers} pessoas'**
  String monthClosePosterCaravan(int scenes, int walkers);

  /// No description provided for @monthClosePosterEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Caravana · {month} {year}'**
  String monthClosePosterEyebrow(String month, String year);

  /// No description provided for @monthClosePosterWalked.
  ///
  /// In pt, this message translates to:
  /// **'Eu caminhei'**
  String get monthClosePosterWalked;

  /// No description provided for @monthCloseShareText.
  ///
  /// In pt, this message translates to:
  /// **'A Caravana de {month} no STWAY. {url}'**
  String monthCloseShareText(String month, String url);

  /// No description provided for @monthCloseSheetBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja quem ficou no pódio e quem levou Constante, Guardião, Companheiros e Desafiante.'**
  String get monthCloseSheetBody;

  /// No description provided for @monthCloseSheetBodyWon.
  ///
  /// In pt, this message translates to:
  /// **'Você levou: {titles}.'**
  String monthCloseSheetBodyWon(String titles);

  /// No description provided for @monthCloseSheetCta.
  ///
  /// In pt, this message translates to:
  /// **'Ver o fechamento'**
  String get monthCloseSheetCta;

  /// No description provided for @monthCloseSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'A Caravana de {month} fechou'**
  String monthCloseSheetTitle(String month);

  /// No description provided for @monthCloseSteps.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 passo} other{{count} passos}}'**
  String monthCloseSteps(int count);

  /// No description provided for @monthCloseTie.
  ///
  /// In pt, this message translates to:
  /// **'Empate: todos levam'**
  String get monthCloseTie;

  /// No description provided for @monthCloseUnnamed.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino'**
  String get monthCloseUnnamed;

  /// No description provided for @monthCloseWalkers.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 pessoa caminhou na Caravana} other{{count} pessoas caminharam juntas}}'**
  String monthCloseWalkers(int count);

  /// No description provided for @monthCloseYouDaysShort.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String monthCloseYouDaysShort(int count);

  /// No description provided for @monthCloseYouEyebrowMonth.
  ///
  /// In pt, this message translates to:
  /// **'Seu {month}'**
  String monthCloseYouEyebrowMonth(String month);

  /// No description provided for @monthCloseYouNone.
  ///
  /// In pt, this message translates to:
  /// **'Este mês passou sem cena sua. O próximo começa agora, e a Caravana espera por você.'**
  String get monthCloseYouNone;

  /// No description provided for @monthCloseYouPart.
  ///
  /// In pt, this message translates to:
  /// **'Suas {mine} estão entre as {total} cenas da Caravana.'**
  String monthCloseYouPart(String mine, int total);

  /// No description provided for @monthCloseYouScenesShort.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena} other{{count} cenas}}'**
  String monthCloseYouScenesShort(int count);

  /// No description provided for @monthCloseYouWon.
  ///
  /// In pt, this message translates to:
  /// **'Você levou'**
  String get monthCloseYouWon;

  /// No description provided for @monthTitleCompanheiro.
  ///
  /// In pt, this message translates to:
  /// **'Companheiro'**
  String get monthTitleCompanheiro;

  /// No description provided for @monthTitleCompanheiroWhat.
  ///
  /// In pt, this message translates to:
  /// **'A dupla que mais caminhou junta'**
  String get monthTitleCompanheiroWhat;

  /// No description provided for @monthTitleConstante.
  ///
  /// In pt, this message translates to:
  /// **'Constante'**
  String get monthTitleConstante;

  /// No description provided for @monthTitleConstanteWhat.
  ///
  /// In pt, this message translates to:
  /// **'Quem mais apareceu no caminho'**
  String get monthTitleConstanteWhat;

  /// No description provided for @monthTitleDesafiante.
  ///
  /// In pt, this message translates to:
  /// **'Desafiante'**
  String get monthTitleDesafiante;

  /// No description provided for @monthTitleDesafianteWhat.
  ///
  /// In pt, this message translates to:
  /// **'Quem mais encarou Desafios'**
  String get monthTitleDesafianteWhat;

  /// No description provided for @monthTitleGuardiao.
  ///
  /// In pt, this message translates to:
  /// **'Guardião'**
  String get monthTitleGuardiao;

  /// No description provided for @monthTitleGuardiaoWhat.
  ///
  /// In pt, this message translates to:
  /// **'Quem mais leu a Bíblia'**
  String get monthTitleGuardiaoWhat;

  /// No description provided for @monthTitlePodium.
  ///
  /// In pt, this message translates to:
  /// **'{place}º lugar no pódio'**
  String monthTitlePodium(int place);

  /// No description provided for @morphAbsolute.
  ///
  /// In pt, this message translates to:
  /// **'absoluto'**
  String get morphAbsolute;

  /// No description provided for @morphAdjective.
  ///
  /// In pt, this message translates to:
  /// **'adjetivo'**
  String get morphAdjective;

  /// No description provided for @morphAdverb.
  ///
  /// In pt, this message translates to:
  /// **'advérbio'**
  String get morphAdverb;

  /// No description provided for @morphAdverbConjAc.
  ///
  /// In pt, this message translates to:
  /// **'advérbio/conj. (ac)'**
  String get morphAdverbConjAc;

  /// No description provided for @morphArticle.
  ///
  /// In pt, this message translates to:
  /// **'artigo'**
  String get morphArticle;

  /// No description provided for @morphBoth.
  ///
  /// In pt, this message translates to:
  /// **'ambos'**
  String get morphBoth;

  /// No description provided for @morphCaseAccusative.
  ///
  /// In pt, this message translates to:
  /// **'acusativo'**
  String get morphCaseAccusative;

  /// No description provided for @morphCaseDative.
  ///
  /// In pt, this message translates to:
  /// **'dativo'**
  String get morphCaseDative;

  /// No description provided for @morphCaseGenitive.
  ///
  /// In pt, this message translates to:
  /// **'genitivo'**
  String get morphCaseGenitive;

  /// No description provided for @morphCaseNominative.
  ///
  /// In pt, this message translates to:
  /// **'nominativo'**
  String get morphCaseNominative;

  /// No description provided for @morphCaseVocative.
  ///
  /// In pt, this message translates to:
  /// **'vocativo'**
  String get morphCaseVocative;

  /// No description provided for @morphConjConsecutive.
  ///
  /// In pt, this message translates to:
  /// **'conjunção consecut./conj.'**
  String get morphConjConsecutive;

  /// No description provided for @morphConjunction.
  ///
  /// In pt, this message translates to:
  /// **'conjunção'**
  String get morphConjunction;

  /// No description provided for @morphConstruct.
  ///
  /// In pt, this message translates to:
  /// **'construto'**
  String get morphConstruct;

  /// No description provided for @morphDemonstrativeArticle.
  ///
  /// In pt, this message translates to:
  /// **'artigo demonstrativo'**
  String get morphDemonstrativeArticle;

  /// No description provided for @morphDetermined.
  ///
  /// In pt, this message translates to:
  /// **'determinado'**
  String get morphDetermined;

  /// No description provided for @morphDivineName.
  ///
  /// In pt, this message translates to:
  /// **'nome divino'**
  String get morphDivineName;

  /// No description provided for @morphDual.
  ///
  /// In pt, this message translates to:
  /// **'dual'**
  String get morphDual;

  /// No description provided for @morphExplainAbsolute.
  ///
  /// In pt, this message translates to:
  /// **'Absoluto = forma livre do nome, sem “de…” colado.'**
  String get morphExplainAbsolute;

  /// No description provided for @morphExplainAdjective.
  ///
  /// In pt, this message translates to:
  /// **'Adjetivo = qualifica o nome (“bom”, “grande”, “santo”).'**
  String get morphExplainAdjective;

  /// No description provided for @morphExplainAdverb.
  ///
  /// In pt, this message translates to:
  /// **'Advérbio = modifica a ação (“ainda”, “muito”, “ali”).'**
  String get morphExplainAdverb;

  /// No description provided for @morphExplainAorist.
  ///
  /// In pt, this message translates to:
  /// **'Aoristo = ação vista como um ponto (sem duração).'**
  String get morphExplainAorist;

  /// No description provided for @morphExplainArticle.
  ///
  /// In pt, this message translates to:
  /// **'Artigo = marca o determinado (“o”, “a”) no hebraico.'**
  String get morphExplainArticle;

  /// No description provided for @morphExplainCohortative.
  ///
  /// In pt, this message translates to:
  /// **'Coortativo = “vamos…” / desejo na 1ª pessoa (“façamos”).'**
  String get morphExplainCohortative;

  /// No description provided for @morphExplainConjunction.
  ///
  /// In pt, this message translates to:
  /// **'Conjunção = une frases ou palavras (“e”, “mas”, “que”).'**
  String get morphExplainConjunction;

  /// No description provided for @morphExplainConstruct.
  ///
  /// In pt, this message translates to:
  /// **'Construto = “de…” — liga dois nomes (casa de Davi).'**
  String get morphExplainConstruct;

  /// No description provided for @morphExplainDetermined.
  ///
  /// In pt, this message translates to:
  /// **'Determinado = forma marcada como “o/a” (definida).'**
  String get morphExplainDetermined;

  /// No description provided for @morphExplainDivineName.
  ///
  /// In pt, this message translates to:
  /// **'Nome divino = referência a Deus no original.'**
  String get morphExplainDivineName;

  /// No description provided for @morphExplainDual.
  ///
  /// In pt, this message translates to:
  /// **'Dual = exatamente dois (olhos, mãos, ou um par).'**
  String get morphExplainDual;

  /// No description provided for @morphExplainFem.
  ///
  /// In pt, this message translates to:
  /// **'Feminino = gênero gramatical no original (não é “fêmea” em português).'**
  String get morphExplainFem;

  /// No description provided for @morphExplainFuture.
  ///
  /// In pt, this message translates to:
  /// **'Futuro = ação ainda por vir.'**
  String get morphExplainFuture;

  /// No description provided for @morphExplainHifil.
  ///
  /// In pt, this message translates to:
  /// **'Hifil = causativo (“fazer alguém fazer”, “fazer acontecer”).'**
  String get morphExplainHifil;

  /// No description provided for @morphExplainHitpael.
  ///
  /// In pt, this message translates to:
  /// **'Hitpael = reflexivo ou recíproco (“fazer a si mesmo”, “uns aos outros”).'**
  String get morphExplainHitpael;

  /// No description provided for @morphExplainHofal.
  ///
  /// In pt, this message translates to:
  /// **'Hofal = passiva do hifil (“foi feito causar”).'**
  String get morphExplainHofal;

  /// No description provided for @morphExplainImperative.
  ///
  /// In pt, this message translates to:
  /// **'Imperativo = ordem ou pedido direto.'**
  String get morphExplainImperative;

  /// No description provided for @morphExplainImperfectGk.
  ///
  /// In pt, this message translates to:
  /// **'Imperfeito grego = ação contínua ou repetida no passado.'**
  String get morphExplainImperfectGk;

  /// No description provided for @morphExplainImperfectHeb.
  ///
  /// In pt, this message translates to:
  /// **'Imperfecto = ação em curso, habitual ou futura.'**
  String get morphExplainImperfectHeb;

  /// No description provided for @morphExplainInfAbsolute.
  ///
  /// In pt, this message translates to:
  /// **'Infinitivo absoluto = ênfase (“certamente fará”, “fazer de fato”).'**
  String get morphExplainInfAbsolute;

  /// No description provided for @morphExplainInfConstruct.
  ///
  /// In pt, this message translates to:
  /// **'Infinitivo construto = forma verbal que se liga a outra palavra (“ao fazer”).'**
  String get morphExplainInfConstruct;

  /// No description provided for @morphExplainJussive.
  ///
  /// In pt, this message translates to:
  /// **'Jussivo = desejo ou ordem suave na 3ª pessoa (“que ele…”).'**
  String get morphExplainJussive;

  /// No description provided for @morphExplainMasc.
  ///
  /// In pt, this message translates to:
  /// **'Masculino = gênero gramatical no original (não é “macho” em português).'**
  String get morphExplainMasc;

  /// No description provided for @morphExplainNeuter.
  ///
  /// In pt, this message translates to:
  /// **'Neutro = gênero gramatical sem masculino nem feminino (comum no grego).'**
  String get morphExplainNeuter;

  /// No description provided for @morphExplainNifal.
  ///
  /// In pt, this message translates to:
  /// **'Nifal = voz passiva ou reflexiva (“foi feito”, “se fez”).'**
  String get morphExplainNifal;

  /// No description provided for @morphExplainNoun.
  ///
  /// In pt, this message translates to:
  /// **'Substantivo = nomeia pessoa, lugar, coisa ou ideia.'**
  String get morphExplainNoun;

  /// No description provided for @morphExplainObjectMarker.
  ///
  /// In pt, this message translates to:
  /// **'Marcador de objeto = aponta o complemento direto no hebraico (não se traduz).'**
  String get morphExplainObjectMarker;

  /// No description provided for @morphExplainParticiple.
  ///
  /// In pt, this message translates to:
  /// **'Particípio = ação como qualidade ou estado contínuo (“o que faz”).'**
  String get morphExplainParticiple;

  /// No description provided for @morphExplainParticle.
  ///
  /// In pt, this message translates to:
  /// **'Partícula = palavra pequena que amarra o sentido (não é o “miolo” do versículo).'**
  String get morphExplainParticle;

  /// No description provided for @morphExplainPerfect.
  ///
  /// In pt, this message translates to:
  /// **'Perfeito = ação vista como completa (muitas vezes no passado).'**
  String get morphExplainPerfect;

  /// No description provided for @morphExplainPerson1.
  ///
  /// In pt, this message translates to:
  /// **'1ª pessoa = eu / nós — quem fala.'**
  String get morphExplainPerson1;

  /// No description provided for @morphExplainPerson2.
  ///
  /// In pt, this message translates to:
  /// **'2ª pessoa = tu / vós — a quem se fala.'**
  String get morphExplainPerson2;

  /// No description provided for @morphExplainPerson3.
  ///
  /// In pt, this message translates to:
  /// **'3ª pessoa = ele / ela / eles — de quem se fala.'**
  String get morphExplainPerson3;

  /// No description provided for @morphExplainPiel.
  ///
  /// In pt, this message translates to:
  /// **'Piel = ação intensa ou causativa (“fazer de verdade”, “intensificar”).'**
  String get morphExplainPiel;

  /// No description provided for @morphExplainPl.
  ///
  /// In pt, this message translates to:
  /// **'Plural = mais de um. Em alguns nomes (como Elohim), pode marcar majestade, não quantidade.'**
  String get morphExplainPl;

  /// No description provided for @morphExplainPrep.
  ///
  /// In pt, this message translates to:
  /// **'Preposição = liga o sentido (“em”, “para”, “com”, “sobre”).'**
  String get morphExplainPrep;

  /// No description provided for @morphExplainPresent.
  ///
  /// In pt, this message translates to:
  /// **'Presente = ação agora ou habitual.'**
  String get morphExplainPresent;

  /// No description provided for @morphExplainPronominal.
  ///
  /// In pt, this message translates to:
  /// **'Pronominal = o sufixo funciona como pronome (“meu”, “nosso”, “deles”).'**
  String get morphExplainPronominal;

  /// No description provided for @morphExplainProper.
  ///
  /// In pt, this message translates to:
  /// **'Próprio = nome de pessoa, lugar ou título específico.'**
  String get morphExplainProper;

  /// No description provided for @morphExplainPual.
  ///
  /// In pt, this message translates to:
  /// **'Pual = passiva do piel (“foi feito com intensidade”).'**
  String get morphExplainPual;

  /// No description provided for @morphExplainQal.
  ///
  /// In pt, this message translates to:
  /// **'Qal = ação simples, no sentido básico do verbo.'**
  String get morphExplainQal;

  /// No description provided for @morphExplainSing.
  ///
  /// In pt, this message translates to:
  /// **'Singular = um só — uma pessoa, coisa ou ação.'**
  String get morphExplainSing;

  /// No description provided for @morphExplainSuffix.
  ///
  /// In pt, this message translates to:
  /// **'Sufixo = terminção colada na palavra (muitas vezes “meu”, “teu”, “dele”).'**
  String get morphExplainSuffix;

  /// No description provided for @morphExplainVerb.
  ///
  /// In pt, this message translates to:
  /// **'Verbo = a ação ou o estado no versículo.'**
  String get morphExplainVerb;

  /// No description provided for @morphExplainWayyiqtol.
  ///
  /// In pt, this message translates to:
  /// **'Wayyiqtol = narrativa sequencial (“e então…”), típica das histórias.'**
  String get morphExplainWayyiqtol;

  /// No description provided for @morphExplainWeqatal.
  ///
  /// In pt, this message translates to:
  /// **'Weqatal = sequência no perfeito — continua a linha narrativa ou instrutiva.'**
  String get morphExplainWeqatal;

  /// No description provided for @morphExtraGentilic.
  ///
  /// In pt, this message translates to:
  /// **'gentílico'**
  String get morphExtraGentilic;

  /// No description provided for @morphExtraLocal.
  ///
  /// In pt, this message translates to:
  /// **'local'**
  String get morphExtraLocal;

  /// No description provided for @morphExtraProper.
  ///
  /// In pt, this message translates to:
  /// **'nome próprio'**
  String get morphExtraProper;

  /// No description provided for @morphExtraTitle.
  ///
  /// In pt, this message translates to:
  /// **'título'**
  String get morphExtraTitle;

  /// No description provided for @morphFem.
  ///
  /// In pt, this message translates to:
  /// **'fem.'**
  String get morphFem;

  /// No description provided for @morphGenderFeminine.
  ///
  /// In pt, this message translates to:
  /// **'feminino'**
  String get morphGenderFeminine;

  /// No description provided for @morphGenderMasculine.
  ///
  /// In pt, this message translates to:
  /// **'masculino'**
  String get morphGenderMasculine;

  /// No description provided for @morphInConstruct.
  ///
  /// In pt, this message translates to:
  /// **'em construto'**
  String get morphInConstruct;

  /// No description provided for @morphInterjection.
  ///
  /// In pt, this message translates to:
  /// **'interjeição'**
  String get morphInterjection;

  /// No description provided for @morphLangAramaic.
  ///
  /// In pt, this message translates to:
  /// **'aramaico'**
  String get morphLangAramaic;

  /// No description provided for @morphLangGreek.
  ///
  /// In pt, this message translates to:
  /// **'grego'**
  String get morphLangGreek;

  /// No description provided for @morphLangHebrew.
  ///
  /// In pt, this message translates to:
  /// **'hebraico'**
  String get morphLangHebrew;

  /// No description provided for @morphMasc.
  ///
  /// In pt, this message translates to:
  /// **'masc.'**
  String get morphMasc;

  /// No description provided for @morphMoodImperative.
  ///
  /// In pt, this message translates to:
  /// **'imperativo'**
  String get morphMoodImperative;

  /// No description provided for @morphMoodIndicative.
  ///
  /// In pt, this message translates to:
  /// **'indicativo'**
  String get morphMoodIndicative;

  /// No description provided for @morphMoodInfinitive.
  ///
  /// In pt, this message translates to:
  /// **'infinitivo'**
  String get morphMoodInfinitive;

  /// No description provided for @morphMoodOptative.
  ///
  /// In pt, this message translates to:
  /// **'optativo'**
  String get morphMoodOptative;

  /// No description provided for @morphMoodParticiple.
  ///
  /// In pt, this message translates to:
  /// **'particípio'**
  String get morphMoodParticiple;

  /// No description provided for @morphMoodSubjunctive.
  ///
  /// In pt, this message translates to:
  /// **'subjuntivo'**
  String get morphMoodSubjunctive;

  /// No description provided for @morphNegativeParticle.
  ///
  /// In pt, this message translates to:
  /// **'partícula negativa'**
  String get morphNegativeParticle;

  /// No description provided for @morphNeuter.
  ///
  /// In pt, this message translates to:
  /// **'neutro'**
  String get morphNeuter;

  /// No description provided for @morphNoun.
  ///
  /// In pt, this message translates to:
  /// **'substantivo'**
  String get morphNoun;

  /// No description provided for @morphNounCommon.
  ///
  /// In pt, this message translates to:
  /// **'comum'**
  String get morphNounCommon;

  /// No description provided for @morphNounGentilic.
  ///
  /// In pt, this message translates to:
  /// **'gentílico'**
  String get morphNounGentilic;

  /// No description provided for @morphNounPlace.
  ///
  /// In pt, this message translates to:
  /// **'lugar'**
  String get morphNounPlace;

  /// No description provided for @morphNounProper.
  ///
  /// In pt, this message translates to:
  /// **'próprio'**
  String get morphNounProper;

  /// No description provided for @morphNounTitle.
  ///
  /// In pt, this message translates to:
  /// **'título'**
  String get morphNounTitle;

  /// No description provided for @morphNumberDual.
  ///
  /// In pt, this message translates to:
  /// **'dual'**
  String get morphNumberDual;

  /// No description provided for @morphNumberPlural.
  ///
  /// In pt, this message translates to:
  /// **'plural'**
  String get morphNumberPlural;

  /// No description provided for @morphNumberSingular.
  ///
  /// In pt, this message translates to:
  /// **'singular'**
  String get morphNumberSingular;

  /// No description provided for @morphObjectMarker.
  ///
  /// In pt, this message translates to:
  /// **'marcador de objeto'**
  String get morphObjectMarker;

  /// No description provided for @morphParticle.
  ///
  /// In pt, this message translates to:
  /// **'partícula'**
  String get morphParticle;

  /// No description provided for @morphParticleInterrogative.
  ///
  /// In pt, this message translates to:
  /// **'partícula interrogativa'**
  String get morphParticleInterrogative;

  /// No description provided for @morphPerson1.
  ///
  /// In pt, this message translates to:
  /// **'1ª pessoa'**
  String get morphPerson1;

  /// No description provided for @morphPerson1p.
  ///
  /// In pt, this message translates to:
  /// **'1ª pl.'**
  String get morphPerson1p;

  /// No description provided for @morphPerson1s.
  ///
  /// In pt, this message translates to:
  /// **'1ª sing.'**
  String get morphPerson1s;

  /// No description provided for @morphPerson2.
  ///
  /// In pt, this message translates to:
  /// **'2ª pessoa'**
  String get morphPerson2;

  /// No description provided for @morphPerson2p.
  ///
  /// In pt, this message translates to:
  /// **'2ª pl.'**
  String get morphPerson2p;

  /// No description provided for @morphPerson2s.
  ///
  /// In pt, this message translates to:
  /// **'2ª sing.'**
  String get morphPerson2s;

  /// No description provided for @morphPerson3.
  ///
  /// In pt, this message translates to:
  /// **'3ª pessoa'**
  String get morphPerson3;

  /// No description provided for @morphPerson3p.
  ///
  /// In pt, this message translates to:
  /// **'3ª pl.'**
  String get morphPerson3p;

  /// No description provided for @morphPerson3s.
  ///
  /// In pt, this message translates to:
  /// **'3ª sing.'**
  String get morphPerson3s;

  /// No description provided for @morphPhraseConj.
  ///
  /// In pt, this message translates to:
  /// **'Conjunção.'**
  String get morphPhraseConj;

  /// No description provided for @morphPhraseConjGloss.
  ///
  /// In pt, this message translates to:
  /// **'Conjunção — {gloss}.'**
  String morphPhraseConjGloss(String gloss);

  /// No description provided for @morphPhraseHead.
  ///
  /// In pt, this message translates to:
  /// **'{head}.'**
  String morphPhraseHead(String head);

  /// No description provided for @morphPhraseHeadGloss.
  ///
  /// In pt, this message translates to:
  /// **'{head} — {gloss}.'**
  String morphPhraseHeadGloss(String head, String gloss);

  /// No description provided for @morphPhrasePersonOfNumber.
  ///
  /// In pt, this message translates to:
  /// **'{person} do {number}'**
  String morphPhrasePersonOfNumber(String person, String number);

  /// No description provided for @morphPhrasePrep.
  ///
  /// In pt, this message translates to:
  /// **'Preposição.'**
  String get morphPhrasePrep;

  /// No description provided for @morphPhrasePrepGloss.
  ///
  /// In pt, this message translates to:
  /// **'Preposição — {gloss}.'**
  String morphPhrasePrepGloss(String gloss);

  /// No description provided for @morphPhrasePrepSuffix.
  ///
  /// In pt, this message translates to:
  /// **'Preposição com sufixo pronominal.'**
  String get morphPhrasePrepSuffix;

  /// No description provided for @morphPhrasePrepSuffixGloss.
  ///
  /// In pt, this message translates to:
  /// **'Preposição com sufixo — {gloss}.'**
  String morphPhrasePrepSuffixGloss(String gloss);

  /// No description provided for @morphPhraseVerbBits.
  ///
  /// In pt, this message translates to:
  /// **'{bits} — {gloss}.'**
  String morphPhraseVerbBits(String bits, String gloss);

  /// No description provided for @morphPhraseVerbBitsPlain.
  ///
  /// In pt, this message translates to:
  /// **'{bits}.'**
  String morphPhraseVerbBitsPlain(String bits);

  /// No description provided for @morphPl.
  ///
  /// In pt, this message translates to:
  /// **'pl.'**
  String get morphPl;

  /// No description provided for @morphPrep.
  ///
  /// In pt, this message translates to:
  /// **'preposição'**
  String get morphPrep;

  /// No description provided for @morphPronominalSuffix.
  ///
  /// In pt, this message translates to:
  /// **'sufixo pronominal'**
  String get morphPronominalSuffix;

  /// No description provided for @morphPronounDemonstrative.
  ///
  /// In pt, this message translates to:
  /// **'pronome demonstrativo'**
  String get morphPronounDemonstrative;

  /// No description provided for @morphPronounPersonal.
  ///
  /// In pt, this message translates to:
  /// **'pronome pessoal'**
  String get morphPronounPersonal;

  /// No description provided for @morphPronounPossessive.
  ///
  /// In pt, this message translates to:
  /// **'pronome possessivo'**
  String get morphPronounPossessive;

  /// No description provided for @morphPronounReciprocal.
  ///
  /// In pt, this message translates to:
  /// **'pronome reciproc./correl.'**
  String get morphPronounReciprocal;

  /// No description provided for @morphPronounReflexive.
  ///
  /// In pt, this message translates to:
  /// **'pronome reflexivo'**
  String get morphPronounReflexive;

  /// No description provided for @morphPronounRelative.
  ///
  /// In pt, this message translates to:
  /// **'pronome relativo'**
  String get morphPronounRelative;

  /// No description provided for @morphRelativeParticle.
  ///
  /// In pt, this message translates to:
  /// **'partícula relativa'**
  String get morphRelativeParticle;

  /// No description provided for @morphSing.
  ///
  /// In pt, this message translates to:
  /// **'sing.'**
  String get morphSing;

  /// No description provided for @morphStemHifil.
  ///
  /// In pt, this message translates to:
  /// **'hifil'**
  String get morphStemHifil;

  /// No description provided for @morphStemHitpael.
  ///
  /// In pt, this message translates to:
  /// **'hitpael'**
  String get morphStemHitpael;

  /// No description provided for @morphStemHofal.
  ///
  /// In pt, this message translates to:
  /// **'hofal'**
  String get morphStemHofal;

  /// No description provided for @morphStemNifal.
  ///
  /// In pt, this message translates to:
  /// **'nifal'**
  String get morphStemNifal;

  /// No description provided for @morphStemPiel.
  ///
  /// In pt, this message translates to:
  /// **'piel'**
  String get morphStemPiel;

  /// No description provided for @morphStemPolal.
  ///
  /// In pt, this message translates to:
  /// **'polal'**
  String get morphStemPolal;

  /// No description provided for @morphStemPual.
  ///
  /// In pt, this message translates to:
  /// **'pual'**
  String get morphStemPual;

  /// No description provided for @morphStemPulal.
  ///
  /// In pt, this message translates to:
  /// **'pulal'**
  String get morphStemPulal;

  /// No description provided for @morphStemQal.
  ///
  /// In pt, this message translates to:
  /// **'qal'**
  String get morphStemQal;

  /// No description provided for @morphSuffix.
  ///
  /// In pt, this message translates to:
  /// **'sufixo'**
  String get morphSuffix;

  /// No description provided for @morphSuffixDirectional.
  ///
  /// In pt, this message translates to:
  /// **'direcional'**
  String get morphSuffixDirectional;

  /// No description provided for @morphSuffixNunParagogic.
  ///
  /// In pt, this message translates to:
  /// **'nun paragógico'**
  String get morphSuffixNunParagogic;

  /// No description provided for @morphSuffixParagogic.
  ///
  /// In pt, this message translates to:
  /// **'paragógico'**
  String get morphSuffixParagogic;

  /// No description provided for @morphSuffixPronominal.
  ///
  /// In pt, this message translates to:
  /// **'pronominal'**
  String get morphSuffixPronominal;

  /// No description provided for @morphTenseAorist.
  ///
  /// In pt, this message translates to:
  /// **'aoristo'**
  String get morphTenseAorist;

  /// No description provided for @morphTenseCohortative.
  ///
  /// In pt, this message translates to:
  /// **'coortativo'**
  String get morphTenseCohortative;

  /// No description provided for @morphTenseFuture.
  ///
  /// In pt, this message translates to:
  /// **'futuro'**
  String get morphTenseFuture;

  /// No description provided for @morphTenseImperative.
  ///
  /// In pt, this message translates to:
  /// **'imperativo'**
  String get morphTenseImperative;

  /// No description provided for @morphTenseImperfectGk.
  ///
  /// In pt, this message translates to:
  /// **'imperfeito'**
  String get morphTenseImperfectGk;

  /// No description provided for @morphTenseImperfectHeb.
  ///
  /// In pt, this message translates to:
  /// **'imperfecto'**
  String get morphTenseImperfectHeb;

  /// No description provided for @morphTenseInfAbsolute.
  ///
  /// In pt, this message translates to:
  /// **'infinitivo absoluto'**
  String get morphTenseInfAbsolute;

  /// No description provided for @morphTenseInfConstruct.
  ///
  /// In pt, this message translates to:
  /// **'infinitivo construto'**
  String get morphTenseInfConstruct;

  /// No description provided for @morphTenseJussive.
  ///
  /// In pt, this message translates to:
  /// **'jussivo'**
  String get morphTenseJussive;

  /// No description provided for @morphTenseParticiple.
  ///
  /// In pt, this message translates to:
  /// **'particípio'**
  String get morphTenseParticiple;

  /// No description provided for @morphTenseParticiplePassive.
  ///
  /// In pt, this message translates to:
  /// **'particípio passivo'**
  String get morphTenseParticiplePassive;

  /// No description provided for @morphTensePerfect.
  ///
  /// In pt, this message translates to:
  /// **'perfeito'**
  String get morphTensePerfect;

  /// No description provided for @morphTensePluperfect.
  ///
  /// In pt, this message translates to:
  /// **'mais-que-perfeito'**
  String get morphTensePluperfect;

  /// No description provided for @morphTensePresent.
  ///
  /// In pt, this message translates to:
  /// **'presente'**
  String get morphTensePresent;

  /// No description provided for @morphTenseSecondAorist.
  ///
  /// In pt, this message translates to:
  /// **'2º aoristo/futuro'**
  String get morphTenseSecondAorist;

  /// No description provided for @morphTenseUndefined.
  ///
  /// In pt, this message translates to:
  /// **'tempo indefinido'**
  String get morphTenseUndefined;

  /// No description provided for @morphTenseWayyiqtol.
  ///
  /// In pt, this message translates to:
  /// **'sequencial imperfecto (wayyiqtol)'**
  String get morphTenseWayyiqtol;

  /// No description provided for @morphTenseWeqatal.
  ///
  /// In pt, this message translates to:
  /// **'sequencial perfeito (weqatal)'**
  String get morphTenseWeqatal;

  /// No description provided for @morphVerb.
  ///
  /// In pt, this message translates to:
  /// **'verbo'**
  String get morphVerb;

  /// No description provided for @morphVoiceActive.
  ///
  /// In pt, this message translates to:
  /// **'ativa'**
  String get morphVoiceActive;

  /// No description provided for @morphVoiceImpersonal.
  ///
  /// In pt, this message translates to:
  /// **'impessoal'**
  String get morphVoiceImpersonal;

  /// No description provided for @morphVoiceMidPassDeponent.
  ///
  /// In pt, this message translates to:
  /// **'médio-passiva deponente'**
  String get morphVoiceMidPassDeponent;

  /// No description provided for @morphVoiceMiddle.
  ///
  /// In pt, this message translates to:
  /// **'média'**
  String get morphVoiceMiddle;

  /// No description provided for @morphVoiceMiddleDeponent.
  ///
  /// In pt, this message translates to:
  /// **'média deponente'**
  String get morphVoiceMiddleDeponent;

  /// No description provided for @morphVoiceMiddlePassive.
  ///
  /// In pt, this message translates to:
  /// **'médio-passiva'**
  String get morphVoiceMiddlePassive;

  /// No description provided for @morphVoicePassive.
  ///
  /// In pt, this message translates to:
  /// **'passiva'**
  String get morphVoicePassive;

  /// No description provided for @morphVoicePassiveDeponent.
  ///
  /// In pt, this message translates to:
  /// **'passiva deponente'**
  String get morphVoicePassiveDeponent;

  /// No description provided for @motiveComfortLabel.
  ///
  /// In pt, this message translates to:
  /// **'Consolo na dor'**
  String get motiveComfortLabel;

  /// No description provided for @motiveComfortLine.
  ///
  /// In pt, this message translates to:
  /// **'Para dias de luto, perda ou cansaço.'**
  String get motiveComfortLine;

  /// No description provided for @motiveFaithLabel.
  ///
  /// In pt, this message translates to:
  /// **'Firmar a fé'**
  String get motiveFaithLabel;

  /// No description provided for @motiveFaithLine.
  ///
  /// In pt, this message translates to:
  /// **'Entender o que você crê, e por quê.'**
  String get motiveFaithLine;

  /// No description provided for @motiveFreshStartLabel.
  ///
  /// In pt, this message translates to:
  /// **'Recomeçar'**
  String get motiveFreshStartLabel;

  /// No description provided for @motiveFreshStartLine.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para Deus, ou voltar a ler.'**
  String get motiveFreshStartLine;

  /// No description provided for @motiveJesusLabel.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer Jesus'**
  String get motiveJesusLabel;

  /// No description provided for @motiveJesusLine.
  ///
  /// In pt, this message translates to:
  /// **'Ver quem ele é, contado por quem andou com ele.'**
  String get motiveJesusLine;

  /// No description provided for @motivePeaceLabel.
  ///
  /// In pt, this message translates to:
  /// **'Paz na ansiedade'**
  String get motivePeaceLabel;

  /// No description provided for @motivePeaceLine.
  ///
  /// In pt, this message translates to:
  /// **'Trocar o peso do dia por palavras que acalmam.'**
  String get motivePeaceLine;

  /// No description provided for @motiveWholeLabel.
  ///
  /// In pt, this message translates to:
  /// **'A história inteira'**
  String get motiveWholeLabel;

  /// No description provided for @motiveWholeLine.
  ///
  /// In pt, this message translates to:
  /// **'Do começo ao fim, para ver o fio todo.'**
  String get motiveWholeLine;

  /// No description provided for @motiveWisdomLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sabedoria'**
  String get motiveWisdomLabel;

  /// No description provided for @motiveWisdomLine.
  ///
  /// In pt, this message translates to:
  /// **'Conselho antigo para as escolhas de hoje.'**
  String get motiveWisdomLine;

  /// No description provided for @myTrailsGift.
  ///
  /// In pt, this message translates to:
  /// **'Presente'**
  String get myTrailsGift;

  /// No description provided for @myTrailsPrincipal.
  ///
  /// In pt, this message translates to:
  /// **'Principal'**
  String get myTrailsPrincipal;

  /// No description provided for @myTrailsSecondary.
  ///
  /// In pt, this message translates to:
  /// **'Secundária'**
  String get myTrailsSecondary;

  /// No description provided for @nameSheetSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Aparece na saudação e para quem caminha com você.'**
  String get nameSheetSubtitle;

  /// No description provided for @nameSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como podemos te chamar?'**
  String get nameSheetTitle;

  /// No description provided for @navBible.
  ///
  /// In pt, this message translates to:
  /// **'Bíblia'**
  String get navBible;

  /// Screen reader label for a bottom tab with a badge
  ///
  /// In pt, this message translates to:
  /// **'{tab}, com novidades'**
  String navTabWithNews(String tab);

  /// No description provided for @navTogether.
  ///
  /// In pt, this message translates to:
  /// **'Juntos'**
  String get navTogether;

  /// No description provided for @navTrails.
  ///
  /// In pt, this message translates to:
  /// **'Explorar'**
  String get navTrails;

  /// No description provided for @newTrailEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Trilha nova} other{{count} trilhas novas}}'**
  String newTrailEyebrow(int count);

  /// No description provided for @newTrailOpen.
  ///
  /// In pt, this message translates to:
  /// **'Ver a trilha'**
  String get newTrailOpen;

  /// No description provided for @newTrailPlusChip.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+'**
  String get newTrailPlusChip;

  /// No description provided for @newTrailScenes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena} other{{count} cenas}}'**
  String newTrailScenes(int count);

  /// No description provided for @newTrailsPick.
  ///
  /// In pt, this message translates to:
  /// **'Por qual você começa?'**
  String get newTrailsPick;

  /// No description provided for @nextStepDeepenCta.
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get nextStepDeepenCta;

  /// No description provided for @nextStepDeepenLineCaminhada.
  ///
  /// In pt, this message translates to:
  /// **'Você foi firme: {percent}% de primeira. Agora as mesmas cenas perguntam por quê.'**
  String nextStepDeepenLineCaminhada(int percent);

  /// No description provided for @nextStepDeepenLineProfundezas.
  ///
  /// In pt, this message translates to:
  /// **'Você foi firme: {percent}% de primeira. Agora as mesmas cenas perguntam o que o texto revela.'**
  String nextStepDeepenLineProfundezas(int percent);

  /// No description provided for @nextStepDeepenTitle.
  ///
  /// In pt, this message translates to:
  /// **'{trail} em {mode}'**
  String nextStepDeepenTitle(String trail, String mode);

  /// No description provided for @nextStepEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Seu próximo passo'**
  String get nextStepEyebrow;

  /// No description provided for @nextStepLater.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get nextStepLater;

  /// No description provided for @nextStepReinforceCta.
  ///
  /// In pt, this message translates to:
  /// **'Treinar'**
  String get nextStepReinforceCta;

  /// No description provided for @nextStepReinforceLine.
  ///
  /// In pt, this message translates to:
  /// **'Você acertou {correct} de {total}. São 5 perguntas das suas últimas cenas.'**
  String nextStepReinforceLine(int correct, int total);

  /// No description provided for @nextStepReinforcePlusCta.
  ///
  /// In pt, this message translates to:
  /// **'Treinar com o Peregrino+'**
  String get nextStepReinforcePlusCta;

  /// No description provided for @nextStepWeakChoice.
  ///
  /// In pt, this message translates to:
  /// **'Treinar escolher a melhor resposta'**
  String get nextStepWeakChoice;

  /// No description provided for @nextStepWeakComplete.
  ///
  /// In pt, this message translates to:
  /// **'Treinar completar o versículo'**
  String get nextStepWeakComplete;

  /// No description provided for @nextStepWeakConnect.
  ///
  /// In pt, this message translates to:
  /// **'Treinar ligar um texto ao outro'**
  String get nextStepWeakConnect;

  /// No description provided for @nextStepWeakInterpret.
  ///
  /// In pt, this message translates to:
  /// **'Treinar interpretar o texto'**
  String get nextStepWeakInterpret;

  /// No description provided for @nextStepWeakOrder.
  ///
  /// In pt, this message translates to:
  /// **'Treinar a ordem dos fatos'**
  String get nextStepWeakOrder;

  /// No description provided for @nextStepWeakOther.
  ///
  /// In pt, this message translates to:
  /// **'Treinar “{gesture}”'**
  String nextStepWeakOther(String gesture);

  /// No description provided for @nextStepWeakTap.
  ///
  /// In pt, this message translates to:
  /// **'Treinar a palavra exata'**
  String get nextStepWeakTap;

  /// No description provided for @nextStepWeakText.
  ///
  /// In pt, this message translates to:
  /// **'Treinar achar a resposta no texto'**
  String get nextStepWeakText;

  /// No description provided for @nextStepWeakTrueFalse.
  ///
  /// In pt, this message translates to:
  /// **'Treinar conferir afirmações'**
  String get nextStepWeakTrueFalse;

  /// No description provided for @noticeOk.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get noticeOk;

  /// No description provided for @noticeRenameBody.
  ///
  /// In pt, this message translates to:
  /// **'Seu nome agora é {name}, porque o anterior não seguia as regras da comunidade. É assim que a Caravana, os grupos e a companhia veem você.'**
  String noticeRenameBody(String name);

  /// No description provided for @noticeRenameTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trocamos o seu nome'**
  String get noticeRenameTitle;

  /// No description provided for @noticeWarningTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aviso da equipe STWAY'**
  String get noticeWarningTitle;

  /// No description provided for @notifChannelDesc.
  ///
  /// In pt, this message translates to:
  /// **'Meta diária, cenas, prática, memorização e favoritos'**
  String get notifChannelDesc;

  /// No description provided for @notifChannelName.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes Stway'**
  String get notifChannelName;

  /// No description provided for @notifContinueTitle.
  ///
  /// In pt, this message translates to:
  /// **'Continue de onde parou'**
  String get notifContinueTitle;

  /// No description provided for @notifCordBody.
  ///
  /// In pt, this message translates to:
  /// **'Faça a cena hoje: o cordão cresce e vocês dois ganham + {steps} passos.'**
  String notifCordBody(int steps);

  /// No description provided for @notifCordFrayTitle.
  ///
  /// In pt, this message translates to:
  /// **'O cordão com {name} está desfiando'**
  String notifCordFrayTitle(String name);

  /// No description provided for @notifCordRepairTitle.
  ///
  /// In pt, this message translates to:
  /// **'O cordão com {name} arrebentou ontem. Hoje dá para reatar'**
  String notifCordRepairTitle(String name);

  /// No description provided for @notifFavoritesBody.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Você guardou um versículo. Que tal revisá-lo agora?} other{Você tem {count} favoritos. Releia um e treine a memória.}}'**
  String notifFavoritesBody(int count);

  /// No description provided for @notifFavoritesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seus favoritos'**
  String get notifFavoritesTitle;

  /// No description provided for @notifFornalhaAlso.
  ///
  /// In pt, this message translates to:
  /// **'A Fornalha de hoje também está acesa.'**
  String get notifFornalhaAlso;

  /// No description provided for @notifFornalhaBody.
  ///
  /// In pt, this message translates to:
  /// **'As mesmas perguntas para todo mundo. Cada dia aceso sobe seu multiplicador.'**
  String get notifFornalhaBody;

  /// No description provided for @notifFornalhaTitle.
  ///
  /// In pt, this message translates to:
  /// **'A Fornalha de hoje está acesa'**
  String get notifFornalhaTitle;

  /// No description provided for @notifFornalhaTomorrowAlso.
  ///
  /// In pt, this message translates to:
  /// **'E tem Fornalha nova.'**
  String get notifFornalhaTomorrowAlso;

  /// No description provided for @notifLastCallBody.
  ///
  /// In pt, this message translates to:
  /// **'Paramos os lembretes de cena até você voltar. A próxima cena fica no mesmo lugar.'**
  String get notifLastCallBody;

  /// No description provided for @notifLastCallTitle.
  ///
  /// In pt, this message translates to:
  /// **'O caminho fica aqui'**
  String get notifLastCallTitle;

  /// No description provided for @notifMedalNearTitle.
  ///
  /// In pt, this message translates to:
  /// **'Uma medalha está perto'**
  String get notifMedalNearTitle;

  /// No description provided for @notifMemoryBody.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Um versículo espera por você. Dois minutos bastam.} other{{count} versículos no deck. Memorizar firma o que você leu.}}'**
  String notifMemoryBody(int count);

  /// No description provided for @notifMistakesBody.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Tem 1 erro para reforçar. Um reforço curto firma o que você viu.} other{Tem {count} erros para reforçar. Um reforço curto firma o que você viu.}}'**
  String notifMistakesBody(int count);

  /// No description provided for @notifPlanDayBody.
  ///
  /// In pt, this message translates to:
  /// **'{title}: o grupo começa o dia junto.'**
  String notifPlanDayBody(String title);

  /// No description provided for @notifPlanDayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Dia {n} de {total} abriu'**
  String notifPlanDayTitle(int n, int total);

  /// No description provided for @notifPlanEveningBody.
  ///
  /// In pt, this message translates to:
  /// **'{title}: ainda dá tempo de cumprir hoje.'**
  String notifPlanEveningBody(String title);

  /// No description provided for @notifPlanEveningTitle.
  ///
  /// In pt, this message translates to:
  /// **'Falta o dia {n} do propósito'**
  String notifPlanEveningTitle(int n);

  /// No description provided for @notifPracticeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Hora de praticar'**
  String get notifPracticeTitle;

  /// No description provided for @notifQuietBody.
  ///
  /// In pt, this message translates to:
  /// **'Alguns minutos no texto de hoje.'**
  String get notifQuietBody;

  /// No description provided for @notifReadingPlanBody.
  ///
  /// In pt, this message translates to:
  /// **'Sua porção da Bíblia de hoje está esperando.'**
  String get notifReadingPlanBody;

  /// No description provided for @notifReadingPlanGuidedBody.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day} de «{plan}» está esperando.'**
  String notifReadingPlanGuidedBody(int day, String plan);

  /// No description provided for @notifReadingPlanTitle.
  ///
  /// In pt, this message translates to:
  /// **'Hora da leitura'**
  String get notifReadingPlanTitle;

  /// No description provided for @notifSceneLeftBody.
  ///
  /// In pt, this message translates to:
  /// **'Falta a cena de hoje para seguir a sequência.'**
  String get notifSceneLeftBody;

  /// No description provided for @notifSceneWaitingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua cena te espera'**
  String get notifSceneWaitingTitle;

  /// No description provided for @notifSceneWaitsBody.
  ///
  /// In pt, this message translates to:
  /// **'{name}, {title} espera.'**
  String notifSceneWaitsBody(String name, String title);

  /// No description provided for @notifSignature.
  ///
  /// In pt, this message translates to:
  /// **'O Peregrino'**
  String get notifSignature;

  /// No description provided for @notifTodaySceneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cena de hoje'**
  String get notifTodaySceneTitle;

  /// No description provided for @notifTrialEndingBody.
  ///
  /// In pt, this message translates to:
  /// **'Gerencie sua assinatura Peregrino+ nas configurações se não quiser continuar.'**
  String get notifTrialEndingBody;

  /// No description provided for @notifTrialEndingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu teste grátis termina amanhã'**
  String get notifTrialEndingTitle;

  /// No description provided for @notifWalkStartsBody.
  ///
  /// In pt, this message translates to:
  /// **'Dia 1 de {total}: hoje a estação abre para todo mundo.'**
  String notifWalkStartsBody(int total);

  /// No description provided for @notifWalkStartsTitle.
  ///
  /// In pt, this message translates to:
  /// **'{title} começou'**
  String notifWalkStartsTitle(String title);

  /// No description provided for @notifWeeklyReviewBody.
  ///
  /// In pt, this message translates to:
  /// **'Reveja o “Hoje:” das cenas que você fez.'**
  String get notifWeeklyReviewBody;

  /// No description provided for @notifWeeklyReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua revisão da semana está pronta'**
  String get notifWeeklyReviewTitle;

  /// No description provided for @nudgeAlreadySubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Você já acenou hoje. Mande também no WhatsApp, se quiser.'**
  String get nudgeAlreadySubtitle;

  /// Share image, friend voice.
  ///
  /// In pt, this message translates to:
  /// **'Vem retomar comigo no Stway'**
  String get nudgeCardCta;

  /// No description provided for @nudgeCardDaysAway.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia sem caminhar} other{{count} dias sem caminhar}}'**
  String nudgeCardDaysAway(int count);

  /// Share image, friend voice.
  ///
  /// In pt, this message translates to:
  /// **'Senti sua falta hoje'**
  String get nudgeCardHeadline;

  /// No description provided for @nudgeCardWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Te esperando'**
  String get nudgeCardWaiting;

  /// No description provided for @nudgeCardWalked.
  ///
  /// In pt, this message translates to:
  /// **'{name} já caminhou'**
  String nudgeCardWalked(String name);

  /// No description provided for @nudgeCompanionFallback.
  ///
  /// In pt, this message translates to:
  /// **'Companheiro'**
  String get nudgeCompanionFallback;

  /// Friend-to-friend wave message (casual, 1st person).
  ///
  /// In pt, this message translates to:
  /// **'Tô te esperando na trilha'**
  String get nudgeDefaultMessage;

  /// No description provided for @nudgeInAppSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Um aceno no app — {name} vê ao abrir o Stway.'**
  String nudgeInAppSubtitle(String name);

  /// No description provided for @nudgeSendFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível enviar o aceno.'**
  String get nudgeSendFailed;

  /// No description provided for @nudgeSent.
  ///
  /// In pt, this message translates to:
  /// **'Aceno enviado. {name} vê ao abrir o Stway.'**
  String nudgeSent(String name);

  /// No description provided for @nudgeShareSubject.
  ///
  /// In pt, this message translates to:
  /// **'Vamos caminhar juntos?'**
  String get nudgeShareSubject;

  /// No description provided for @nudgeSignInSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre na conta para acenar no app, ou mande no WhatsApp.'**
  String get nudgeSignInSubtitle;

  /// No description provided for @nudgeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acenar para {name}'**
  String nudgeTitle(String name);

  /// No description provided for @nudgeWriteHint.
  ///
  /// In pt, this message translates to:
  /// **'Escreva para {name}'**
  String nudgeWriteHint(String name);

  /// No description provided for @nudgeWriteOwn.
  ///
  /// In pt, this message translates to:
  /// **'Escrever o meu'**
  String get nudgeWriteOwn;

  /// No description provided for @offlineBody.
  ///
  /// In pt, this message translates to:
  /// **'Na primeira abertura, o Stway baixa o currículo da nuvem. Precisa de internet uma vez — depois fica no aparelho.'**
  String get offlineBody;

  /// No description provided for @offlineDownloadFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível baixar as cenas. Tente de novo em instantes.'**
  String get offlineDownloadFailed;

  /// No description provided for @offlineDownloading.
  ///
  /// In pt, this message translates to:
  /// **'Baixando…'**
  String get offlineDownloading;

  /// No description provided for @offlineNoInternet.
  ///
  /// In pt, this message translates to:
  /// **'Sem internet no momento. Ligue o Wi‑Fi ou os dados e tente de novo.'**
  String get offlineNoInternet;

  /// No description provided for @offlineTitle.
  ///
  /// In pt, this message translates to:
  /// **'As cenas ainda não chegaram'**
  String get offlineTitle;

  /// No description provided for @onboardingDarkVerse.
  ///
  /// In pt, this message translates to:
  /// **'No princípio… havia trevas sobre a face do abismo.'**
  String get onboardingDarkVerse;

  /// No description provided for @onboardingDemoAnswer.
  ///
  /// In pt, this message translates to:
  /// **'princípio'**
  String get onboardingDemoAnswer;

  /// No description provided for @onboardingDemoAnswerConfused.
  ///
  /// In pt, this message translates to:
  /// **'entendimento'**
  String get onboardingDemoAnswerConfused;

  /// No description provided for @onboardingDemoAnswerFar.
  ///
  /// In pt, this message translates to:
  /// **'correu'**
  String get onboardingDemoAnswerFar;

  /// No description provided for @onboardingDemoAnswerPeace.
  ///
  /// In pt, this message translates to:
  /// **'descanso'**
  String get onboardingDemoAnswerPeace;

  /// No description provided for @onboardingDemoOthers.
  ///
  /// In pt, this message translates to:
  /// **'Deus|terra'**
  String get onboardingDemoOthers;

  /// No description provided for @onboardingDemoOthersConfused.
  ///
  /// In pt, this message translates to:
  /// **'abriu|Escrituras'**
  String get onboardingDemoOthersConfused;

  /// No description provided for @onboardingDemoOthersFar.
  ///
  /// In pt, this message translates to:
  /// **'viu|abraçou'**
  String get onboardingDemoOthersFar;

  /// No description provided for @onboardingDemoOthersPeace.
  ///
  /// In pt, this message translates to:
  /// **'cansados|sobrecarregados'**
  String get onboardingDemoOthersPeace;

  /// No description provided for @onboardingDemoQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Quando Deus criou os céus e a terra?'**
  String get onboardingDemoQuestion;

  /// No description provided for @onboardingDemoQuestionConfused.
  ///
  /// In pt, this message translates to:
  /// **'O que Jesus abriu nos discípulos?'**
  String get onboardingDemoQuestionConfused;

  /// No description provided for @onboardingDemoQuestionFar.
  ///
  /// In pt, this message translates to:
  /// **'O que o pai fez quando viu o filho?'**
  String get onboardingDemoQuestionFar;

  /// No description provided for @onboardingDemoQuestionPeace.
  ///
  /// In pt, this message translates to:
  /// **'O que Jesus promete a quem está cansado?'**
  String get onboardingDemoQuestionPeace;

  /// No description provided for @onboardingDemoRef.
  ///
  /// In pt, this message translates to:
  /// **'Gênesis 1:1'**
  String get onboardingDemoRef;

  /// No description provided for @onboardingDemoRefConfused.
  ///
  /// In pt, this message translates to:
  /// **'Lucas 24:45'**
  String get onboardingDemoRefConfused;

  /// No description provided for @onboardingDemoRefFar.
  ///
  /// In pt, this message translates to:
  /// **'Lucas 15:20'**
  String get onboardingDemoRefFar;

  /// No description provided for @onboardingDemoRefPeace.
  ///
  /// In pt, this message translates to:
  /// **'Mateus 11:28'**
  String get onboardingDemoRefPeace;

  /// No description provided for @onboardingDemoRight.
  ///
  /// In pt, this message translates to:
  /// **'Isso! Você leu procurando, e o texto ficou. Cada cena é assim: 3 minutos.'**
  String get onboardingDemoRight;

  /// No description provided for @onboardingDemoRightConfused.
  ///
  /// In pt, this message translates to:
  /// **'Isso! Entender é presente dEle, e ler procurando abre caminho. É assim em cada cena.'**
  String get onboardingDemoRightConfused;

  /// No description provided for @onboardingDemoRightFar.
  ///
  /// In pt, this message translates to:
  /// **'Isso. O pai não esperou o filho chegar: correu. É Ele quem vem ao seu encontro.'**
  String get onboardingDemoRightFar;

  /// No description provided for @onboardingDemoRightPeace.
  ///
  /// In pt, this message translates to:
  /// **'Isso. Descanso é promessa dEle, não prêmio para quem aguenta. Cada cena é um respiro de 3 minutos.'**
  String get onboardingDemoRightPeace;

  /// Botão do acerto na demonstração do onboarding: abre a 1ª cena
  ///
  /// In pt, this message translates to:
  /// **'Começar minha 1ª cena'**
  String get onboardingDemoStart;

  /// No description provided for @onboardingDemoVerse.
  ///
  /// In pt, this message translates to:
  /// **'No princípio, criou Deus os céus e a terra.'**
  String get onboardingDemoVerse;

  /// No description provided for @onboardingDemoVerseConfused.
  ///
  /// In pt, this message translates to:
  /// **'Então lhes abriu o entendimento para compreenderem as Escrituras.'**
  String get onboardingDemoVerseConfused;

  /// No description provided for @onboardingDemoVerseFar.
  ///
  /// In pt, this message translates to:
  /// **'Vinha ele ainda longe, quando o pai o viu e, cheio de compaixão, correu e o abraçou.'**
  String get onboardingDemoVerseFar;

  /// No description provided for @onboardingDemoVersePeace.
  ///
  /// In pt, this message translates to:
  /// **'Venham a mim, todos os que estão cansados e sobrecarregados, e eu darei descanso a vocês.'**
  String get onboardingDemoVersePeace;

  /// No description provided for @onboardingDemoWrong.
  ///
  /// In pt, this message translates to:
  /// **'Quase! Leia de novo com calma.'**
  String get onboardingDemoWrong;

  /// Link no 1º passo do onboarding para quem reinstalou entrar direto
  ///
  /// In pt, this message translates to:
  /// **'Já tenho conta'**
  String get onboardingHaveAccount;

  /// No description provided for @onboardingIntentHabitCaption.
  ///
  /// In pt, this message translates to:
  /// **'todo dia'**
  String get onboardingIntentHabitCaption;

  /// No description provided for @onboardingIntentHabitTitle.
  ///
  /// In pt, this message translates to:
  /// **'Criar uma sequência'**
  String get onboardingIntentHabitTitle;

  /// No description provided for @onboardingIntentKnowCaption.
  ///
  /// In pt, this message translates to:
  /// **'de perto'**
  String get onboardingIntentKnowCaption;

  /// No description provided for @onboardingIntentKnowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer a Deus'**
  String get onboardingIntentKnowTitle;

  /// No description provided for @onboardingIntentPeaceCaption.
  ///
  /// In pt, this message translates to:
  /// **'um respiro'**
  String get onboardingIntentPeaceCaption;

  /// No description provided for @onboardingIntentPeaceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Paz no dia'**
  String get onboardingIntentPeaceTitle;

  /// No description provided for @onboardingIntentUnderstandCaption.
  ///
  /// In pt, this message translates to:
  /// **'de verdade'**
  String get onboardingIntentUnderstandCaption;

  /// No description provided for @onboardingIntentUnderstandTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entender a Bíblia'**
  String get onboardingIntentUnderstandTitle;

  /// No description provided for @onboardingLetThereBeLight.
  ///
  /// In pt, this message translates to:
  /// **'E disse Deus: Haja luz.'**
  String get onboardingLetThereBeLight;

  /// No description provided for @onboardingLightAnan.
  ///
  /// In pt, this message translates to:
  /// **'Eu sou o Anan. Vou caminhar com você.'**
  String get onboardingLightAnan;

  /// No description provided for @onboardingLightRef.
  ///
  /// In pt, this message translates to:
  /// **'Salmo 119:105'**
  String get onboardingLightRef;

  /// No description provided for @onboardingLightVerse.
  ///
  /// In pt, this message translates to:
  /// **'Lâmpada para os meus pés é a tua palavra, e luz para o meu caminho.'**
  String get onboardingLightVerse;

  /// No description provided for @onboardingNameHint.
  ///
  /// In pt, this message translates to:
  /// **'seu nome'**
  String get onboardingNameHint;

  /// No description provided for @onboardingOpening.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo…'**
  String get onboardingOpening;

  /// No description provided for @onboardingPainConfused.
  ///
  /// In pt, this message translates to:
  /// **'Leio, mas não entendo'**
  String get onboardingPainConfused;

  /// No description provided for @onboardingPainConfusedDetail.
  ///
  /// In pt, this message translates to:
  /// **'Como a Bíblia se organiza e como ler cada parte. Depois, Gênesis com outros olhos.'**
  String get onboardingPainConfusedDetail;

  /// No description provided for @onboardingPainFar.
  ///
  /// In pt, this message translates to:
  /// **'Me afastei de Deus'**
  String get onboardingPainFar;

  /// No description provided for @onboardingPainFarDetail.
  ///
  /// In pt, this message translates to:
  /// **'Quem Deus é, pelo que Ele mesmo revela. Depois, Jesus nos Evangelhos. Um primeiro passo de volta para Ele.'**
  String get onboardingPainFarDetail;

  /// No description provided for @onboardingPainHint.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a que mais parece com você. A gente começa por aí.'**
  String get onboardingPainHint;

  /// Dica na escolha da dor quando a pessoa entrou pelo login antes de fazer a introdução (conta nova)
  ///
  /// In pt, this message translates to:
  /// **'Sua conta está pronta. Escolha a que mais parece com você, e a gente começa por aí.'**
  String get onboardingPainHintAccountReady;

  /// No description provided for @onboardingPainOpens.
  ///
  /// In pt, this message translates to:
  /// **'Você começa pela trilha {trail}'**
  String onboardingPainOpens(String trail);

  /// No description provided for @onboardingPainPeace.
  ///
  /// In pt, this message translates to:
  /// **'A ansiedade tira minha paz'**
  String get onboardingPainPeace;

  /// No description provided for @onboardingPainPeaceDetail.
  ///
  /// In pt, this message translates to:
  /// **'Palavra para os dias de ansiedade: cenas curtas para respirar e confiar a Ele o seu dia. Depois, o Sermão do Monte.'**
  String get onboardingPainPeaceDetail;

  /// No description provided for @onboardingPainQuestion.
  ///
  /// In pt, this message translates to:
  /// **'E você, onde está hoje?'**
  String get onboardingPainQuestion;

  /// No description provided for @onboardingPainStops.
  ///
  /// In pt, this message translates to:
  /// **'Começo a Bíblia e paro no meio'**
  String get onboardingPainStops;

  /// No description provided for @onboardingPainStopsDetail.
  ///
  /// In pt, this message translates to:
  /// **'Da Criação a Babel, em cenas de 3 minutos. Um passo por dia, sem maratona.'**
  String get onboardingPainStopsDetail;

  /// No description provided for @onboardingTurnConfused.
  ///
  /// In pt, this message translates to:
  /// **'Aqui você lê respondendo, e cada erro vem explicado.'**
  String get onboardingTurnConfused;

  /// No description provided for @onboardingTurnFar.
  ///
  /// In pt, this message translates to:
  /// **'Aqui você volta a conhecer quem Ele é, uma cena por dia.'**
  String get onboardingTurnFar;

  /// No description provided for @onboardingTurnPeace.
  ///
  /// In pt, this message translates to:
  /// **'Aqui tem uma trilha feita para os dias de ansiedade.'**
  String get onboardingTurnPeace;

  /// No description provided for @onboardingTurnStops.
  ///
  /// In pt, this message translates to:
  /// **'Aqui é uma cena de 3 minutos por dia, e amanhã outra.'**
  String get onboardingTurnStops;

  /// No description provided for @onboardingTurnTitleConfused.
  ///
  /// In pt, this message translates to:
  /// **'Não entender não é falta de fé.'**
  String get onboardingTurnTitleConfused;

  /// No description provided for @onboardingTurnTitleFar.
  ///
  /// In pt, this message translates to:
  /// **'Ele não saiu do lugar.'**
  String get onboardingTurnTitleFar;

  /// No description provided for @onboardingTurnTitlePeace.
  ///
  /// In pt, this message translates to:
  /// **'Ansiedade não é falta de fé.'**
  String get onboardingTurnTitlePeace;

  /// No description provided for @onboardingTurnTitleStops.
  ///
  /// In pt, this message translates to:
  /// **'Parar não é falta de fé.'**
  String get onboardingTurnTitleStops;

  /// No description provided for @onboardingTurnWhyConfused.
  ///
  /// In pt, this message translates to:
  /// **'A Bíblia é uma biblioteca de 66 livros, e ninguém te mostrou por onde entrar.'**
  String get onboardingTurnWhyConfused;

  /// No description provided for @onboardingTurnWhyFar.
  ///
  /// In pt, this message translates to:
  /// **'Na parábola, o pai vê o filho ainda de longe e corre ao encontro dele (Lucas 15:20).'**
  String get onboardingTurnWhyFar;

  /// No description provided for @onboardingTurnWhyPeace.
  ///
  /// In pt, this message translates to:
  /// **'A própria Palavra manda lançar sobre Ele toda a ansiedade (1 Pedro 5:7).'**
  String get onboardingTurnWhyPeace;

  /// No description provided for @onboardingTurnWhyStops.
  ///
  /// In pt, this message translates to:
  /// **'Plano de um ano é maratona.\nE ninguém corre maratona no primeiro dia.\nFé se constrói passo a passo.'**
  String get onboardingTurnWhyStops;

  /// No description provided for @oneTrailBody.
  ///
  /// In pt, this message translates to:
  /// **'Você está caminhando em {walking}. Para começar {target}, termine {walking} ou saia dela.'**
  String oneTrailBody(String walking, String target);

  /// No description provided for @oneTrailEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Uma trilha por vez'**
  String get oneTrailEyebrow;

  /// No description provided for @oneTrailKeep.
  ///
  /// In pt, this message translates to:
  /// **'Continuar em {trail}'**
  String oneTrailKeep(String trail);

  /// No description provided for @oneTrailLeave.
  ///
  /// In pt, this message translates to:
  /// **'Sair de {trail}'**
  String oneTrailLeave(String trail);

  /// No description provided for @oneTrailPlusLine.
  ///
  /// In pt, this message translates to:
  /// **'No Peregrino+, você caminha em várias trilhas ao mesmo tempo, sem perder o que já fez.'**
  String get oneTrailPlusLine;

  /// No description provided for @oneTrailTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você já está em uma trilha'**
  String get oneTrailTitle;

  /// No description provided for @panoramaMoveBody.
  ///
  /// In pt, this message translates to:
  /// **'{plusTrail} agora faz parte do Panorama, no Peregrino+. Seu progresso e seus passos ficam guardados. De graça, você segue a Bíblia inteira capítulo a capítulo, por {freeTrail}.'**
  String panoramaMoveBody(String plusTrail, String freeTrail);

  /// No description provided for @panoramaMoveEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Panorama no Peregrino+'**
  String get panoramaMoveEyebrow;

  /// No description provided for @panoramaMoveFree.
  ///
  /// In pt, this message translates to:
  /// **'Seguir por {trail}'**
  String panoramaMoveFree(String trail);

  /// No description provided for @panoramaMovePlus.
  ///
  /// In pt, this message translates to:
  /// **'Continuar {trail} com o Peregrino+'**
  String panoramaMovePlus(String trail);

  /// No description provided for @panoramaMoveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua leitura segue de graça'**
  String get panoramaMoveTitle;

  /// No description provided for @pausedSceneBody.
  ///
  /// In pt, this message translates to:
  /// **'Você parou na pergunta {act} de {total}. Continue de onde saiu: lâmpadas e acertos estão guardados.'**
  String pausedSceneBody(int act, int total);

  /// No description provided for @pausedSceneBodyTrail.
  ///
  /// In pt, this message translates to:
  /// **'Em {trail}, você parou na pergunta {act} de {total}. Continue de onde saiu: lâmpadas e acertos estão guardados.'**
  String pausedSceneBodyTrail(int act, int total, String trail);

  /// No description provided for @pausedSceneCardSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Continuar a cena {title}'**
  String pausedSceneCardSemantics(String title);

  /// No description provided for @pausedSceneCardSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta {act} de {total} · {trail}'**
  String pausedSceneCardSubtitle(int act, int total, String trail);

  /// No description provided for @pausedSceneCta.
  ///
  /// In pt, this message translates to:
  /// **'Continuar a cena'**
  String get pausedSceneCta;

  /// Folha e card: cena que ficou no meio (ponto de parada guardado)
  ///
  /// In pt, this message translates to:
  /// **'Cena parada no meio'**
  String get pausedSceneEyebrow;

  /// No description provided for @paywallAlreadyPlus.
  ///
  /// In pt, this message translates to:
  /// **'Você já é Peregrino+'**
  String get paywallAlreadyPlus;

  /// No description provided for @paywallAppleEula.
  ///
  /// In pt, this message translates to:
  /// **'Termos da Apple (EULA)'**
  String get paywallAppleEula;

  /// No description provided for @paywallAutoRenew.
  ///
  /// In pt, this message translates to:
  /// **'Renova automaticamente pelo mesmo preço até você cancelar. Cancele quando quiser na App Store ou no Google Play, até 24 horas antes da renovação.'**
  String get paywallAutoRenew;

  /// No description provided for @paywallBestValue.
  ///
  /// In pt, this message translates to:
  /// **'Melhor valor'**
  String get paywallBestValue;

  /// No description provided for @paywallBillingIssue.
  ///
  /// In pt, this message translates to:
  /// **'Houve um problema no pagamento. Atualize na loja para não perder o acesso.'**
  String get paywallBillingIssue;

  /// No description provided for @paywallBuyLifetime.
  ///
  /// In pt, this message translates to:
  /// **'Garantir meu vitalício'**
  String get paywallBuyLifetime;

  /// No description provided for @paywallBuyOnce.
  ///
  /// In pt, this message translates to:
  /// **'Comprar'**
  String get paywallBuyOnce;

  /// No description provided for @paywallCancelAnytime.
  ///
  /// In pt, this message translates to:
  /// **'Cancele quando quiser.'**
  String get paywallCancelAnytime;

  /// No description provided for @paywallCtaNoteTrial.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia grátis, depois {price}} other{{count} dias grátis, depois {price}}}'**
  String paywallCtaNoteTrial(int count, String price);

  /// No description provided for @paywallEndsOn.
  ///
  /// In pt, this message translates to:
  /// **'Cancelada. Seu acesso vai até {date}.'**
  String paywallEndsOn(String date);

  /// No description provided for @paywallFamilyHow.
  ///
  /// In pt, this message translates to:
  /// **'Cada pessoa usa a própria conta. Você assina e manda o link; quem entra por ele ganha o Peregrino+ enquanto o seu plano estiver ativo. Dá para tirar ou trocar as pessoas no Perfil.'**
  String get paywallFamilyHow;

  /// No description provided for @paywallFamilyIntro.
  ///
  /// In pt, this message translates to:
  /// **'O mesmo Peregrino+ para quem caminha com você em casa. Cada pessoa tem a própria conta e o próprio caminho.'**
  String get paywallFamilyIntro;

  /// No description provided for @paywallFamilyPerPerson.
  ///
  /// In pt, this message translates to:
  /// **'{price} por pessoa no ano'**
  String paywallFamilyPerPerson(String price);

  /// No description provided for @paywallFamilySeatsLine.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Você + 1 pessoa} other{Você + {count} pessoas}}'**
  String paywallFamilySeatsLine(int count);

  /// No description provided for @paywallForFamily.
  ///
  /// In pt, this message translates to:
  /// **'Família'**
  String get paywallForFamily;

  /// No description provided for @paywallForSolo.
  ///
  /// In pt, this message translates to:
  /// **'Só eu'**
  String get paywallForSolo;

  /// No description provided for @paywallFounderBadge.
  ///
  /// In pt, this message translates to:
  /// **'Lançamento'**
  String get paywallFounderBadge;

  /// No description provided for @paywallFounderBody.
  ///
  /// In pt, this message translates to:
  /// **'Um valor de lançamento para quem chega primeiro ao Stway. Você paga {price} uma vez e tem o Peregrino+ para sempre, sem renovação.'**
  String paywallFounderBody(String price);

  /// Dias até pioneer_until no contador do Pioneiro
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{último dia} =1{falta 1 dia} other{faltam {days} dias}}'**
  String paywallFounderDaysLeft(int days);

  /// Teto do Pioneiro no paywall quando não há pioneer_until
  ///
  /// In pt, this message translates to:
  /// **'Só para as primeiras {cap} pessoas.'**
  String paywallFounderLimitCap(int cap);

  /// Prazo do Pioneiro no paywall (pioneer_until e teto de vagas)
  ///
  /// In pt, this message translates to:
  /// **'Só até {date} ou até acabarem as {cap} vagas.'**
  String paywallFounderLimitUntil(String date, int cap);

  /// No description provided for @paywallFounderNote.
  ///
  /// In pt, this message translates to:
  /// **'Pague uma vez. É seu para sempre.'**
  String get paywallFounderNote;

  /// Contador do Pioneiro no paywall: o número grande ao lado são as vagas que restam
  ///
  /// In pt, this message translates to:
  /// **'de {cap} vagas restantes'**
  String paywallFounderRemaining(int cap);

  /// No description provided for @paywallFounderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vitalício de lançamento'**
  String get paywallFounderTitle;

  /// No description provided for @paywallFreeForever.
  ///
  /// In pt, this message translates to:
  /// **'A Bíblia inteira, capítulo a capítulo, e as portas de entrada continuam grátis — uma trilha por vez. Sempre.'**
  String get paywallFreeForever;

  /// No description provided for @paywallHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Mantenha seu ritmo'**
  String get paywallHeadline;

  /// No description provided for @paywallHeroBody.
  ///
  /// In pt, this message translates to:
  /// **'Todas as trilhas abertas, no seu ritmo. E seu apoio mantém o Stway grátis para quem não pode pagar.'**
  String get paywallHeroBody;

  /// No description provided for @paywallHeroTitle.
  ///
  /// In pt, this message translates to:
  /// **'Caminhe sem limites'**
  String get paywallHeroTitle;

  /// No description provided for @paywallLaunchFreeBody.
  ///
  /// In pt, this message translates to:
  /// **'Tudo do Peregrino+ liberado até {date}. Depois, você decide se quer continuar.'**
  String paywallLaunchFreeBody(String date);

  /// No description provided for @paywallLaunchFreeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Grátis no lançamento'**
  String get paywallLaunchFreeTitle;

  /// No description provided for @paywallLifetimeActive.
  ///
  /// In pt, this message translates to:
  /// **'Vitalício: não expira.'**
  String get paywallLifetimeActive;

  /// No description provided for @paywallLifetimeNote.
  ///
  /// In pt, this message translates to:
  /// **'{price} uma vez · acesso vitalício, sem renovação'**
  String paywallLifetimeNote(String price);

  /// No description provided for @paywallManage.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar assinatura'**
  String get paywallManage;

  /// No description provided for @paywallManageHint.
  ///
  /// In pt, this message translates to:
  /// **'Mudar de plano ou cancelar é na App Store ou no Google Play.'**
  String get paywallManageHint;

  /// No description provided for @paywallMoreComing.
  ///
  /// In pt, this message translates to:
  /// **'E muitos outros benefícios estão a caminho.'**
  String get paywallMoreComing;

  /// No description provided for @paywallOffersFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não conseguimos carregar os planos. Confira sua conexão e tente de novo.'**
  String get paywallOffersFailed;

  /// No description provided for @paywallOnceShort.
  ///
  /// In pt, this message translates to:
  /// **'pagamento único'**
  String get paywallOnceShort;

  /// No description provided for @paywallPerPersonShort.
  ///
  /// In pt, this message translates to:
  /// **'{price} por pessoa'**
  String paywallPerPersonShort(String price);

  /// No description provided for @paywallPerkBadgeBody.
  ///
  /// In pt, this message translates to:
  /// **'Um selo exclusivo no seu perfil e na Caravana.'**
  String get paywallPerkBadgeBody;

  /// No description provided for @paywallPerkBadgeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Selo de Peregrino no perfil'**
  String get paywallPerkBadgeTitle;

  /// No description provided for @paywallPerkGiftBody.
  ///
  /// In pt, this message translates to:
  /// **'Todo mês, 1 trilha do Peregrino+ inteira de presente para quem você escolher. Quem recebe não paga nada.'**
  String get paywallPerkGiftBody;

  /// No description provided for @paywallPerkGiftTitle.
  ///
  /// In pt, this message translates to:
  /// **'Uma trilha de presente por mês'**
  String get paywallPerkGiftTitle;

  /// Benefício Plus, texto
  ///
  /// In pt, this message translates to:
  /// **'Como líder, você leva o grupo por qualquer trilha de tema ou estação.'**
  String get paywallPerkGroupsBody;

  /// Benefício Plus: líder escolhe trilha Plus para o grupo
  ///
  /// In pt, this message translates to:
  /// **'Grupos com todas as trilhas'**
  String get paywallPerkGroupsTitle;

  /// No description provided for @paywallPerkManyTrailsBody.
  ///
  /// In pt, this message translates to:
  /// **'No grátis é uma trilha por vez. No Peregrino+, você abre quantas quiser, cada uma no seu ritmo.'**
  String get paywallPerkManyTrailsBody;

  /// No description provided for @paywallPerkManyTrailsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trilhas ilimitadas'**
  String get paywallPerkManyTrailsTitle;

  /// No description provided for @paywallPerkPanoramaBody.
  ///
  /// In pt, this message translates to:
  /// **'Os pontos altos de cada livro, guiados cena a cena. A Bíblia capítulo a capítulo continua grátis.'**
  String get paywallPerkPanoramaBody;

  /// No description provided for @paywallPerkPanoramaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Panorama da Bíblia'**
  String get paywallPerkPanoramaTitle;

  /// No description provided for @paywallPerkPlansBody.
  ///
  /// In pt, this message translates to:
  /// **'Os Evangelhos em 30 dias, o Novo Testamento em 90 e outros caminhos.'**
  String get paywallPerkPlansBody;

  /// No description provided for @paywallPerkPlansTitle.
  ///
  /// In pt, this message translates to:
  /// **'Planos de leitura'**
  String get paywallPerkPlansTitle;

  /// Benefício Plus, texto
  ///
  /// In pt, this message translates to:
  /// **'Compartilhe a revelação do postal em vídeo, pronta para o status e os stories.'**
  String get paywallPerkPostcardsBody;

  /// Benefício Plus: vídeo do postal
  ///
  /// In pt, this message translates to:
  /// **'Postal animado'**
  String get paywallPerkPostcardsTitle;

  /// No description provided for @paywallPerkRecognitionBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja quem reconheceu a sua jornada e as suas medalhas.'**
  String get paywallPerkRecognitionBody;

  /// No description provided for @paywallPerkRecognitionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem reconheceu sua jornada'**
  String get paywallPerkRecognitionTitle;

  /// No description provided for @paywallPerkReinforceBody.
  ///
  /// In pt, this message translates to:
  /// **'Você vê onde tropeça. Depois, um treino na medida para você.'**
  String get paywallPerkReinforceBody;

  /// No description provided for @paywallPerkReinforceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Treino do que você mais erra'**
  String get paywallPerkReinforceTitle;

  /// No description provided for @paywallPerkSeasonBody.
  ///
  /// In pt, this message translates to:
  /// **'O Advento, o Natal, a Páscoa e as próximas estações quando chegarem: uma cena por dia e a revisão de cada semana.'**
  String get paywallPerkSeasonBody;

  /// No description provided for @paywallPerkSeasonTitle.
  ///
  /// In pt, this message translates to:
  /// **'Estações completas'**
  String get paywallPerkSeasonTitle;

  /// No description provided for @paywallPerkThemesBody.
  ///
  /// In pt, this message translates to:
  /// **'Vida Cristã, Teologia, Oração, Família, História da Igreja e mais, inteiras desde a 1ª cena.'**
  String get paywallPerkThemesBody;

  /// No description provided for @paywallPerkThemesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Todas as trilhas de tema'**
  String get paywallPerkThemesTitle;

  /// Benefício Plus, texto
  ///
  /// In pt, this message translates to:
  /// **'A retrospectiva é de todos. No Peregrino+, ela vira um vídeo para compartilhar.'**
  String get paywallPerkYearReviewBody;

  /// Benefício Plus: retrospectiva do ano
  ///
  /// In pt, this message translates to:
  /// **'Seu ano em vídeo'**
  String get paywallPerkYearReviewTitle;

  /// No description provided for @paywallPerksHeader.
  ///
  /// In pt, this message translates to:
  /// **'O que vem no Peregrino+'**
  String get paywallPerksHeader;

  /// No description provided for @paywallPitch.
  ///
  /// In pt, this message translates to:
  /// **'Seu apoio mantém o Stway grátis para quem não pode pagar.\nE você ainda ganha os benefícios abaixo.'**
  String get paywallPitch;

  /// No description provided for @paywallPlanAnnual.
  ///
  /// In pt, this message translates to:
  /// **'Anual'**
  String get paywallPlanAnnual;

  /// No description provided for @paywallPlanCouple.
  ///
  /// In pt, this message translates to:
  /// **'Casal'**
  String get paywallPlanCouple;

  /// No description provided for @paywallPlanFamilyOf.
  ///
  /// In pt, this message translates to:
  /// **'Família · {count} pessoas'**
  String paywallPlanFamilyOf(int count);

  /// No description provided for @paywallPlanFounder.
  ///
  /// In pt, this message translates to:
  /// **'Pioneiro'**
  String get paywallPlanFounder;

  /// No description provided for @paywallPlanLifetime.
  ///
  /// In pt, this message translates to:
  /// **'Vitalício'**
  String get paywallPlanLifetime;

  /// No description provided for @paywallPlanMonthly.
  ///
  /// In pt, this message translates to:
  /// **'Mensal'**
  String get paywallPlanMonthly;

  /// No description provided for @paywallPriceAnnual.
  ///
  /// In pt, this message translates to:
  /// **'{price} por ano'**
  String paywallPriceAnnual(String price);

  /// No description provided for @paywallPriceLifetime.
  ///
  /// In pt, this message translates to:
  /// **'{price} pagamento único'**
  String paywallPriceLifetime(String price);

  /// No description provided for @paywallPriceMonthly.
  ///
  /// In pt, this message translates to:
  /// **'{price} por mês'**
  String paywallPriceMonthly(String price);

  /// No description provided for @paywallPriceMonths.
  ///
  /// In pt, this message translates to:
  /// **'{price} por {months} meses'**
  String paywallPriceMonths(int months, String price);

  /// No description provided for @paywallPricePerMonthShort.
  ///
  /// In pt, this message translates to:
  /// **'{price}/mês'**
  String paywallPricePerMonthShort(String price);

  /// No description provided for @paywallPricePerYearShort.
  ///
  /// In pt, this message translates to:
  /// **'{price}/ano'**
  String paywallPricePerYearShort(String price);

  /// No description provided for @paywallPriceWeekly.
  ///
  /// In pt, this message translates to:
  /// **'{price} por semana'**
  String paywallPriceWeekly(String price);

  /// No description provided for @paywallPromoSubscribeNote.
  ///
  /// In pt, this message translates to:
  /// **'Você pode assinar desde já: o plano começa hoje, pelas regras da loja, sem esperar {date}.'**
  String paywallPromoSubscribeNote(String date);

  /// No description provided for @paywallPurchaseAlreadyOwned.
  ///
  /// In pt, this message translates to:
  /// **'Esta conta da loja já tem o Peregrino+. Toque em Restaurar compra.'**
  String get paywallPurchaseAlreadyOwned;

  /// No description provided for @paywallPurchaseFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível concluir a compra.'**
  String get paywallPurchaseFailed;

  /// No description provided for @paywallPurchaseNoAccess.
  ///
  /// In pt, this message translates to:
  /// **'A compra foi feita, mas o Peregrino+ não veio para esta conta. Toque em Restaurar compra.'**
  String get paywallPurchaseNoAccess;

  /// No description provided for @paywallPurchasePending.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento em processamento. O Peregrino+ abre assim que a loja confirmar.'**
  String get paywallPurchasePending;

  /// No description provided for @paywallRenewsOn.
  ///
  /// In pt, this message translates to:
  /// **'Renova em {date}.'**
  String paywallRenewsOn(String date);

  /// No description provided for @paywallRestore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar compra'**
  String get paywallRestore;

  /// No description provided for @paywallRestoreDone.
  ///
  /// In pt, this message translates to:
  /// **'Assinatura restaurada. Que bom ter você de volta!'**
  String get paywallRestoreDone;

  /// No description provided for @paywallRestoreFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível restaurar a compra.'**
  String get paywallRestoreFailed;

  /// No description provided for @paywallRestoreNone.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma assinatura ativa nesta conta da loja.'**
  String get paywallRestoreNone;

  /// No description provided for @paywallSave.
  ///
  /// In pt, this message translates to:
  /// **'Economize {percent}%'**
  String paywallSave(int percent);

  /// No description provided for @paywallSeeAllPerks.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos os benefícios'**
  String get paywallSeeAllPerks;

  /// No description provided for @paywallSeeFewerPerks.
  ///
  /// In pt, this message translates to:
  /// **'Ver menos'**
  String get paywallSeeFewerPerks;

  /// No description provided for @paywallStartTrial.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Começar 1 dia grátis} other{Começar {count} dias grátis}}'**
  String paywallStartTrial(int count);

  /// No description provided for @paywallSubscribe.
  ///
  /// In pt, this message translates to:
  /// **'Assinar'**
  String get paywallSubscribe;

  /// No description provided for @paywallThanks.
  ///
  /// In pt, this message translates to:
  /// **'Obrigado por apoiar o Stway.'**
  String get paywallThanks;

  /// No description provided for @paywallTimelineChargeBody.
  ///
  /// In pt, this message translates to:
  /// **'Começa a cobrança: {price}. Cancele antes e não paga nada.'**
  String paywallTimelineChargeBody(String price);

  /// No description provided for @paywallTimelineDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day} · {date}'**
  String paywallTimelineDay(int day, String date);

  /// No description provided for @paywallTimelineReminderBody.
  ///
  /// In pt, this message translates to:
  /// **'Avisamos que o teste está acabando.'**
  String get paywallTimelineReminderBody;

  /// No description provided for @paywallTimelineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como funciona o teste de {days} dias grátis'**
  String paywallTimelineTitle(int days);

  /// No description provided for @paywallTimelineToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get paywallTimelineToday;

  /// No description provided for @paywallTimelineTodayBody.
  ///
  /// In pt, this message translates to:
  /// **'Tudo do Peregrino+ liberado, sem pagar nada.'**
  String get paywallTimelineTodayBody;

  /// Paywall: dízimo do Stway (manifesto) — lido depois do "10%" grande
  ///
  /// In pt, this message translates to:
  /// **'da receita líquida do Peregrino+ vai para missões e tradução da Bíblia.'**
  String get paywallTitheBody;

  /// Paywall: dízimo do Stway — frase em destaque, linha própria
  ///
  /// In pt, this message translates to:
  /// **'Sua assinatura sustenta o campo missionário.'**
  String get paywallTitheField;

  /// Paywall: dízimo do Stway (manifesto)
  ///
  /// In pt, this message translates to:
  /// **'Ver o manifesto'**
  String get paywallTitheLink;

  /// Paywall: dízimo do Stway (manifesto) — título do card
  ///
  /// In pt, this message translates to:
  /// **'O dízimo do Stway'**
  String get paywallTitheTitle;

  /// Name of the supporter subscription
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+'**
  String get paywallTitle;

  /// No description provided for @paywallTrialDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia grátis} other{{count} dias grátis}}'**
  String paywallTrialDays(int count);

  /// No description provided for @paywallTrialUntil.
  ///
  /// In pt, this message translates to:
  /// **'Teste grátis até {date}. Depois, renova sozinho.'**
  String paywallTrialUntil(String date);

  /// No description provided for @paywallUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Assinatura ainda não disponível nesta versão.'**
  String get paywallUnavailable;

  /// No description provided for @paywallWelcomeBody.
  ///
  /// In pt, this message translates to:
  /// **'Seu apoio mantém o Stway grátis para quem não pode pagar.'**
  String get paywallWelcomeBody;

  /// No description provided for @paywallWelcomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você é Peregrino+!'**
  String get paywallWelcomeTitle;

  /// No description provided for @paywallYourPlan.
  ///
  /// In pt, this message translates to:
  /// **'Seu plano'**
  String get paywallYourPlan;

  /// No description provided for @pilgrimAccuracyForming.
  ///
  /// In pt, this message translates to:
  /// **'Ainda em formação'**
  String get pilgrimAccuracyForming;

  /// No description provided for @pilgrimAccuracyGood.
  ///
  /// In pt, this message translates to:
  /// **'Boa compreensão nas cenas'**
  String get pilgrimAccuracyGood;

  /// No description provided for @pilgrimAccuracySharp.
  ///
  /// In pt, this message translates to:
  /// **'Leitura afiada das Escrituras'**
  String get pilgrimAccuracySharp;

  /// No description provided for @pilgrimAccuracySteady.
  ///
  /// In pt, this message translates to:
  /// **'Caminhando com firmeza'**
  String get pilgrimAccuracySteady;

  /// No description provided for @pilgrimAccuracyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acertos'**
  String get pilgrimAccuracyTitle;

  /// No description provided for @pilgrimBadge.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino'**
  String get pilgrimBadge;

  /// No description provided for @pilgrimBooksDone.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 concluído} other{{count} concluídos}}'**
  String pilgrimBooksDone(int count);

  /// No description provided for @pilgrimChaptersBooks.
  ///
  /// In pt, this message translates to:
  /// **'{chapters, plural, =1{1 capítulo} other{{chapters} capítulos}} · {books, plural, =1{1 livro} other{{books} livros}}'**
  String pilgrimChaptersBooks(int chapters, int books);

  /// No description provided for @pilgrimChaptersWordMedal.
  ///
  /// In pt, this message translates to:
  /// **'{chapters, plural, =1{1 capítulo} other{{chapters} capítulos}} · medalha Palavra'**
  String pilgrimChaptersWordMedal(int chapters);

  /// No description provided for @pilgrimCollections.
  ///
  /// In pt, this message translates to:
  /// **'Cofre'**
  String get pilgrimCollections;

  /// No description provided for @pilgrimCompletedOn.
  ///
  /// In pt, this message translates to:
  /// **'Concluída em {date}'**
  String pilgrimCompletedOn(String date);

  /// No description provided for @pilgrimCorrectOf.
  ///
  /// In pt, this message translates to:
  /// **'{correct} de {total}'**
  String pilgrimCorrectOf(int correct, int total);

  /// No description provided for @pilgrimCorrectOnJourney.
  ///
  /// In pt, this message translates to:
  /// **'perguntas certas na jornada'**
  String get pilgrimCorrectOnJourney;

  /// No description provided for @pilgrimCorrectRatio.
  ///
  /// In pt, this message translates to:
  /// **'{correct}/{total} certas'**
  String pilgrimCorrectRatio(int correct, int total);

  /// Shown when the user has no name
  ///
  /// In pt, this message translates to:
  /// **'Peregrino'**
  String get pilgrimFallbackName;

  /// No description provided for @pilgrimLastSeen.
  ///
  /// In pt, this message translates to:
  /// **'Visto por último · {when}'**
  String pilgrimLastSeen(String when);

  /// No description provided for @pilgrimLastStudyDay.
  ///
  /// In pt, this message translates to:
  /// **'Última vez no caminho'**
  String get pilgrimLastStudyDay;

  /// No description provided for @pilgrimLedOverall.
  ///
  /// In pt, this message translates to:
  /// **'Já liderou o ranking geral'**
  String get pilgrimLedOverall;

  /// No description provided for @pilgrimMoreBooks.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{+1 livro} other{+{count} livros}}'**
  String pilgrimMoreBooks(int count);

  /// No description provided for @pilgrimMoreTrails.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{+1 trilha} other{+{count} trilhas}}'**
  String pilgrimMoreTrails(int count);

  /// No description provided for @pilgrimNoReadingYet.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem leitura registrada'**
  String get pilgrimNoReadingYet;

  /// No description provided for @pilgrimNoTrailYet.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma trilha em andamento ainda.'**
  String get pilgrimNoTrailYet;

  /// No description provided for @pilgrimOnTheJourney.
  ///
  /// In pt, this message translates to:
  /// **'na jornada'**
  String get pilgrimOnTheJourney;

  /// No description provided for @pilgrimPrivacyBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque no olho de cada card para escolher o que a caravana vê.'**
  String get pilgrimPrivacyBody;

  /// No description provided for @pilgrimPrivacyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade do perfil'**
  String get pilgrimPrivacyTitle;

  /// No description provided for @pilgrimPrivateBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolheu não compartilhar detalhes com a caravana.'**
  String get pilgrimPrivateBody;

  /// No description provided for @pilgrimPrivateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perfil privado'**
  String get pilgrimPrivateTitle;

  /// No description provided for @pilgrimRank.
  ///
  /// In pt, this message translates to:
  /// **'{rank}º no ranking'**
  String pilgrimRank(int rank);

  /// No description provided for @pilgrimRankLeader.
  ///
  /// In pt, this message translates to:
  /// **'Líder do ranking'**
  String get pilgrimRankLeader;

  /// No description provided for @pilgrimRankListed.
  ///
  /// In pt, this message translates to:
  /// **'No ranking'**
  String get pilgrimRankListed;

  /// No description provided for @pilgrimRankPodium.
  ///
  /// In pt, this message translates to:
  /// **'No pódio'**
  String get pilgrimRankPodium;

  /// No description provided for @pilgrimRankRunnerUp.
  ///
  /// In pt, this message translates to:
  /// **'Vice-líder'**
  String get pilgrimRankRunnerUp;

  /// No description provided for @pilgrimSceneFallback.
  ///
  /// In pt, this message translates to:
  /// **'Cena'**
  String get pilgrimSceneFallback;

  /// No description provided for @pilgrimScenesOf.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} cenas'**
  String pilgrimScenesOf(int done, int total);

  /// No description provided for @pilgrimScriptures.
  ///
  /// In pt, this message translates to:
  /// **'Escrituras'**
  String get pilgrimScriptures;

  /// No description provided for @pilgrimSealsAndTrails.
  ///
  /// In pt, this message translates to:
  /// **'Selos e trilhas'**
  String get pilgrimSealsAndTrails;

  /// No description provided for @pilgrimStatScenes.
  ///
  /// In pt, this message translates to:
  /// **'Cenas'**
  String get pilgrimStatScenes;

  /// No description provided for @pilgrimStatSteps.
  ///
  /// In pt, this message translates to:
  /// **'Passos'**
  String get pilgrimStatSteps;

  /// No description provided for @pilgrimStreak.
  ///
  /// In pt, this message translates to:
  /// **'Sequência'**
  String get pilgrimStreak;

  /// No description provided for @pilgrimStreakOngoing.
  ///
  /// In pt, this message translates to:
  /// **'Em andamento'**
  String get pilgrimStreakOngoing;

  /// No description provided for @pilgrimTrail.
  ///
  /// In pt, this message translates to:
  /// **'Trilha'**
  String get pilgrimTrail;

  /// No description provided for @pilgrimTrails.
  ///
  /// In pt, this message translates to:
  /// **'Trilhas'**
  String get pilgrimTrails;

  /// No description provided for @pilgrimTrailsInProgress.
  ///
  /// In pt, this message translates to:
  /// **'{count} em curso'**
  String pilgrimTrailsInProgress(int count);

  /// No description provided for @pilgrimYourTrail.
  ///
  /// In pt, this message translates to:
  /// **'Sua trilha'**
  String get pilgrimYourTrail;

  /// No description provided for @pilgrimYourTrails.
  ///
  /// In pt, this message translates to:
  /// **'Suas trilhas'**
  String get pilgrimYourTrails;

  /// No description provided for @pioneerBadge.
  ///
  /// In pt, this message translates to:
  /// **'Pioneiro'**
  String get pioneerBadge;

  /// No description provided for @planAllRead.
  ///
  /// In pt, this message translates to:
  /// **'Tudo lido'**
  String get planAllRead;

  /// No description provided for @planAlreadyRead.
  ///
  /// In pt, this message translates to:
  /// **'Já lidos'**
  String get planAlreadyRead;

  /// Ação secundária sob o botão de ler
  ///
  /// In pt, this message translates to:
  /// **'Já li, marcar o dia'**
  String get planAlreadyReadMark;

  /// No description provided for @planAnswerCta.
  ///
  /// In pt, this message translates to:
  /// **'Responder'**
  String get planAnswerCta;

  /// No description provided for @planAnswerDelete.
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get planAnswerDelete;

  /// No description provided for @planAnswerDeleteBody.
  ///
  /// In pt, this message translates to:
  /// **'Ela some para todo o grupo.'**
  String get planAnswerDeleteBody;

  /// No description provided for @planAnswerDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar esta resposta?'**
  String get planAnswerDeleteTitle;

  /// No description provided for @planAnswerEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Você abriu a roda. Agora é a vez do grupo.'**
  String get planAnswerEmpty;

  /// No description provided for @planAnswerError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível enviar. Tente de novo.'**
  String get planAnswerError;

  /// No description provided for @planAnswerHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque e segure uma resposta para denunciar ou apagar.'**
  String get planAnswerHint;

  /// No description provided for @planAnswerSaved.
  ///
  /// In pt, this message translates to:
  /// **'Resposta enviada.'**
  String get planAnswerSaved;

  /// No description provided for @planAnswerSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar'**
  String get planAnswerSend;

  /// No description provided for @planAnswerSheetHint.
  ///
  /// In pt, this message translates to:
  /// **'Escreva em poucas linhas. Só o grupo vê.'**
  String get planAnswerSheetHint;

  /// No description provided for @planAnswersCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Ninguém respondeu ainda.} =1{1 pessoa já respondeu.} other{{count} pessoas já responderam.}}'**
  String planAnswersCount(int count);

  /// No description provided for @planAnswersLocked.
  ///
  /// In pt, this message translates to:
  /// **'Responda para ver o que o grupo escreveu.'**
  String get planAnswersLocked;

  /// No description provided for @planAnswersLockedPrivate.
  ///
  /// In pt, this message translates to:
  /// **'Sua resposta fica com você e o líder.'**
  String get planAnswersLockedPrivate;

  /// No description provided for @planAnswersNowOpen.
  ///
  /// In pt, this message translates to:
  /// **'Quem responder vê as respostas do grupo.'**
  String get planAnswersNowOpen;

  /// No description provided for @planAnswersNowPrivate.
  ///
  /// In pt, this message translates to:
  /// **'Agora só você vê as respostas.'**
  String get planAnswersNowPrivate;

  /// No description provided for @planAnswersPrivateNote.
  ///
  /// In pt, this message translates to:
  /// **'Neste grupo, as respostas ficam com o líder.'**
  String get planAnswersPrivateNote;

  /// No description provided for @planApproxDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{~1 dia} other{~{count} dias}}'**
  String planApproxDays(int count);

  /// No description provided for @planApproxHours.
  ///
  /// In pt, this message translates to:
  /// **'~{hours} h'**
  String planApproxHours(int hours);

  /// No description provided for @planApproxMinutes.
  ///
  /// In pt, this message translates to:
  /// **'~{minutes} min'**
  String planApproxMinutes(int minutes);

  /// No description provided for @planApproxMinutesPerDay.
  ///
  /// In pt, this message translates to:
  /// **'~{duration}'**
  String planApproxMinutesPerDay(String duration);

  /// No description provided for @planApproxMonths.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{~1 mês} other{~{count} meses}}'**
  String planApproxMonths(int count);

  /// No description provided for @planAtYourPace.
  ///
  /// In pt, this message translates to:
  /// **'No seu ritmo'**
  String get planAtYourPace;

  /// No description provided for @planAutoTitle.
  ///
  /// In pt, this message translates to:
  /// **'{what} em {count} dias'**
  String planAutoTitle(String what, int count);

  /// No description provided for @planBibleFinished.
  ///
  /// In pt, this message translates to:
  /// **'Você concluiu a Bíblia neste plano.'**
  String get planBibleFinished;

  /// No description provided for @planCardDoneToday.
  ///
  /// In pt, this message translates to:
  /// **'Leitura de hoje feita'**
  String get planCardDoneToday;

  /// No description provided for @planCardIdle.
  ///
  /// In pt, this message translates to:
  /// **'Canônico ou cronológico, no seu tempo'**
  String get planCardIdle;

  /// No description provided for @planCardToday.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min hoje · {order}'**
  String planCardToday(int minutes, String order);

  /// No description provided for @planCatchUpHint.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia para recuperar} other{{count} dias para recuperar}}'**
  String planCatchUpHint(int count);

  /// No description provided for @planCatchUpTag.
  ///
  /// In pt, this message translates to:
  /// **'Recuperar'**
  String get planCatchUpTag;

  /// No description provided for @planChain.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Corrente de 1 dia} other{Corrente de {count} dias}}'**
  String planChain(int count);

  /// No description provided for @planChainBody.
  ///
  /// In pt, this message translates to:
  /// **'Quando metade do grupo cumpre o dia na data, a corrente cresce.'**
  String get planChainBody;

  /// No description provided for @planChainZero.
  ///
  /// In pt, this message translates to:
  /// **'Comece a corrente'**
  String get planChainZero;

  /// No description provided for @planChaptersReadOnDay.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Sem leitura neste dia} =1{1 capítulo lido} other{{count} capítulos lidos}}'**
  String planChaptersReadOnDay(int count);

  /// No description provided for @planChaptersSkipped.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 capítulo pulado} other{{count} capítulos pulados}}'**
  String planChaptersSkipped(int count);

  /// No description provided for @planCloseReveal.
  ///
  /// In pt, this message translates to:
  /// **'Fechar e revelar'**
  String get planCloseReveal;

  /// No description provided for @planClosing.
  ///
  /// In pt, this message translates to:
  /// **'Fechando…'**
  String get planClosing;

  /// No description provided for @planClosingBannerTitle.
  ///
  /// In pt, this message translates to:
  /// **'O propósito do grupo foi fechado'**
  String get planClosingBannerTitle;

  /// No description provided for @planCoverDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia {n} de {total}'**
  String planCoverDay(int n, int total);

  /// No description provided for @planCoverNoneToday.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém foi hoje ainda'**
  String get planCoverNoneToday;

  /// No description provided for @planCoverStarts.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{Começa hoje} =1{Começa amanhã} other{Começa em {days} dias}}'**
  String planCoverStarts(int days);

  /// No description provided for @planCoverToday.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} já foram hoje'**
  String planCoverToday(int done, int total);

  /// No description provided for @planCoverTogether.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 caminha aqui} other{{count} caminham juntos}}'**
  String planCoverTogether(int count);

  /// No description provided for @planDailyReading.
  ///
  /// In pt, this message translates to:
  /// **'Leitura por dia'**
  String get planDailyReading;

  /// No description provided for @planDateRange.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}} · {from} a {to}'**
  String planDateRange(int count, String from, String to);

  /// Dia futuro do plano guiado, na legenda da bolinha tocada
  ///
  /// In pt, this message translates to:
  /// **'Ainda vem'**
  String get planDayAhead;

  /// No description provided for @planDayDate.
  ///
  /// In pt, this message translates to:
  /// **'Dia {n} · {date}'**
  String planDayDate(int n, String date);

  /// No description provided for @planDayDone.
  ///
  /// In pt, this message translates to:
  /// **'Dia {n} feito'**
  String planDayDone(int n);

  /// No description provided for @planDayDoneToast.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Leitura do dia concluída · 1 capítulo} other{Leitura do dia concluída · {count} capítulos}}'**
  String planDayDoneToast(int count);

  /// No description provided for @planDayEditNote.
  ///
  /// In pt, this message translates to:
  /// **'Recado de quem conduz (opcional)'**
  String get planDayEditNote;

  /// No description provided for @planDayEditQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta'**
  String get planDayEditQuestion;

  /// Day row in the plan editor when the day has nothing.
  ///
  /// In pt, this message translates to:
  /// **'Sem cena nem capítulo neste dia'**
  String get planDayEmpty;

  /// Day row in the plan editor: the leader's note for that day.
  ///
  /// In pt, this message translates to:
  /// **'Recado: {text}'**
  String planDayNoteLine(String text);

  /// No description provided for @planDayNumber.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day}'**
  String planDayNumber(int day);

  /// Day row in the plan editor: the question of that day.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta: {text}'**
  String planDayQuestionLine(String text);

  /// No description provided for @planDaysRead.
  ///
  /// In pt, this message translates to:
  /// **'Dias lidos'**
  String get planDaysRead;

  /// No description provided for @planDeadlineBody.
  ///
  /// In pt, this message translates to:
  /// **'Dividimos o que falta em porções iguais até o prazo — na ordem da Bíblia ou na ordem dos acontecimentos. Capítulos que você já leu são pulados.'**
  String get planDeadlineBody;

  /// No description provided for @planDeadlineMonths.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 mês} other{{count} meses}}'**
  String planDeadlineMonths(int count);

  /// No description provided for @planDeadlineQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Em quanto tempo quer ler a Bíblia?'**
  String get planDeadlineQuestion;

  /// No description provided for @planDeadlineYears.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 ano} other{{count} anos}}'**
  String planDeadlineYears(int count);

  /// Prazo do plano: "1 ano e 3 meses"
  ///
  /// In pt, this message translates to:
  /// **'{years} e {months}'**
  String planDeadlineYearsMonths(String years, String months);

  /// No description provided for @planDecreaseTime.
  ///
  /// In pt, this message translates to:
  /// **'Menos tempo'**
  String get planDecreaseTime;

  /// No description provided for @planDone.
  ///
  /// In pt, this message translates to:
  /// **'Feito'**
  String get planDone;

  /// No description provided for @planEditorCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum dia no período} =1{1 dia com algo para fazer} other{{count} dias com algo para fazer}}'**
  String planEditorCount(int count);

  /// No description provided for @planEditorDayOpen.
  ///
  /// In pt, this message translates to:
  /// **'Já abriu'**
  String get planEditorDayOpen;

  /// No description provided for @planEditorDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String planEditorDays(int count);

  /// No description provided for @planEditorDuration.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get planEditorDuration;

  /// No description provided for @planEditorDurationBody.
  ///
  /// In pt, this message translates to:
  /// **'Quantas semanas o grupo caminha junto. Você escolhe o dia de começar; o fim fecha a última semana.'**
  String get planEditorDurationBody;

  /// No description provided for @planEditorDurationSeason.
  ///
  /// In pt, this message translates to:
  /// **'Segue as datas do {name}: um dia do propósito para cada dia da estação.'**
  String planEditorDurationSeason(String name);

  /// No description provided for @planEditorDurationTrail.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena} other{{count} cenas}} da trilha {name}, uma por dia. Dias de descanso não contam.'**
  String planEditorDurationTrail(String name, int count);

  /// No description provided for @planEditorEnd.
  ///
  /// In pt, this message translates to:
  /// **'Termina'**
  String get planEditorEnd;

  /// No description provided for @planEditorHideDays.
  ///
  /// In pt, this message translates to:
  /// **'Esconder os dias'**
  String get planEditorHideDays;

  /// No description provided for @planEditorHowLong.
  ///
  /// In pt, this message translates to:
  /// **'Por quanto tempo'**
  String get planEditorHowLong;

  /// No description provided for @planEditorNameDefault.
  ///
  /// In pt, this message translates to:
  /// **'Propósito de {count} dias'**
  String planEditorNameDefault(int count);

  /// No description provided for @planEditorNeedContent.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a cena da trilha ou o capítulo da Bíblia para começar.'**
  String get planEditorNeedContent;

  /// No description provided for @planEditorQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta do dia'**
  String get planEditorQuestion;

  /// No description provided for @planEditorReadingEnds.
  ///
  /// In pt, this message translates to:
  /// **'O livro acaba no dia {n}; depois, sem capítulo.'**
  String planEditorReadingEnds(int n);

  /// No description provided for @planEditorReadingPreview.
  ///
  /// In pt, this message translates to:
  /// **'Dia 1: {first} · último dia: {last}'**
  String planEditorReadingPreview(String first, String last);

  /// No description provided for @planEditorRename.
  ///
  /// In pt, this message translates to:
  /// **'Editar o nome'**
  String get planEditorRename;

  /// No description provided for @planEditorRestHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque num dia para deixá-lo de descanso: nele não abre nada.'**
  String get planEditorRestHint;

  /// No description provided for @planEditorRestShort.
  ///
  /// In pt, this message translates to:
  /// **'Dias da semana com propósito'**
  String get planEditorRestShort;

  /// No description provided for @planEditorSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get planEditorSave;

  /// No description provided for @planEditorSaveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar o propósito.'**
  String get planEditorSaveError;

  /// No description provided for @planEditorSaveNew.
  ///
  /// In pt, this message translates to:
  /// **'Começar o propósito'**
  String get planEditorSaveNew;

  /// No description provided for @planEditorSaved.
  ///
  /// In pt, this message translates to:
  /// **'Propósito salvo. O grupo já vê.'**
  String get planEditorSaved;

  /// No description provided for @planEditorScenesAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas ({count})'**
  String planEditorScenesAll(int count);

  /// No description provided for @planEditorShowDays.
  ///
  /// In pt, this message translates to:
  /// **'Ver a pergunta de cada dia ({count})'**
  String planEditorShowDays(int count);

  /// No description provided for @planEditorStart.
  ///
  /// In pt, this message translates to:
  /// **'Começa'**
  String get planEditorStart;

  /// No description provided for @planEditorTitleEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar propósito'**
  String get planEditorTitleEdit;

  /// No description provided for @planEditorTitleNew.
  ///
  /// In pt, this message translates to:
  /// **'Novo propósito'**
  String get planEditorTitleNew;

  /// No description provided for @planEditorWeeks.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 semana} other{{count} semanas}}'**
  String planEditorWeeks(int count);

  /// No description provided for @planEditorWhatDaily.
  ///
  /// In pt, this message translates to:
  /// **'O que o grupo faz todo dia'**
  String get planEditorWhatDaily;

  /// No description provided for @planEmptyCta.
  ///
  /// In pt, this message translates to:
  /// **'Criar o propósito'**
  String get planEmptyCta;

  /// No description provided for @planEmptyLabel.
  ///
  /// In pt, this message translates to:
  /// **'Propósito do grupo'**
  String get planEmptyLabel;

  /// No description provided for @planEmptyLeaderBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a trilha, o livro e as datas. Todo dia o grupo recebe uma cena, um capítulo e uma pergunta.'**
  String get planEmptyLeaderBody;

  /// No description provided for @planEmptyLeaderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Qual será o propósito do grupo?'**
  String get planEmptyLeaderTitle;

  /// No description provided for @planEmptyMemberBody.
  ///
  /// In pt, this message translates to:
  /// **'{leader} escolhe a trilha, o livro e as datas. Depois, o dia de cada um aparece aqui.'**
  String planEmptyMemberBody(String leader);

  /// No description provided for @planEmptyMemberTitle.
  ///
  /// In pt, this message translates to:
  /// **'O propósito ainda não começou'**
  String get planEmptyMemberTitle;

  /// No description provided for @planEndBody.
  ///
  /// In pt, this message translates to:
  /// **'Os dias que faltam somem e o propósito termina hoje. O que o grupo já fez continua contado.'**
  String get planEndBody;

  /// No description provided for @planEndConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar'**
  String get planEndConfirm;

  /// No description provided for @planEndConfirmAction.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar'**
  String get planEndConfirmAction;

  /// No description provided for @planEndConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Seu progresso no plano será zerado. Os capítulos já marcados como lidos na Bíblia permanecem.'**
  String get planEndConfirmBody;

  /// No description provided for @planEndConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar plano?'**
  String get planEndConfirmTitle;

  /// No description provided for @planEndCta.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar plano'**
  String get planEndCta;

  /// No description provided for @planEndTitle.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar o propósito?'**
  String get planEndTitle;

  /// No description provided for @planEstimate.
  ///
  /// In pt, this message translates to:
  /// **'Estimativa'**
  String get planEstimate;

  /// No description provided for @planFinished.
  ///
  /// In pt, this message translates to:
  /// **'Plano concluído'**
  String get planFinished;

  /// No description provided for @planFirstDay.
  ///
  /// In pt, this message translates to:
  /// **'No dia 1: {items}'**
  String planFirstDay(String items);

  /// No description provided for @planGoScene.
  ///
  /// In pt, this message translates to:
  /// **'Abrir a cena'**
  String get planGoScene;

  /// Countdown label until the plan ends (end of the last day).
  ///
  /// In pt, this message translates to:
  /// **'Termina em'**
  String get planHearthEnds;

  /// No description provided for @planHearthEndsIn.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{Termina hoje} =1{Termina amanhã} other{Termina em {days} dias}}'**
  String planHearthEndsIn(int days);

  /// Header of the group card (people + countdown) while a plan exists.
  ///
  /// In pt, this message translates to:
  /// **'Quem caminha junto'**
  String get planHearthLabel;

  /// Countdown label until the plan starts.
  ///
  /// In pt, this message translates to:
  /// **'Começa em'**
  String get planHearthStarts;

  /// No description provided for @planIncreaseTime.
  ///
  /// In pt, this message translates to:
  /// **'Mais tempo'**
  String get planIncreaseTime;

  /// No description provided for @planInviteBody.
  ///
  /// In pt, this message translates to:
  /// **'Você escolhe quando começa e quando termina. Todo dia o grupo recebe algo para fazer junto: um capítulo, uma cena e uma pergunta.'**
  String get planInviteBody;

  /// No description provided for @planInviteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Criar um propósito'**
  String get planInviteTitle;

  /// No description provided for @planItemManual.
  ///
  /// In pt, this message translates to:
  /// **'Marcar o dia como feito'**
  String get planItemManual;

  /// No description provided for @planItemManualBody.
  ///
  /// In pt, this message translates to:
  /// **'Hoje é só você e Deus. Marque quando terminar.'**
  String get planItemManualBody;

  /// No description provided for @planItemQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta do dia'**
  String get planItemQuestion;

  /// No description provided for @planItemRead.
  ///
  /// In pt, this message translates to:
  /// **'Ler {ref}'**
  String planItemRead(String ref);

  /// No description provided for @planItemScene.
  ///
  /// In pt, this message translates to:
  /// **'Cena: {title}'**
  String planItemScene(String title);

  /// No description provided for @planJoin.
  ///
  /// In pt, this message translates to:
  /// **'Estou dentro'**
  String get planJoin;

  /// No description provided for @planJoined.
  ///
  /// In pt, this message translates to:
  /// **'Você está dentro'**
  String get planJoined;

  /// No description provided for @planJoinedCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {total} estão dentro'**
  String planJoinedCount(int count, int total);

  /// No description provided for @planJoinedToast.
  ///
  /// In pt, this message translates to:
  /// **'Você está dentro. O dia 1 abre {when}.'**
  String planJoinedToast(String when);

  /// No description provided for @planLabelDay.
  ///
  /// In pt, this message translates to:
  /// **'Propósito · Dia {n} de {total}'**
  String planLabelDay(int n, int total);

  /// No description provided for @planLabelEnded.
  ///
  /// In pt, this message translates to:
  /// **'Propósito encerrado'**
  String get planLabelEnded;

  /// No description provided for @planLabelStartsIn.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{Propósito · começa hoje} =1{Propósito · começa amanhã} other{Propósito · começa em {days} dias}}'**
  String planLabelStartsIn(int days);

  /// No description provided for @planLastDayDone.
  ///
  /// In pt, this message translates to:
  /// **'Era o último dia do propósito.'**
  String get planLastDayDone;

  /// No description provided for @planLockedGuidedBody.
  ///
  /// In pt, this message translates to:
  /// **'Seus 3 dias grátis deste plano acabaram. Ele continua no Peregrino+; a Bíblia inteira segue grátis.'**
  String get planLockedGuidedBody;

  /// No description provided for @planMarkDayRead.
  ///
  /// In pt, this message translates to:
  /// **'Marcar leitura do dia'**
  String get planMarkDayRead;

  /// No description provided for @planMenuAnswersOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir as respostas ao grupo'**
  String get planMenuAnswersOpen;

  /// No description provided for @planMenuAnswersPrivate.
  ///
  /// In pt, this message translates to:
  /// **'Fechar as respostas (só o líder vê)'**
  String get planMenuAnswersPrivate;

  /// No description provided for @planMenuCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar propósito'**
  String get planMenuCreate;

  /// No description provided for @planMenuEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar propósito'**
  String get planMenuEdit;

  /// No description provided for @planMenuEnd.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar o propósito'**
  String get planMenuEnd;

  /// No description provided for @planMinutes.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min'**
  String planMinutes(int minutes);

  /// Plano de leitura: escolher pelos minutos diários
  ///
  /// In pt, this message translates to:
  /// **'Tempo por dia'**
  String get planModeDaily;

  /// Plano de leitura: escolher em quanto tempo terminar
  ///
  /// In pt, this message translates to:
  /// **'Prazo'**
  String get planModeDeadline;

  /// No description provided for @planNextOpens.
  ///
  /// In pt, this message translates to:
  /// **'O dia {n} abre {when}.'**
  String planNextOpens(int n, String when);

  /// No description provided for @planNextReading.
  ///
  /// In pt, this message translates to:
  /// **'Próxima leitura'**
  String get planNextReading;

  /// Body of the not-started dialog; date is the short start date.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{Começa amanhã, {date}.} other{Começa em {days} dias, {date}.}} No primeiro dia, a cena e o capítulo do grupo aparecem aqui.'**
  String planNotStartedBody(int days, String date);

  /// Anan dialog when someone taps to study before the group's plan starts.
  ///
  /// In pt, this message translates to:
  /// **'O propósito ainda não começou'**
  String get planNotStartedTitle;

  /// No description provided for @planOrderAlphabetical.
  ///
  /// In pt, this message translates to:
  /// **'Ordem alfabética'**
  String get planOrderAlphabetical;

  /// No description provided for @planOrderAlphabeticalShort.
  ///
  /// In pt, this message translates to:
  /// **'Alfabética'**
  String get planOrderAlphabeticalShort;

  /// No description provided for @planOrderCanonical.
  ///
  /// In pt, this message translates to:
  /// **'Ordem da Bíblia'**
  String get planOrderCanonical;

  /// No description provided for @planOrderCanonicalShort.
  ///
  /// In pt, this message translates to:
  /// **'Canônica'**
  String get planOrderCanonicalShort;

  /// No description provided for @planOrderChronological.
  ///
  /// In pt, this message translates to:
  /// **'Ordem cronológica'**
  String get planOrderChronological;

  /// No description provided for @planOrderChronologicalShort.
  ///
  /// In pt, this message translates to:
  /// **'Cronológica'**
  String get planOrderChronologicalShort;

  /// No description provided for @planPendingChapters.
  ///
  /// In pt, this message translates to:
  /// **'Capítulos pendentes'**
  String get planPendingChapters;

  /// No description provided for @planPerDay.
  ///
  /// In pt, this message translates to:
  /// **'{count} por dia'**
  String planPerDay(int count);

  /// No description provided for @planPickReadingChapter.
  ///
  /// In pt, this message translates to:
  /// **'Capítulo'**
  String get planPickReadingChapter;

  /// No description provided for @planPickReadingSave.
  ///
  /// In pt, this message translates to:
  /// **'Começar aqui'**
  String get planPickReadingSave;

  /// No description provided for @planPickReadingSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O grupo lê em sequência a partir daqui.'**
  String get planPickReadingSubtitle;

  /// No description provided for @planPickReadingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Livro e capítulo de partida'**
  String get planPickReadingTitle;

  /// No description provided for @planPickSceneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cena de partida'**
  String get planPickSceneTitle;

  /// No description provided for @planPortionMeta.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{~{minutes} min · 1 capítulo} other{~{minutes} min · {count} capítulos}}'**
  String planPortionMeta(int minutes, int count);

  /// No description provided for @planProgressBible.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% da Bíblia lida'**
  String planProgressBible(int percent);

  /// No description provided for @planProgressGuided.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% do plano'**
  String planProgressGuided(int percent);

  /// No description provided for @planPulseDone.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} já cumpriram o dia {n}'**
  String planPulseDone(int done, int total, int n);

  /// No description provided for @planPulseNone.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém cumpriu o dia {n} ainda. Seja o primeiro.'**
  String planPulseNone(int n);

  /// No description provided for @planPulseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Hoje no grupo'**
  String get planPulseTitle;

  /// No description provided for @planQ1.
  ///
  /// In pt, this message translates to:
  /// **'O que {ref} mostra sobre quem Deus é?'**
  String planQ1(String ref);

  /// No description provided for @planQ10.
  ///
  /// In pt, this message translates to:
  /// **'Que promessa ou aviso aparece em {ref}?'**
  String planQ10(String ref);

  /// No description provided for @planQ2.
  ///
  /// In pt, this message translates to:
  /// **'Qual frase de {ref} ficou com você hoje?'**
  String planQ2(String ref);

  /// No description provided for @planQ3.
  ///
  /// In pt, this message translates to:
  /// **'O que {ref} pede de você nesta semana?'**
  String planQ3(String ref);

  /// No description provided for @planQ4.
  ///
  /// In pt, this message translates to:
  /// **'Onde você se vê em {ref}?'**
  String planQ4(String ref);

  /// No description provided for @planQ5.
  ///
  /// In pt, this message translates to:
  /// **'O que surpreendeu você em {ref}?'**
  String planQ5(String ref);

  /// No description provided for @planQ6.
  ///
  /// In pt, this message translates to:
  /// **'Pelo que {ref} faz você agradecer?'**
  String planQ6(String ref);

  /// No description provided for @planQ7.
  ///
  /// In pt, this message translates to:
  /// **'Que pergunta você levaria ao grupo sobre {ref}?'**
  String planQ7(String ref);

  /// No description provided for @planQ8.
  ///
  /// In pt, this message translates to:
  /// **'Como {ref} aponta para Jesus?'**
  String planQ8(String ref);

  /// No description provided for @planQ9.
  ///
  /// In pt, this message translates to:
  /// **'O que você quer pedir a Deus depois de ler {ref}?'**
  String planQ9(String ref);

  /// No description provided for @planQuestionDayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta do dia {n}'**
  String planQuestionDayTitle(int n);

  /// No description provided for @planQuestionTodayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta de hoje'**
  String get planQuestionTodayTitle;

  /// Botão do card de hoje no plano: abre o próximo capítulo
  ///
  /// In pt, this message translates to:
  /// **'Ler {chapter}'**
  String planReadChapter(String chapter);

  /// No description provided for @planReadingDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia de leitura} other{{count} dias de leitura}}'**
  String planReadingDays(int count);

  /// No description provided for @planRemaining.
  ///
  /// In pt, this message translates to:
  /// **'Restante'**
  String get planRemaining;

  /// No description provided for @planReminderBody.
  ///
  /// In pt, this message translates to:
  /// **'Um aviso por dia, na hora que você escolher, até a leitura do dia.'**
  String get planReminderBody;

  /// No description provided for @planReminderHeader.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete diário'**
  String get planReminderHeader;

  /// No description provided for @planReminderHour.
  ///
  /// In pt, this message translates to:
  /// **'{hour}h'**
  String planReminderHour(String hour);

  /// No description provided for @planReminderOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado'**
  String get planReminderOff;

  /// No description provided for @planRestToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje é dia de descanso'**
  String get planRestToday;

  /// No description provided for @planReveal.
  ///
  /// In pt, this message translates to:
  /// **'Ver a revelação'**
  String get planReveal;

  /// No description provided for @planRevealConstantBody.
  ///
  /// In pt, this message translates to:
  /// **'Cumpriu mais dias na data certa.'**
  String get planRevealConstantBody;

  /// No description provided for @planRevealEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Propósito · {room}'**
  String planRevealEyebrow(String room);

  /// No description provided for @planRevealFaithfulBody.
  ///
  /// In pt, this message translates to:
  /// **'Cumpriram todos os dias. Cada um ganha o selo.'**
  String get planRevealFaithfulBody;

  /// No description provided for @planRevealFaithfulCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 pessoa cumpriu todos os dias do propósito.} other{{count} pessoas cumpriram todos os dias do propósito.}}'**
  String planRevealFaithfulCount(int count);

  /// No description provided for @planRevealFaithfulNone.
  ///
  /// In pt, this message translates to:
  /// **'Desta vez ninguém cumpriu todos os dias. O próximo propósito é uma nova chance.'**
  String get planRevealFaithfulNone;

  /// No description provided for @planRevealFaithfulTitle.
  ///
  /// In pt, this message translates to:
  /// **'Constantes no propósito'**
  String get planRevealFaithfulTitle;

  /// No description provided for @planRevealGroupLine.
  ///
  /// In pt, this message translates to:
  /// **'O grupo cumpriu {pct}% dos dias do propósito.'**
  String planRevealGroupLine(int pct);

  /// No description provided for @planRevealGroupPct.
  ///
  /// In pt, this message translates to:
  /// **'dos dias do propósito, o grupo cumpriu junto'**
  String get planRevealGroupPct;

  /// No description provided for @planRevealYourSeal.
  ///
  /// In pt, this message translates to:
  /// **'Você ganhou o selo Constante. Ele fica ao lado do seu nome no grupo.'**
  String get planRevealYourSeal;

  /// Person sheet: day label above one answer.
  ///
  /// In pt, this message translates to:
  /// **'Dia {n}'**
  String planSeatAnswerDay(int n);

  /// Person sheet: the person answered days the viewer hasn't answered yet.
  ///
  /// In pt, this message translates to:
  /// **'Responda os mesmos dias para ver o que {name} escreveu.'**
  String planSeatAnswersHidden(String name);

  /// Person sheet: section with this person's answers to the plan's daily questions.
  ///
  /// In pt, this message translates to:
  /// **'Respostas'**
  String get planSeatAnswersLabel;

  /// Person sheet stat label: days of the plan this person closed (value like 5/21).
  ///
  /// In pt, this message translates to:
  /// **'Dias do propósito'**
  String get planSeatDays;

  /// Person sheet: tapped 'I'm in' on the group's plan.
  ///
  /// In pt, this message translates to:
  /// **'Dentro'**
  String get planSeatIn;

  /// Person sheet stat label before the plan starts (value says if they're in).
  ///
  /// In pt, this message translates to:
  /// **'Propósito'**
  String get planSeatLabel;

  /// Person sheet: hasn't tapped 'I'm in' yet.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não'**
  String get planSeatNotIn;

  /// No description provided for @planSectionDeadline.
  ///
  /// In pt, this message translates to:
  /// **'Terminar em'**
  String get planSectionDeadline;

  /// No description provided for @planSectionOrder.
  ///
  /// In pt, this message translates to:
  /// **'Ordem'**
  String get planSectionOrder;

  /// No description provided for @planSectionTime.
  ///
  /// In pt, this message translates to:
  /// **'Tempo disponível'**
  String get planSectionTime;

  /// No description provided for @planSetupBody.
  ///
  /// In pt, this message translates to:
  /// **'Montamos a porção diária para caber nesse tempo — na ordem da Bíblia ou na ordem dos acontecimentos. Capítulos que você já leu são pulados.'**
  String get planSetupBody;

  /// No description provided for @planSetupQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Quanto tempo você tem por dia?'**
  String get planSetupQuestion;

  /// No description provided for @planSkippedChaptersToast.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 capítulo já lido foi pulado} other{{count} capítulos já lidos foram pulados}}'**
  String planSkippedChaptersToast(int count);

  /// No description provided for @planSourceChangedFollows.
  ///
  /// In pt, this message translates to:
  /// **'{name}: {now} dias. A duração e as perguntas seguem a escolha nova.'**
  String planSourceChangedFollows(String name, int now);

  /// No description provided for @planSourceChangedLonger.
  ///
  /// In pt, this message translates to:
  /// **'{name} é maior que a escolha anterior: {now} dias em vez de {before}. A duração e as perguntas seguem a escolha nova.'**
  String planSourceChangedLonger(String name, int now, int before);

  /// No description provided for @planSourceChangedSame.
  ///
  /// In pt, this message translates to:
  /// **'{name} tem a mesma duração da escolha anterior: {now} dias. As perguntas seguem a escolha nova.'**
  String planSourceChangedSame(String name, int now);

  /// No description provided for @planSourceChangedShorter.
  ///
  /// In pt, this message translates to:
  /// **'{name} é menor que a escolha anterior: {now} dias em vez de {before}. A duração e as perguntas seguem a escolha nova.'**
  String planSourceChangedShorter(String name, int now, int before);

  /// No description provided for @planSourceFromTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'O propósito já começou: a troca vale a partir de amanhã.'**
  String get planSourceFromTomorrow;

  /// No description provided for @planSourcePick.
  ///
  /// In pt, this message translates to:
  /// **'Escolher'**
  String get planSourcePick;

  /// No description provided for @planSourceQuestionBody.
  ///
  /// In pt, this message translates to:
  /// **'Todo dia o grupo responde uma pergunta, tirada da cena do dia ou, sem cena, do capítulo. Escolha para ver cada dia e trocar a que quiser.'**
  String get planSourceQuestionBody;

  /// No description provided for @planSourceQuestionNone.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a cena ou o capítulo: a pergunta sai deles.'**
  String get planSourceQuestionNone;

  /// Question of the day card body when the toggle is off.
  ///
  /// In pt, this message translates to:
  /// **'Desligada: o grupo faz a cena e lê o capítulo, sem pergunta para responder.'**
  String get planSourceQuestionOff;

  /// No description provided for @planSourceReading.
  ///
  /// In pt, this message translates to:
  /// **'Capítulo da Bíblia'**
  String get planSourceReading;

  /// No description provided for @planSourceReadingEmpty.
  ///
  /// In pt, this message translates to:
  /// **'O grupo ainda não tem leitura. Escolha um livro e o capítulo de partida.'**
  String get planSourceReadingEmpty;

  /// No description provided for @planSourceReadingFrom.
  ///
  /// In pt, this message translates to:
  /// **'{book}, a partir do capítulo {from}'**
  String planSourceReadingFrom(String book, int from);

  /// No description provided for @planSourceReadingScenes.
  ///
  /// In pt, this message translates to:
  /// **'Segue as cenas: cada dia traz o capítulo da passagem da cena do dia.'**
  String get planSourceReadingScenes;

  /// No description provided for @planSourceRemove.
  ///
  /// In pt, this message translates to:
  /// **'Tirar'**
  String get planSourceRemove;

  /// No description provided for @planSourceRestart.
  ///
  /// In pt, this message translates to:
  /// **'O propósito recomeça no dia 1, em {date}. Quem já entrou continua dentro.'**
  String planSourceRestart(String date);

  /// No description provided for @planSourceScene.
  ///
  /// In pt, this message translates to:
  /// **'Cena da trilha'**
  String get planSourceScene;

  /// No description provided for @planSourceSceneCount.
  ///
  /// In pt, this message translates to:
  /// **'Uma cena por dia: {scenes} de {days} dias têm cena.'**
  String planSourceSceneCount(int scenes, int days);

  /// No description provided for @planSourceSceneEmpty.
  ///
  /// In pt, this message translates to:
  /// **'O grupo ainda não tem cena marcada. Escolha a cena de partida da trilha.'**
  String get planSourceSceneEmpty;

  /// No description provided for @planSourceSceneFrom.
  ///
  /// In pt, this message translates to:
  /// **'{trail} · a partir de “{title}”'**
  String planSourceSceneFrom(String trail, String title);

  /// No description provided for @planSourceSeason.
  ///
  /// In pt, this message translates to:
  /// **'{name} · cada dia traz a cena do dia da estação, na mesma data.'**
  String planSourceSeason(String name);

  /// No description provided for @planStartAnother.
  ///
  /// In pt, this message translates to:
  /// **'Começar outro propósito'**
  String get planStartAnother;

  /// No description provided for @planStartCta.
  ///
  /// In pt, this message translates to:
  /// **'Começar plano · {duration}/dia'**
  String planStartCta(String duration);

  /// No description provided for @planStepRead.
  ///
  /// In pt, this message translates to:
  /// **'Leitura'**
  String get planStepRead;

  /// No description provided for @planStepScene.
  ///
  /// In pt, this message translates to:
  /// **'Cena'**
  String get planStepScene;

  /// No description provided for @planStreakDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Comece a sequência hoje} =1{1 dia seguido} other{{count} dias seguidos}}'**
  String planStreakDays(int count);

  /// No description provided for @planSuggestGeneral.
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get planSuggestGeneral;

  /// No description provided for @planSuggestLife.
  ///
  /// In pt, this message translates to:
  /// **'Para a vida'**
  String get planSuggestLife;

  /// No description provided for @planSuggestText.
  ///
  /// In pt, this message translates to:
  /// **'Sobre o texto'**
  String get planSuggestText;

  /// No description provided for @planSuggestTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sugestões'**
  String get planSuggestTitle;

  /// No description provided for @planSwitchBody.
  ///
  /// In pt, this message translates to:
  /// **'O plano atual será encerrado. Os capítulos já lidos continuam marcados na Bíblia.'**
  String get planSwitchBody;

  /// No description provided for @planSwitchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trocar de plano?'**
  String get planSwitchTitle;

  /// No description provided for @planThisWeek.
  ///
  /// In pt, this message translates to:
  /// **'Esta semana'**
  String get planThisWeek;

  /// No description provided for @planTimePerDay.
  ///
  /// In pt, this message translates to:
  /// **'Tempo por dia'**
  String get planTimePerDay;

  /// No description provided for @planTitle.
  ///
  /// In pt, this message translates to:
  /// **'Plano de leitura'**
  String get planTitle;

  /// No description provided for @planTodayDoneBody.
  ///
  /// In pt, this message translates to:
  /// **'Porção de hoje concluída. Volte amanhã — ou continue explorando a Bíblia livremente.'**
  String get planTodayDoneBody;

  /// No description provided for @planTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'amanhã'**
  String get planTomorrow;

  /// No description provided for @planWaitReveal.
  ///
  /// In pt, this message translates to:
  /// **'Quem conduz vai revelar como o grupo foi.'**
  String get planWaitReveal;

  /// No description provided for @planYouDid.
  ///
  /// In pt, this message translates to:
  /// **'Você cumpriu {done} de {total} dias'**
  String planYouDid(int done, int total);

  /// No description provided for @planYourTurn.
  ///
  /// In pt, this message translates to:
  /// **'Sua vez'**
  String get planYourTurn;

  /// No description provided for @planYourTurnHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque e escreva a sua.'**
  String get planYourTurnHint;

  /// No description provided for @plansChooseNext.
  ///
  /// In pt, this message translates to:
  /// **'Escolher o próximo plano'**
  String get plansChooseNext;

  /// No description provided for @plansContinueWithPlus.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com o Peregrino+'**
  String get plansContinueWithPlus;

  /// No description provided for @plansDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String plansDays(int count);

  /// No description provided for @plansFinishDaily.
  ///
  /// In pt, this message translates to:
  /// **'Lendo todo dia, termina em {date}'**
  String plansFinishDaily(String date);

  /// No description provided for @plansFinishPace.
  ///
  /// In pt, this message translates to:
  /// **'No seu ritmo ({days}x por semana), termina perto de {date}'**
  String plansFinishPace(String date, int days);

  /// Trecho em destaque dentro de plansTileFreeDetail
  ///
  /// In pt, this message translates to:
  /// **'{days} dias grátis'**
  String plansFreeDaysShort(int days);

  /// Uma linha sob o título do catálogo, para quem não tem Plus
  ///
  /// In pt, this message translates to:
  /// **'Guiados: 3 dias grátis, depois Peregrino+'**
  String get plansGuidedFreeShort;

  /// No description provided for @plansIntroBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o motivo abaixo. O plano vem pronto: um pouco por dia, do começo ao fim.'**
  String get plansIntroBody;

  /// No description provided for @plansIntroDays.
  ///
  /// In pt, this message translates to:
  /// **'De {min} a {max} dias'**
  String plansIntroDays(int min, int max);

  /// No description provided for @plansIntroTitle.
  ///
  /// In pt, this message translates to:
  /// **'Por que você quer ler?'**
  String get plansIntroTitle;

  /// No description provided for @plansInviteCta.
  ///
  /// In pt, this message translates to:
  /// **'Convidar para este plano'**
  String get plansInviteCta;

  /// No description provided for @plansInviteSubject.
  ///
  /// In pt, this message translates to:
  /// **'Lê comigo?'**
  String get plansInviteSubject;

  /// No description provided for @plansInviteText.
  ///
  /// In pt, this message translates to:
  /// **'Comecei «{plan}» no Stway, um pouco por dia. Lê comigo? Cada um no seu celular, e a gente conversa sobre o que leu: {link}'**
  String plansInviteText(String plan, String link);

  /// No description provided for @plansMapCaption.
  ///
  /// In pt, this message translates to:
  /// **'Cada capítulo lido no app, em plano ou não'**
  String get plansMapCaption;

  /// No description provided for @plansMapCount.
  ///
  /// In pt, this message translates to:
  /// **'{read} de {total} capítulos lidos'**
  String plansMapCount(int read, int total);

  /// No description provided for @plansMapEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Leia um capítulo e ele acende aqui.'**
  String get plansMapEmpty;

  /// No description provided for @plansMapTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua Bíblia'**
  String get plansMapTitle;

  /// No description provided for @plansMotiveCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 plano} other{{count} planos}}'**
  String plansMotiveCount(int count);

  /// No description provided for @plansMotivePlansLabel.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 plano para isso} other{{count} planos para isso}}'**
  String plansMotivePlansLabel(int count);

  /// No description provided for @plansNextMilestone.
  ///
  /// In pt, this message translates to:
  /// **'{left, plural, =1{Falta 1 capítulo para terminar {book}} other{Faltam {left} capítulos para terminar {book}}}'**
  String plansNextMilestone(int left, String book);

  /// No description provided for @plansOpenPlan.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o plano'**
  String get plansOpenPlan;

  /// No description provided for @plansOtherWhyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ler por outro porquê'**
  String get plansOtherWhyTitle;

  /// No description provided for @plansPercentDone.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% feito'**
  String plansPercentDone(int percent);

  /// No description provided for @plansPreviewFirstDays.
  ///
  /// In pt, this message translates to:
  /// **'Primeiros dias'**
  String get plansPreviewFirstDays;

  /// No description provided for @plansPreviewLengthTitle.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get plansPreviewLengthTitle;

  /// No description provided for @plansPreviewReplaces.
  ///
  /// In pt, this message translates to:
  /// **'Começar este plano encerra «{plan}». O que você já leu continua contando.'**
  String plansPreviewReplaces(String plan);

  /// No description provided for @plansPreviewRhythm.
  ///
  /// In pt, this message translates to:
  /// **'Ler {goal} dias por semana já é um bom ritmo. Sem atraso: o dia só avança quando você lê.'**
  String plansPreviewRhythm(int goal);

  /// Terceira ficha da prévia do plano, para quem já tem Plus
  ///
  /// In pt, this message translates to:
  /// **'{goal} dias por semana'**
  String plansPreviewRhythmDetail(int goal);

  /// No description provided for @plansPreviewRhythmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu ritmo'**
  String get plansPreviewRhythmTitle;

  /// Trecho em destaque dentro de plansIntroDays e plansTileMinutesDetail
  ///
  /// In pt, this message translates to:
  /// **'{min} a {max}'**
  String plansRangeShort(int min, int max);

  /// No description provided for @plansResumeCta.
  ///
  /// In pt, this message translates to:
  /// **'Retomar plano'**
  String get plansResumeCta;

  /// No description provided for @plansShareAchievement.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get plansShareAchievement;

  /// No description provided for @plansShareCardBibleTitle.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% da Bíblia lida'**
  String plansShareCardBibleTitle(int percent);

  /// No description provided for @plansShareCardEyebrowBible.
  ///
  /// In pt, this message translates to:
  /// **'Minha Bíblia'**
  String get plansShareCardEyebrowBible;

  /// No description provided for @plansShareCardEyebrowPlan.
  ///
  /// In pt, this message translates to:
  /// **'Meu plano de leitura'**
  String get plansShareCardEyebrowPlan;

  /// No description provided for @plansShareCardMapLine.
  ///
  /// In pt, this message translates to:
  /// **'{read} de {total} capítulos'**
  String plansShareCardMapLine(int read, int total);

  /// No description provided for @plansShareCardWhy.
  ///
  /// In pt, this message translates to:
  /// **'Por quê: {why}'**
  String plansShareCardWhy(String why);

  /// No description provided for @plansShareCta.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar meu progresso'**
  String get plansShareCta;

  /// No description provided for @plansShareTextBible.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Já li 1 capítulo da Bíblia no Stway.} other{Já li {count} capítulos da Bíblia no Stway.}}'**
  String plansShareTextBible(int count);

  /// No description provided for @plansShareTextPlan.
  ///
  /// In pt, this message translates to:
  /// **'Estou lendo «{plan}» no Stway.'**
  String plansShareTextPlan(String plan);

  /// No description provided for @plansStartCta.
  ///
  /// In pt, this message translates to:
  /// **'Começar plano'**
  String get plansStartCta;

  /// No description provided for @plansStatusActive.
  ///
  /// In pt, this message translates to:
  /// **'Em andamento'**
  String get plansStatusActive;

  /// No description provided for @plansStatusDone.
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get plansStatusDone;

  /// No description provided for @plansStatusResume.
  ///
  /// In pt, this message translates to:
  /// **'Retomar no dia {day}'**
  String plansStatusResume(int day);

  /// No description provided for @plansTileEndTitle.
  ///
  /// In pt, this message translates to:
  /// **'Com fim'**
  String get plansTileEndTitle;

  /// Selo no plano da Bíblia inteira, para quem não tem Plus
  ///
  /// In pt, this message translates to:
  /// **'Grátis'**
  String get plansTileFreeBadge;

  /// No description provided for @plansTileFreeDetail.
  ///
  /// In pt, this message translates to:
  /// **'{days} dias grátis em cada plano guiado'**
  String plansTileFreeDetail(int days);

  /// No description provided for @plansTileFreeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Para provar'**
  String get plansTileFreeTitle;

  /// No description provided for @plansTileMinutesDetail.
  ///
  /// In pt, this message translates to:
  /// **'{min} a {max} min de leitura'**
  String plansTileMinutesDetail(int min, int max);

  /// No description provided for @plansTileMinutesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Por dia'**
  String get plansTileMinutesTitle;

  /// Selo no plano guiado, para quem não tem Plus (os 3 primeiros dias são grátis)
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+'**
  String get plansTilePlusBadge;

  /// No description provided for @plansTileWhyDetail.
  ///
  /// In pt, this message translates to:
  /// **'No topo da leitura, todo dia'**
  String get plansTileWhyDetail;

  /// No description provided for @plansTileWhyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu porquê'**
  String get plansTileWhyTitle;

  /// No description provided for @plansTogetherBody.
  ///
  /// In pt, this message translates to:
  /// **'Quem lê com alguém volta mais. Chame uma pessoa para o mesmo plano: cada um no seu celular, e vocês conversam sobre o que leram.'**
  String get plansTogetherBody;

  /// No description provided for @plansTogetherBodyNoPlan.
  ///
  /// In pt, this message translates to:
  /// **'Mostre quanto da Bíblia você já leu e chame alguém para ler também.'**
  String get plansTogetherBodyNoPlan;

  /// No description provided for @plansTogetherTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ler junto'**
  String get plansTogetherTitle;

  /// No description provided for @plansWholeBibleMeta.
  ///
  /// In pt, this message translates to:
  /// **'Você escolhe os minutos por dia'**
  String get plansWholeBibleMeta;

  /// No description provided for @plansWholeBibleSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Canônica ou cronológica, no tempo que você tem'**
  String get plansWholeBibleSubtitle;

  /// No description provided for @plansWholeBibleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bíblia inteira'**
  String get plansWholeBibleTitle;

  /// No description provided for @plansWhyAskBody.
  ///
  /// In pt, this message translates to:
  /// **'Um porquê ajuda a voltar nos dias difíceis.'**
  String get plansWhyAskBody;

  /// No description provided for @plansWhyAskTitle.
  ///
  /// In pt, this message translates to:
  /// **'Por que você quer ler?'**
  String get plansWhyAskTitle;

  /// No description provided for @plansWhyEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Seu porquê'**
  String get plansWhyEyebrow;

  /// No description provided for @plansWhyOwnHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: quero ler com minha filha'**
  String get plansWhyOwnHint;

  /// No description provided for @plansWhyOwnLabel.
  ///
  /// In pt, this message translates to:
  /// **'Com suas palavras (opcional)'**
  String get plansWhyOwnLabel;

  /// No description provided for @plansWhySave.
  ///
  /// In pt, this message translates to:
  /// **'Guardar'**
  String get plansWhySave;

  /// No description provided for @plansWhySheetBody.
  ///
  /// In pt, this message translates to:
  /// **'Ele fica no topo do plano, todo dia.'**
  String get plansWhySheetBody;

  /// No description provided for @plansWhySheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu porquê'**
  String get plansWhySheetTitle;

  /// No description provided for @plusBillingHomeAction.
  ///
  /// In pt, this message translates to:
  /// **'Ver meu plano'**
  String get plusBillingHomeAction;

  /// No description provided for @plusBillingHomeBody.
  ///
  /// In pt, this message translates to:
  /// **'A loja não conseguiu cobrar. Atualize o pagamento para não perder o acesso quando o plano vencer.'**
  String get plusBillingHomeBody;

  /// No description provided for @plusBillingHomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Problema no pagamento do Peregrino+'**
  String get plusBillingHomeTitle;

  /// No description provided for @plusCodeAlready.
  ///
  /// In pt, this message translates to:
  /// **'Você já ganhou nesta ação.'**
  String get plusCodeAlready;

  /// No description provided for @plusCodeCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Este código não vale mais.'**
  String get plusCodeCancelled;

  /// No description provided for @plusCodeCta.
  ///
  /// In pt, this message translates to:
  /// **'Usar código'**
  String get plusCodeCta;

  /// No description provided for @plusCodeDoneBody.
  ///
  /// In pt, this message translates to:
  /// **'É um presente: não pede cartão e não renova sozinho.'**
  String get plusCodeDoneBody;

  /// No description provided for @plusCodeDoneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+ liberado'**
  String get plusCodeDoneTitle;

  /// No description provided for @plusCodeDoneTitleUntil.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+ liberado até {date}'**
  String plusCodeDoneTitleUntil(String date);

  /// No description provided for @plusCodeExpired.
  ///
  /// In pt, this message translates to:
  /// **'Este código venceu.'**
  String get plusCodeExpired;

  /// No description provided for @plusCodeExpiredOn.
  ///
  /// In pt, this message translates to:
  /// **'Este código venceu em {date}.'**
  String plusCodeExpiredOn(String date);

  /// No description provided for @plusCodeFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível liberar agora. Tente de novo com o mesmo código.'**
  String get plusCodeFailed;

  /// No description provided for @plusCodeHasPlus.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem o Peregrino+. O código continua valendo para outra pessoa.'**
  String get plusCodeHasPlus;

  /// No description provided for @plusCodeInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Código não encontrado. Confira as letras.'**
  String get plusCodeInvalid;

  /// No description provided for @plusCodeNeedsAccount.
  ///
  /// In pt, this message translates to:
  /// **'Entre na sua conta para usar o código.'**
  String get plusCodeNeedsAccount;

  /// No description provided for @plusCodeProfileCaption.
  ///
  /// In pt, this message translates to:
  /// **'Passe de trilha ou Peregrino+'**
  String get plusCodeProfileCaption;

  /// No description provided for @plusCodeSheetSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Cole a mensagem que você recebeu ou digite o código.'**
  String get plusCodeSheetSubtitle;

  /// No description provided for @plusCodeTooMany.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas. Espere uma hora e tente de novo.'**
  String get plusCodeTooMany;

  /// No description provided for @plusCodeUsed.
  ///
  /// In pt, this message translates to:
  /// **'Este código já foi usado.'**
  String get plusCodeUsed;

  /// No description provided for @plusEndedHomeBody.
  ///
  /// In pt, this message translates to:
  /// **'Suas revisões, planos guiados, o Panorama e as trilhas da estação estão esperando. A Bíblia inteira, capítulo a capítulo, continua grátis, como sempre.'**
  String get plusEndedHomeBody;

  /// No description provided for @plusEndedHomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu Peregrino+ acabou'**
  String get plusEndedHomeTitle;

  /// No description provided for @plusGraceHomeBody.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda tem alguns dias de acesso enquanto a loja confirma. Abra para conferir seu plano.'**
  String get plusGraceHomeBody;

  /// No description provided for @plusGraceHomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu Peregrino+ venceu há pouco'**
  String get plusGraceHomeTitle;

  /// No description provided for @plusLockedSheetBody.
  ///
  /// In pt, this message translates to:
  /// **'Esta trilha faz parte do Peregrino+. A Bíblia inteira, capítulo a capítulo, e as portas de entrada continuam grátis — uma trilha por vez.'**
  String get plusLockedSheetBody;

  /// No description provided for @plusLockedSheetCta.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer o Peregrino+'**
  String get plusLockedSheetCta;

  /// No description provided for @plusNoticeContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com o Peregrino+'**
  String get plusNoticeContinue;

  /// No description provided for @plusNoticeEndedBody.
  ///
  /// In pt, this message translates to:
  /// **'O lançamento terminou em {date}. Obrigado por caminhar com a gente desde o começo.'**
  String plusNoticeEndedBody(String date);

  /// No description provided for @plusNoticeEndedTitle.
  ///
  /// In pt, this message translates to:
  /// **'O Peregrino+ grátis acabou'**
  String get plusNoticeEndedTitle;

  /// No description provided for @plusNoticeEndingBody.
  ///
  /// In pt, this message translates to:
  /// **'Ele vai até {date}. Depois, você escolhe se quer continuar.'**
  String plusNoticeEndingBody(String date);

  /// No description provided for @plusNoticeEndingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu Peregrino+ grátis está acabando'**
  String get plusNoticeEndingTitle;

  /// No description provided for @plusNoticeFreeBible.
  ///
  /// In pt, this message translates to:
  /// **'A Bíblia, livro a livro'**
  String get plusNoticeFreeBible;

  /// No description provided for @plusNoticeFreeHeader.
  ///
  /// In pt, this message translates to:
  /// **'Continua grátis, sempre'**
  String get plusNoticeFreeHeader;

  /// No description provided for @plusNoticeFreeLearning.
  ///
  /// In pt, this message translates to:
  /// **'Revisão da semana, erros explicados e a evolução da sua leitura'**
  String get plusNoticeFreeLearning;

  /// No description provided for @plusNoticeFreeScenes.
  ///
  /// In pt, this message translates to:
  /// **'Uma trilha por vez, nos 3 modos — e as portas de entrada'**
  String get plusNoticeFreeScenes;

  /// No description provided for @plusNoticeFreeSocial.
  ///
  /// In pt, this message translates to:
  /// **'Caravana e companhia'**
  String get plusNoticeFreeSocial;

  /// No description provided for @plusNoticeFreeSocialCaravan.
  ///
  /// In pt, this message translates to:
  /// **'Caravana'**
  String get plusNoticeFreeSocialCaravan;

  /// No description provided for @plusNoticeFreeStreak.
  ///
  /// In pt, this message translates to:
  /// **'Sua sequência diária e os lembretes'**
  String get plusNoticeFreeStreak;

  /// No description provided for @plusNoticeLockedHeader.
  ///
  /// In pt, this message translates to:
  /// **'Só no Peregrino+'**
  String get plusNoticeLockedHeader;

  /// No description provided for @plusNoticeLockedHeaderSoon.
  ///
  /// In pt, this message translates to:
  /// **'A partir de {date}, só no Peregrino+'**
  String plusNoticeLockedHeaderSoon(String date);

  /// No description provided for @plusOfferDaysLeft.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 dia} other{Faltam {count} dias}}'**
  String plusOfferDaysLeft(int count);

  /// No description provided for @plusOfferFromPrice.
  ///
  /// In pt, this message translates to:
  /// **'Depois, a partir de {price}/mês. Cancele quando quiser.'**
  String plusOfferFromPrice(String price);

  /// No description provided for @plusOfferScenesBody.
  ///
  /// In pt, this message translates to:
  /// **'Você está criando um hábito. O Peregrino+ ajuda a não parar e mantém o Stway grátis para quem não pode pagar.'**
  String get plusOfferScenesBody;

  /// No description provided for @plusOfferScenesTitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena concluída} other{{count} cenas concluídas}}'**
  String plusOfferScenesTitle(int count);

  /// No description provided for @plusOfferTryFree.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Testar 1 dia grátis} other{Testar {count} dias grátis}}'**
  String plusOfferTryFree(int count);

  /// No description provided for @plusOfferWinbackBody.
  ///
  /// In pt, this message translates to:
  /// **'Seu Peregrino+ acabou, mas suas revisões, planos e as trilhas da estação continuam aqui. Voltar é um toque — e mantém o Stway grátis para quem não pode pagar.'**
  String get plusOfferWinbackBody;

  /// No description provided for @plusOfferWinbackTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu Peregrino+ sente sua falta'**
  String get plusOfferWinbackTitle;

  /// No description provided for @plusPerksHeader.
  ///
  /// In pt, this message translates to:
  /// **'Com o Peregrino+'**
  String get plusPerksHeader;

  /// No description provided for @plusPerksMore.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{E mais 1 benefício} other{E mais {count} benefícios}}'**
  String plusPerksMore(int count);

  /// No description provided for @portraitAvatar.
  ///
  /// In pt, this message translates to:
  /// **'Avatar'**
  String get portraitAvatar;

  /// No description provided for @portraitAvatarHint.
  ///
  /// In pt, this message translates to:
  /// **'Um peregrino ilustrado'**
  String get portraitAvatarHint;

  /// No description provided for @portraitEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Retrato'**
  String get portraitEyebrow;

  /// No description provided for @portraitLetter.
  ///
  /// In pt, this message translates to:
  /// **'Letra'**
  String get portraitLetter;

  /// No description provided for @portraitLetterHint.
  ///
  /// In pt, this message translates to:
  /// **'As iniciais do nome'**
  String get portraitLetterHint;

  /// No description provided for @portraitNoPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Sem foto nesta conta'**
  String get portraitNoPhoto;

  /// No description provided for @portraitPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get portraitPhoto;

  /// No description provided for @portraitPhotoHint.
  ///
  /// In pt, this message translates to:
  /// **'A foto da sua conta'**
  String get portraitPhotoHint;

  /// No description provided for @portraitTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como você aparece no perfil'**
  String get portraitTitle;

  /// Rótulo acima do título da cena na revelação do postal (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Novo postal'**
  String get postcardEyebrow;

  /// Botão no postal aberto pelo álbum
  ///
  /// In pt, this message translates to:
  /// **'Refazer a cena'**
  String get postcardRedo;

  /// Botão que revela a pintura da cena no fim da cena
  ///
  /// In pt, this message translates to:
  /// **'Revelar o postal'**
  String get postcardReveal;

  /// Linha na placa Hoje quando a cena rende postal novo (carimbo)
  ///
  /// In pt, this message translates to:
  /// **'Novo postal guardado'**
  String get postcardSavedNew;

  /// Card de compartilhar do postal (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Postal {index} de {total} · {trail}'**
  String postcardShareChip(int index, int total, String trail);

  /// Card de compartilhar do postal (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'De: {name}'**
  String postcardShareFrom(String name);

  /// Card de compartilhar do postal (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Imagem'**
  String get postcardShareImage;

  /// Card de compartilhar do postal (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Preparando o vídeo…'**
  String get postcardShareRendering;

  /// Card de compartilhar do postal (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Como quer enviar o postal?'**
  String get postcardShareSheetTitle;

  /// Card de compartilhar do postal (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Um postal da minha caminhada'**
  String get postcardShareTagline;

  /// Texto que acompanha a imagem do postal compartilhado
  ///
  /// In pt, this message translates to:
  /// **'{insight}\n{ref}\n\nUm postal da minha caminhada no Stway.'**
  String postcardShareText(String insight, String ref);

  /// Card de compartilhar do postal (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Para: você'**
  String get postcardShareTo;

  /// Card de compartilhar do postal (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Postal animado'**
  String get postcardShareVideo;

  /// Card de compartilhar do postal (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar o vídeo. Enviei a imagem.'**
  String get postcardShareVideoFailed;

  /// Card de compartilhar do postal (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+'**
  String get postcardShareVideoPlus;

  /// Dica sob o postal ainda velado
  ///
  /// In pt, this message translates to:
  /// **'Toque no postal para revelar'**
  String get postcardTapHint;

  /// Rótulo do postal aberto pelo selinho no versículo da Bíblia
  ///
  /// In pt, this message translates to:
  /// **'Você esteve aqui'**
  String get postcardYouWereHere;

  /// Postais revelados na trilha
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total}'**
  String postcardsCount(int done, int total);

  /// Álbum vazio, texto
  ///
  /// In pt, this message translates to:
  /// **'Conclua uma cena para revelar o primeiro.'**
  String get postcardsEmptyBody;

  /// Álbum vazio
  ///
  /// In pt, this message translates to:
  /// **'Seus postais ficam aqui'**
  String get postcardsEmptyTitle;

  /// Aba do Cofre com o álbum de postais (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Postais'**
  String get postcardsTitle;

  /// No description provided for @practiceEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'Continue as cenas. Quando errar, a pergunta volta aqui.'**
  String get practiceEmptyBody;

  /// No description provided for @practiceEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum erro guardado ainda'**
  String get practiceEmptyTitle;

  /// No description provided for @practiceIntro.
  ///
  /// In pt, this message translates to:
  /// **'Volte às perguntas em que você errou. Cada acerto limpa a pergunta da fila.'**
  String get practiceIntro;

  /// No description provided for @practiceSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Reforce as passagens'**
  String get practiceSubtitle;

  /// No description provided for @practiceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Revisar erros'**
  String get practiceTitle;

  /// No description provided for @profileAccuracyBody.
  ///
  /// In pt, this message translates to:
  /// **'Respostas certas de primeira, por modo e por gesto.'**
  String get profileAccuracyBody;

  /// No description provided for @profileAccuracyEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Responda algumas cenas para ver aqui seu acerto por modo e por gesto.'**
  String get profileAccuracyEmpty;

  /// No description provided for @profileAccuracyFewGestures.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Com 1 resposta em pelo menos dois gestos, aparecem o ponto forte e o que reforçar.} other{Com {count} respostas em pelo menos dois gestos, aparecem o ponto forte e o que reforçar.}}'**
  String profileAccuracyFewGestures(int count);

  /// No description provided for @profileAccuracyLine.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% · {correct} de {total}'**
  String profileAccuracyLine(int percent, int correct, int total);

  /// No description provided for @profileAccuracyNoAnswers.
  ///
  /// In pt, this message translates to:
  /// **'Sem respostas ainda'**
  String get profileAccuracyNoAnswers;

  /// No description provided for @profileAccuracyStrongest.
  ///
  /// In pt, this message translates to:
  /// **'Ponto forte'**
  String get profileAccuracyStrongest;

  /// No description provided for @profileAccuracyToStrengthen.
  ///
  /// In pt, this message translates to:
  /// **'A reforçar'**
  String get profileAccuracyToStrengthen;

  /// No description provided for @profileBestStreak.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Melhor sequência: 1 dia} other{Melhor sequência: {count} dias}}'**
  String profileBestStreak(int count);

  /// Selo do livro concluído
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{livro concluído} other{livros concluídos}}'**
  String profileBooksFinished(int count);

  /// No description provided for @profileCoverBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a pintura de uma cena que você já fez. Quem abrir seu perfil vê esta capa.'**
  String get profileCoverBody;

  /// No description provided for @profileCoverChange.
  ///
  /// In pt, this message translates to:
  /// **'Trocar capa'**
  String get profileCoverChange;

  /// No description provided for @profileCoverEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Faça sua primeira cena para ganhar uma pintura de capa.'**
  String get profileCoverEmpty;

  /// No description provided for @profileCoverLatest.
  ///
  /// In pt, this message translates to:
  /// **'Mais recente'**
  String get profileCoverLatest;

  /// No description provided for @profileCoverTitle.
  ///
  /// In pt, this message translates to:
  /// **'Capa do perfil'**
  String get profileCoverTitle;

  /// No description provided for @profileDaysOnTop.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia no topo} other{{count} dias no topo}}'**
  String profileDaysOnTop(int count);

  /// No description provided for @profileDaysPerWeek.
  ///
  /// In pt, this message translates to:
  /// **'dias por semana'**
  String get profileDaysPerWeek;

  /// No description provided for @profileGroupSealsBody.
  ///
  /// In pt, this message translates to:
  /// **'Ganhos nos fechamentos do seu grupo, nas semanas em que você fez tudo o que o líder marcou.'**
  String get profileGroupSealsBody;

  /// No description provided for @profileGrowthSteady.
  ///
  /// In pt, this message translates to:
  /// **'Sua leitura está firme: {pct}% de acerto em {mode}.'**
  String profileGrowthSteady(String mode, int pct);

  /// No description provided for @profileGrowthUp.
  ///
  /// In pt, this message translates to:
  /// **'Sua leitura cresceu: em {mode}, você acertava {from}% e agora acerta {to}%.'**
  String profileGrowthUp(String mode, int from, int to);

  /// No description provided for @profileGrowthWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Continue caminhando: em algumas semanas, aqui aparece como a sua leitura cresceu.'**
  String get profileGrowthWaiting;

  /// No description provided for @profileInTheWord.
  ///
  /// In pt, this message translates to:
  /// **'Na Palavra'**
  String get profileInTheWord;

  /// No description provided for @profileInTheWordWhisper.
  ///
  /// In pt, this message translates to:
  /// **'Versos que você guarda, anota e os que já saíram daqui.'**
  String get profileInTheWordWhisper;

  /// No description provided for @profileLampHelp.
  ///
  /// In pt, this message translates to:
  /// **'Cada lamparina é uma semana: o azeite sobe a cada dia caminhado e a chama cresce.'**
  String get profileLampHelp;

  /// No description provided for @profileLastThreeMonths.
  ///
  /// In pt, this message translates to:
  /// **'Últimos 3 meses'**
  String get profileLastThreeMonths;

  /// No description provided for @profileMonthRank.
  ///
  /// In pt, this message translates to:
  /// **'{rank}º no ranking do mês'**
  String profileMonthRank(int rank);

  /// No description provided for @profileMonthWalked.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum dia no mês} =1{1 dia no mês} other{{count} dias no mês}}'**
  String profileMonthWalked(int count);

  /// No description provided for @profileNearAlbum.
  ///
  /// In pt, this message translates to:
  /// **'Álbum {trail}'**
  String profileNearAlbum(String trail);

  /// No description provided for @profileNearAlbumLine.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} postais · {left, plural, =1{falta 1} other{faltam {left}}}'**
  String profileNearAlbumLine(int done, int total, int left);

  /// No description provided for @profileNearSeal.
  ///
  /// In pt, this message translates to:
  /// **'Selo de {name}'**
  String profileNearSeal(String name);

  /// No description provided for @profileNearSealLine.
  ///
  /// In pt, this message translates to:
  /// **'Na próxima cena de {trail}'**
  String profileNearSealLine(String trail);

  /// No description provided for @profileNearTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quase lá'**
  String get profileNearTitle;

  /// No description provided for @profileNotes.
  ///
  /// In pt, this message translates to:
  /// **'Anotações'**
  String get profileNotes;

  /// No description provided for @profileNotesAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get profileNotesAll;

  /// No description provided for @profileNumbersPrivacyLabel.
  ///
  /// In pt, this message translates to:
  /// **'Seu placar (posição, dias no topo e acerto)'**
  String get profileNumbersPrivacyLabel;

  /// No description provided for @profileOfSevenDays.
  ///
  /// In pt, this message translates to:
  /// **'{count} de 7 dias'**
  String profileOfSevenDays(int count);

  /// No description provided for @profileOpenBible.
  ///
  /// In pt, this message translates to:
  /// **'Abrir a Bíblia'**
  String get profileOpenBible;

  /// No description provided for @profileOpenRef.
  ///
  /// In pt, this message translates to:
  /// **'Abrir {ref}'**
  String profileOpenRef(String ref);

  /// No description provided for @profilePlusGestureNudge.
  ///
  /// In pt, this message translates to:
  /// **'Ponto forte, o que reforçar e o treino na medida são do Peregrino+.'**
  String get profilePlusGestureNudge;

  /// No description provided for @profilePlusGestureNudgeCta.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer'**
  String get profilePlusGestureNudgeCta;

  /// No description provided for @profilePrivacyHiddenSemantics.
  ///
  /// In pt, this message translates to:
  /// **'{label} oculto da caravana'**
  String profilePrivacyHiddenSemantics(String label);

  /// No description provided for @profilePrivacyHiddenToast.
  ///
  /// In pt, this message translates to:
  /// **'{label} fica só com você.'**
  String profilePrivacyHiddenToast(String label);

  /// No description provided for @profilePrivacyShownSemantics.
  ///
  /// In pt, this message translates to:
  /// **'{label} visível para a caravana'**
  String profilePrivacyShownSemantics(String label);

  /// No description provided for @profilePrivacyShownToast.
  ///
  /// In pt, this message translates to:
  /// **'{label} aparece no seu perfil na caravana.'**
  String profilePrivacyShownToast(String label);

  /// No description provided for @profileSavedVerses.
  ///
  /// In pt, this message translates to:
  /// **'Guardados'**
  String get profileSavedVerses;

  /// No description provided for @profileSavedVersesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Na leitura, toque num versículo e escolha Guardar para voltar a ele depois.'**
  String get profileSavedVersesEmpty;

  /// No description provided for @profileSectionAccuracy.
  ///
  /// In pt, this message translates to:
  /// **'Taxa de acertos'**
  String get profileSectionAccuracy;

  /// No description provided for @profileSectionAccuracyHint.
  ///
  /// In pt, this message translates to:
  /// **'Percentual de acertos nas cenas'**
  String get profileSectionAccuracyHint;

  /// No description provided for @profileSectionBibleHint.
  ///
  /// In pt, this message translates to:
  /// **'Livros e capítulos lidos'**
  String get profileSectionBibleHint;

  /// No description provided for @profileSectionDaysOnTop.
  ///
  /// In pt, this message translates to:
  /// **'Dias no topo'**
  String get profileSectionDaysOnTop;

  /// No description provided for @profileSectionDaysOnTopHint.
  ///
  /// In pt, this message translates to:
  /// **'Quantos dias ficou em 1º no ranking geral'**
  String get profileSectionDaysOnTopHint;

  /// No description provided for @profileSectionGroupSeals.
  ///
  /// In pt, this message translates to:
  /// **'Selos de grupo'**
  String get profileSectionGroupSeals;

  /// No description provided for @profileSectionGroupSealsHint.
  ///
  /// In pt, this message translates to:
  /// **'Selos \"Constante na semana\" dos grupos'**
  String get profileSectionGroupSealsHint;

  /// No description provided for @profileSectionLastScene.
  ///
  /// In pt, this message translates to:
  /// **'Última cena'**
  String get profileSectionLastScene;

  /// No description provided for @profileSectionLastSceneHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome da última cena concluída'**
  String get profileSectionLastSceneHint;

  /// No description provided for @profileSectionMedals.
  ///
  /// In pt, this message translates to:
  /// **'Medalhas'**
  String get profileSectionMedals;

  /// No description provided for @profileSectionMedalsHint.
  ///
  /// In pt, this message translates to:
  /// **'Medalhas da jornada'**
  String get profileSectionMedalsHint;

  /// No description provided for @profileSectionPresence.
  ///
  /// In pt, this message translates to:
  /// **'Presença'**
  String get profileSectionPresence;

  /// No description provided for @profileSectionPresenceHint.
  ///
  /// In pt, this message translates to:
  /// **'Semana, sequência e marcos, de Semente a Fruto'**
  String get profileSectionPresenceHint;

  /// No description provided for @profileSectionRanking.
  ///
  /// In pt, this message translates to:
  /// **'Ranking e passos'**
  String get profileSectionRanking;

  /// No description provided for @profileSectionRankingHint.
  ///
  /// In pt, this message translates to:
  /// **'Posição e passos totais'**
  String get profileSectionRankingHint;

  /// No description provided for @profileSectionStudyHint.
  ///
  /// In pt, this message translates to:
  /// **'Acerto por profundidade, semanas e gestos'**
  String get profileSectionStudyHint;

  /// No description provided for @profileSectionTrailsHint.
  ///
  /// In pt, this message translates to:
  /// **'Progresso nas trilhas e selos adquiridos'**
  String get profileSectionTrailsHint;

  /// No description provided for @profileSectionWordHint.
  ///
  /// In pt, this message translates to:
  /// **'Quantos favoritos e anotações (o texto fica só com você)'**
  String get profileSectionWordHint;

  /// No description provided for @profileSharedVerses.
  ///
  /// In pt, this message translates to:
  /// **'Enviados'**
  String get profileSharedVerses;

  /// No description provided for @profileSharedVersesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Versículos que você compartilhar aparecem aqui — só a referência.'**
  String get profileSharedVersesEmpty;

  /// No description provided for @profileSince.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino desde {month} de {year}'**
  String profileSince(String month, int year);

  /// No description provided for @profileStatStreak.
  ///
  /// In pt, this message translates to:
  /// **'Dias seguidos'**
  String get profileStatStreak;

  /// No description provided for @profileStreakGoalDone.
  ///
  /// In pt, this message translates to:
  /// **'Compromisso de {goal} dias cumprido. Siga firme.'**
  String profileStreakGoalDone(int goal);

  /// No description provided for @profileStreakOf.
  ///
  /// In pt, this message translates to:
  /// **'Sequência de {streak} de {goal} dias'**
  String profileStreakOf(int streak, int goal);

  /// No description provided for @profileStreakOfGoal.
  ///
  /// In pt, this message translates to:
  /// **'de {goal}'**
  String profileStreakOfGoal(int goal);

  /// No description provided for @profileStreakRemaining.
  ///
  /// In pt, this message translates to:
  /// **'{left, plural, =1{Falta 1 dia para cumprir o compromisso de {goal} dias.} other{Faltam {left} dias para cumprir o compromisso de {goal} dias.}}'**
  String profileStreakRemaining(int left, int goal);

  /// No description provided for @profileStreakStart.
  ///
  /// In pt, this message translates to:
  /// **'Uma cena hoje acende o primeiro dia.'**
  String get profileStreakStart;

  /// No description provided for @profileStudyErrors.
  ///
  /// In pt, this message translates to:
  /// **'Ver erros ({count})'**
  String profileStudyErrors(int count);

  /// No description provided for @profileStudyErrorsNone.
  ///
  /// In pt, this message translates to:
  /// **'Erros explicados'**
  String get profileStudyErrorsNone;

  /// No description provided for @profileStudyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Meu caminho'**
  String get profileStudyTitle;

  /// No description provided for @profileThisWeek.
  ///
  /// In pt, this message translates to:
  /// **'Esta semana'**
  String get profileThisWeek;

  /// No description provided for @profileThisWeekSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Esta semana: {count} de 7 dias caminhados'**
  String profileThisWeekSemantics(int count);

  /// No description provided for @profileTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// No description provided for @profileTitlesHeading.
  ///
  /// In pt, this message translates to:
  /// **'Títulos da Caravana'**
  String get profileTitlesHeading;

  /// No description provided for @profileTodayLower.
  ///
  /// In pt, this message translates to:
  /// **'hoje'**
  String get profileTodayLower;

  /// No description provided for @profileWeekHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico das semanas'**
  String get profileWeekHistory;

  /// No description provided for @profileWeeksWalkedSemantics.
  ///
  /// In pt, this message translates to:
  /// **'{walked} dias caminhados nas últimas {weeks} semanas'**
  String profileWeeksWalkedSemantics(int walked, int weeks);

  /// No description provided for @profileWordFavorites.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 favorito} other{{count} favoritos}}'**
  String profileWordFavorites(int count);

  /// No description provided for @profileWordNotes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 anotação} other{{count} anotações}}'**
  String profileWordNotes(int count);

  /// No description provided for @profileWordShared.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 compartilhado} other{{count} compartilhados}}'**
  String profileWordShared(int count);

  /// No description provided for @profileYourJourney.
  ///
  /// In pt, this message translates to:
  /// **'Sua jornada'**
  String get profileYourJourney;

  /// No description provided for @promiseTrail01Intro.
  ///
  /// In pt, this message translates to:
  /// **'Tudo começa com uma promessa: terra, descendência e bênção para todas as famílias da terra. Siga esse fio de Abraão até Cristo.'**
  String get promiseTrail01Intro;

  /// No description provided for @promiseTrail01Note.
  ///
  /// In pt, this message translates to:
  /// **'Deus promete a um homem sem filhos que, por meio dele, todas as famílias da terra serão abençoadas.'**
  String get promiseTrail01Note;

  /// No description provided for @promiseTrail01Title.
  ///
  /// In pt, this message translates to:
  /// **'Em ti, todas as famílias'**
  String get promiseTrail01Title;

  /// No description provided for @promiseTrail02Intro.
  ///
  /// In pt, this message translates to:
  /// **'Abrão ainda não tem filho. Deus o leva para fora e manda olhar o céu.'**
  String get promiseTrail02Intro;

  /// No description provided for @promiseTrail02Note.
  ///
  /// In pt, this message translates to:
  /// **'Abrão creu, e isso lhe foi contado como justiça. Paulo vai voltar a este versículo.'**
  String get promiseTrail02Note;

  /// No description provided for @promiseTrail02Title.
  ///
  /// In pt, this message translates to:
  /// **'Conte as estrelas'**
  String get promiseTrail02Title;

  /// No description provided for @promiseTrail03Intro.
  ///
  /// In pt, this message translates to:
  /// **'O filho da promessa sobe o monte. A promessa parece em risco.'**
  String get promiseTrail03Intro;

  /// No description provided for @promiseTrail03Note.
  ///
  /// In pt, this message translates to:
  /// **'No Moriá, Deus provê o cordeiro no lugar do filho, e confirma a promessa com juramento.'**
  String get promiseTrail03Note;

  /// No description provided for @promiseTrail03Title.
  ///
  /// In pt, this message translates to:
  /// **'O Senhor proverá'**
  String get promiseTrail03Title;

  /// No description provided for @promiseTrail04Intro.
  ///
  /// In pt, this message translates to:
  /// **'Séculos depois, a família de Abraão é um povo escravo no Egito. Parece que a promessa morreu. Deus não esqueceu.'**
  String get promiseTrail04Intro;

  /// No description provided for @promiseTrail04Note.
  ///
  /// In pt, this message translates to:
  /// **'Deus se apresenta como o Deus de Abraão, de Isaque e de Jacó: a promessa antiga move o resgate.'**
  String get promiseTrail04Note;

  /// No description provided for @promiseTrail04Title.
  ///
  /// In pt, this message translates to:
  /// **'Deus se lembra'**
  String get promiseTrail04Title;

  /// No description provided for @promiseTrail05Intro.
  ///
  /// In pt, this message translates to:
  /// **'Livre do Egito, o povo chega ao Sinai. A promessa ganha forma de aliança.'**
  String get promiseTrail05Intro;

  /// No description provided for @promiseTrail05Note.
  ///
  /// In pt, this message translates to:
  /// **'Israel será um reino de sacerdotes: a bênção de Abraão passa por um povo para alcançar as nações.'**
  String get promiseTrail05Note;

  /// No description provided for @promiseTrail05Title.
  ///
  /// In pt, this message translates to:
  /// **'Um povo para as nações'**
  String get promiseTrail05Title;

  /// No description provided for @promiseTrail06Intro.
  ///
  /// In pt, this message translates to:
  /// **'Já na terra, Josué reconta a história e chama o povo a escolher a quem servir.'**
  String get promiseTrail06Intro;

  /// No description provided for @promiseTrail06Note.
  ///
  /// In pt, this message translates to:
  /// **'A terra foi dada; a fidelidade do povo vai falhar. A promessa vai precisar de alguém maior que Israel.'**
  String get promiseTrail06Note;

  /// No description provided for @promiseTrail06Title.
  ///
  /// In pt, this message translates to:
  /// **'Na terra prometida'**
  String get promiseTrail06Title;

  /// No description provided for @promiseTrail07Intro.
  ///
  /// In pt, this message translates to:
  /// **'O povo falha, mas Deus não desiste. Agora a promessa se concentra num rei: Davi.'**
  String get promiseTrail07Intro;

  /// No description provided for @promiseTrail07Note.
  ///
  /// In pt, this message translates to:
  /// **'Deus escolhe o menor dos filhos de Jessé. Da linhagem de Davi virá o rei cujo trono não terá fim (2 Samuel 7).'**
  String get promiseTrail07Note;

  /// No description provided for @promiseTrail07Title.
  ///
  /// In pt, this message translates to:
  /// **'O rei escolhido'**
  String get promiseTrail07Title;

  /// No description provided for @promiseTrail08Intro.
  ///
  /// In pt, this message translates to:
  /// **'Os profetas anunciam alguém que carrega a culpa dos outros.'**
  String get promiseTrail08Intro;

  /// No description provided for @promiseTrail08Note.
  ///
  /// In pt, this message translates to:
  /// **'Como no Moriá, alguém toma o lugar de outro: o Servo é ferido pelas nossas transgressões.'**
  String get promiseTrail08Note;

  /// No description provided for @promiseTrail08Title.
  ///
  /// In pt, this message translates to:
  /// **'O Servo ferido'**
  String get promiseTrail08Title;

  /// No description provided for @promiseTrail09Intro.
  ///
  /// In pt, this message translates to:
  /// **'A aliança do Sinai foi quebrada. Deus promete outra.'**
  String get promiseTrail09Intro;

  /// No description provided for @promiseTrail09Note.
  ///
  /// In pt, this message translates to:
  /// **'Deus promete escrever a lei no coração e perdoar o pecado. Jesus vai chamar o cálice da ceia de nova aliança.'**
  String get promiseTrail09Note;

  /// No description provided for @promiseTrail09Title.
  ///
  /// In pt, this message translates to:
  /// **'Uma nova aliança'**
  String get promiseTrail09Title;

  /// No description provided for @promiseTrail10Intro.
  ///
  /// In pt, this message translates to:
  /// **'Mateus abre o Novo Testamento com Jesus, filho de Davi, filho de Abraão. O fio chega a uma pessoa.'**
  String get promiseTrail10Intro;

  /// No description provided for @promiseTrail10Note.
  ///
  /// In pt, this message translates to:
  /// **'Emanuel, Deus conosco: o filho prometido a Abraão e o rei prometido a Davi são o mesmo.'**
  String get promiseTrail10Note;

  /// No description provided for @promiseTrail10Title.
  ///
  /// In pt, this message translates to:
  /// **'Filho de Davi, filho de Abraão'**
  String get promiseTrail10Title;

  /// No description provided for @promiseTrail11Intro.
  ///
  /// In pt, this message translates to:
  /// **'O cumprimento chega pequeno: numa manjedoura, anunciado a pastores.'**
  String get promiseTrail11Intro;

  /// No description provided for @promiseTrail11Note.
  ///
  /// In pt, this message translates to:
  /// **'A grande alegria é para todo o povo: eco da bênção prometida a todas as famílias da terra.'**
  String get promiseTrail11Note;

  /// No description provided for @promiseTrail11Title.
  ///
  /// In pt, this message translates to:
  /// **'Alegria para todo o povo'**
  String get promiseTrail11Title;

  /// No description provided for @promiseTrail12Intro.
  ///
  /// In pt, this message translates to:
  /// **'Paulo fecha o fio: a promessa feita a Abraão chega a quem crê.'**
  String get promiseTrail12Intro;

  /// No description provided for @promiseTrail12Note.
  ///
  /// In pt, this message translates to:
  /// **'Em Cristo, a bênção de Abraão alcança as nações pela fé. E a promessa ainda aponta para a nova criação.'**
  String get promiseTrail12Note;

  /// No description provided for @promiseTrail12Title.
  ///
  /// In pt, this message translates to:
  /// **'A bênção chega a você'**
  String get promiseTrail12Title;

  /// No description provided for @promiseTrailMapCardBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja o que ficou firme em cada parte do fio e o que pede revisão.'**
  String get promiseTrailMapCardBody;

  /// No description provided for @promiseTrailMapFirm.
  ///
  /// In pt, this message translates to:
  /// **'Firme'**
  String get promiseTrailMapFirm;

  /// No description provided for @promiseTrailMapReview.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 erro para revisar} other{{count} erros para revisar}}'**
  String promiseTrailMapReview(int count);

  /// No description provided for @promiseTrailMapReviewCta.
  ///
  /// In pt, this message translates to:
  /// **'Revisar'**
  String get promiseTrailMapReviewCta;

  /// No description provided for @promiseTrailMapReviewIntro.
  ///
  /// In pt, this message translates to:
  /// **'Os erros deste bloco, de novo. Sem pressa.'**
  String get promiseTrailMapReviewIntro;

  /// No description provided for @promiseTrailMapReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Revisão: {block}'**
  String promiseTrailMapReviewTitle(String block);

  /// No description provided for @promiseTrailMapSheetBody.
  ///
  /// In pt, this message translates to:
  /// **'Cada bloco mostra os erros que ainda estão na sua revisão. Revise e o bloco fica firme.'**
  String get promiseTrailMapSheetBody;

  /// No description provided for @promiseTrailMapSynthesis.
  ///
  /// In pt, this message translates to:
  /// **'Síntese'**
  String get promiseTrailMapSynthesis;

  /// No description provided for @promiseTrailMapTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mapa da Promessa'**
  String get promiseTrailMapTitle;

  /// No description provided for @promiseTrailModule1.
  ///
  /// In pt, this message translates to:
  /// **'A promessa feita'**
  String get promiseTrailModule1;

  /// No description provided for @promiseTrailModule2.
  ///
  /// In pt, this message translates to:
  /// **'A promessa guardada'**
  String get promiseTrailModule2;

  /// No description provided for @promiseTrailModule3.
  ///
  /// In pt, this message translates to:
  /// **'A promessa anunciada'**
  String get promiseTrailModule3;

  /// No description provided for @promiseTrailModule4.
  ///
  /// In pt, this message translates to:
  /// **'A promessa cumprida'**
  String get promiseTrailModule4;

  /// No description provided for @promiseTrailQ1A.
  ///
  /// In pt, this message translates to:
  /// **'O cordeiro que Deus provê'**
  String get promiseTrailQ1A;

  /// No description provided for @promiseTrailQ1B.
  ///
  /// In pt, this message translates to:
  /// **'A obediência que salva'**
  String get promiseTrailQ1B;

  /// No description provided for @promiseTrailQ1C.
  ///
  /// In pt, this message translates to:
  /// **'O monte como lugar de culto'**
  String get promiseTrailQ1C;

  /// No description provided for @promiseTrailQ1Correct.
  ///
  /// In pt, this message translates to:
  /// **'Deus provê o cordeiro no Moriá; João aponta Jesus como o Cordeiro.'**
  String get promiseTrailQ1Correct;

  /// No description provided for @promiseTrailQ1Hint.
  ///
  /// In pt, this message translates to:
  /// **'Veja quem provê e o que é provido.'**
  String get promiseTrailQ1Hint;

  /// No description provided for @promiseTrailQ1Question.
  ///
  /// In pt, this message translates to:
  /// **'O que Gênesis 22:8 comunica que se liga a João 1:29?'**
  String get promiseTrailQ1Question;

  /// No description provided for @promiseTrailQ1WrongB.
  ///
  /// In pt, this message translates to:
  /// **'Abraão obedece, mas quem provê o cordeiro é Deus.'**
  String get promiseTrailQ1WrongB;

  /// No description provided for @promiseTrailQ1WrongC.
  ///
  /// In pt, this message translates to:
  /// **'João não fala do monte: fala do Cordeiro que tira o pecado.'**
  String get promiseTrailQ1WrongC;

  /// No description provided for @promiseTrailQ2A.
  ///
  /// In pt, this message translates to:
  /// **'A lei do Sinai repetida'**
  String get promiseTrailQ2A;

  /// No description provided for @promiseTrailQ2B.
  ///
  /// In pt, this message translates to:
  /// **'A nova aliança no sangue de Jesus'**
  String get promiseTrailQ2B;

  /// No description provided for @promiseTrailQ2C.
  ///
  /// In pt, this message translates to:
  /// **'Uma aliança só para os profetas'**
  String get promiseTrailQ2C;

  /// No description provided for @promiseTrailQ2Correct.
  ///
  /// In pt, this message translates to:
  /// **'Jeremias promete uma nova aliança; na ceia, Jesus diz que ela vem no seu sangue.'**
  String get promiseTrailQ2Correct;

  /// No description provided for @promiseTrailQ2Hint.
  ///
  /// In pt, this message translates to:
  /// **'Procure a palavra que os dois textos repetem.'**
  String get promiseTrailQ2Hint;

  /// No description provided for @promiseTrailQ2Question.
  ///
  /// In pt, this message translates to:
  /// **'O que Jeremias 31:31 comunica que se liga a Lucas 22:20?'**
  String get promiseTrailQ2Question;

  /// No description provided for @promiseTrailQ2WrongA.
  ///
  /// In pt, this message translates to:
  /// **'Jeremias diz que não será como a aliança feita com os pais.'**
  String get promiseTrailQ2WrongA;

  /// No description provided for @promiseTrailQ2WrongC.
  ///
  /// In pt, this message translates to:
  /// **'A aliança é com a casa de Israel; Jesus a dá aos discípulos no cálice.'**
  String get promiseTrailQ2WrongC;

  /// No description provided for @promiseTrailQ3A.
  ///
  /// In pt, this message translates to:
  /// **'A bênção fica só com Israel'**
  String get promiseTrailQ3A;

  /// No description provided for @promiseTrailQ3B.
  ///
  /// In pt, this message translates to:
  /// **'A bênção vem pela circuncisão'**
  String get promiseTrailQ3B;

  /// No description provided for @promiseTrailQ3C.
  ///
  /// In pt, this message translates to:
  /// **'O evangelho chega às nações pela fé'**
  String get promiseTrailQ3C;

  /// No description provided for @promiseTrailQ3Correct.
  ///
  /// In pt, this message translates to:
  /// **'Paulo lê Gênesis 12 como o evangelho anunciado a Abraão: as nações abençoadas pela fé.'**
  String get promiseTrailQ3Correct;

  /// No description provided for @promiseTrailQ3Hint.
  ///
  /// In pt, this message translates to:
  /// **'Veja quem é abençoado e por qual caminho.'**
  String get promiseTrailQ3Hint;

  /// No description provided for @promiseTrailQ3Question.
  ///
  /// In pt, this message translates to:
  /// **'O que Gênesis 12:3 comunica que se liga a Gálatas 3:8?'**
  String get promiseTrailQ3Question;

  /// No description provided for @promiseTrailQ3WrongA.
  ///
  /// In pt, this message translates to:
  /// **'A promessa já dizia todas as famílias da terra.'**
  String get promiseTrailQ3WrongA;

  /// No description provided for @promiseTrailQ3WrongB.
  ///
  /// In pt, this message translates to:
  /// **'Paulo diz que Deus justifica as nações pela fé.'**
  String get promiseTrailQ3WrongB;

  /// No description provided for @promiseTrailSynthIntro.
  ///
  /// In pt, this message translates to:
  /// **'Três pontes para ligar o que foi prometido ao que se cumpriu.'**
  String get promiseTrailSynthIntro;

  /// No description provided for @promiseTrailSynthNote.
  ///
  /// In pt, this message translates to:
  /// **'Desde o começo, a bênção prometida a Abraão era para todas as nações.'**
  String get promiseTrailSynthNote;

  /// No description provided for @promiseTrailSynthObjective.
  ///
  /// In pt, this message translates to:
  /// **'Ligar a promessa a Abraão ao seu cumprimento em Cristo.'**
  String get promiseTrailSynthObjective;

  /// No description provided for @promiseTrailSynthTitle.
  ///
  /// In pt, this message translates to:
  /// **'Travessia: a promessa inteira'**
  String get promiseTrailSynthTitle;

  /// No description provided for @promiseTrailTrailDescription.
  ///
  /// In pt, this message translates to:
  /// **'De Abraão a Cristo em 12 cenas: o fio que costura a Bíblia. Cada cena também conta na trilha de origem.'**
  String get promiseTrailTrailDescription;

  /// No description provided for @promiseTrailTrailTitle.
  ///
  /// In pt, this message translates to:
  /// **'A Promessa'**
  String get promiseTrailTrailTitle;

  /// No description provided for @questDone.
  ///
  /// In pt, this message translates to:
  /// **'Feito'**
  String get questDone;

  /// No description provided for @questDoneLower.
  ///
  /// In pt, this message translates to:
  /// **'feito'**
  String get questDoneLower;

  /// No description provided for @questMilestone100Subtitle.
  ///
  /// In pt, this message translates to:
  /// **'100% — continue caminhando'**
  String get questMilestone100Subtitle;

  /// No description provided for @questMilestone100Title.
  ///
  /// In pt, this message translates to:
  /// **'Jornada percorrida'**
  String get questMilestone100Title;

  /// No description provided for @questMilestone25Subtitle.
  ///
  /// In pt, this message translates to:
  /// **'25% da trilha'**
  String get questMilestone25Subtitle;

  /// No description provided for @questMilestone25Title.
  ///
  /// In pt, this message translates to:
  /// **'Bom começo'**
  String get questMilestone25Title;

  /// No description provided for @questMilestone50Subtitle.
  ///
  /// In pt, this message translates to:
  /// **'50% da trilha'**
  String get questMilestone50Subtitle;

  /// No description provided for @questMilestone50Title.
  ///
  /// In pt, this message translates to:
  /// **'Meio do caminho'**
  String get questMilestone50Title;

  /// No description provided for @questMilestone75Subtitle.
  ///
  /// In pt, this message translates to:
  /// **'75% da trilha'**
  String get questMilestone75Subtitle;

  /// No description provided for @questMilestone75Title.
  ///
  /// In pt, this message translates to:
  /// **'Quase lá'**
  String get questMilestone75Title;

  /// No description provided for @realmAntigoTestamento.
  ///
  /// In pt, this message translates to:
  /// **'Antigo Testamento'**
  String get realmAntigoTestamento;

  /// No description provided for @realmEyebrowAntigoTestamento.
  ///
  /// In pt, this message translates to:
  /// **'A promessa'**
  String get realmEyebrowAntigoTestamento;

  /// No description provided for @realmEyebrowNovoTestamento.
  ///
  /// In pt, this message translates to:
  /// **'O cumprimento'**
  String get realmEyebrowNovoTestamento;

  /// No description provided for @realmEyebrowTeologia.
  ///
  /// In pt, this message translates to:
  /// **'O fundamento'**
  String get realmEyebrowTeologia;

  /// No description provided for @realmEyebrowVidaCrista.
  ///
  /// In pt, this message translates to:
  /// **'O caminhar'**
  String get realmEyebrowVidaCrista;

  /// No description provided for @realmNovoTestamento.
  ///
  /// In pt, this message translates to:
  /// **'Novo Testamento'**
  String get realmNovoTestamento;

  /// Catch-all area when suggesting a trail
  ///
  /// In pt, this message translates to:
  /// **'Outros'**
  String get realmOther;

  /// No description provided for @realmTaglineAntigoTestamento.
  ///
  /// In pt, this message translates to:
  /// **'Da criação aos profetas — o caminho da aliança'**
  String get realmTaglineAntigoTestamento;

  /// No description provided for @realmTaglineNovoTestamento.
  ///
  /// In pt, this message translates to:
  /// **'Cristo, a Igreja e a esperança que não falha'**
  String get realmTaglineNovoTestamento;

  /// No description provided for @realmTaglineTeologia.
  ///
  /// In pt, this message translates to:
  /// **'Hermenêutica, línguas e a doutrina da fé'**
  String get realmTaglineTeologia;

  /// No description provided for @realmTaglineVidaCrista.
  ///
  /// In pt, this message translates to:
  /// **'Discipulado, oração e a história da fé'**
  String get realmTaglineVidaCrista;

  /// No description provided for @realmTeologia.
  ///
  /// In pt, this message translates to:
  /// **'Teologia'**
  String get realmTeologia;

  /// No description provided for @realmVidaCrista.
  ///
  /// In pt, this message translates to:
  /// **'Vida Cristã'**
  String get realmVidaCrista;

  /// No description provided for @recognitionAMedal.
  ///
  /// In pt, this message translates to:
  /// **'Uma medalha'**
  String get recognitionAMedal;

  /// No description provided for @recognitionAlready.
  ///
  /// In pt, this message translates to:
  /// **'Você já reconheceu'**
  String get recognitionAlready;

  /// No description provided for @recognitionCardHearts.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 coração na sua jornada} other{{count} corações na sua jornada}}'**
  String recognitionCardHearts(int count);

  /// No description provided for @recognitionDaysAgo.
  ///
  /// In pt, this message translates to:
  /// **'Há {count} dias'**
  String recognitionDaysAgo(int count);

  /// No description provided for @recognitionEmptySheet.
  ///
  /// In pt, this message translates to:
  /// **'Ainda ninguém reconheceu sua jornada.\nNa caravana, outros podem tocar no coração.'**
  String get recognitionEmptySheet;

  /// No description provided for @recognitionFailedGive.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível reconhecer'**
  String get recognitionFailedGive;

  /// No description provided for @recognitionFailedWithdraw.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível retirar'**
  String get recognitionFailedWithdraw;

  /// No description provided for @recognitionGivenTapWithdraw.
  ///
  /// In pt, this message translates to:
  /// **'Reconhecida · toque para retirar'**
  String get recognitionGivenTapWithdraw;

  /// No description provided for @recognitionHeadlineMedal.
  ///
  /// In pt, this message translates to:
  /// **'{name} reconheceu {title}'**
  String recognitionHeadlineMedal(String name, String title);

  /// No description provided for @recognitionHeadlineMedalUnknown.
  ///
  /// In pt, this message translates to:
  /// **'{name} reconheceu uma medalha sua'**
  String recognitionHeadlineMedalUnknown(String name);

  /// No description provided for @recognitionHeadlineWalk.
  ///
  /// In pt, this message translates to:
  /// **'{name} reconheceu sua cena'**
  String recognitionHeadlineWalk(String name);

  /// No description provided for @recognitionHeartOnMedal.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 coração nesta medalha} other{{count} corações nesta medalha}}'**
  String recognitionHeartOnMedal(int count);

  /// No description provided for @recognitionHomeSeeWho.
  ///
  /// In pt, this message translates to:
  /// **'Ver quem reconheceu'**
  String get recognitionHomeSeeWho;

  /// No description provided for @recognitionHomeTitleAnonymous.
  ///
  /// In pt, this message translates to:
  /// **'Alguém reconheceu sua jornada'**
  String get recognitionHomeTitleAnonymous;

  /// No description provided for @recognitionHomeTitleMany.
  ///
  /// In pt, this message translates to:
  /// **'Reconheceram sua jornada'**
  String get recognitionHomeTitleMany;

  /// No description provided for @recognitionHomeTitleSingle.
  ///
  /// In pt, this message translates to:
  /// **'{name} reconheceu sua jornada'**
  String recognitionHomeTitleSingle(String name);

  /// No description provided for @recognitionMedalDone.
  ///
  /// In pt, this message translates to:
  /// **'Medalha reconhecida'**
  String get recognitionMedalDone;

  /// No description provided for @recognitionMedalFirstScene.
  ///
  /// In pt, this message translates to:
  /// **'Primeira cena'**
  String get recognitionMedalFirstScene;

  /// No description provided for @recognitionMedalInterpretation.
  ///
  /// In pt, this message translates to:
  /// **'Interpretação'**
  String get recognitionMedalInterpretation;

  /// No description provided for @recognitionMedalObservation.
  ///
  /// In pt, this message translates to:
  /// **'Observação'**
  String get recognitionMedalObservation;

  /// No description provided for @recognitionMedalUnderstanding.
  ///
  /// In pt, this message translates to:
  /// **'Compreensão'**
  String get recognitionMedalUnderstanding;

  /// No description provided for @recognitionRecognizeScene.
  ///
  /// In pt, this message translates to:
  /// **'Reconhecer a cena'**
  String get recognitionRecognizeScene;

  /// No description provided for @recognitionRemoved.
  ///
  /// In pt, this message translates to:
  /// **'Reconhecimento retirado'**
  String get recognitionRemoved;

  /// No description provided for @recognitionSceneDone.
  ///
  /// In pt, this message translates to:
  /// **'Cena reconhecida'**
  String get recognitionSceneDone;

  /// No description provided for @recognitionSceneOf.
  ///
  /// In pt, this message translates to:
  /// **'Cena de {date}'**
  String recognitionSceneOf(String date);

  /// No description provided for @recognitionSummaryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Cena do dia e medalhas que outros viram em você.'**
  String get recognitionSummaryEmpty;

  /// No description provided for @recognitionTapToWithdraw.
  ///
  /// In pt, this message translates to:
  /// **'Toque de novo para retirar'**
  String get recognitionTapToWithdraw;

  /// No description provided for @recognitionWhichMedal.
  ///
  /// In pt, this message translates to:
  /// **'Qual medalha você viu?'**
  String get recognitionWhichMedal;

  /// No description provided for @recognitionWhoLockedBody.
  ///
  /// In pt, this message translates to:
  /// **'O Peregrino+ mostra quem foi.'**
  String get recognitionWhoLockedBody;

  /// No description provided for @recognitionWhoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem reconheceu'**
  String get recognitionWhoTitle;

  /// No description provided for @recognitionYesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get recognitionYesterday;

  /// No description provided for @recognitionYourScene.
  ///
  /// In pt, this message translates to:
  /// **'Sua cena'**
  String get recognitionYourScene;

  /// No description provided for @referralBankedLine.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 mês de Plus guardado por convites} other{{count} meses de Plus guardados por convites}}'**
  String referralBankedLine(int count);

  /// No description provided for @referralInviteLine.
  ///
  /// In pt, this message translates to:
  /// **'Se a pessoa assinar o Peregrino+, você ganha 1 mês de Peregrino+ grátis.'**
  String get referralInviteLine;

  /// No description provided for @referralRewardGranted.
  ///
  /// In pt, this message translates to:
  /// **'{name} assinou o Peregrino+ pelo seu convite. Você ganhou 1 mês de Plus!'**
  String referralRewardGranted(String name);

  /// No description provided for @referralRewardGrantedAnon.
  ///
  /// In pt, this message translates to:
  /// **'Alguém assinou o Peregrino+ pelo seu convite. Você ganhou 1 mês de Plus!'**
  String get referralRewardGrantedAnon;

  /// No description provided for @referralRewardKept.
  ///
  /// In pt, this message translates to:
  /// **'{name} assinou o Peregrino+ pelo seu convite. Seu mês ganho fica guardado para quando o seu Plus acabar.'**
  String referralRewardKept(String name);

  /// No description provided for @referralRewardKeptAnon.
  ///
  /// In pt, this message translates to:
  /// **'Alguém assinou o Peregrino+ pelo seu convite. Seu mês ganho fica guardado para quando o seu Plus acabar.'**
  String get referralRewardKeptAnon;

  /// No description provided for @reinforceCta.
  ///
  /// In pt, this message translates to:
  /// **'Reforçar {gesture}'**
  String reinforceCta(String gesture);

  /// No description provided for @reinforceEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há perguntas desse gesto nas cenas que você fez.'**
  String get reinforceEmpty;

  /// No description provided for @reinforceMissionIntro.
  ///
  /// In pt, this message translates to:
  /// **'Perguntas de {gesture} das cenas que você já fez.'**
  String reinforceMissionIntro(String gesture);

  /// No description provided for @reinforceMissionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Reforço: {gesture}'**
  String reinforceMissionTitle(String gesture);

  /// No description provided for @reminderDailyEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete diário'**
  String get reminderDailyEyebrow;

  /// No description provided for @reminderHour.
  ///
  /// In pt, this message translates to:
  /// **'{hour}h'**
  String reminderHour(int hour);

  /// No description provided for @reminderMorning.
  ///
  /// In pt, this message translates to:
  /// **'Manhã'**
  String get reminderMorning;

  /// No description provided for @reminderNight.
  ///
  /// In pt, this message translates to:
  /// **'Noite'**
  String get reminderNight;

  /// No description provided for @reminderNoon.
  ///
  /// In pt, this message translates to:
  /// **'Meio-dia'**
  String get reminderNoon;

  /// No description provided for @reminderPathDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day} de {goal} feito  ·  1 cena por dia'**
  String reminderPathDay(int day, int goal);

  /// Rótulo da folha de lembrete depois da 1ª cena (firmar 7 dias)
  ///
  /// In pt, this message translates to:
  /// **'Seu caminho'**
  String get reminderPathEyebrow;

  /// Rótulo da folha de lembrete ao sair da 1ª cena
  ///
  /// In pt, this message translates to:
  /// **'Até amanhã'**
  String get reminderPromptEyebrow;

  /// No description provided for @reminderRemindAt.
  ///
  /// In pt, this message translates to:
  /// **'Lembrar às {hour}h'**
  String reminderRemindAt(int hour);

  /// No description provided for @reminderSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Um horário fixo cola o hábito. Amanhã te avisamos da próxima cena.'**
  String get reminderSubtitle;

  /// No description provided for @reminderSubtitleSettings.
  ///
  /// In pt, this message translates to:
  /// **'Um aviso por dia, no horário que você escolher.'**
  String get reminderSubtitleSettings;

  /// No description provided for @reminderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Em que hora lembramos você?'**
  String get reminderTitle;

  /// No description provided for @reportCategoryFeedback.
  ///
  /// In pt, this message translates to:
  /// **'Feedback confuso'**
  String get reportCategoryFeedback;

  /// No description provided for @reportCategoryInterpretation.
  ///
  /// In pt, this message translates to:
  /// **'Interpretação questionável'**
  String get reportCategoryInterpretation;

  /// No description provided for @reportCategoryOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get reportCategoryOther;

  /// No description provided for @reportCategoryTheological.
  ///
  /// In pt, this message translates to:
  /// **'Erro teológico'**
  String get reportCategoryTheological;

  /// No description provided for @reportCategoryTypo.
  ///
  /// In pt, this message translates to:
  /// **'Ortografia / texto'**
  String get reportCategoryTypo;

  /// No description provided for @reportCategoryWrongAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Resposta marcada errada'**
  String get reportCategoryWrongAnswer;

  /// No description provided for @reportCommentHint.
  ///
  /// In pt, this message translates to:
  /// **'Opcional: conte o que parece errado…'**
  String get reportCommentHint;

  /// No description provided for @reportHintFeedback.
  ///
  /// In pt, this message translates to:
  /// **'Explicação após a resposta confunde ou erra'**
  String get reportHintFeedback;

  /// No description provided for @reportHintInterpretation.
  ///
  /// In pt, this message translates to:
  /// **'Leitura do texto bíblico parece forçada ou imprecisa'**
  String get reportHintInterpretation;

  /// No description provided for @reportHintOther.
  ///
  /// In pt, this message translates to:
  /// **'Algo mais que não se encaixa acima'**
  String get reportHintOther;

  /// No description provided for @reportHintTheological.
  ///
  /// In pt, this message translates to:
  /// **'Doutrina ou doutrina implícita parece incorreta'**
  String get reportHintTheological;

  /// No description provided for @reportHintTypo.
  ///
  /// In pt, this message translates to:
  /// **'Erro de digitação, referência ou formatação'**
  String get reportHintTypo;

  /// No description provided for @reportHintWrongAnswer.
  ///
  /// In pt, this message translates to:
  /// **'A opção marcada como certa parece errada'**
  String get reportHintWrongAnswer;

  /// No description provided for @reportIntro.
  ///
  /// In pt, this message translates to:
  /// **'Ajude a melhorar a trilha — erro teológico, interpretação, resposta ou texto.'**
  String get reportIntro;

  /// No description provided for @reportSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar relato'**
  String get reportSend;

  /// No description provided for @reportSendError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível enviar. Tente de novo.'**
  String get reportSendError;

  /// No description provided for @reportSending.
  ///
  /// In pt, this message translates to:
  /// **'Enviando…'**
  String get reportSending;

  /// No description provided for @reportSignInRequired.
  ///
  /// In pt, this message translates to:
  /// **'Entre com Google para enviar o relato.'**
  String get reportSignInRequired;

  /// No description provided for @reportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Reportar'**
  String get reportTitle;

  /// No description provided for @resetAwareness.
  ///
  /// In pt, this message translates to:
  /// **'Estou ciente de que vou perder o progresso'**
  String get resetAwareness;

  /// No description provided for @resetBody.
  ///
  /// In pt, this message translates to:
  /// **'Todos os passos, a sequência e o progresso serão apagados. A introdução volta a aparecer. Não dá para desfazer.'**
  String get resetBody;

  /// No description provided for @resetConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get resetConfirm;

  /// No description provided for @resetConfirmCountdown.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar · {seconds}s'**
  String resetConfirmCountdown(int seconds);

  /// No description provided for @resetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar progresso'**
  String get resetTitle;

  /// No description provided for @reviewSlotTaken.
  ///
  /// In pt, this message translates to:
  /// **'A revisão de hoje já foi feita — esta fica para amanhã.'**
  String get reviewSlotTaken;

  /// No description provided for @roomCloseWeek.
  ///
  /// In pt, this message translates to:
  /// **'Fechar a semana e revelar'**
  String get roomCloseWeek;

  /// No description provided for @roomCloseWeekBusy.
  ///
  /// In pt, this message translates to:
  /// **'Fechando…'**
  String get roomCloseWeekBusy;

  /// No description provided for @roomCloseWeekConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Quem fez tudo até agora ganha o selo. Você pode fechar de novo antes de domingo se mais gente terminar.'**
  String get roomCloseWeekConfirmBody;

  /// No description provided for @roomCloseWeekConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fechar a semana agora?'**
  String get roomCloseWeekConfirmTitle;

  /// No description provided for @roomCloseWeekFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível fechar a semana. Tente de novo.'**
  String get roomCloseWeekFailed;

  /// No description provided for @roomCloseWeekHint.
  ///
  /// In pt, this message translates to:
  /// **'Faça na reunião: o grupo vê junto quem caminhou a semana toda.'**
  String get roomCloseWeekHint;

  /// No description provided for @roomClosedNotice.
  ///
  /// In pt, this message translates to:
  /// **'O grupo «{room}» foi encerrado por {name} em {date}.'**
  String roomClosedNotice(String room, String name, String date);

  /// No description provided for @roomClosedNoticeAnon.
  ///
  /// In pt, this message translates to:
  /// **'O grupo «{room}» foi encerrado pelo líder em {date}.'**
  String roomClosedNoticeAnon(String room, String date);

  /// No description provided for @roomClosedNoticeMine.
  ///
  /// In pt, this message translates to:
  /// **'Você encerrou o grupo «{room}» em {date}. Tudo continua guardado.'**
  String roomClosedNoticeMine(String room, String date);

  /// No description provided for @roomClosingBannerBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja como o grupo foi e quem ganhou o selo.'**
  String get roomClosingBannerBody;

  /// No description provided for @roomClosingBannerTitle.
  ///
  /// In pt, this message translates to:
  /// **'A semana do grupo foi fechada'**
  String get roomClosingBannerTitle;

  /// No description provided for @roomErrorClosedJoin.
  ///
  /// In pt, this message translates to:
  /// **'Este grupo foi encerrado pelo líder.'**
  String get roomErrorClosedJoin;

  /// No description provided for @roomErrorCreate.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível criar o grupo. Tente de novo.'**
  String get roomErrorCreate;

  /// No description provided for @roomErrorCreateFirst.
  ///
  /// In pt, this message translates to:
  /// **'Crie o grupo antes de chamar alguém.'**
  String get roomErrorCreateFirst;

  /// No description provided for @roomErrorFull.
  ///
  /// In pt, this message translates to:
  /// **'Este grupo já tem {limit} pessoas.'**
  String roomErrorFull(int limit);

  /// No description provided for @roomErrorFullAskLeader.
  ///
  /// In pt, this message translates to:
  /// **'Este grupo já tem {limit} pessoas. Peça ao líder para abrir outro grupo.'**
  String roomErrorFullAskLeader(int limit);

  /// No description provided for @roomErrorInvalidCode.
  ///
  /// In pt, this message translates to:
  /// **'Código inválido ou grupo não encontrado.'**
  String get roomErrorInvalidCode;

  /// No description provided for @roomErrorLoad.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir seu grupo. Confira a internet.'**
  String get roomErrorLoad;

  /// No description provided for @roomErrorLostGroup.
  ///
  /// In pt, this message translates to:
  /// **'Não achamos o grupo em que você estava.'**
  String get roomErrorLostGroup;

  /// No description provided for @roomErrorRemovedJoin.
  ///
  /// In pt, this message translates to:
  /// **'O líder tirou você deste grupo. Para voltar, peça um convite.'**
  String get roomErrorRemovedJoin;

  /// No description provided for @roomErrorSignInCreate.
  ///
  /// In pt, this message translates to:
  /// **'Entre com Google para criar um grupo.'**
  String get roomErrorSignInCreate;

  /// No description provided for @roomErrorSignInJoin.
  ///
  /// In pt, this message translates to:
  /// **'Entre com Google para entrar num grupo.'**
  String get roomErrorSignInJoin;

  /// No description provided for @roomFallbackName.
  ///
  /// In pt, this message translates to:
  /// **'Grupo'**
  String get roomFallbackName;

  /// No description provided for @roomFormingBody.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 pessoa} other{Faltam {count} pessoas}} para o grupo começar. Até lá, propósito, semana e presentes do grupo esperam.'**
  String roomFormingBody(int count);

  /// No description provided for @roomFormingCompanion.
  ///
  /// In pt, this message translates to:
  /// **'Só vocês dois? Caminhem em Companhia'**
  String get roomFormingCompanion;

  /// No description provided for @roomFormingInvite.
  ///
  /// In pt, this message translates to:
  /// **'Chamar pessoas'**
  String get roomFormingInvite;

  /// No description provided for @roomFormingTitle.
  ///
  /// In pt, this message translates to:
  /// **'O grupo começa com {count}'**
  String roomFormingTitle(int count);

  /// No description provided for @roomKindAmigos.
  ///
  /// In pt, this message translates to:
  /// **'Círculo'**
  String get roomKindAmigos;

  /// No description provided for @roomKindCelula.
  ///
  /// In pt, this message translates to:
  /// **'Célula'**
  String get roomKindCelula;

  /// No description provided for @roomKindDiscipulado.
  ///
  /// In pt, this message translates to:
  /// **'Discipulado'**
  String get roomKindDiscipulado;

  /// No description provided for @roomKindEbd.
  ///
  /// In pt, this message translates to:
  /// **'EBD'**
  String get roomKindEbd;

  /// No description provided for @roomKindFamilia.
  ///
  /// In pt, this message translates to:
  /// **'Família'**
  String get roomKindFamilia;

  /// No description provided for @roomKindOutro.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get roomKindOutro;

  /// No description provided for @roomLeaderAmigos.
  ///
  /// In pt, this message translates to:
  /// **'Anfitrião'**
  String get roomLeaderAmigos;

  /// No description provided for @roomLeaderCelula.
  ///
  /// In pt, this message translates to:
  /// **'Líder'**
  String get roomLeaderCelula;

  /// No description provided for @roomLeaderDiscipulado.
  ///
  /// In pt, this message translates to:
  /// **'Discipulador'**
  String get roomLeaderDiscipulado;

  /// No description provided for @roomLeaderEbd.
  ///
  /// In pt, this message translates to:
  /// **'Professor'**
  String get roomLeaderEbd;

  /// No description provided for @roomLeaderFamilia.
  ///
  /// In pt, this message translates to:
  /// **'Responsável'**
  String get roomLeaderFamilia;

  /// No description provided for @roomLeaderOutro.
  ///
  /// In pt, this message translates to:
  /// **'Líder'**
  String get roomLeaderOutro;

  /// No description provided for @roomLeaderWeekDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String roomLeaderWeekDays(int count);

  /// No description provided for @roomLeaderWeekScene.
  ///
  /// In pt, this message translates to:
  /// **'cena'**
  String get roomLeaderWeekScene;

  /// No description provided for @roomLeaderWeekTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acompanhamento da semana'**
  String get roomLeaderWeekTitle;

  /// No description provided for @roomLeaveAloneBody.
  ///
  /// In pt, this message translates to:
  /// **'Só você está no grupo. Ao sair, ele é encerrado. Nada é apagado.'**
  String get roomLeaveAloneBody;

  /// No description provided for @roomLeaveAloneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair e encerrar o grupo?'**
  String get roomLeaveAloneTitle;

  /// No description provided for @roomNameHintAmigos.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Círculo da facul'**
  String get roomNameHintAmigos;

  /// No description provided for @roomNameHintCelula.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Célula Norte'**
  String get roomNameHintCelula;

  /// No description provided for @roomNameHintDiscipulado.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Discipulado de quinta'**
  String get roomNameHintDiscipulado;

  /// No description provided for @roomNameHintEbd.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: EBD Jovens'**
  String get roomNameHintEbd;

  /// No description provided for @roomNameHintFamilia.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Família Souza'**
  String get roomNameHintFamilia;

  /// No description provided for @roomNameHintOutro.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Grupo de oração'**
  String get roomNameHintOutro;

  /// No description provided for @roomReadingBook.
  ///
  /// In pt, this message translates to:
  /// **'Livro'**
  String get roomReadingBook;

  /// No description provided for @roomReadingChange.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get roomReadingChange;

  /// No description provided for @roomReadingDone.
  ///
  /// In pt, this message translates to:
  /// **'Leitura feita nesta semana · toque para reler'**
  String get roomReadingDone;

  /// No description provided for @roomReadingFrom.
  ///
  /// In pt, this message translates to:
  /// **'Do capítulo'**
  String get roomReadingFrom;

  /// No description provided for @roomReadingLabel.
  ///
  /// In pt, this message translates to:
  /// **'Leitura da semana'**
  String get roomReadingLabel;

  /// No description provided for @roomReadingOrOther.
  ///
  /// In pt, this message translates to:
  /// **'Ou escolha outro texto'**
  String get roomReadingOrOther;

  /// No description provided for @roomReadingPickBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha capítulos da Bíblia para o grupo ler até a reunião.'**
  String get roomReadingPickBody;

  /// No description provided for @roomReadingPickTitle.
  ///
  /// In pt, this message translates to:
  /// **'Marcar a leitura da semana'**
  String get roomReadingPickTitle;

  /// No description provided for @roomReadingPickerSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Até {max} capítulos de um livro.'**
  String roomReadingPickerSubtitle(int max);

  /// No description provided for @roomReadingProgressTap.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} lidos nesta semana · toque para ler'**
  String roomReadingProgressTap(int done, int total);

  /// No description provided for @roomReadingSameAsStudy.
  ///
  /// In pt, this message translates to:
  /// **'Mesmo texto da cena'**
  String get roomReadingSameAsStudy;

  /// No description provided for @roomReadingSameAsStudyBody.
  ///
  /// In pt, this message translates to:
  /// **'{reading} — a passagem de “{study}”. O grupo lê o capítulo e faz a cena.'**
  String roomReadingSameAsStudyBody(String reading, String study);

  /// No description provided for @roomReadingSave.
  ///
  /// In pt, this message translates to:
  /// **'Marcar para o grupo'**
  String get roomReadingSave;

  /// No description provided for @roomReadingSaved.
  ///
  /// In pt, this message translates to:
  /// **'Leitura marcada para o grupo'**
  String get roomReadingSaved;

  /// No description provided for @roomReadingTo.
  ///
  /// In pt, this message translates to:
  /// **'Até o capítulo'**
  String get roomReadingTo;

  /// No description provided for @roomReadingTooFast.
  ///
  /// In pt, this message translates to:
  /// **'Capítulo marcado. Para contar na leitura do grupo, leia com calma (uns {minutes} min) ou ouça o áudio, e conclua de novo.'**
  String roomReadingTooFast(int minutes);

  /// No description provided for @roomRemoveMemberAction.
  ///
  /// In pt, this message translates to:
  /// **'Remover do grupo'**
  String get roomRemoveMemberAction;

  /// No description provided for @roomRemoveMemberBody.
  ///
  /// In pt, this message translates to:
  /// **'{name} sai da lista e não volta pelo código. Se quiser {name} de volta, mande um convite.'**
  String roomRemoveMemberBody(String name);

  /// No description provided for @roomRemoveMemberConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get roomRemoveMemberConfirm;

  /// No description provided for @roomRemoveMemberDone.
  ///
  /// In pt, this message translates to:
  /// **'{name} saiu do grupo.'**
  String roomRemoveMemberDone(String name);

  /// No description provided for @roomRemoveMemberTitle.
  ///
  /// In pt, this message translates to:
  /// **'Remover {name} do grupo?'**
  String roomRemoveMemberTitle(String name);

  /// No description provided for @roomRemovedNotice.
  ///
  /// In pt, this message translates to:
  /// **'O líder tirou você do grupo. Você pode criar um grupo ou entrar em outro.'**
  String get roomRemovedNotice;

  /// No description provided for @roomReopen.
  ///
  /// In pt, this message translates to:
  /// **'Reabrir o grupo'**
  String get roomReopen;

  /// No description provided for @roomReopenFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para reabrir o grupo. Tente de novo.'**
  String get roomReopenFailed;

  /// No description provided for @roomRevealAgain.
  ///
  /// In pt, this message translates to:
  /// **'Ver a revelação de novo'**
  String get roomRevealAgain;

  /// No description provided for @roomRevealAnanHigh.
  ///
  /// In pt, this message translates to:
  /// **'Que caminhada! O grupo foi firme, junto, do começo ao fim.'**
  String get roomRevealAnanHigh;

  /// No description provided for @roomRevealAnanLow.
  ///
  /// In pt, this message translates to:
  /// **'Cada passo conta. Vem aí uma nova chance de caminhar junto.'**
  String get roomRevealAnanLow;

  /// No description provided for @roomRevealAnanMid.
  ///
  /// In pt, this message translates to:
  /// **'Caminhamos juntos. Agora é dar o próximo passo.'**
  String get roomRevealAnanMid;

  /// No description provided for @roomRevealAnanSeal.
  ///
  /// In pt, this message translates to:
  /// **'O selo Constante é seu! Ele já brilha ao lado do seu nome.'**
  String get roomRevealAnanSeal;

  /// No description provided for @roomRevealConstantBody.
  ///
  /// In pt, this message translates to:
  /// **'Esteve com a Palavra o maior número de dias.'**
  String get roomRevealConstantBody;

  /// No description provided for @roomRevealConstantTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mais constante'**
  String get roomRevealConstantTitle;

  /// No description provided for @roomRevealDone.
  ///
  /// In pt, this message translates to:
  /// **'Amém'**
  String get roomRevealDone;

  /// No description provided for @roomRevealEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Fechamento · {room}'**
  String roomRevealEyebrow(String room);

  /// No description provided for @roomRevealFaithfulBody.
  ///
  /// In pt, this message translates to:
  /// **'Fizeram tudo o que o líder marcou. Cada um ganha o selo.'**
  String get roomRevealFaithfulBody;

  /// No description provided for @roomRevealFaithfulCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 pessoa fez tudo o que o líder marcou.} other{{count} pessoas fizeram tudo o que o líder marcou.}}'**
  String roomRevealFaithfulCount(int count);

  /// No description provided for @roomRevealFaithfulNone.
  ///
  /// In pt, this message translates to:
  /// **'Desta vez ninguém completou tudo. A próxima semana começa segunda.'**
  String get roomRevealFaithfulNone;

  /// No description provided for @roomRevealFaithfulSeal.
  ///
  /// In pt, this message translates to:
  /// **'Cada uma leva o selo Constante para o perfil.'**
  String get roomRevealFaithfulSeal;

  /// No description provided for @roomRevealFaithfulTitle.
  ///
  /// In pt, this message translates to:
  /// **'Constantes na semana'**
  String get roomRevealFaithfulTitle;

  /// No description provided for @roomRevealGiftCta.
  ///
  /// In pt, this message translates to:
  /// **'Dar um passe de trilha a alguém'**
  String get roomRevealGiftCta;

  /// No description provided for @roomRevealGiftHint.
  ///
  /// In pt, this message translates to:
  /// **'Seu passe do mês libera uma trilha do Peregrino+ inteira para quem você escolher.'**
  String get roomRevealGiftHint;

  /// No description provided for @roomRevealGiftPickBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a trilha. Depois envie o link para quem você quer premiar.'**
  String get roomRevealGiftPickBody;

  /// No description provided for @roomRevealGiftPickTitle.
  ///
  /// In pt, this message translates to:
  /// **'Qual trilha?'**
  String get roomRevealGiftPickTitle;

  /// No description provided for @roomRevealGroupHigh.
  ///
  /// In pt, this message translates to:
  /// **'Que caminhada!'**
  String get roomRevealGroupHigh;

  /// No description provided for @roomRevealGroupLine.
  ///
  /// In pt, this message translates to:
  /// **'O grupo fez {pct}% do que o líder marcou nesta semana.'**
  String roomRevealGroupLine(int pct);

  /// No description provided for @roomRevealGroupLow.
  ///
  /// In pt, this message translates to:
  /// **'Cada passo conta'**
  String get roomRevealGroupLow;

  /// No description provided for @roomRevealGroupMid.
  ///
  /// In pt, this message translates to:
  /// **'Caminhamos juntos'**
  String get roomRevealGroupMid;

  /// No description provided for @roomRevealGroupPct.
  ///
  /// In pt, this message translates to:
  /// **'do que o líder marcou, o grupo fez junto'**
  String get roomRevealGroupPct;

  /// No description provided for @roomRevealGrownBody.
  ///
  /// In pt, this message translates to:
  /// **'Acertou mais nesta semana do que nas próprias semanas anteriores.'**
  String get roomRevealGrownBody;

  /// No description provided for @roomRevealGrownTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem mais cresceu'**
  String get roomRevealGrownTitle;

  /// No description provided for @roomRevealShareCta.
  ///
  /// In pt, this message translates to:
  /// **'Mandar o resumo no grupo'**
  String get roomRevealShareCta;

  /// No description provided for @roomRevealTapHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque para revelar'**
  String get roomRevealTapHint;

  /// No description provided for @roomRevealTitle.
  ///
  /// In pt, this message translates to:
  /// **'A semana do grupo'**
  String get roomRevealTitle;

  /// No description provided for @roomRevealYourSeal.
  ///
  /// In pt, this message translates to:
  /// **'Você ganhou o selo Constante na semana. Ele fica ao lado do seu nome no grupo.'**
  String get roomRevealYourSeal;

  /// No description provided for @roomSealCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 selo Constante na semana} other{{count} selos Constante na semana}}'**
  String roomSealCount(int count);

  /// No description provided for @roomShareConstant.
  ///
  /// In pt, this message translates to:
  /// **'Mais constante: {names}'**
  String roomShareConstant(String names);

  /// No description provided for @roomShareFaithful.
  ///
  /// In pt, this message translates to:
  /// **'Constantes (ganharam o selo): {names}'**
  String roomShareFaithful(String names);

  /// No description provided for @roomShareFooter.
  ///
  /// In pt, this message translates to:
  /// **'Caminhamos juntos no STWAY: {link}'**
  String roomShareFooter(String link);

  /// No description provided for @roomShareGrown.
  ///
  /// In pt, this message translates to:
  /// **'Quem mais cresceu: {names}'**
  String roomShareGrown(String names);

  /// No description provided for @roomStudyFallbackTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cena da semana'**
  String get roomStudyFallbackTitle;

  /// No description provided for @sceneAddress.
  ///
  /// In pt, this message translates to:
  /// **'{collection} › {trail} › Cena {number}'**
  String sceneAddress(String collection, String trail, int number);

  /// No description provided for @sceneStudyCta.
  ///
  /// In pt, this message translates to:
  /// **'Para aprofundar'**
  String get sceneStudyCta;

  /// No description provided for @sceneStudyKeyword.
  ///
  /// In pt, this message translates to:
  /// **'Palavra-chave'**
  String get sceneStudyKeyword;

  /// No description provided for @sceneStudyLinks.
  ///
  /// In pt, this message translates to:
  /// **'Ligações na Bíblia'**
  String get sceneStudyLinks;

  /// No description provided for @sceneStudyThink.
  ///
  /// In pt, this message translates to:
  /// **'Para pensar'**
  String get sceneStudyThink;

  /// No description provided for @sealsAllRevealed.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} — todos os selos revelados.'**
  String sealsAllRevealed(int done, int total);

  /// No description provided for @sealsCountFact.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 selo — fato e verso, no texto.} other{{count} selos — fato e verso, no texto.}}'**
  String sealsCountFact(int count);

  /// No description provided for @sealsEmptyHint.
  ///
  /// In pt, this message translates to:
  /// **'Fato e verso de quem o texto já mostrou.'**
  String get sealsEmptyHint;

  /// No description provided for @sealsSemanticsLocked.
  ///
  /// In pt, this message translates to:
  /// **'Selo ainda fechado'**
  String get sealsSemanticsLocked;

  /// No description provided for @sealsSemanticsNamed.
  ///
  /// In pt, this message translates to:
  /// **'Selo {name}'**
  String sealsSemanticsNamed(String name);

  /// No description provided for @sealsStartsAt.
  ///
  /// In pt, this message translates to:
  /// **'Ainda no texto — começa em {name}.'**
  String sealsStartsAt(String name);

  /// No description provided for @sealsStillInText.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} — ainda no texto: {name}'**
  String sealsStillInText(int done, int total, String name);

  /// No description provided for @sealsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Selos'**
  String get sealsTitle;

  /// No description provided for @seasonCandleHope.
  ///
  /// In pt, this message translates to:
  /// **'Esperança'**
  String get seasonCandleHope;

  /// No description provided for @seasonCandleJoy.
  ///
  /// In pt, this message translates to:
  /// **'Alegria'**
  String get seasonCandleJoy;

  /// No description provided for @seasonCandleLove.
  ///
  /// In pt, this message translates to:
  /// **'Amor'**
  String get seasonCandleLove;

  /// No description provided for @seasonCandlePeace.
  ///
  /// In pt, this message translates to:
  /// **'Paz'**
  String get seasonCandlePeace;

  /// No description provided for @seasonCardJoined.
  ///
  /// In pt, this message translates to:
  /// **'{count} peregrinos já entraram'**
  String seasonCardJoined(int count);

  /// No description provided for @seasonCardWalkedToday.
  ///
  /// In pt, this message translates to:
  /// **'{count} hoje'**
  String seasonCardWalkedToday(int count);

  /// No description provided for @seasonCardWalking.
  ///
  /// In pt, this message translates to:
  /// **'{count} peregrinos caminhando'**
  String seasonCardWalking(int count);

  /// No description provided for @seasonChristCandle.
  ///
  /// In pt, this message translates to:
  /// **'Caminhe os {total} dias e acenda a vela do Natal.'**
  String seasonChristCandle(int total);

  /// No description provided for @seasonChristCandleLit.
  ///
  /// In pt, this message translates to:
  /// **'A vela do Natal está acesa.'**
  String get seasonChristCandleLit;

  /// No description provided for @seasonDayLine.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day} · {title}'**
  String seasonDayLine(int day, String title);

  /// No description provided for @seasonDayMissed.
  ///
  /// In pt, this message translates to:
  /// **'Ainda dá para caminhar'**
  String get seasonDayMissed;

  /// No description provided for @seasonDayOf.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day} de {total}'**
  String seasonDayOf(String day, int total);

  /// No description provided for @seasonDayTrailLocked.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day} · {trail}'**
  String seasonDayTrailLocked(int day, String trail);

  /// No description provided for @seasonDaysWalked.
  ///
  /// In pt, this message translates to:
  /// **'{done} / {total} dias caminhados'**
  String seasonDaysWalked(int done, int total);

  /// No description provided for @seasonEnded.
  ///
  /// In pt, this message translates to:
  /// **'Estação encerrada'**
  String get seasonEnded;

  /// Selo da estação aberta a todos (Advento 2026), sem Plus
  ///
  /// In pt, this message translates to:
  /// **'Presente de lançamento'**
  String get seasonGiftTag;

  /// No description provided for @seasonHowItWorks.
  ///
  /// In pt, this message translates to:
  /// **'Como funciona'**
  String get seasonHowItWorks;

  /// No description provided for @seasonOpensIn.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{Abre hoje} =1{Abre amanhã} other{Abre em {days} dias}}'**
  String seasonOpensIn(int days);

  /// No description provided for @seasonPlusFromDay.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+ a partir do dia {day}.'**
  String seasonPlusFromDay(int day);

  /// No description provided for @seasonReviewEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há perguntas desta semana no aparelho. Abra um dia primeiro.'**
  String get seasonReviewEmpty;

  /// No description provided for @seasonReviewMissionIntro.
  ///
  /// In pt, this message translates to:
  /// **'Três perguntas dos textos por onde você já passou.'**
  String get seasonReviewMissionIntro;

  /// No description provided for @seasonReviewMissionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Revisão da semana'**
  String get seasonReviewMissionTitle;

  /// No description provided for @seasonReviewPreparing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando…'**
  String get seasonReviewPreparing;

  /// No description provided for @seasonReviewStart.
  ///
  /// In pt, this message translates to:
  /// **'3 perguntas de revisão'**
  String get seasonReviewStart;

  /// No description provided for @seasonStartsIn.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Começa em 1 dia} other{Começa em {count} dias}}'**
  String seasonStartsIn(int count);

  /// No description provided for @seasonTodayInsight.
  ///
  /// In pt, this message translates to:
  /// **'Hoje: {insight}'**
  String seasonTodayInsight(String insight);

  /// No description provided for @seasonWaitingBody.
  ///
  /// In pt, this message translates to:
  /// **'Aguarde: ela aparece aqui quando estiver perto de abrir.'**
  String get seasonWaitingBody;

  /// No description provided for @seasonWaitingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova trilha especial a caminho'**
  String get seasonWaitingTitle;

  /// No description provided for @seasonWalkAdvento2026Day01Insight.
  ///
  /// In pt, this message translates to:
  /// **'Deus se aproximou'**
  String get seasonWalkAdvento2026Day01Insight;

  /// No description provided for @seasonWalkAdvento2026Day01Title.
  ///
  /// In pt, this message translates to:
  /// **'O Verbo se fez carne'**
  String get seasonWalkAdvento2026Day01Title;

  /// No description provided for @seasonWalkAdvento2026Day02Insight.
  ///
  /// In pt, this message translates to:
  /// **'Deus é o centro, não eu'**
  String get seasonWalkAdvento2026Day02Insight;

  /// No description provided for @seasonWalkAdvento2026Day02Title.
  ///
  /// In pt, this message translates to:
  /// **'No princípio'**
  String get seasonWalkAdvento2026Day02Title;

  /// No description provided for @seasonWalkAdvento2026Day03Insight.
  ///
  /// In pt, this message translates to:
  /// **'Fomos feitos para refletir'**
  String get seasonWalkAdvento2026Day03Insight;

  /// No description provided for @seasonWalkAdvento2026Day03Title.
  ///
  /// In pt, this message translates to:
  /// **'Imagem'**
  String get seasonWalkAdvento2026Day03Title;

  /// No description provided for @seasonWalkAdvento2026Day04Insight.
  ///
  /// In pt, this message translates to:
  /// **'A fé anda quando Deus chama'**
  String get seasonWalkAdvento2026Day04Insight;

  /// No description provided for @seasonWalkAdvento2026Day04Title.
  ///
  /// In pt, this message translates to:
  /// **'Chamado'**
  String get seasonWalkAdvento2026Day04Title;

  /// No description provided for @seasonWalkAdvento2026Day05Insight.
  ///
  /// In pt, this message translates to:
  /// **'A promessa é maior que o medo'**
  String get seasonWalkAdvento2026Day05Insight;

  /// No description provided for @seasonWalkAdvento2026Day05Title.
  ///
  /// In pt, this message translates to:
  /// **'Estrelas'**
  String get seasonWalkAdvento2026Day05Title;

  /// No description provided for @seasonWalkAdvento2026Day06Insight.
  ///
  /// In pt, this message translates to:
  /// **'Deus proverá o cordeiro'**
  String get seasonWalkAdvento2026Day06Insight;

  /// No description provided for @seasonWalkAdvento2026Day06Title.
  ///
  /// In pt, this message translates to:
  /// **'Moriah'**
  String get seasonWalkAdvento2026Day06Title;

  /// No description provided for @seasonWalkAdvento2026Day07Insight.
  ///
  /// In pt, this message translates to:
  /// **'Deus levanta libertador'**
  String get seasonWalkAdvento2026Day07Insight;

  /// No description provided for @seasonWalkAdvento2026Day07Title.
  ///
  /// In pt, this message translates to:
  /// **'Moisés'**
  String get seasonWalkAdvento2026Day07Title;

  /// No description provided for @seasonWalkAdvento2026Day08Insight.
  ///
  /// In pt, this message translates to:
  /// **'O sangue guarda a casa'**
  String get seasonWalkAdvento2026Day08Insight;

  /// No description provided for @seasonWalkAdvento2026Day08Title.
  ///
  /// In pt, this message translates to:
  /// **'Páscoa'**
  String get seasonWalkAdvento2026Day08Title;

  /// No description provided for @seasonWalkAdvento2026Day09Insight.
  ///
  /// In pt, this message translates to:
  /// **'O Reino tem voz'**
  String get seasonWalkAdvento2026Day09Insight;

  /// No description provided for @seasonWalkAdvento2026Day09Title.
  ///
  /// In pt, this message translates to:
  /// **'O Rei no monte'**
  String get seasonWalkAdvento2026Day09Title;

  /// No description provided for @seasonWalkAdvento2026Day10Insight.
  ///
  /// In pt, this message translates to:
  /// **'O Reino cabe no vazio'**
  String get seasonWalkAdvento2026Day10Insight;

  /// No description provided for @seasonWalkAdvento2026Day10Title.
  ///
  /// In pt, this message translates to:
  /// **'Pobres de espírito'**
  String get seasonWalkAdvento2026Day10Title;

  /// No description provided for @seasonWalkAdvento2026Day11Insight.
  ///
  /// In pt, this message translates to:
  /// **'Há conforto para quem chora'**
  String get seasonWalkAdvento2026Day11Insight;

  /// No description provided for @seasonWalkAdvento2026Day11Title.
  ///
  /// In pt, this message translates to:
  /// **'Os que choram'**
  String get seasonWalkAdvento2026Day11Title;

  /// No description provided for @seasonWalkAdvento2026Day12Insight.
  ///
  /// In pt, this message translates to:
  /// **'Shalom é missão'**
  String get seasonWalkAdvento2026Day12Insight;

  /// No description provided for @seasonWalkAdvento2026Day12Title.
  ///
  /// In pt, this message translates to:
  /// **'Pacificadores'**
  String get seasonWalkAdvento2026Day12Title;

  /// No description provided for @seasonWalkAdvento2026Day13Insight.
  ///
  /// In pt, this message translates to:
  /// **'O céu se abre sobre o Filho'**
  String get seasonWalkAdvento2026Day13Insight;

  /// No description provided for @seasonWalkAdvento2026Day13Title.
  ///
  /// In pt, this message translates to:
  /// **'Batismo'**
  String get seasonWalkAdvento2026Day13Title;

  /// No description provided for @seasonWalkAdvento2026Day14Insight.
  ///
  /// In pt, this message translates to:
  /// **'O monte ensina o Reino'**
  String get seasonWalkAdvento2026Day14Insight;

  /// No description provided for @seasonWalkAdvento2026Day14Title.
  ///
  /// In pt, this message translates to:
  /// **'Sermão'**
  String get seasonWalkAdvento2026Day14Title;

  /// No description provided for @seasonWalkAdvento2026Day15Insight.
  ///
  /// In pt, this message translates to:
  /// **'Orar é pedir o Reino'**
  String get seasonWalkAdvento2026Day15Insight;

  /// No description provided for @seasonWalkAdvento2026Day15Title.
  ///
  /// In pt, this message translates to:
  /// **'Pai nosso'**
  String get seasonWalkAdvento2026Day15Title;

  /// No description provided for @seasonWalkAdvento2026Day16Insight.
  ///
  /// In pt, this message translates to:
  /// **'Nada me faltará'**
  String get seasonWalkAdvento2026Day16Insight;

  /// No description provided for @seasonWalkAdvento2026Day16Title.
  ///
  /// In pt, this message translates to:
  /// **'Meu pastor'**
  String get seasonWalkAdvento2026Day16Title;

  /// No description provided for @seasonWalkAdvento2026Day17Insight.
  ///
  /// In pt, this message translates to:
  /// **'Cristo desceu até a cruz'**
  String get seasonWalkAdvento2026Day17Insight;

  /// No description provided for @seasonWalkAdvento2026Day17Title.
  ///
  /// In pt, this message translates to:
  /// **'Humildade'**
  String get seasonWalkAdvento2026Day17Title;

  /// No description provided for @seasonWalkAdvento2026Day18Insight.
  ///
  /// In pt, this message translates to:
  /// **'O Reino se escuta em história'**
  String get seasonWalkAdvento2026Day18Insight;

  /// No description provided for @seasonWalkAdvento2026Day18Title.
  ///
  /// In pt, this message translates to:
  /// **'Parábolas'**
  String get seasonWalkAdvento2026Day18Title;

  /// No description provided for @seasonWalkAdvento2026Day19Insight.
  ///
  /// In pt, this message translates to:
  /// **'O Reino toca o corpo'**
  String get seasonWalkAdvento2026Day19Insight;

  /// No description provided for @seasonWalkAdvento2026Day19Title.
  ///
  /// In pt, this message translates to:
  /// **'Milagres'**
  String get seasonWalkAdvento2026Day19Title;

  /// No description provided for @seasonWalkAdvento2026Day20Insight.
  ///
  /// In pt, this message translates to:
  /// **'O tesouro puxa o coração'**
  String get seasonWalkAdvento2026Day20Insight;

  /// No description provided for @seasonWalkAdvento2026Day20Title.
  ///
  /// In pt, this message translates to:
  /// **'Ansiedade'**
  String get seasonWalkAdvento2026Day20Title;

  /// No description provided for @seasonWalkAdvento2026Day21Insight.
  ///
  /// In pt, this message translates to:
  /// **'O pão antecipa a entrega'**
  String get seasonWalkAdvento2026Day21Insight;

  /// No description provided for @seasonWalkAdvento2026Day21Title.
  ///
  /// In pt, this message translates to:
  /// **'Ceia'**
  String get seasonWalkAdvento2026Day21Title;

  /// No description provided for @seasonWalkAdvento2026Day22Insight.
  ///
  /// In pt, this message translates to:
  /// **'O Rei reina pregado'**
  String get seasonWalkAdvento2026Day22Insight;

  /// No description provided for @seasonWalkAdvento2026Day22Title.
  ///
  /// In pt, this message translates to:
  /// **'Cruz'**
  String get seasonWalkAdvento2026Day22Title;

  /// No description provided for @seasonWalkAdvento2026Day23Insight.
  ///
  /// In pt, this message translates to:
  /// **'A espera não foi vã'**
  String get seasonWalkAdvento2026Day23Insight;

  /// No description provided for @seasonWalkAdvento2026Day23Title.
  ///
  /// In pt, this message translates to:
  /// **'Ressurreição'**
  String get seasonWalkAdvento2026Day23Title;

  /// No description provided for @seasonWalkAdvento2026Day24Insight.
  ///
  /// In pt, this message translates to:
  /// **'O sétimo dia é dádiva'**
  String get seasonWalkAdvento2026Day24Insight;

  /// No description provided for @seasonWalkAdvento2026Day24Title.
  ///
  /// In pt, this message translates to:
  /// **'Descanso'**
  String get seasonWalkAdvento2026Day24Title;

  /// No description provided for @seasonWalkAdvento2026Day25Insight.
  ///
  /// In pt, this message translates to:
  /// **'Alegrai-vos no Senhor'**
  String get seasonWalkAdvento2026Day25Insight;

  /// No description provided for @seasonWalkAdvento2026Day25Title.
  ///
  /// In pt, this message translates to:
  /// **'Alegria'**
  String get seasonWalkAdvento2026Day25Title;

  /// No description provided for @seasonWalkAdvento2026Day26Insight.
  ///
  /// In pt, this message translates to:
  /// **'O Rei prometido nasce pequeno'**
  String get seasonWalkAdvento2026Day26Insight;

  /// No description provided for @seasonWalkAdvento2026Day26Title.
  ///
  /// In pt, this message translates to:
  /// **'A pequena Belém'**
  String get seasonWalkAdvento2026Day26Title;

  /// No description provided for @seasonWalkAdvento2026Subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Espera do Verbo · uma cena por dia'**
  String get seasonWalkAdvento2026Subtitle;

  /// No description provided for @seasonWeek.
  ///
  /// In pt, this message translates to:
  /// **'Semana {week}'**
  String seasonWeek(int week);

  /// No description provided for @seasonWeekCandle.
  ///
  /// In pt, this message translates to:
  /// **'Semana {week} · {candle}'**
  String seasonWeekCandle(int week, String candle);

  /// No description provided for @seasonWeekInsightsHeader.
  ///
  /// In pt, this message translates to:
  /// **'Os 7 “Hoje:” desta semana'**
  String get seasonWeekInsightsHeader;

  /// No description provided for @seasonWeekReview.
  ///
  /// In pt, this message translates to:
  /// **'Revisão da semana'**
  String get seasonWeekReview;

  /// No description provided for @seasonWeekReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Revisão da semana {week}'**
  String seasonWeekReviewTitle(int week);

  /// No description provided for @setPieceCrossingEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Travessia'**
  String get setPieceCrossingEyebrow;

  /// No description provided for @setPieceSeasonEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Nova estação'**
  String get setPieceSeasonEyebrow;

  /// No description provided for @setPieceStreakEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Sequência'**
  String get setPieceStreakEyebrow;

  /// No description provided for @setPieceStreakGoalLine.
  ///
  /// In pt, this message translates to:
  /// **'Compromisso cumprido. Agora é seguir caminhando.'**
  String get setPieceStreakGoalLine;

  /// No description provided for @setPieceStreakLine.
  ///
  /// In pt, this message translates to:
  /// **'{count} dias de sequência no caminho.'**
  String setPieceStreakLine(int count);

  /// No description provided for @setPieceStreakTitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String setPieceStreakTitle(int count);

  /// No description provided for @setPieceTrailEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Trilha concluída'**
  String get setPieceTrailEyebrow;

  /// No description provided for @setPieceTrailLine.
  ///
  /// In pt, this message translates to:
  /// **'Você chegou ao fim no modo {mode}.'**
  String setPieceTrailLine(String mode);

  /// No description provided for @setPieceTrailLineBase.
  ///
  /// In pt, this message translates to:
  /// **'Você chegou ao fim desta trilha.'**
  String get setPieceTrailLineBase;

  /// No description provided for @settingsAbout.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get settingsAbout;

  /// No description provided for @settingsAboutPage.
  ///
  /// In pt, this message translates to:
  /// **'Conheça o Stway'**
  String get settingsAboutPage;

  /// No description provided for @settingsAboutPageSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Nome, missão, visão e valores'**
  String get settingsAboutPageSubtitle;

  /// No description provided for @settingsAboutSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Aprenda a Bíblia em cenas curtas, no seu ritmo.'**
  String get settingsAboutSubtitle;

  /// No description provided for @settingsAboutTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sobre o Stway'**
  String get settingsAboutTitle;

  /// No description provided for @settingsAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get settingsAccount;

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get settingsAppearanceTitle;

  /// Settings: acerto segue sozinho após a contagem
  ///
  /// In pt, this message translates to:
  /// **'Avançar sozinho'**
  String get settingsAutoAdvance;

  /// No description provided for @settingsAutoAdvanceOn.
  ///
  /// In pt, this message translates to:
  /// **'Nas cenas, ao acertar, a próxima pergunta abre sozinha em {seconds} s.'**
  String settingsAutoAdvanceOn(int seconds);

  /// Settings: label over the live preview of the Continue button
  ///
  /// In pt, this message translates to:
  /// **'ASSIM FICA DEPOIS DE UM ACERTO'**
  String get settingsAutoAdvancePreview;

  /// No description provided for @settingsAutoAdvanceSeconds.
  ///
  /// In pt, this message translates to:
  /// **'{seconds} s'**
  String settingsAutoAdvanceSeconds(int seconds);

  /// No description provided for @settingsAutoAdvanceTimeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tempo da contagem'**
  String get settingsAutoAdvanceTimeLabel;

  /// No description provided for @settingsBackupInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Backup inválido.'**
  String get settingsBackupInvalid;

  /// No description provided for @settingsBackupSheetBody.
  ///
  /// In pt, this message translates to:
  /// **'Exporte o progresso como texto, ou copie um backup e toque em restaurar.'**
  String get settingsBackupSheetBody;

  /// No description provided for @settingsBackupSubject.
  ///
  /// In pt, this message translates to:
  /// **'Backup Stway'**
  String get settingsBackupSubject;

  /// No description provided for @settingsBlockedEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Você não bloqueou ninguém.'**
  String get settingsBlockedEmpty;

  /// No description provided for @settingsBlockedPeople.
  ///
  /// In pt, this message translates to:
  /// **'Pessoas bloqueadas'**
  String get settingsBlockedPeople;

  /// No description provided for @settingsBlockedPeopleSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Ninguém bloqueado} =1{1 pessoa} other{{count} pessoas}}'**
  String settingsBlockedPeopleSubtitle(int count);

  /// No description provided for @settingsCheckUpdate.
  ///
  /// In pt, this message translates to:
  /// **'Procurar atualização'**
  String get settingsCheckUpdate;

  /// No description provided for @settingsCheckingUpdate.
  ///
  /// In pt, this message translates to:
  /// **'Procurando atualização…'**
  String get settingsCheckingUpdate;

  /// No description provided for @settingsCreditsRowSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Textos bíblicos e ferramentas'**
  String get settingsCreditsRowSubtitle;

  /// No description provided for @settingsCreditsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Textos bíblicos e ferramentas usados no Stway.'**
  String get settingsCreditsSubtitle;

  /// No description provided for @settingsCreditsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Traduções e créditos'**
  String get settingsCreditsTitle;

  /// No description provided for @settingsDailyReminder.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete diário'**
  String get settingsDailyReminder;

  /// No description provided for @settingsDangerSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Não tem como desfazer.'**
  String get settingsDangerSubtitle;

  /// No description provided for @settingsDangerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar dados'**
  String get settingsDangerTitle;

  /// No description provided for @settingsDataTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados'**
  String get settingsDataTitle;

  /// No description provided for @settingsDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String settingsDays(int count);

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In pt, this message translates to:
  /// **'Excluir conta'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Apaga a conta e os dados na nuvem · pede confirmação'**
  String get settingsDeleteAccountSubtitle;

  /// No description provided for @settingsDeleteProgress.
  ///
  /// In pt, this message translates to:
  /// **'Apagar progresso'**
  String get settingsDeleteProgress;

  /// No description provided for @settingsDeleteProgressSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Apaga o progresso de vez · pede confirmação'**
  String get settingsDeleteProgressSubtitle;

  /// No description provided for @settingsDeviceId.
  ///
  /// In pt, this message translates to:
  /// **'Dispositivo · {id}'**
  String settingsDeviceId(String id);

  /// No description provided for @settingsDeviceOnly.
  ///
  /// In pt, this message translates to:
  /// **'Só neste aparelho'**
  String get settingsDeviceOnly;

  /// No description provided for @settingsExport.
  ///
  /// In pt, this message translates to:
  /// **'Exportar'**
  String get settingsExport;

  /// No description provided for @settingsFontExtra.
  ///
  /// In pt, this message translates to:
  /// **'Extra'**
  String get settingsFontExtra;

  /// No description provided for @settingsFontLarge.
  ///
  /// In pt, this message translates to:
  /// **'Grande'**
  String get settingsFontLarge;

  /// No description provided for @settingsFontMedium.
  ///
  /// In pt, this message translates to:
  /// **'Médio'**
  String get settingsFontMedium;

  /// No description provided for @settingsFontSmall.
  ///
  /// In pt, this message translates to:
  /// **'Pequeno'**
  String get settingsFontSmall;

  /// No description provided for @settingsGenesisTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gênesis 1–11'**
  String get settingsGenesisTitle;

  /// Botão nos Ajustes para visitante
  ///
  /// In pt, this message translates to:
  /// **'Entrar e salvar minha caminhada'**
  String get settingsGuestSignIn;

  /// No description provided for @settingsHelpSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Rever como tudo funciona ou contar o que deu errado.'**
  String get settingsHelpSubtitle;

  /// Settings > Preferences: card with replay intro, replay scene guide and report a problem
  ///
  /// In pt, this message translates to:
  /// **'Ajuda'**
  String get settingsHelpTitle;

  /// No description provided for @settingsInCloud.
  ///
  /// In pt, this message translates to:
  /// **'Na nuvem'**
  String get settingsInCloud;

  /// No description provided for @settingsIntentHint.
  ///
  /// In pt, this message translates to:
  /// **'Define a trilha de entrada. Depois, o app segue a última trilha que você andou.'**
  String get settingsIntentHint;

  /// No description provided for @settingsIntentLabel.
  ///
  /// In pt, this message translates to:
  /// **'Seu motivo'**
  String get settingsIntentLabel;

  /// No description provided for @settingsIntentNone.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não escolhido'**
  String get settingsIntentNone;

  /// No description provided for @settingsIntros.
  ///
  /// In pt, this message translates to:
  /// **'Telas de apresentação'**
  String get settingsIntros;

  /// No description provided for @settingsIntrosSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Juntos e Fornalha explicam as regras ao abrir'**
  String get settingsIntrosSubtitle;

  /// No description provided for @settingsLastBackup.
  ///
  /// In pt, this message translates to:
  /// **'Último backup · {date}'**
  String settingsLastBackup(String date);

  /// No description provided for @settingsLastShort.
  ///
  /// In pt, this message translates to:
  /// **'Último · {date}'**
  String settingsLastShort(String date);

  /// No description provided for @settingsManifesto.
  ///
  /// In pt, this message translates to:
  /// **'Nosso manifesto'**
  String get settingsManifesto;

  /// No description provided for @settingsManifestoSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'No que cremos e o dízimo do Stway'**
  String get settingsManifestoSubtitle;

  /// No description provided for @settingsManualBackup.
  ///
  /// In pt, this message translates to:
  /// **'Backup manual'**
  String get settingsManualBackup;

  /// No description provided for @settingsManualBackupSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Exportar ou restaurar o progresso'**
  String get settingsManualBackupSubtitle;

  /// No description provided for @settingsPasteBackupFirst.
  ///
  /// In pt, this message translates to:
  /// **'Cole o backup na área de transferência primeiro.'**
  String get settingsPasteBackupFirst;

  /// No description provided for @settingsPlusFreeBadge.
  ///
  /// In pt, this message translates to:
  /// **'Grátis'**
  String get settingsPlusFreeBadge;

  /// No description provided for @settingsPlusLaunchFree.
  ///
  /// In pt, this message translates to:
  /// **'Grátis no lançamento até {date}'**
  String settingsPlusLaunchFree(String date);

  /// No description provided for @settingsPlusSubscribe.
  ///
  /// In pt, this message translates to:
  /// **'Assinar o Peregrino+'**
  String get settingsPlusSubscribe;

  /// No description provided for @settingsPlusTeaser.
  ///
  /// In pt, this message translates to:
  /// **'Trilhas da estação, planos de leitura e revisão da semana'**
  String get settingsPlusTeaser;

  /// No description provided for @settingsProgressInCloud.
  ///
  /// In pt, this message translates to:
  /// **'Progresso na nuvem'**
  String get settingsProgressInCloud;

  /// No description provided for @settingsProgressRestored.
  ///
  /// In pt, this message translates to:
  /// **'Progresso restaurado.'**
  String get settingsProgressRestored;

  /// No description provided for @settingsRateApp.
  ///
  /// In pt, this message translates to:
  /// **'Avaliar o STWAY'**
  String get settingsRateApp;

  /// No description provided for @settingsRateAppSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Deixe sua nota na loja'**
  String get settingsRateAppSubtitle;

  /// No description provided for @settingsReminderAt.
  ///
  /// In pt, this message translates to:
  /// **'Às {hour}h · toque para mudar'**
  String settingsReminderAt(int hour);

  /// No description provided for @settingsRemindersTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes'**
  String get settingsRemindersTitle;

  /// No description provided for @settingsReplayIntro.
  ///
  /// In pt, this message translates to:
  /// **'Rever introdução'**
  String get settingsReplayIntro;

  /// No description provided for @settingsReplayIntroSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'A apresentação do começo, de novo'**
  String get settingsReplayIntroSubtitle;

  /// No description provided for @settingsReplaySceneGuide.
  ///
  /// In pt, this message translates to:
  /// **'Rever o guia da cena'**
  String get settingsReplaySceneGuide;

  /// No description provided for @settingsReplaySceneGuideSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O Anan mostra de novo como a cena funciona'**
  String get settingsReplaySceneGuideSubtitle;

  /// No description provided for @settingsReplaySceneGuideToast.
  ///
  /// In pt, this message translates to:
  /// **'Na próxima cena, o Anan te guia de novo.'**
  String get settingsReplaySceneGuideToast;

  /// No description provided for @settingsReportProblem.
  ///
  /// In pt, this message translates to:
  /// **'Relatar um problema'**
  String get settingsReportProblem;

  /// No description provided for @settingsReportProblemSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Algo não funcionou? Conte para nós'**
  String get settingsReportProblemSubtitle;

  /// No description provided for @settingsRestoreFromClipboard.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar da área de transferência'**
  String get settingsRestoreFromClipboard;

  /// No description provided for @settingsSampleVerse.
  ///
  /// In pt, this message translates to:
  /// **'No princípio, criou Deus os céus e a terra.'**
  String get settingsSampleVerse;

  /// No description provided for @settingsSaveName.
  ///
  /// In pt, this message translates to:
  /// **'Salvar nome'**
  String get settingsSaveName;

  /// No description provided for @settingsSavedInCloud.
  ///
  /// In pt, this message translates to:
  /// **'Salvo na nuvem · {date}'**
  String settingsSavedInCloud(String date);

  /// No description provided for @settingsScenes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena} other{{count} cenas}}'**
  String settingsScenes(int count);

  /// No description provided for @settingsScenesPerDay.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena por dia} other{{count} cenas por dia}}'**
  String settingsScenesPerDay(int count);

  /// No description provided for @settingsSignInAgain.
  ///
  /// In pt, this message translates to:
  /// **'Entre de novo para sincronizar o progresso.'**
  String get settingsSignInAgain;

  /// No description provided for @settingsSignOut.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível sair. Tente de novo.'**
  String get settingsSignOutFailed;

  /// No description provided for @settingsSignOutSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Limpa este aparelho · o progresso fica na nuvem'**
  String get settingsSignOutSubtitle;

  /// No description provided for @settingsSignedInAs.
  ///
  /// In pt, this message translates to:
  /// **'Conectado como {email}'**
  String settingsSignedInAs(String email);

  /// No description provided for @settingsSounds.
  ///
  /// In pt, this message translates to:
  /// **'Sons'**
  String get settingsSounds;

  /// No description provided for @settingsSoundsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Efeitos nas cenas'**
  String get settingsSoundsSubtitle;

  /// No description provided for @settingsStreakGoalHint.
  ///
  /// In pt, this message translates to:
  /// **'Até quantos dias você quer levar sua sequência.'**
  String get settingsStreakGoalHint;

  /// No description provided for @settingsStreakGoalLabel.
  ///
  /// In pt, this message translates to:
  /// **'Compromisso de sequência'**
  String get settingsStreakGoalLabel;

  /// No description provided for @settingsStudyAttribution.
  ///
  /// In pt, this message translates to:
  /// **'Original (Strong) — {attribution}'**
  String settingsStudyAttribution(String attribution);

  /// No description provided for @settingsStudySubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O modo das cenas e o seu motivo.'**
  String get settingsStudySubtitle;

  /// Settings: card with mode, intent and auto advance
  ///
  /// In pt, this message translates to:
  /// **'Como você caminha'**
  String get settingsStudyTitle;

  /// No description provided for @settingsSubscriptionActive.
  ///
  /// In pt, this message translates to:
  /// **'Assinatura ativa'**
  String get settingsSubscriptionActive;

  /// No description provided for @settingsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Conta, aparência e lembretes'**
  String get settingsSubtitle;

  /// No description provided for @settingsSupport.
  ///
  /// In pt, this message translates to:
  /// **'Ajude a continuar'**
  String get settingsSupport;

  /// No description provided for @settingsTabAbout.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get settingsTabAbout;

  /// No description provided for @settingsTabAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get settingsTabAccount;

  /// No description provided for @settingsTabPreferences.
  ///
  /// In pt, this message translates to:
  /// **'Preferências'**
  String get settingsTabPreferences;

  /// No description provided for @settingsTextSize.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho do texto'**
  String get settingsTextSize;

  /// No description provided for @settingsTextSizeHint.
  ///
  /// In pt, this message translates to:
  /// **'O versículo abaixo muda junto.'**
  String get settingsTextSizeHint;

  /// No description provided for @settingsThemeAuto.
  ///
  /// In pt, this message translates to:
  /// **'Automático'**
  String get settingsThemeAuto;

  /// No description provided for @settingsThemeBlurbAuto.
  ///
  /// In pt, this message translates to:
  /// **'Manhã, tarde e noite acompanham o horário do seu dia.'**
  String get settingsThemeBlurbAuto;

  /// No description provided for @settingsThemeBlurbDark.
  ///
  /// In pt, this message translates to:
  /// **'Céu de noite: menos brilho para ler antes de dormir.'**
  String get settingsThemeBlurbDark;

  /// No description provided for @settingsThemeBlurbLight.
  ///
  /// In pt, this message translates to:
  /// **'Papel claro e céu de manhã — bom para ler de dia.'**
  String get settingsThemeBlurbLight;

  /// No description provided for @settingsThemeBlurbMedium.
  ///
  /// In pt, this message translates to:
  /// **'Meia-luz azul: descansa os olhos sem apagar a tela.'**
  String get settingsThemeBlurbMedium;

  /// No description provided for @settingsThemeCaptionAuto.
  ///
  /// In pt, this message translates to:
  /// **'Muda com o horário'**
  String get settingsThemeCaptionAuto;

  /// No description provided for @settingsThemeCaptionDark.
  ///
  /// In pt, this message translates to:
  /// **'Sempre escuro'**
  String get settingsThemeCaptionDark;

  /// No description provided for @settingsThemeCaptionLight.
  ///
  /// In pt, this message translates to:
  /// **'Sempre claro'**
  String get settingsThemeCaptionLight;

  /// No description provided for @settingsThemeCaptionMedium.
  ///
  /// In pt, this message translates to:
  /// **'Sempre em meia-luz'**
  String get settingsThemeCaptionMedium;

  /// No description provided for @settingsThemeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeHint.
  ///
  /// In pt, this message translates to:
  /// **'Um tema fixo, ou automático conforme o horário.'**
  String get settingsThemeHint;

  /// No description provided for @settingsThemeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tema'**
  String get settingsThemeLabel;

  /// No description provided for @settingsThemeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeMedium.
  ///
  /// In pt, this message translates to:
  /// **'Médio'**
  String get settingsThemeMedium;

  /// No description provided for @settingsThemeOrdinal.
  ///
  /// In pt, this message translates to:
  /// **'Tema {ordinal}'**
  String settingsThemeOrdinal(String ordinal);

  /// No description provided for @settingsThemeSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como você quer ver o app?'**
  String get settingsThemeSheetTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsUpToDate.
  ///
  /// In pt, this message translates to:
  /// **'Você está na versão mais recente · {version}'**
  String settingsUpToDate(String version);

  /// No description provided for @settingsVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get settingsVersion;

  /// No description provided for @settingsWhatsNew.
  ///
  /// In pt, this message translates to:
  /// **'Novidades'**
  String get settingsWhatsNew;

  /// No description provided for @settingsWhatsNewSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O que chegou nesta versão'**
  String get settingsWhatsNewSubtitle;

  /// No description provided for @settingsYourName.
  ///
  /// In pt, this message translates to:
  /// **'Seu nome'**
  String get settingsYourName;

  /// No description provided for @shellReferralBonus.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Seu convite valeu +{steps} passos} other{Seus convites valeram +{steps} passos}}'**
  String shellReferralBonus(int count, int steps);

  /// No description provided for @shellTogetherSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Companhia · Desafio · Caravana · Grupos'**
  String get shellTogetherSubtitle;

  /// No description provided for @shellTrailsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O mapa da jornada'**
  String get shellTrailsSubtitle;

  /// No description provided for @splashPreparing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando sua jornada…'**
  String get splashPreparing;

  /// Pílula do palco do gesto: ouvir o trecho em voz alta
  ///
  /// In pt, this message translates to:
  /// **'Ouvir'**
  String get stageListenShort;

  /// No description provided for @storeRatingBody.
  ///
  /// In pt, this message translates to:
  /// **'Sua avaliação na loja ajuda outras pessoas a acharem o caminho. Leva menos de um minuto.'**
  String get storeRatingBody;

  /// No description provided for @storeRatingCta.
  ///
  /// In pt, this message translates to:
  /// **'Avaliar na loja'**
  String get storeRatingCta;

  /// No description provided for @storeRatingEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Avaliar'**
  String get storeRatingEyebrow;

  /// No description provided for @storeRatingOpenFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para abrir a loja agora.'**
  String get storeRatingOpenFailed;

  /// No description provided for @storeRatingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Que tal avaliar o STWAY?'**
  String get storeRatingTitle;

  /// No description provided for @streakDayEmpty.
  ///
  /// In pt, this message translates to:
  /// **'sem cena'**
  String get streakDayEmpty;

  /// No description provided for @streakDayFrozen.
  ///
  /// In pt, this message translates to:
  /// **'protegido pelo gelo'**
  String get streakDayFrozen;

  /// No description provided for @streakDayRepaired.
  ///
  /// In pt, this message translates to:
  /// **'recuperado'**
  String get streakDayRepaired;

  /// No description provided for @streakDaySemantics.
  ///
  /// In pt, this message translates to:
  /// **'{day}: {status}'**
  String streakDaySemantics(String day, String status);

  /// No description provided for @streakDayTodaySemantics.
  ///
  /// In pt, this message translates to:
  /// **'Hoje, {day}: {status}'**
  String streakDayTodaySemantics(String day, String status);

  /// No description provided for @streakRepairAction.
  ///
  /// In pt, this message translates to:
  /// **'Recuperar'**
  String get streakRepairAction;

  /// No description provided for @streakRepairBody.
  ///
  /// In pt, this message translates to:
  /// **'{broken, plural, =1{Sua sequência de 1 dia recomeçou, e tudo bem. Se quiser, ela volta para {restored} dias. Dá para fazer isso 1× por mês.} other{Sua sequência de {broken} dias recomeçou, e tudo bem. Se quiser, ela volta para {restored} dias. Dá para fazer isso 1× por mês.}}'**
  String streakRepairBody(int broken, int restored);

  /// No description provided for @streakRepairCanReturn.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia ainda pode voltar} other{{count} dias ainda podem voltar}}'**
  String streakRepairCanReturn(int count);

  /// No description provided for @streakRepairContinueWith.
  ///
  /// In pt, this message translates to:
  /// **'Continue com {count} · 1× neste mês'**
  String streakRepairContinueWith(int count);

  /// No description provided for @streakRepairDismiss.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Ficar com 1 dia} other{Ficar com {count} dias}}'**
  String streakRepairDismiss(int count);

  /// No description provided for @streakRepairDone.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Sequência de volta · 1 dia} other{Sequência de volta · {count} dias}}'**
  String streakRepairDone(int count);

  /// No description provided for @streakRepairTitle.
  ///
  /// In pt, this message translates to:
  /// **'Que bom te ver de volta'**
  String get streakRepairTitle;

  /// Share text the user sends to friends. {signature} is empty or a new line with the user's name.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{🔥 1 dia no Stway!\n\nEstou aprendendo a Bíblia em cenas curtas — {steps} passos até agora.{signature}\n\nBaixe o Stway e venha junto.} other{🔥 {count} dias no Stway!\n\nEstou aprendendo a Bíblia em cenas curtas — {steps} passos até agora.{signature}\n\nBaixe o Stway e venha junto.}}'**
  String streakShareDays(int count, int steps, String signature);

  /// No description provided for @streakShareStart.
  ///
  /// In pt, this message translates to:
  /// **'🔥 Comecei a aprender a Bíblia com o Stway.{signature}\n\nBaixe o Stway e venha junto.'**
  String streakShareStart(String signature);

  /// No description provided for @streakShareSteps.
  ///
  /// In pt, this message translates to:
  /// **'🔥 Estou aprendendo a Bíblia no Stway — {steps} passos até agora.{signature}\n\nBaixe o Stway e venha junto.'**
  String streakShareSteps(int steps, String signature);

  /// No description provided for @streakShareSubject.
  ///
  /// In pt, this message translates to:
  /// **'Minha sequência no Stway'**
  String get streakShareSubject;

  /// No description provided for @streakShareTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar sequência'**
  String get streakShareTooltip;

  /// No description provided for @strongKindConjunction.
  ///
  /// In pt, this message translates to:
  /// **'Conjunção'**
  String get strongKindConjunction;

  /// No description provided for @strongKindGreek.
  ///
  /// In pt, this message translates to:
  /// **'Grego'**
  String get strongKindGreek;

  /// No description provided for @strongKindHebrew.
  ///
  /// In pt, this message translates to:
  /// **'Hebraico'**
  String get strongKindHebrew;

  /// No description provided for @strongKindParticle.
  ///
  /// In pt, this message translates to:
  /// **'Partícula'**
  String get strongKindParticle;

  /// No description provided for @strongKindPrefix.
  ///
  /// In pt, this message translates to:
  /// **'Prefixo'**
  String get strongKindPrefix;

  /// No description provided for @strongKindPronoun.
  ///
  /// In pt, this message translates to:
  /// **'Pronome'**
  String get strongKindPronoun;

  /// No description provided for @strongKindPunctuation.
  ///
  /// In pt, this message translates to:
  /// **'Pontuação'**
  String get strongKindPunctuation;

  /// No description provided for @strongKindSuffix.
  ///
  /// In pt, this message translates to:
  /// **'Sufixo'**
  String get strongKindSuffix;

  /// No description provided for @strongNoteConjunction.
  ///
  /// In pt, this message translates to:
  /// **'Conjunção prefixada (vav). O sentido está no verbo ou no nome que ela liga.'**
  String get strongNoteConjunction;

  /// No description provided for @strongNoteParticle.
  ///
  /// In pt, this message translates to:
  /// **'Partícula gramatical do sistema STEP, não um número Strong clássico.'**
  String get strongNoteParticle;

  /// No description provided for @strongNotePrefix.
  ///
  /// In pt, this message translates to:
  /// **'Preposição ou artigo inseparável — cola-se à palavra seguinte. Não é verbete do Strong clássico.'**
  String get strongNotePrefix;

  /// No description provided for @strongNotePronoun.
  ///
  /// In pt, this message translates to:
  /// **'Pronome sufixado: quem recebe ou possui o que a palavra diz.'**
  String get strongNotePronoun;

  /// No description provided for @strongNotePunctuation.
  ///
  /// In pt, this message translates to:
  /// **'Marca de leitura do texto hebraico, não uma palavra.'**
  String get strongNotePunctuation;

  /// No description provided for @strongNoteSuffix.
  ///
  /// In pt, this message translates to:
  /// **'Terminação gramatical, não um verbete de dicionário.'**
  String get strongNoteSuffix;

  /// No description provided for @studyAnswersOf.
  ///
  /// In pt, this message translates to:
  /// **'{correct} de {total} respostas'**
  String studyAnswersOf(int correct, int total);

  /// No description provided for @studyDepthAnswers.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 resposta} other{{count} respostas}}'**
  String studyDepthAnswers(int count);

  /// No description provided for @studyDepthNext.
  ///
  /// In pt, this message translates to:
  /// **'seu próximo passo'**
  String get studyDepthNext;

  /// No description provided for @studyDepthNone.
  ///
  /// In pt, this message translates to:
  /// **'nenhuma ainda'**
  String get studyDepthNone;

  /// No description provided for @studyDepthTitle.
  ///
  /// In pt, this message translates to:
  /// **'Profundidade'**
  String get studyDepthTitle;

  /// No description provided for @studyDepthToExplore.
  ///
  /// In pt, this message translates to:
  /// **'a explorar'**
  String get studyDepthToExplore;

  /// No description provided for @studyFirstTry.
  ///
  /// In pt, this message translates to:
  /// **'de primeira'**
  String get studyFirstTry;

  /// No description provided for @studyGesturesTapHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque num gesto para treinar só ele.'**
  String get studyGesturesTapHint;

  /// No description provided for @studyGesturesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seus gestos'**
  String get studyGesturesTitle;

  /// No description provided for @studyWeeksEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Jogue uma cena e a barra desta semana acende aqui.'**
  String get studyWeeksEmpty;

  /// No description provided for @studyWeeksTitle.
  ///
  /// In pt, this message translates to:
  /// **'Últimas semanas'**
  String get studyWeeksTitle;

  /// No description provided for @suggestionAuthorEmail.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get suggestionAuthorEmail;

  /// No description provided for @suggestionAuthorEmailHint.
  ///
  /// In pt, this message translates to:
  /// **'nome@email.com'**
  String get suggestionAuthorEmailHint;

  /// No description provided for @suggestionAuthorHintContact.
  ///
  /// In pt, this message translates to:
  /// **'Informe telefone, e-mail ou Instagram.'**
  String get suggestionAuthorHintContact;

  /// No description provided for @suggestionAuthorHintEmail.
  ///
  /// In pt, this message translates to:
  /// **'Confira o e-mail.'**
  String get suggestionAuthorHintEmail;

  /// No description provided for @suggestionAuthorHintInstagram.
  ///
  /// In pt, this message translates to:
  /// **'Confira o Instagram.'**
  String get suggestionAuthorHintInstagram;

  /// No description provided for @suggestionAuthorHintName.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o nome — pelo menos 2 letras.'**
  String get suggestionAuthorHintName;

  /// No description provided for @suggestionAuthorHintPhone.
  ///
  /// In pt, this message translates to:
  /// **'Confira o telefone, com DDD.'**
  String get suggestionAuthorHintPhone;

  /// No description provided for @suggestionAuthorInstagramHint.
  ///
  /// In pt, this message translates to:
  /// **'@usuario'**
  String get suggestionAuthorInstagramHint;

  /// No description provided for @suggestionAuthorName.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get suggestionAuthorName;

  /// No description provided for @suggestionAuthorNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Como a pessoa se apresenta'**
  String get suggestionAuthorNameHint;

  /// No description provided for @suggestionAuthorPhone.
  ///
  /// In pt, this message translates to:
  /// **'Telefone'**
  String get suggestionAuthorPhone;

  /// No description provided for @suggestionAuthorSent.
  ///
  /// In pt, this message translates to:
  /// **'Sugestão enviada. Obrigado por indicar o autor.'**
  String get suggestionAuthorSent;

  /// No description provided for @suggestionAuthorSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem ainda falta no mapa?'**
  String get suggestionAuthorSubtitle;

  /// No description provided for @suggestionAuthorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sugerir um autor'**
  String get suggestionAuthorTitle;

  /// No description provided for @suggestionHintAntigoTestamento.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Salmos, Êxodo, os profetas…'**
  String get suggestionHintAntigoTestamento;

  /// No description provided for @suggestionHintNovoTestamento.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: o Sermão do Monte, Romanos, Atos…'**
  String get suggestionHintNovoTestamento;

  /// No description provided for @suggestionHintOther.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: um tema, um livro ou uma pergunta que ainda falta…'**
  String get suggestionHintOther;

  /// No description provided for @suggestionHintTeologia.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Trindade, hermenêutica, hebraico…'**
  String get suggestionHintTeologia;

  /// No description provided for @suggestionHintVidaCrista.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: oração, jejum, a história da igreja…'**
  String get suggestionHintVidaCrista;

  /// No description provided for @suggestionSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar sugestão'**
  String get suggestionSend;

  /// No description provided for @suggestionSendError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível enviar. Tente de novo.'**
  String get suggestionSendError;

  /// No description provided for @suggestionSending.
  ///
  /// In pt, this message translates to:
  /// **'Enviando…'**
  String get suggestionSending;

  /// No description provided for @suggestionSignInToSend.
  ///
  /// In pt, this message translates to:
  /// **'Entre para enviar a sugestão.'**
  String get suggestionSignInToSend;

  /// No description provided for @suggestionTrailHintBoth.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma coleção e descreva a trilha.'**
  String get suggestionTrailHintBoth;

  /// No description provided for @suggestionTrailHintRealm.
  ///
  /// In pt, this message translates to:
  /// **'Escolha onde essa trilha encaixa.'**
  String get suggestionTrailHintRealm;

  /// No description provided for @suggestionTrailHintText.
  ///
  /// In pt, this message translates to:
  /// **'Escreva a trilha — pelo menos 4 letras.'**
  String get suggestionTrailHintText;

  /// No description provided for @suggestionTrailPlaceholder.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma coleção e descreva a trilha…'**
  String get suggestionTrailPlaceholder;

  /// No description provided for @suggestionTrailRealmLabel.
  ///
  /// In pt, this message translates to:
  /// **'Onde encaixa'**
  String get suggestionTrailRealmLabel;

  /// No description provided for @suggestionTrailSent.
  ///
  /// In pt, this message translates to:
  /// **'Sugestão enviada. Obrigado.'**
  String get suggestionTrailSent;

  /// No description provided for @suggestionTrailSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O que ainda falta no mapa?'**
  String get suggestionTrailSubtitle;

  /// No description provided for @suggestionTrailTextLabel.
  ///
  /// In pt, this message translates to:
  /// **'A trilha'**
  String get suggestionTrailTextLabel;

  /// No description provided for @suggestionTrailTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sugerir uma trilha'**
  String get suggestionTrailTitle;

  /// No description provided for @supportAmount.
  ///
  /// In pt, this message translates to:
  /// **'Apoiar com {price}'**
  String supportAmount(String price);

  /// No description provided for @supportBody.
  ///
  /// In pt, this message translates to:
  /// **'O Stway é grátis para todos. Seu apoio paga servidores e novas trilhas. Não libera nada no app: é um presente, e você ganha o selo de apoiador.'**
  String get supportBody;

  /// No description provided for @supportFinePrint.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento único pela App Store ou Google Play. Não é assinatura.'**
  String get supportFinePrint;

  /// No description provided for @supportHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Ajude o Stway a continuar'**
  String get supportHeadline;

  /// No description provided for @supportThanksBody.
  ///
  /// In pt, this message translates to:
  /// **'Seu apoio ajuda mais gente a caminhar na Palavra. O selo de apoiador já está no seu perfil.'**
  String get supportThanksBody;

  /// No description provided for @supportThanksTitle.
  ///
  /// In pt, this message translates to:
  /// **'Obrigado!'**
  String get supportThanksTitle;

  /// No description provided for @supportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apoiar o Stway'**
  String get supportTitle;

  /// No description provided for @supporterBadge.
  ///
  /// In pt, this message translates to:
  /// **'Apoiador'**
  String get supporterBadge;

  /// No description provided for @takeawaysReadChapter.
  ///
  /// In pt, this message translates to:
  /// **'Ler {chapter} inteiro'**
  String takeawaysReadChapter(String chapter);

  /// No description provided for @takeawaysReviewLabel.
  ///
  /// In pt, this message translates to:
  /// **'Para rever'**
  String get takeawaysReviewLabel;

  /// No description provided for @takeawaysRow.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Você encontrou 1 coisa no texto} other{Você encontrou {count} coisas no texto}}'**
  String takeawaysRow(int count);

  /// No description provided for @takeawaysRowReviewOnly.
  ///
  /// In pt, this message translates to:
  /// **'Veja o que rever no texto'**
  String get takeawaysRowReviewOnly;

  /// No description provided for @takeawaysSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Toque numa frase para estudar o versículo.'**
  String get takeawaysSubtitle;

  /// No description provided for @takeawaysTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que você viu no texto'**
  String get takeawaysTitle;

  /// Rótulo do segundo slide do carrossel Hoje
  ///
  /// In pt, this message translates to:
  /// **'Seu postal'**
  String get todayPostcardSlideHint;

  /// CTA na placa Hoje: imagem da frase do dia
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar esta frase'**
  String get todayShareInsight;

  /// Convite do Anan para compartilhar a frase (variante)
  ///
  /// In pt, this message translates to:
  /// **'Alguém perto de você precisa ouvir isso.'**
  String get todayShareNudgeA;

  /// Convite do Anan para compartilhar a frase (variante)
  ///
  /// In pt, this message translates to:
  /// **'Compartilhe a Palavra. Ela muda vidas.'**
  String get todayShareNudgeB;

  /// Convite do Anan para compartilhar a frase (variante)
  ///
  /// In pt, this message translates to:
  /// **'Leve essa frase a alguém hoje.'**
  String get todayShareNudgeC;

  /// Rótulo do Anan acima do convite para compartilhar
  ///
  /// In pt, this message translates to:
  /// **'Palavra'**
  String get todayShareNudgeMark;

  /// CTA no slide do postal na placa Hoje; abre imagem (grátis) ou vídeo (Plus)
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar postal'**
  String get todaySharePostcard;

  /// No description provided for @tomorrowDayOf.
  ///
  /// In pt, this message translates to:
  /// **'Dia {streak} de {goal}'**
  String tomorrowDayOf(int streak, int goal);

  /// No description provided for @tomorrowLine.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã: {title}'**
  String tomorrowLine(String title);

  /// No description provided for @tomorrowNextTrail.
  ///
  /// In pt, this message translates to:
  /// **'Próxima trilha'**
  String get tomorrowNextTrail;

  /// No description provided for @tomorrowNextTrailOnMap.
  ///
  /// In pt, this message translates to:
  /// **'A próxima trilha já está no mapa.'**
  String get tomorrowNextTrailOnMap;

  /// No description provided for @tomorrowSevenDays.
  ///
  /// In pt, this message translates to:
  /// **'Sete dias. O hábito pegou.'**
  String get tomorrowSevenDays;

  /// No description provided for @tomorrowStoryContinues.
  ///
  /// In pt, this message translates to:
  /// **'A história continua no texto.'**
  String get tomorrowStoryContinues;

  /// No description provided for @tomorrowTodayYouSaw.
  ///
  /// In pt, this message translates to:
  /// **'Hoje você viu'**
  String get tomorrowTodayYouSaw;

  /// No description provided for @tomorrowYesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem: {text}'**
  String tomorrowYesterday(String text);

  /// No description provided for @trailGiftCardBody.
  ///
  /// In pt, this message translates to:
  /// **'Seu passe do mês libera ela inteira para quem você escolher.'**
  String get trailGiftCardBody;

  /// No description provided for @trailGiftCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Dar esta trilha a alguém'**
  String get trailGiftCardTitle;

  /// No description provided for @trailGiftCodeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Cole a mensagem com o link do passe ou digite o código de 8 letras.'**
  String get trailGiftCodeSubtitle;

  /// No description provided for @trailGiftEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Passe de trilha'**
  String get trailGiftEyebrow;

  /// No description provided for @trailGiftFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o passe. Tente de novo.'**
  String get trailGiftFailed;

  /// No description provided for @trailGiftGivePickSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem receber caminha nela inteira, sem pagar e sem prazo.'**
  String get trailGiftGivePickSubtitle;

  /// No description provided for @trailGiftGivePickTitle.
  ///
  /// In pt, this message translates to:
  /// **'Qual trilha você vai liberar?'**
  String get trailGiftGivePickTitle;

  /// No description provided for @trailGiftInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Este passe não existe. Confira o link.'**
  String get trailGiftInvalid;

  /// No description provided for @trailGiftMonthChoose.
  ///
  /// In pt, this message translates to:
  /// **'Escolher a trilha eu mesmo'**
  String get trailGiftMonthChoose;

  /// No description provided for @trailGiftMonthOpen.
  ///
  /// In pt, this message translates to:
  /// **'Você chamou alguém para a Companhia, e o passe deste mês foi junto no convite. Quem aceitar ganha uma trilha do Peregrino+ e escolhe qual. Se preferir, escolha você a trilha agora.'**
  String get trailGiftMonthOpen;

  /// No description provided for @trailGiftMonthOpenLink.
  ///
  /// In pt, this message translates to:
  /// **'Seu passe deste mês está pronto e ninguém recebeu ainda. Quem abrir o link escolhe a trilha.'**
  String get trailGiftMonthOpenLink;

  /// No description provided for @trailGiftMonthPick.
  ///
  /// In pt, this message translates to:
  /// **'Escolher a trilha por ela'**
  String get trailGiftMonthPick;

  /// No description provided for @trailGiftMonthReady.
  ///
  /// In pt, this message translates to:
  /// **'Você tem 1 passe neste mês. Mande para alguém: a pessoa escolhe uma trilha do Peregrino+ e caminha nela inteira, sem pagar e sem prazo.'**
  String get trailGiftMonthReady;

  /// No description provided for @trailGiftMonthReserved.
  ///
  /// In pt, this message translates to:
  /// **'Seu passe deste mês está guardado para {trail}. Ninguém recebeu ainda.'**
  String trailGiftMonthReserved(String trail);

  /// No description provided for @trailGiftMonthReshare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar de novo'**
  String get trailGiftMonthReshare;

  /// No description provided for @trailGiftMonthSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar o passe'**
  String get trailGiftMonthSend;

  /// No description provided for @trailGiftMonthSwap.
  ///
  /// In pt, this message translates to:
  /// **'Trocar a trilha'**
  String get trailGiftMonthSwap;

  /// No description provided for @trailGiftMonthTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua assinatura libera alguém'**
  String get trailGiftMonthTitle;

  /// No description provided for @trailGiftMonthTrial.
  ///
  /// In pt, this message translates to:
  /// **'Depois do teste grátis, você libera 1 trilha do Peregrino+ por mês para quem quiser.'**
  String get trailGiftMonthTrial;

  /// No description provided for @trailGiftNeedsAccount.
  ///
  /// In pt, this message translates to:
  /// **'Entre na sua conta para receber o passe. Ele abre sozinho logo depois.'**
  String get trailGiftNeedsAccount;

  /// No description provided for @trailGiftNotNeeded.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem esta trilha. O passe fica para outra pessoa.'**
  String get trailGiftNotNeeded;

  /// No description provided for @trailGiftOwn.
  ///
  /// In pt, this message translates to:
  /// **'Este passe é seu. Compartilhe com alguém.'**
  String get trailGiftOwn;

  /// No description provided for @trailGiftPending.
  ///
  /// In pt, this message translates to:
  /// **'Termine {trail}, que você recebeu, para receber outro passe. Este passe continua com quem enviou.'**
  String trailGiftPending(String trail);

  /// No description provided for @trailGiftPickSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha qual trilha do Peregrino+ é sua. Ela fica aberta inteira, sem prazo.'**
  String get trailGiftPickSubtitle;

  /// No description provided for @trailGiftPickTitle.
  ///
  /// In pt, this message translates to:
  /// **'{name} te deu uma trilha'**
  String trailGiftPickTitle(String name);

  /// Perfil: entrada para resgatar passe de trilha por código
  ///
  /// In pt, this message translates to:
  /// **'Cole o link ou digite o código de 8 letras'**
  String get trailGiftProfileCaption;

  /// Perfil: entrada para resgatar passe de trilha por código
  ///
  /// In pt, this message translates to:
  /// **'Recebeu um passe de trilha?'**
  String get trailGiftProfileTitle;

  /// No description provided for @trailGiftReceivedBody.
  ///
  /// In pt, this message translates to:
  /// **'{name} liberou esta trilha para você. Ela é sua, inteira e sem prazo.'**
  String trailGiftReceivedBody(String name);

  /// No description provided for @trailGiftSendFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível criar o passe. Tente de novo.'**
  String get trailGiftSendFailed;

  /// No description provided for @trailGiftShareCta.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar o passe'**
  String get trailGiftShareCta;

  /// No description provided for @trailGiftShareOpenText.
  ///
  /// In pt, this message translates to:
  /// **'Sem pesquisar: o que os magos deram a Jesus?\n\nOuro, incenso e mirra. Acertou? 😏 (Mateus 2:11)\n\nAgora é minha vez: te dei uma trilha do Stway, você escolhe qual 🎁 E ela fica sua, inteira.\n\nAbre aqui: {link}\nAinda não tem o app? Instala, entra e toca em “Recebeu um passe de trilha?” no Perfil. Código: {code}'**
  String trailGiftShareOpenText(String link, String code);

  /// No description provided for @trailGiftShareSubject.
  ///
  /// In pt, this message translates to:
  /// **'Uma trilha do Stway para você'**
  String get trailGiftShareSubject;

  /// No description provided for @trailGiftShareText.
  ///
  /// In pt, this message translates to:
  /// **'Sem pesquisar: o que os magos deram a Jesus?\n\nOuro, incenso e mirra. Acertou? 😏 (Mateus 2:11)\n\nAgora é minha vez: te dei de presente a trilha {trail} no Stway 🎁 Inteira, é sua.\n\nAbre aqui: {link}\nAinda não tem o app? Instala, entra e toca em “Recebeu um passe de trilha?” no Perfil. Código: {code}'**
  String trailGiftShareText(String trail, String link, String code);

  /// No description provided for @trailGiftSheetBody.
  ///
  /// In pt, this message translates to:
  /// **'Quem receber caminha nesta trilha inteira, sem pagar e sem prazo. Você tem 1 passe por mês.'**
  String get trailGiftSheetBody;

  /// No description provided for @trailGiftSheetSwap.
  ///
  /// In pt, this message translates to:
  /// **'Seu passe deste mês está guardado para {trail} e ninguém o recebeu ainda. Compartilhar esta trilha no lugar?'**
  String trailGiftSheetSwap(String trail);

  /// No description provided for @trailGiftSheetSwapOpen.
  ///
  /// In pt, this message translates to:
  /// **'Seu passe deste mês está no seu convite de companhia e ninguém aceitou ainda. Compartilhar esta trilha no lugar?'**
  String get trailGiftSheetSwapOpen;

  /// No description provided for @trailGiftSheetUsed.
  ///
  /// In pt, this message translates to:
  /// **'Neste mês você liberou {trail} para {name}. Um novo passe chega no dia 1º.'**
  String trailGiftSheetUsed(String trail, String name);

  /// No description provided for @trailGiftSomeone.
  ///
  /// In pt, this message translates to:
  /// **'Alguém'**
  String get trailGiftSomeone;

  /// No description provided for @trailGiftTaken.
  ///
  /// In pt, this message translates to:
  /// **'Outra pessoa já recebeu este passe.'**
  String get trailGiftTaken;

  /// Boss/review scene at the end of a stage
  ///
  /// In pt, this message translates to:
  /// **'Travessia'**
  String get trailMapCrossing;

  /// No description provided for @trailMapGoToScene.
  ///
  /// In pt, this message translates to:
  /// **'Ir para {scene}'**
  String trailMapGoToScene(String scene);

  /// No description provided for @trailMapSceneLockedBody.
  ///
  /// In pt, this message translates to:
  /// **'Termine “{scene}” para abrir esta cena. Elas vão em ordem: cada uma prepara a próxima.'**
  String trailMapSceneLockedBody(String scene);

  /// Status of a scene, stage or trail (feminine in pt/es)
  ///
  /// In pt, this message translates to:
  /// **'Concluída'**
  String get trailsCleared;

  /// Screen reader label; title = scene title
  ///
  /// In pt, this message translates to:
  /// **'Continuar · {title}'**
  String trailsContinueSemantics(String title);

  /// No description provided for @trailsDonateBody.
  ///
  /// In pt, this message translates to:
  /// **'Uma contribuição voluntária para as próximas trilhas.'**
  String get trailsDonateBody;

  /// No description provided for @trailsDonateCta.
  ///
  /// In pt, this message translates to:
  /// **'Doar'**
  String get trailsDonateCta;

  /// No description provided for @trailsDonateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ajude a continuar'**
  String get trailsDonateTitle;

  /// No description provided for @trailsDoneOfTotal.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total}'**
  String trailsDoneOfTotal(int done, int total);

  /// No description provided for @trailsDoorIntroBible.
  ///
  /// In pt, this message translates to:
  /// **'A Bíblia inteira, livro a livro. O Antigo Testamento guarda a promessa; o Novo mostra o cumprimento em Jesus. No Panorama, os pontos altos de cada livro em poucas cenas.'**
  String get trailsDoorIntroBible;

  /// No description provided for @trailsDoorIntroHowItWorks.
  ///
  /// In pt, this message translates to:
  /// **'Cada trilha é feita de etapas e cenas curtas. Ao terminar uma trilha, a seguinte se abre.'**
  String get trailsDoorIntroHowItWorks;

  /// No description provided for @trailsDoorIntroLabel.
  ///
  /// In pt, this message translates to:
  /// **'Antes de começar'**
  String get trailsDoorIntroLabel;

  /// No description provided for @trailsDoorIntroLife.
  ///
  /// In pt, this message translates to:
  /// **'A fé no dia a dia. Discipulado, oração e a história da igreja: como seguir Jesus hoje, como orar e como a fé chegou até nós.'**
  String get trailsDoorIntroLife;

  /// No description provided for @trailsDoorIntroStudy.
  ///
  /// In pt, this message translates to:
  /// **'Ferramentas para ler a Bíblia com mais cuidado: hermenêutica, hebraico e grego, doutrina e a pessoa de Cristo, sempre a partir do próprio texto.'**
  String get trailsDoorIntroStudy;

  /// No description provided for @trailsDoorIntroThemes.
  ///
  /// In pt, this message translates to:
  /// **'A Bíblia lida por fios, não por livros: as pessoas que a carregam, as promessas e o cumprimento, os grandes temas e as parábolas. Cada trilha segue um fio por vários livros.'**
  String get trailsDoorIntroThemes;

  /// No description provided for @trailsDownloading.
  ///
  /// In pt, this message translates to:
  /// **'Baixando…'**
  String get trailsDownloading;

  /// No description provided for @trailsEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'O currículo baixa na primeira abertura. Se a rede oscilar, toque para tentar de novo.'**
  String get trailsEmptyBody;

  /// No description provided for @trailsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'As cenas ainda não chegaram'**
  String get trailsEmptyTitle;

  /// No description provided for @trailsHorizonBody.
  ///
  /// In pt, this message translates to:
  /// **'Novas trilhas estão sendo preparadas.'**
  String get trailsHorizonBody;

  /// No description provided for @trailsHorizonEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'No horizonte'**
  String get trailsHorizonEyebrow;

  /// No description provided for @trailsHubBibleBody.
  ///
  /// In pt, this message translates to:
  /// **'Antigo e Novo Testamento, e o Panorama.'**
  String get trailsHubBibleBody;

  /// No description provided for @trailsHubStudy.
  ///
  /// In pt, this message translates to:
  /// **'Fundamentos'**
  String get trailsHubStudy;

  /// No description provided for @trailsHubStudyBody.
  ///
  /// In pt, this message translates to:
  /// **'Hermenêutica, línguas e doutrina.'**
  String get trailsHubStudyBody;

  /// No description provided for @trailsHubThemes.
  ///
  /// In pt, this message translates to:
  /// **'Temas'**
  String get trailsHubThemes;

  /// No description provided for @trailsHubThemesBody.
  ///
  /// In pt, this message translates to:
  /// **'Sabedoria e os fios da Bíblia.'**
  String get trailsHubThemesBody;

  /// No description provided for @trailsInProgress.
  ///
  /// In pt, this message translates to:
  /// **'Em andamento'**
  String get trailsInProgress;

  /// No description provided for @trailsJourneySoonBody.
  ///
  /// In pt, this message translates to:
  /// **'Estas trilhas ainda estão sendo preparadas.'**
  String get trailsJourneySoonBody;

  /// label is a study mode name or a trail title
  ///
  /// In pt, this message translates to:
  /// **'{total, plural, =1{{label} · {done} de 1 cena} other{{label} · {done} de {total} cenas}}'**
  String trailsLabeledScenesOf(String label, int done, int total);

  /// No description provided for @trailsLeaveAllAwareness.
  ///
  /// In pt, this message translates to:
  /// **'Estou ciente de que vou perder o progresso, as medalhas e os selos das trilhas abertas'**
  String get trailsLeaveAllAwareness;

  /// No description provided for @trailsLeaveAllBody.
  ///
  /// In pt, this message translates to:
  /// **'Tudo das trilhas abertas some — cenas, modos, baús, medalhas, selos e postais. Trilhas concluídas, passos e sequência do app permanecem. Não dá para desfazer.'**
  String get trailsLeaveAllBody;

  /// Quiet danger CTA at the end of the open-trails sheet
  ///
  /// In pt, this message translates to:
  /// **'Sair de todas as trilhas'**
  String get trailsLeaveAllCta;

  /// No description provided for @trailsLeaveAllDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronto. Escolha uma trilha para recomeçar.'**
  String get trailsLeaveAllDone;

  /// No description provided for @trailsLeaveAllTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair de todas as trilhas?'**
  String get trailsLeaveAllTitle;

  /// No description provided for @trailsLeaveAwareness.
  ///
  /// In pt, this message translates to:
  /// **'Estou ciente de que vou perder o progresso, as medalhas e os selos desta trilha'**
  String get trailsLeaveAwareness;

  /// No description provided for @trailsLeaveBody.
  ///
  /// In pt, this message translates to:
  /// **'Tudo desta trilha some — cenas, modos, baús, medalhas, selos e postais. Passos e sequência do app permanecem. Não dá para desfazer.'**
  String get trailsLeaveBody;

  /// Danger CTA at the end of the trail map
  ///
  /// In pt, this message translates to:
  /// **'Sair da trilha'**
  String get trailsLeaveCta;

  /// No description provided for @trailsLeaveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair da trilha?'**
  String get trailsLeaveTitle;

  /// No description provided for @trailsModeAllSealed.
  ///
  /// In pt, this message translates to:
  /// **'{mode} concluída · os três modos desta trilha estão selados'**
  String trailsModeAllSealed(String mode);

  /// No description provided for @trailsModeChip.
  ///
  /// In pt, this message translates to:
  /// **'Modo {mode}'**
  String trailsModeChip(String mode);

  /// mode = Observação/Compreensão/Interpretação
  ///
  /// In pt, this message translates to:
  /// **'{mode} concluída'**
  String trailsModeCleared(String mode);

  /// No description provided for @trailsModeNextHint.
  ///
  /// In pt, this message translates to:
  /// **'{mode} concluída · o próximo modo é {next}'**
  String trailsModeNextHint(String mode, String next);

  /// No description provided for @trailsModeReplayHint.
  ///
  /// In pt, this message translates to:
  /// **'{cleared} concluída · progresso abaixo é do modo {active}'**
  String trailsModeReplayHint(String cleared, String active);

  /// modes = list of mode names joined by ' · '
  ///
  /// In pt, this message translates to:
  /// **'{modes} concluídas'**
  String trailsModesCleared(String modes);

  /// No description provided for @trailsOpenMore.
  ///
  /// In pt, this message translates to:
  /// **'{first} e mais {count}'**
  String trailsOpenMore(String first, int count);

  /// No description provided for @trailsOpenSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha por onde continuar.'**
  String get trailsOpenSubtitle;

  /// No description provided for @trailsOpenTitle.
  ///
  /// In pt, this message translates to:
  /// **'Suas trilhas abertas'**
  String get trailsOpenTitle;

  /// No description provided for @trailsRealmTrailCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 trilha} other{{count} trilhas}}'**
  String trailsRealmTrailCount(int count);

  /// No description provided for @trailsRealmTrailsDone.
  ///
  /// In pt, this message translates to:
  /// **'{total, plural, =1{{done} de 1 trilha} other{{done} de {total} trilhas}}'**
  String trailsRealmTrailsDone(int done, int total);

  /// No description provided for @trailsScenesOf.
  ///
  /// In pt, this message translates to:
  /// **'{total, plural, =1{{done} de 1 cena} other{{done} de {total} cenas}}'**
  String trailsScenesOf(int done, int total);

  /// No description provided for @trailsScenesShort.
  ///
  /// In pt, this message translates to:
  /// **'{total, plural, =1{{done}/1 cena} other{{done}/{total} cenas}}'**
  String trailsScenesShort(int done, int total);

  /// No description provided for @trailsShelfBible.
  ///
  /// In pt, this message translates to:
  /// **'Bíblia'**
  String get trailsShelfBible;

  /// No description provided for @trailsShelfThemes.
  ///
  /// In pt, this message translates to:
  /// **'Temáticos'**
  String get trailsShelfThemes;

  /// Module number in Roman numerals, e.g. Etapa II
  ///
  /// In pt, this message translates to:
  /// **'Etapa {roman}'**
  String trailsStage(String roman);

  /// Trilhas tab card label when the trail is a suggestion, not one of the user's trails
  ///
  /// In pt, this message translates to:
  /// **'Sugestão para começar'**
  String get trailsSuggestedStart;

  /// Trail number in Roman numerals
  ///
  /// In pt, this message translates to:
  /// **'Trilha {roman}'**
  String trailsTrailNumber(String roman);

  /// No description provided for @ttsNoVoices.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma voz em {language} instalada. Instale nas configurações de texto para fala do aparelho.'**
  String ttsNoVoices(String language);

  /// No description provided for @ttsSectionVoice.
  ///
  /// In pt, this message translates to:
  /// **'Voz da leitura'**
  String get ttsSectionVoice;

  /// No description provided for @ttsSpeedFast.
  ///
  /// In pt, this message translates to:
  /// **'Rápido'**
  String get ttsSpeedFast;

  /// No description provided for @ttsSpeedNormal.
  ///
  /// In pt, this message translates to:
  /// **'Normal'**
  String get ttsSpeedNormal;

  /// No description provided for @ttsSpeedSlow.
  ///
  /// In pt, this message translates to:
  /// **'Devagar'**
  String get ttsSpeedSlow;

  /// No description provided for @ttsTest.
  ///
  /// In pt, this message translates to:
  /// **'Testar voz'**
  String get ttsTest;

  /// No description provided for @ttsTestStop.
  ///
  /// In pt, this message translates to:
  /// **'Parar'**
  String get ttsTestStop;

  /// No description provided for @ttsVoiceAuto.
  ///
  /// In pt, this message translates to:
  /// **'Automática'**
  String get ttsVoiceAuto;

  /// No description provided for @ttsVoiceFemale.
  ///
  /// In pt, this message translates to:
  /// **'feminina'**
  String get ttsVoiceFemale;

  /// No description provided for @ttsVoiceHint.
  ///
  /// In pt, this message translates to:
  /// **'Vozes instaladas neste aparelho para {language}.'**
  String ttsVoiceHint(String language);

  /// No description provided for @ttsVoiceMale.
  ///
  /// In pt, this message translates to:
  /// **'masculina'**
  String get ttsVoiceMale;

  /// No description provided for @ttsVoiceNumbered.
  ///
  /// In pt, this message translates to:
  /// **'Voz {number}'**
  String ttsVoiceNumbered(int number);

  /// No description provided for @updateCheckFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível verificar agora.'**
  String get updateCheckFailed;

  /// No description provided for @updateDefaultMessage.
  ///
  /// In pt, this message translates to:
  /// **'Tem versão nova do STWAY esperando por você, com novidades e correções. Atualize para ver tudo o que chegou.'**
  String get updateDefaultMessage;

  /// No description provided for @updateEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Atualização'**
  String get updateEyebrow;

  /// No description provided for @updateInStore.
  ///
  /// In pt, this message translates to:
  /// **'Na loja'**
  String get updateInStore;

  /// No description provided for @updateNow.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar agora'**
  String get updateNow;

  /// No description provided for @updateSoftTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova versão disponível'**
  String get updateSoftTitle;

  /// No description provided for @updateStoreOpenFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir a loja. Tente de novo.'**
  String get updateStoreOpenFailed;

  /// No description provided for @vaultSeeAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver coleção completa'**
  String get vaultSeeAll;

  /// No description provided for @verseStudyAttribution.
  ///
  /// In pt, this message translates to:
  /// **'Léxico e texto etiquetado: STEPBible / Tyndale House Cambridge (CC BY 4.0). Tradução do léxico: A soma da Palavra (somadapalavra.com.br), CC BY 4.0. Referências cruzadas: openbible.info (CC BY).'**
  String get verseStudyAttribution;

  /// No description provided for @verseStudyCopied.
  ///
  /// In pt, this message translates to:
  /// **'Copiado'**
  String get verseStudyCopied;

  /// No description provided for @verseStudyCrossRefs.
  ///
  /// In pt, this message translates to:
  /// **'Referências cruzadas'**
  String get verseStudyCrossRefs;

  /// No description provided for @verseStudyDefinition.
  ///
  /// In pt, this message translates to:
  /// **'Definição'**
  String get verseStudyDefinition;

  /// No description provided for @verseStudyEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'O léxico Strong, a gramática e cada vez que ela aparece nas Escrituras abrem aqui.'**
  String get verseStudyEmptyBody;

  /// No description provided for @verseStudyEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Toque numa palavra original'**
  String get verseStudyEmptyTitle;

  /// No description provided for @verseStudyEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'No original'**
  String get verseStudyEyebrow;

  /// No description provided for @verseStudyFirst.
  ///
  /// In pt, this message translates to:
  /// **'primeira'**
  String get verseStudyFirst;

  /// No description provided for @verseStudyGlossCount.
  ///
  /// In pt, this message translates to:
  /// **'{gloss} · {count}×'**
  String verseStudyGlossCount(String gloss, int count);

  /// No description provided for @verseStudyGoToText.
  ///
  /// In pt, this message translates to:
  /// **'Ir para o texto'**
  String get verseStudyGoToText;

  /// No description provided for @verseStudyInThisBook.
  ///
  /// In pt, this message translates to:
  /// **'Neste livro — em ordem canônica.'**
  String get verseStudyInThisBook;

  /// No description provided for @verseStudyInThisVerse.
  ///
  /// In pt, this message translates to:
  /// **'Neste versículo'**
  String get verseStudyInThisVerse;

  /// No description provided for @verseStudyLast.
  ///
  /// In pt, this message translates to:
  /// **'última'**
  String get verseStudyLast;

  /// No description provided for @verseStudyLemma.
  ///
  /// In pt, this message translates to:
  /// **'Lema'**
  String get verseStudyLemma;

  /// No description provided for @verseStudyListenLemma.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir o original'**
  String get verseStudyListenLemma;

  /// No description provided for @verseStudyLoadFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o original.'**
  String get verseStudyLoadFailed;

  /// No description provided for @verseStudyLoading.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo o léxico…'**
  String get verseStudyLoading;

  /// No description provided for @verseStudyMorphTap.
  ///
  /// In pt, this message translates to:
  /// **'Toque um termo para explicar'**
  String get verseStudyMorphTap;

  /// No description provided for @verseStudyNeedsRestart.
  ///
  /// In pt, this message translates to:
  /// **'Feche e abra o app de novo para carregar o original.'**
  String get verseStudyNeedsRestart;

  /// No description provided for @verseStudyNoCrossRefs.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexões catalogadas para este versículo.'**
  String get verseStudyNoCrossRefs;

  /// No description provided for @verseStudyNoData.
  ///
  /// In pt, this message translates to:
  /// **'Sem dados de originais para este versículo.'**
  String get verseStudyNoData;

  /// No description provided for @verseStudyNoOtherHits.
  ///
  /// In pt, this message translates to:
  /// **'Sem outras ocorrências neste recorte.'**
  String get verseStudyNoOtherHits;

  /// No description provided for @verseStudyNotLiteral.
  ///
  /// In pt, this message translates to:
  /// **'A Tradução Brasileira não traz esta forma à letra neste versículo.'**
  String get verseStudyNotLiteral;

  /// No description provided for @verseStudyOccurrencesIn.
  ///
  /// In pt, this message translates to:
  /// **'Ocorrências em {book}'**
  String verseStudyOccurrencesIn(String book);

  /// No description provided for @verseStudyOnlyHere.
  ///
  /// In pt, this message translates to:
  /// **'Só neste versículo no índice.'**
  String get verseStudyOnlyHere;

  /// No description provided for @verseStudyOriginalForm.
  ///
  /// In pt, this message translates to:
  /// **'Forma no {lang}'**
  String verseStudyOriginalForm(String lang);

  /// No description provided for @verseStudyOtherBooks.
  ///
  /// In pt, this message translates to:
  /// **'Em outros livros'**
  String get verseStudyOtherBooks;

  /// No description provided for @verseStudyOtherBooksBody.
  ///
  /// In pt, this message translates to:
  /// **'A primeira aparição em cada livro, em ordem canônica.'**
  String get verseStudyOtherBooksBody;

  /// No description provided for @verseStudyParticleNearby.
  ///
  /// In pt, this message translates to:
  /// **'Esta partícula aparece milhares de vezes. Abaixo, as formas perto deste versículo.'**
  String get verseStudyParticleNearby;

  /// No description provided for @verseStudyParticleNote.
  ///
  /// In pt, this message translates to:
  /// **'Partícula gramatical · {count} formas no cânon. O sentido está no nome ou no verbo que ela acompanha.'**
  String verseStudyParticleNote(int count);

  /// No description provided for @verseStudySpan.
  ///
  /// In pt, this message translates to:
  /// **'{count} lugares · de {first} a {last}'**
  String verseStudySpan(int count, String first, String last);

  /// No description provided for @verseStudyTabLinks.
  ///
  /// In pt, this message translates to:
  /// **'Conexões'**
  String get verseStudyTabLinks;

  /// No description provided for @verseStudyTabLinksCount.
  ///
  /// In pt, this message translates to:
  /// **'Conexões · {count}'**
  String verseStudyTabLinksCount(int count);

  /// No description provided for @verseStudyTabUses.
  ///
  /// In pt, this message translates to:
  /// **'Usos'**
  String get verseStudyTabUses;

  /// No description provided for @verseStudyTabUsesCount.
  ///
  /// In pt, this message translates to:
  /// **'Usos · {count}'**
  String verseStudyTabUsesCount(int count);

  /// No description provided for @verseStudyTabWord.
  ///
  /// In pt, this message translates to:
  /// **'Palavra'**
  String get verseStudyTabWord;

  /// No description provided for @verseStudyThisForm.
  ///
  /// In pt, this message translates to:
  /// **'Nesta forma'**
  String get verseStudyThisForm;

  /// No description provided for @verseStudyTranslations.
  ///
  /// In pt, this message translates to:
  /// **'Como a TB traduz'**
  String get verseStudyTranslations;

  /// No description provided for @verseStudyTranslationsAlso.
  ///
  /// In pt, this message translates to:
  /// **'Também: {list}'**
  String verseStudyTranslationsAlso(String list);

  /// No description provided for @verseStudyTranslationsBody.
  ///
  /// In pt, this message translates to:
  /// **'A mesma palavra original aparece com estes sentidos na Tradução Brasileira.'**
  String get verseStudyTranslationsBody;

  /// No description provided for @verseStudyTranslationsHere.
  ///
  /// In pt, this message translates to:
  /// **'Aqui: {word}'**
  String verseStudyTranslationsHere(String word);

  /// No description provided for @verseStudyVerseUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Versículo indisponível nesta tradução.'**
  String get verseStudyVerseUnavailable;

  /// No description provided for @verseStudyViewInterlinear.
  ///
  /// In pt, this message translates to:
  /// **'Interlinear'**
  String get verseStudyViewInterlinear;

  /// No description provided for @verseStudyViewVerse.
  ///
  /// In pt, this message translates to:
  /// **'Versículo'**
  String get verseStudyViewVerse;

  /// No description provided for @walkCountdownDays.
  ///
  /// In pt, this message translates to:
  /// **'dias'**
  String get walkCountdownDays;

  /// No description provided for @walkCountdownHours.
  ///
  /// In pt, this message translates to:
  /// **'horas'**
  String get walkCountdownHours;

  /// No description provided for @walkCountdownLabel.
  ///
  /// In pt, this message translates to:
  /// **'Abre em'**
  String get walkCountdownLabel;

  /// No description provided for @walkCountdownMinutes.
  ///
  /// In pt, this message translates to:
  /// **'min'**
  String get walkCountdownMinutes;

  /// No description provided for @walkCountdownSeconds.
  ///
  /// In pt, this message translates to:
  /// **'seg'**
  String get walkCountdownSeconds;

  /// No description provided for @walkCrowdEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém entrou ainda.\nSeja o primeiro.'**
  String get walkCrowdEmpty;

  /// No description provided for @walkCrowdHeader.
  ///
  /// In pt, this message translates to:
  /// **'Quem vai caminhar junto'**
  String get walkCrowdHeader;

  /// No description provided for @walkCrowdListSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Toque em alguém para ver o perfil.'**
  String get walkCrowdListSubtitle;

  /// No description provided for @walkTogetherDayOf.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day} de {total}'**
  String walkTogetherDayOf(int day, int total);

  /// No description provided for @walkTogetherDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia no mesmo ritmo} other{{count} dias no mesmo ritmo}}'**
  String walkTogetherDays(int count);

  /// No description provided for @walkTogetherInvite.
  ///
  /// In pt, this message translates to:
  /// **'Chamar alguém'**
  String get walkTogetherInvite;

  /// No description provided for @walkTogetherJoin.
  ///
  /// In pt, this message translates to:
  /// **'Contar comigo'**
  String get walkTogetherJoin;

  /// No description provided for @walkTogetherKicker.
  ///
  /// In pt, this message translates to:
  /// **'Estação'**
  String get walkTogetherKicker;

  /// No description provided for @walkTogetherOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o calendário'**
  String get walkTogetherOpen;

  /// No description provided for @walkTogetherPitch.
  ///
  /// In pt, this message translates to:
  /// **'{count} dias · uma cena por dia.'**
  String walkTogetherPitch(int count);

  /// No description provided for @walkTogetherShareSubject.
  ///
  /// In pt, this message translates to:
  /// **'{title} · Stway'**
  String walkTogetherShareSubject(String title);

  /// Share text sent from the user's own phone: first person, Bible gotcha hook first, no sender name. Magi hook fits Advent only; other seasons need their own.
  ///
  /// In pt, this message translates to:
  /// **'Sem pesquisar: quantos magos visitaram Jesus?\n\nSe respondeu três… a Bíblia não diz. 😏 (Mateus 2:1)\n\nVem comigo no {title} do Stway? Você lê a cena e o quiz te pega no detalhe.\n{pitch}\nComeça em {start}.\n\n{url}'**
  String walkTogetherShareText(
    String title,
    String pitch,
    String start,
    String url,
  );

  /// No description provided for @walkTogetherStartsIn.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{Começa hoje} =1{Começa amanhã} other{Começa em {days} dias}}'**
  String walkTogetherStartsIn(int days);

  /// No description provided for @walkTogetherToday.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{ninguém fez o dia ainda} =1{1 fez o dia de hoje} other{{count} fizeram o dia de hoje}}'**
  String walkTogetherToday(int count);

  /// No description provided for @walkTogetherWalkers.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Ninguém ainda} =1{1 peregrino} other{{count} peregrinos}}'**
  String walkTogetherWalkers(int count);

  /// No description provided for @waveCta.
  ///
  /// In pt, this message translates to:
  /// **'Acenar'**
  String get waveCta;

  /// Wave message: encouragement.
  ///
  /// In pt, this message translates to:
  /// **'Força, o grupo está com você'**
  String get waveKindCheer;

  /// Wave message: missing them.
  ///
  /// In pt, this message translates to:
  /// **'Sentimos sua falta'**
  String get waveKindMiss;

  /// Wave message: invite into the group plan.
  ///
  /// In pt, this message translates to:
  /// **'Entra no propósito com a gente?'**
  String get waveKindPlan;

  /// Wave message: prayer support.
  ///
  /// In pt, this message translates to:
  /// **'Estou orando por você'**
  String get waveKindPray;

  /// Wave message: default call to study.
  ///
  /// In pt, this message translates to:
  /// **'Vem caminhar com o grupo'**
  String get waveKindStudy;

  /// Wave picker subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o recado. Chega como notificação para {name}.'**
  String waveSheetSubtitle(String name);

  /// No description provided for @webRedeemDone.
  ///
  /// In pt, this message translates to:
  /// **'Peregrino+ ativado. A assinatura do site agora está na sua conta.'**
  String get webRedeemDone;

  /// No description provided for @webRedeemExpired.
  ///
  /// In pt, this message translates to:
  /// **'O link venceu. Um novo foi enviado para {email}.'**
  String webRedeemExpired(String email);

  /// No description provided for @webRedeemFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível ativar a assinatura do site. Tente de novo em instantes.'**
  String get webRedeemFailed;

  /// No description provided for @webRedeemInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Este link de ativação não vale mais. Se você já ativou, o Peregrino+ está na sua conta.'**
  String get webRedeemInvalid;

  /// No description provided for @webRedeemNeedsAccount.
  ///
  /// In pt, this message translates to:
  /// **'Entre na sua conta e toque no link de novo para ativar o Peregrino+ do site.'**
  String get webRedeemNeedsAccount;

  /// No description provided for @webRedeemOtherAccount.
  ///
  /// In pt, this message translates to:
  /// **'Esta assinatura do site já está ligada a outra conta do Stway.'**
  String get webRedeemOtherAccount;

  /// No description provided for @weeklyReviewDoneBody.
  ///
  /// In pt, this message translates to:
  /// **'Revisão feita. Na próxima semana tem outra.'**
  String get weeklyReviewDoneBody;

  /// No description provided for @weeklyReviewEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Faça pelo menos 1 cena nova na semana para ter a revisão.} other{Faça pelo menos {count} cenas novas na semana para ter a revisão.}}'**
  String weeklyReviewEmptyBody(int count);

  /// No description provided for @weeklyReviewEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há revisão'**
  String get weeklyReviewEmptyTitle;

  /// No description provided for @weeklyReviewHeadline.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena nesta semana} other{{count} cenas nesta semana}}'**
  String weeklyReviewHeadline(int count);

  /// No description provided for @weeklyReviewInsightsHeader.
  ///
  /// In pt, this message translates to:
  /// **'O “Hoje:” de cada cena'**
  String get weeklyReviewInsightsHeader;

  /// No description provided for @weeklyReviewIntro.
  ///
  /// In pt, this message translates to:
  /// **'Toque numa cena para reler o “Hoje:” e, no fim, responda 3 perguntas sobre elas.'**
  String get weeklyReviewIntro;

  /// No description provided for @weeklyReviewMissionIntro.
  ///
  /// In pt, this message translates to:
  /// **'Três perguntas das cenas desta semana.'**
  String get weeklyReviewMissionIntro;

  /// No description provided for @weeklyReviewMissionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Revisão da semana'**
  String get weeklyReviewMissionTitle;

  /// No description provided for @weeklyReviewNoQuestions.
  ///
  /// In pt, this message translates to:
  /// **'Não achei as perguntas destas cenas no aparelho. Tente de novo com internet.'**
  String get weeklyReviewNoQuestions;

  /// No description provided for @weeklyReviewPreparing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando…'**
  String get weeklyReviewPreparing;

  /// No description provided for @weeklyReviewRange.
  ///
  /// In pt, this message translates to:
  /// **'{start} – {end}'**
  String weeklyReviewRange(String start, String end);

  /// No description provided for @weeklyReviewSceneLine.
  ///
  /// In pt, this message translates to:
  /// **'{trail} · {scene}'**
  String weeklyReviewSceneLine(String trail, String scene);

  /// No description provided for @weeklyReviewSeePlus.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer o Peregrino+'**
  String get weeklyReviewSeePlus;

  /// No description provided for @weeklyReviewStart.
  ///
  /// In pt, this message translates to:
  /// **'Responder 3 perguntas'**
  String get weeklyReviewStart;

  /// No description provided for @weeklyReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Revisão da semana'**
  String get weeklyReviewTitle;

  /// No description provided for @weeklyReviewTodayInsight.
  ///
  /// In pt, this message translates to:
  /// **'Hoje: {insight}'**
  String weeklyReviewTodayInsight(String insight);

  /// No description provided for @weeklyReviewTodayNext.
  ///
  /// In pt, this message translates to:
  /// **'Próxima cena'**
  String get weeklyReviewTodayNext;

  /// No description provided for @weeklyReviewTodayPage.
  ///
  /// In pt, this message translates to:
  /// **'{index} de {total}'**
  String weeklyReviewTodayPage(int index, int total);

  /// No description provided for @weeklyReviewTodayPrev.
  ///
  /// In pt, this message translates to:
  /// **'Cena anterior'**
  String get weeklyReviewTodayPrev;

  /// No description provided for @whatsNew112AtlasBody.
  ///
  /// In pt, this message translates to:
  /// **'Na aba Bíblia, veja quem é quem e onde fica, com mapa. Ou toque num versículo durante a leitura.'**
  String get whatsNew112AtlasBody;

  /// No description provided for @whatsNew112AtlasTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atlas: pessoas e lugares'**
  String get whatsNew112AtlasTitle;

  /// No description provided for @whatsNew112GesturesBody.
  ///
  /// In pt, this message translates to:
  /// **'Dois jeitos novos de responder: ligue as palavras na cena e carimbe os pares na Travessia.'**
  String get whatsNew112GesturesBody;

  /// No description provided for @whatsNew112GesturesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ponte de palavras e Ligar pares'**
  String get whatsNew112GesturesTitle;

  /// No description provided for @whatsNew112JourneyBody.
  ///
  /// In pt, this message translates to:
  /// **'Cada parada da Jornada tem o capítulo onde aconteceu. Ler acende ele na aba Lidos.'**
  String get whatsNew112JourneyBody;

  /// No description provided for @whatsNew112JourneyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Jornada: leia onde aconteceu'**
  String get whatsNew112JourneyTitle;

  /// No description provided for @whatsNew112MemoryBody.
  ///
  /// In pt, this message translates to:
  /// **'Monte o versículo peça por peça. Ele volta no dia certo para firmar, e cada revisão segura sua sequência.'**
  String get whatsNew112MemoryBody;

  /// No description provided for @whatsNew112MemoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Memorizar: até +160 passos por dia'**
  String get whatsNew112MemoryTitle;

  /// No description provided for @whatsNew112MonthBody.
  ///
  /// In pt, this message translates to:
  /// **'Placares de passos, dias, leitura, Companhia e Desafio mostram quanto falta para alcançar quem vai na frente. No dia 2, o mês vira história: pódio, Constante e Guardião de cada livro.'**
  String get whatsNew112MonthBody;

  /// No description provided for @whatsNew112MonthTitle.
  ///
  /// In pt, this message translates to:
  /// **'Caravana: placares e fim de mês'**
  String get whatsNew112MonthTitle;

  /// No description provided for @whatsNew112ReaderBody.
  ///
  /// In pt, this message translates to:
  /// **'Só o texto na tela. Toque num versículo para guardar, ouvir, comparar ou ver o original. O que você lê acende na aba Lidos.'**
  String get whatsNew112ReaderBody;

  /// No description provided for @whatsNew112ReaderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Leitor da Bíblia mais limpo'**
  String get whatsNew112ReaderTitle;

  /// No description provided for @whatsNew112ScenesBody.
  ///
  /// In pt, this message translates to:
  /// **'Sem meta e sem limite por dia. A 1ª cena do dia ainda soma +10 por dia seguido no mês.'**
  String get whatsNew112ScenesBody;

  /// No description provided for @whatsNew112ScenesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Toda cena nova vale 100%'**
  String get whatsNew112ScenesTitle;

  /// No description provided for @whatsNew114CodeBody.
  ///
  /// In pt, this message translates to:
  /// **'Ganhou um código? No Perfil, ele libera uma trilha ou o Peregrino+, sem cartão e sem renovação.'**
  String get whatsNew114CodeBody;

  /// No description provided for @whatsNew114CodeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tenho um código'**
  String get whatsNew114CodeTitle;

  /// No description provided for @whatsNew114CompanionBody.
  ///
  /// In pt, this message translates to:
  /// **'Chame alguém para caminhar já depois da sua cena. No dia em que os dois fazem a cena, o cordão cresce e os dois ganham.'**
  String get whatsNew114CompanionBody;

  /// No description provided for @whatsNew114CompanionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Companhia: +{steps} passos por dia'**
  String whatsNew114CompanionTitle(int steps);

  /// No description provided for @whatsNewEyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Novidades'**
  String get whatsNewEyebrow;

  /// No description provided for @whatsNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Olhe o que chegou no caminho'**
  String get whatsNewTitle;

  /// No description provided for @widgetBackToTrail.
  ///
  /// In pt, this message translates to:
  /// **'Volte para a trilha'**
  String get widgetBackToTrail;

  /// No description provided for @widgetDayDone.
  ///
  /// In pt, this message translates to:
  /// **'Dia garantido'**
  String get widgetDayDone;

  /// No description provided for @widgetKeepStreak.
  ///
  /// In pt, this message translates to:
  /// **'Mantenha sua sequência'**
  String get widgetKeepStreak;

  /// No description provided for @widgetScenesLeftToday.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 cena hoje} other{Faltam {count} cenas hoje}}'**
  String widgetScenesLeftToday(int count);

  /// No description provided for @widgetShortAway.
  ///
  /// In pt, this message translates to:
  /// **'Volte hoje'**
  String get widgetShortAway;

  /// No description provided for @widgetShortSafe.
  ///
  /// In pt, this message translates to:
  /// **'Feito hoje'**
  String get widgetShortSafe;

  /// No description provided for @widgetStartStreak.
  ///
  /// In pt, this message translates to:
  /// **'Comece sua sequência'**
  String get widgetStartStreak;

  /// No description provided for @widgetStreakSafe.
  ///
  /// In pt, this message translates to:
  /// **'Sequência garantida hoje'**
  String get widgetStreakSafe;

  /// No description provided for @widgetTodayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Hoje: {title}'**
  String widgetTodayTitle(String title);

  /// No description provided for @widgetTomorrowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã: {title}'**
  String widgetTomorrowTitle(String title);

  /// No description provided for @widgetWeekdayInitials.
  ///
  /// In pt, this message translates to:
  /// **'S,T,Q,Q,S,S,D'**
  String get widgetWeekdayInitials;

  /// No description provided for @wordStatBooks.
  ///
  /// In pt, this message translates to:
  /// **'Livros'**
  String get wordStatBooks;

  /// No description provided for @wordStatChapters.
  ///
  /// In pt, this message translates to:
  /// **'Capítulos'**
  String get wordStatChapters;

  /// No description provided for @wordStatFavorites.
  ///
  /// In pt, this message translates to:
  /// **'Favoritos'**
  String get wordStatFavorites;

  /// No description provided for @wordStatNotes.
  ///
  /// In pt, this message translates to:
  /// **'Anotações'**
  String get wordStatNotes;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'de {total} dias do Advento'**
  String yearReviewAdventWord(int total);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{book} foi a sua casa este ano.'**
  String yearReviewAnanBook(String book);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Cada quadradinho aceso foi um dia em que você voltou.'**
  String get yearReviewAnanDays;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Isso é caminho de quem leva a Palavra a sério.'**
  String get yearReviewAnanFeats;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Isso não é sorte. É leitura que ficou em você.'**
  String get yearReviewAnanGrowth;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Cada luz é um livro que você abriu este ano.'**
  String get yearReviewAnanMap;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'É aqui que o seu olhar está mais afiado.'**
  String get yearReviewAnanMode;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Não é sobre vencer ninguém. É sobre não parar.'**
  String get yearReviewAnanStanding;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Caminhar junto deixa o caminho mais leve.'**
  String get yearReviewAnanTogether;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'O livro onde você mais esteve'**
  String get yearReviewBookEyebrow;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{livro concluído} other{livros concluídos}}'**
  String yearReviewBooksFinishedWord(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'dias no caminho'**
  String get yearReviewCardDays;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'postais'**
  String get yearReviewCardPostcards;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'dias seguidos'**
  String get yearReviewCardStreak;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{capítulo lido na Bíblia} other{capítulos lidos na Bíblia}}'**
  String yearReviewChaptersWord(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Sua coleção'**
  String get yearReviewCollectionEyebrow;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cena virou postal} other{{count} cenas viraram postais}}'**
  String yearReviewCollectionTitle(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{dia lado a lado com {name}} other{dias lado a lado com {name}}}'**
  String yearReviewCompanionWord(int count, String name);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Caminha à tarde'**
  String get yearReviewDaypartAfternoon;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Caminha de madrugada'**
  String get yearReviewDaypartDawn;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Caminha de manhã'**
  String get yearReviewDaypartMorning;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Caminha à noite'**
  String get yearReviewDaypartNight;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'em {count, plural, =1{1 dia} other{{count} dias}} de caminhada'**
  String yearReviewDays(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Seu ano, dia a dia'**
  String get yearReviewDaysEyebrow;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{dia no caminho} other{dias no caminho}}'**
  String yearReviewDaysWord(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Cada postal guarda um trecho que você leu. Que venha {next}!'**
  String yearReviewEndBody(String next);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Retrospectiva'**
  String get yearReviewEyebrow;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Marcos do ano'**
  String get yearReviewFeatsEyebrow;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'O primeiro'**
  String get yearReviewFirst;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Caminhando com o grupo {name}'**
  String yearReviewGroupLine(String name);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Você cresceu'**
  String get yearReviewGrowthEyebrow;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Acerto de primeira em {mode}: de {from}% para {to}%'**
  String yearReviewGrowthLine(String mode, int from, int to);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'pontos a mais de acerto'**
  String get yearReviewGrowthWord;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'O mais recente'**
  String get yearReviewLatest;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Sua Bíblia acesa'**
  String get yearReviewMapEyebrow;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'concluído'**
  String get yearReviewMapFinished;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'com postal'**
  String get yearReviewMapPostcard;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'lido na Bíblia'**
  String get yearReviewMapRead;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 livro aceso de 66} other{{count} livros acesos de 66}}'**
  String yearReviewMapTitle(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Onde você mais acerta'**
  String get yearReviewModeEyebrow;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'de acerto de primeira'**
  String get yearReviewModeWord;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Ver a retrospectiva'**
  String get yearReviewOpen;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{cena sem errar nada} other{cenas sem errar nada}}'**
  String yearReviewPerfectWord(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Peregrino do Advento'**
  String get yearReviewPersonaAdvent;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Você esperou o Natal caminhando, dia após dia.'**
  String get yearReviewPersonaAdventLine;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Peregrino constante'**
  String get yearReviewPersonaConstant;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Você voltou dia após dia. É assim que se caminha.'**
  String get yearReviewPersonaConstantLine;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Explorador das Escrituras'**
  String get yearReviewPersonaExplorer;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Você atravessou a Bíblia de ponta a ponta.'**
  String get yearReviewPersonaExplorerLine;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Quem você foi em {year}'**
  String yearReviewPersonaEyebrow(String year);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Constante no grupo'**
  String get yearReviewPersonaGroup;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Você fez o caminho com outros e não largou ninguém.'**
  String get yearReviewPersonaGroupLine;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Aprendiz que cresce'**
  String get yearReviewPersonaGrower;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Hoje você entende o que não entendia no começo do ano.'**
  String get yearReviewPersonaGrowerLine;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Peregrino a caminho'**
  String get yearReviewPersonaPilgrim;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Todo caminho começa com os primeiros passos. Os seus foram dados.'**
  String get yearReviewPersonaPilgrimLine;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Leitor da Palavra'**
  String get yearReviewPersonaReader;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Você leu capítulo por capítulo, sem pressa.'**
  String get yearReviewPersonaReaderLine;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'A frase que ficou'**
  String get yearReviewPhraseEyebrow;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 postal} other{{count} postais}}'**
  String yearReviewPostcards(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{postal no caminho} other{postais no caminho}}'**
  String yearReviewPostcardsWord(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{vez que alguém reconheceu sua caminhada} other{vezes que alguém reconheceu sua caminhada}}'**
  String yearReviewRecognitionsWord(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{selo Constante no grupo} other{selos Constante no grupo}}'**
  String yearReviewSealsWord(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar meu ano'**
  String get yearReviewShareCta;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Seu ano em um card'**
  String get yearReviewShareEyebrow;

  /// Retrospectiva do ano: compartilhar o slide da tela
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get yearReviewShareSlide;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Minha caminhada na Bíblia em {year}, cena a cena, no STWAY: {link}'**
  String yearReviewShareText(String year, String link);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Na Caravana'**
  String get yearReviewStandingEyebrow;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Em {month}, você ficou entre os {pct}% que mais caminharam, de {total} peregrinos.'**
  String yearReviewStandingLine(String month, int pct, int total);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Top {pct}%'**
  String yearReviewStandingTop(int pct);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Toque para continuar'**
  String get yearReviewTap;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Sua caminhada em {year}'**
  String yearReviewTitle(String year);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Você não caminhou sozinho'**
  String get yearReviewTogetherEyebrow;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Mês mais forte: {month}'**
  String yearReviewTopMonthLine(String month);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{trilha completa} other{trilhas completas}}'**
  String yearReviewTrailsWord(int count);

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{versículo guardado de cor} other{versículos guardados de cor}}'**
  String yearReviewVersesWord(int count);

  /// Retrospectiva do ano: vídeo (Peregrino+)
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar em vídeo'**
  String get yearReviewVideoCta;

  /// Retrospectiva do ano: vídeo (Peregrino+)
  ///
  /// In pt, this message translates to:
  /// **'Montando o vídeo do seu ano…'**
  String get yearReviewVideoRendering;

  /// Retrospectiva do ano (docs/postais.md)
  ///
  /// In pt, this message translates to:
  /// **'Maior sequência: {count, plural, =1{1 dia} other{{count} dias seguidos}}'**
  String yearReviewYearStreak(int count);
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
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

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
