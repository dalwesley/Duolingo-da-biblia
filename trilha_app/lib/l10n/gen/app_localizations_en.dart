// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get adventPrizeClosed =>
      'The gift deadline has passed. The walk stays open.';

  @override
  String adventPrizeConfirmed(int done, int total) {
    return '$done of $total scenes confirmed';
  }

  @override
  String get adventPrizeEarnedGroup => 'Your group reached Christmas together.';

  @override
  String get adventPrizeEarnedPair =>
      'You and your Companion reached Christmas together.';

  @override
  String get adventPrizeEarnedSolo =>
      'You walked all of Advent, one step a day.';

  @override
  String adventPrizeEarnedTitle(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return 'You got $_temp0 of Peregrino+';
  }

  @override
  String get adventPrizeKept =>
      'Your months are saved and start when your subscription ends.';

  @override
  String get adventPrizeKicker => 'Advent gift';

  @override
  String adventPrizeMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get adventPrizeNeedsLogin =>
      'Sign in to your account so the gift counts.';

  @override
  String adventPrizePlusUntil(String date) {
    return 'Peregrino+ until $date';
  }

  @override
  String adventPrizePromise(int days, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return 'Walk the $days days of Advent and get up to $_temp0 of Peregrino+.';
  }

  @override
  String adventPrizeRosterBefore(String date) {
    return 'Companion and group count if they are formed by the end of day 1 ($date).';
  }

  @override
  String adventPrizeRosterGroup(int count) {
    return 'You walk with a group. Once $count from the group finish, everyone who finishes gets 3 months.';
  }

  @override
  String get adventPrizeRosterPair =>
      'You walk as a pair. If you both finish, each of you gets 2 months.';

  @override
  String get adventPrizeRosterSolo =>
      'This season you walk on your own. Finish and you get 1 month.';

  @override
  String adventPrizeShareLine(int days, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return 'Walk the $days days and get up to $_temp0 of Peregrino+. As a pair or a group, you get more.';
  }

  @override
  String adventPrizeStepADay(String date, int max) {
    return 'One step a day; each scene counts from its own day. Missed a day? You can do it later, up to $max scenes a day, until $date.';
  }

  @override
  String adventPrizeTierGroup(int count) {
    return 'Finish with $count+ from your group';
  }

  @override
  String get adventPrizeTierPair => 'Finish with your Companion';

  @override
  String get adventPrizeTierSolo => 'Finish on your own';

  @override
  String get adventPrizeUnconfirmed =>
      'Some days weren\'t confirmed (offline, too fast, or over the day\'s limit). Redo the scene while online so it counts toward the gift.';

  @override
  String get adventPrizeWaitingOthers =>
      'When your Companion or group finishes, your gift goes up.';

  @override
  String get appReportCategoryAccount => 'Account and progress';

  @override
  String get appReportCategoryBug => 'Something doesn\'t work';

  @override
  String get appReportCategoryOther => 'Other';

  @override
  String get appReportCategorySubscription => 'Subscription and purchases';

  @override
  String get appReportCategorySuggestion => 'Suggestion';

  @override
  String get appReportCommentHint => 'What you were doing and what went wrong…';

  @override
  String get appReportHintAccount => 'Sign-in, sync, or lost progress';

  @override
  String get appReportHintBug =>
      'A screen froze, a button doesn\'t respond, something vanishes or closes';

  @override
  String get appReportHintOther => 'Something else that doesn\'t fit above';

  @override
  String get appReportHintSubscription =>
      'Peregrino+, billing, or restoring a purchase';

  @override
  String get appReportHintSuggestion => 'An idea to make Stway better';

  @override
  String get appReportIntro =>
      'Tell us what happened. The app version and device go along so we can reproduce it.';

  @override
  String get appReportSent => 'Report sent. Thank you.';

  @override
  String get appReportTitle => 'Report a problem';

  @override
  String atlasAlsoCalled(String names) {
    return 'Also: $names';
  }

  @override
  String atlasAppears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Appears in $count verses',
      one: 'Appears in 1 verse',
    );
    return '$_temp0';
  }

  @override
  String get atlasAttribution =>
      'Data: STEPBible (Tyndale House) and OpenBible.info, CC BY 4.0. Map: Natural Earth.';

  @override
  String get atlasChild => 'child';

  @override
  String get atlasFamily => 'Family';

  @override
  String get atlasFather => 'father';

  @override
  String get atlasFirstMention => 'First mention';

  @override
  String get atlasFound => 'You\'ve met them in scenes';

  @override
  String get atlasLinkedPeople => 'Linked to this place';

  @override
  String atlasMoreRefs(int count) {
    return '+$count';
  }

  @override
  String get atlasMostCited => 'Most mentioned';

  @override
  String get atlasMother => 'mother';

  @override
  String get atlasNoResults => 'No names found.';

  @override
  String get atlasOpen => 'Open the Atlas';

  @override
  String get atlasPartner => 'spouse';

  @override
  String get atlasPassageEmpty =>
      'This passage doesn\'t name any people or places.';

  @override
  String get atlasPassageTitle => 'Who, where and when';

  @override
  String get atlasPeople => 'People';

  @override
  String get atlasPerson => 'Person';

  @override
  String get atlasPlace => 'Place';

  @override
  String get atlasPlaces => 'Places';

  @override
  String get atlasPlacesOf => 'Places in their story';

  @override
  String get atlasReadLess => 'Show less';

  @override
  String get atlasReadMore => 'Read more';

  @override
  String get atlasSearchHint => 'Search a name';

  @override
  String get atlasSibling => 'sibling';

  @override
  String get atlasSoonRow => 'Timeline and maps: coming soon';

  @override
  String get atlasSubtitle => 'People and places of the Bible';

  @override
  String get atlasTitle => 'Atlas';

  @override
  String get atlasTogether => 'Appears together with';

  @override
  String get atlasVerseSection => 'People and places';

  @override
  String atlasVersesShort(int count) {
    return '$count vv.';
  }

  @override
  String get atlasWhen => 'When';

  @override
  String get atlasWhere => 'Where';

  @override
  String get atlasWho => 'Who';

  @override
  String atlasYearsAd(int from, int to) {
    return 'c. AD $from–$to';
  }

  @override
  String atlasYearsBc(int from, int to) {
    return 'c. $from–$to BC';
  }

  @override
  String atlasYearsCross(int from, int to) {
    return 'c. $from BC–AD $to';
  }

  @override
  String get authAccountDisabled =>
      'This account is suspended or inactive. If you think this is a mistake, contact the team at stway.com.br.';

  @override
  String get authAccountExists =>
      'An account already exists with this email using another sign-in method.';

  @override
  String get authEnableProviders =>
      'Enable providers in Firebase Console: Authentication → Sign-in method → Anonymous and/or Google.';

  @override
  String get authFirebaseNotReady => 'Firebase isn\'t ready yet.';

  @override
  String authGenericError(String code, String message) {
    return 'Auth error ($code): $message';
  }

  @override
  String get authInvalidCredential =>
      'Invalid Google credential. Add the app SHA-1 in Firebase and download google-services.json again.';

  @override
  String get authLoginInProgress => 'Sign-in already in progress.';

  @override
  String get authMissingIdToken =>
      'Couldn\'t sign in with Google. Please try again.';

  @override
  String get authNetworkReset =>
      'Network error talking to Firebase Auth (connection reset). Try again on stable Wi‑Fi or mobile data.';

  @override
  String get authNoInternet =>
      'No internet connection. Check your Wi‑Fi or mobile data.';

  @override
  String get authTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get avatarChangePortrait => 'Change portrait';

  @override
  String get avatarOpenProfile => 'Open profile';

  @override
  String bibleBookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books',
      one: '1 book',
    );
    return '$_temp0';
  }

  @override
  String bibleBookFallback(int number) {
    return 'Book $number';
  }

  @override
  String get bibleBookFinished => 'Finished';

  @override
  String bibleBookFinishedOn(String date) {
    return 'Finished on $date';
  }

  @override
  String bibleBookReadSemantics(String book, int read, int total) {
    return '$book, $read of $total chapters read';
  }

  @override
  String bibleChapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String bibleChapterCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ch.',
      one: '1 ch.',
    );
    return '$_temp0';
  }

  @override
  String bibleChapterLabel(int chapter) {
    return 'Chapter $chapter';
  }

  @override
  String bibleChapterReadSemantics(int chapter) {
    return 'Chapter $chapter, read';
  }

  @override
  String bibleChaptersReadOf(int read, int total) {
    return '$read of $total read';
  }

  @override
  String get bibleCompareCopiedAll => 'Comparison copied';

  @override
  String get bibleCompareCopyAll => 'Copy all';

  @override
  String get bibleCompareGreek => 'Greek';

  @override
  String get bibleCompareHebrew => 'Hebrew';

  @override
  String get bibleCompareLiteral => 'Literal';

  @override
  String get bibleCompareLoading => 'Finding this verse in every version…';

  @override
  String get bibleCompareMissing => 'This version does not include this verse.';

  @override
  String get bibleCompareNextVerse => 'Next verse';

  @override
  String get bibleCompareOriginalMissing =>
      'The original of this verse is not in the app yet.';

  @override
  String get bibleComparePrevVerse => 'Previous verse';

  @override
  String get bibleCompareReading => 'reading';

  @override
  String get bibleCompareRtlHint => 'reads right to left ←';

  @override
  String get bibleCompareStudyCta => 'Word by word in the original';

  @override
  String bibleCompareVerseOf(int verse, int total) {
    return 'Verse $verse of $total';
  }

  @override
  String get bibleDonate => 'Donate';

  @override
  String get bibleHeroContinueReading => 'Continue reading';

  @override
  String get bibleHeroFreshBlurb =>
      'Jesus, the Word made flesh — a good place to start.';

  @override
  String bibleHeroOrContinue(String reference) {
    return 'or continue $reference';
  }

  @override
  String get bibleHeroPlanDoneToday => 'Plan: today\'s reading done';

  @override
  String get bibleHeroPlanReading => 'Plan reading';

  @override
  String bibleHeroPlanTodayLine(String portion, int minutes) {
    return 'Today: $portion · ~$minutes min';
  }

  @override
  String get bibleHeroStartHere => 'Continue reading';

  @override
  String get bibleIntroAudience => 'For whom';

  @override
  String bibleIntroAuthorByTradition(String author) {
    return '$author · by tradition';
  }

  @override
  String get bibleIntroWhen => 'When';

  @override
  String get bibleIntroWho => 'Who';

  @override
  String bibleListenVoiceMissing(String language) {
    return 'Your device has no $language voice. Install it in the device\'s text-to-speech settings to listen to this version.';
  }

  @override
  String get bibleLoadError => 'Couldn\'t open the Bible.';

  @override
  String get bibleNewTestament => 'New Testament';

  @override
  String get bibleNoteDelete => 'Delete note';

  @override
  String get bibleNoteHint => 'What does this verse say to you? (optional)';

  @override
  String get bibleNoteSave => 'Save note';

  @override
  String get bibleNoteSaved => 'Note saved';

  @override
  String get bibleNoteShare => 'Share note';

  @override
  String get bibleNoteTagDeus => 'God speaking';

  @override
  String get bibleNoteTagFamilia => 'Family';

  @override
  String get bibleNoteTagJesus => 'Jesus speaking';

  @override
  String get bibleNoteTagMandamento => 'Commandment';

  @override
  String get bibleNoteTagOracao => 'Prayer';

  @override
  String get bibleNoteTagPessoal => 'Personal';

  @override
  String get bibleNoteTagProfecia => 'Prophecy';

  @override
  String get bibleNoteTagPromessa => 'Promise';

  @override
  String get bibleNoteTheme => 'Theme';

  @override
  String get bibleOldTestament => 'Old Testament';

  @override
  String get biblePaperAuto => 'Automatic';

  @override
  String get biblePaperLight => 'Light';

  @override
  String get biblePaperNight => 'Night';

  @override
  String biblePaperSemantics(String paper) {
    return '$paper paper';
  }

  @override
  String get biblePaperSepia => 'Sepia';

  @override
  String get biblePickerBackToBooks => 'Back to books';

  @override
  String get biblePickerTitle => 'Go to';

  @override
  String bibleReadOf(int read, int total) {
    return '$read of $total';
  }

  @override
  String get bibleReaderChapterDone => 'Chapter read';

  @override
  String bibleReaderChapterEnd(String book, int chapter) {
    return 'End of $book $chapter';
  }

  @override
  String bibleReaderChapterReadToast(String book, int chapter) {
    return '$book $chapter read';
  }

  @override
  String get bibleReaderCompleteChapter => 'Finish chapter';

  @override
  String get bibleReaderListen => 'Listen';

  @override
  String get bibleReaderNextChapter => 'Next chapter';

  @override
  String bibleReaderOpenFailed(String reference) {
    return 'Couldn\'t open $reference.';
  }

  @override
  String get bibleReaderPaper => 'Paper';

  @override
  String get bibleReaderPrevChapter => 'Previous chapter';

  @override
  String get bibleReaderPreviewRef => 'Psalm 119:105';

  @override
  String get bibleReaderPreviewVerse =>
      'Your word is a lamp to my feet and a light to my path.';

  @override
  String get bibleReaderReadTag => 'read';

  @override
  String get bibleReaderSettings => 'Reading settings';

  @override
  String get bibleReaderStop => 'Stop';

  @override
  String bibleReaderSubtitle(int chapter, String translation) {
    return 'Chapter $chapter · $translation';
  }

  @override
  String get bibleReaderTextSize => 'Text size';

  @override
  String bibleReaderTooFastToast(String book, int chapter, int minutes) {
    return '$book $chapter marked. To count on the Caravan Reading board, stay about $minutes min in the chapter or listen to the audio, then finish again.';
  }

  @override
  String get bibleReaderUpNext => 'Up next';

  @override
  String get bibleReaderVersion => 'Version';

  @override
  String get bibleSceneHookChapter => 'Scene in this chapter';

  @override
  String bibleSceneHookMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more in this chapter',
      one: '1 more in this chapter',
    );
    return '$_temp0';
  }

  @override
  String get bibleSceneHookPlay => 'Enter the scene';

  @override
  String get bibleSceneHookVerse => 'Scene in this passage';

  @override
  String get bibleSearchBookHit => 'Book';

  @override
  String get bibleSearchButtonHint => 'Search book, verse or word…';

  @override
  String get bibleSearchButtonSemantics => 'Search book or verse';

  @override
  String get bibleSearchEmpty => 'No results found';

  @override
  String get bibleSearchFieldHint => 'E.g. Apocalipse, amor, fé…';

  @override
  String get bibleSearchSubtitle => 'Books and verses';

  @override
  String get bibleSearchTitle => 'Search';

  @override
  String bibleSectionBooksSemantics(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$title, $count books',
      one: '$title, 1 book',
    );
    return '$_temp0';
  }

  @override
  String get bibleShareAsText => 'Share as text';

  @override
  String get bibleShareImage => 'Share image';

  @override
  String get bibleShareIncludeNote => 'Include my note';

  @override
  String bibleShareNoteBy(String name) {
    return '$name\'s note';
  }

  @override
  String get bibleShareNoteMine => 'My note';

  @override
  String get bibleSharePreparing => 'Preparing…';

  @override
  String get bibleShareTextFooter => 'Via Stway';

  @override
  String get bibleShareTitle => 'Share verse';

  @override
  String bibleShareVia(String ref) {
    return '$ref — via Stway';
  }

  @override
  String bibleShelfChapters(int read, int total) {
    return '$read of $total chapters';
  }

  @override
  String get bibleTabRead => 'Read';

  @override
  String get bibleTabReading => 'Plans';

  @override
  String get bibleTapToClose => 'Tap to close';

  @override
  String get bibleTapToOpen => 'Tap to open';

  @override
  String get bibleTitle => 'Bible';

  @override
  String bibleTranslationSoonBody(String name) {
    return 'We don\'t have $name yet. It\'s coming to the app soon. You can support the project to help bring more versions.';
  }

  @override
  String get bibleTranslationSoonTitle => 'Translation coming soon';

  @override
  String get bibleVerseCompare => 'Compare versions';

  @override
  String get bibleVerseCompareShort => 'Compare';

  @override
  String get bibleVerseCompareShortDetail => 'this verse in other versions';

  @override
  String get bibleVerseCopied => 'Verse copied';

  @override
  String get bibleVerseCopy => 'Copy';

  @override
  String get bibleVerseCopyDetail => 'text with the reference';

  @override
  String bibleVerseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
    );
    return '$_temp0';
  }

  @override
  String get bibleVerseDeepBody => 'What lies behind these words.';

  @override
  String get bibleVerseDeepTitle => 'Go deeper';

  @override
  String get bibleVerseKeepBody => 'Save, note or copy this verse.';

  @override
  String get bibleVerseKeepTitle => 'Keep it';

  @override
  String get bibleVerseListenDetail => 'read aloud from here on';

  @override
  String get bibleVerseListenFromHere => 'Listen from here';

  @override
  String get bibleVerseListenShort => 'Listen';

  @override
  String get bibleVerseNote => 'Note';

  @override
  String get bibleVerseNoteDetail => 'a theme and what spoke to you';

  @override
  String get bibleVerseNoted => 'Noted';

  @override
  String get bibleVerseNotedDetail => 'tap to see your note';

  @override
  String get bibleVerseOriginal => 'In the original';

  @override
  String get bibleVerseOriginalAll => 'See all';

  @override
  String get bibleVerseOriginalDetail => 'Hebrew and Greek, word by word';

  @override
  String bibleVersePeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count names in this verse',
      one: '1 name in this verse',
      zero: 'no one named here',
    );
    return '$_temp0';
  }

  @override
  String get bibleVersePeopleDetail => 'who and where the text names';

  @override
  String bibleVerseRefsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linked passages',
      one: '1 linked passage',
      zero: 'none linked',
    );
    return '$_temp0';
  }

  @override
  String get bibleVerseRefsDetail => 'other linked passages';

  @override
  String get bibleVerseRefsShort => 'Cross-references';

  @override
  String get bibleVerseSave => 'Save';

  @override
  String get bibleVerseSaveDetail => 'find it in your saved verses';

  @override
  String get bibleVerseSaved => 'Saved';

  @override
  String get bibleVerseSavedDetail => 'in your saved verses';

  @override
  String bibleVerseSemantics(int number, String text) {
    return 'Verse $number. $text';
  }

  @override
  String get bibleVerseShareDetail => 'a card to send';

  @override
  String get bibleVerseStudy => 'See in the original';

  @override
  String get bibleVerseVoiceBody =>
      'Out loud, in another version or on a card.';

  @override
  String get bibleVerseVoiceTitle => 'Hear it, pass it on';

  @override
  String get bibleVoiceEnglish => 'English';

  @override
  String get bibleVoicePortuguese => 'Portuguese';

  @override
  String get bibleVoiceSpanish => 'Spanish';

  @override
  String get bonusEarnedLabel => 'Scene bonus';

  @override
  String bonusIntroAlmost(int steps) {
    return '1 word wrong: +$steps';
  }

  @override
  String bonusIntroFirstTry(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n first-try rights',
      one: '1 first-try right',
    );
    return '$_temp0';
  }

  @override
  String bonusIntroMath(int base, int n) {
    return '$base steps × $n';
  }

  @override
  String get bonusIntroPerfect => 'Perfect scene! All on the first try.';

  @override
  String bonusIntroRight(int steps) {
    return 'All right: +$steps';
  }

  @override
  String get bonusIntroRule =>
      'All right: you get it all. One miss: half. More: nothing.';

  @override
  String bonusIntroStake(int steps) {
    return 'Worth $steps steps';
  }

  @override
  String get bonusIntroTapToStart => 'Tap to start';

  @override
  String get bonusIntroTitle => 'Bonus question!';

  @override
  String get bonusIntroWrong => '2 or more wrong: 0 steps';

  @override
  String get bonusStepsUnit => 'steps';

  @override
  String get bonusWrongTitle => 'Wrong';

  @override
  String get bookFinishedBody =>
      'Chapter by chapter, to the end. The seal stays in your Bible with today’s date.';

  @override
  String get bookFinishedEyebrow => 'Book finished';

  @override
  String bookFinishedTitle(String book) {
    return 'You finished $book';
  }

  @override
  String broughtCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people came through your invite',
      one: '1 person came through your invite',
    );
    return '$_temp0';
  }

  @override
  String get broughtInvite => 'Invite someone';

  @override
  String broughtMonthsEarned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You\'ve earned $count months of Peregrino+ from invites.',
      one: 'You\'ve earned 1 month of Peregrino+ from invites.',
    );
    return '$_temp0';
  }

  @override
  String broughtNextMedal(int current, int target, String medal) {
    return '$current of $target to the $medal medal';
  }

  @override
  String get broughtPitch =>
      'Call someone to walk through the Word with you. Whoever joins through your link shows up here.';

  @override
  String get broughtPitchTitle => 'No one walks alone';

  @override
  String get broughtPlusBadge => 'Subscribed';

  @override
  String broughtSeeAll(int count) {
    return 'See all ($count)';
  }

  @override
  String broughtTileMedalDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Medal for bringing $count people',
      one: 'Medal for bringing 1 person',
    );
    return '$_temp0';
  }

  @override
  String get broughtTilePlusDetail => '1 free month if they subscribe';

  @override
  String get broughtTilePlusTitle => 'Peregrino+';

  @override
  String get broughtTitle => 'Who you brought';

  @override
  String get broughtViaCompanion => 'through Companion';

  @override
  String get broughtViaGift => 'through a trail pass';

  @override
  String get broughtViaGroup => 'through your group';

  @override
  String get broughtViaLink => 'through your link';

  @override
  String get canonEvangelhosBlurb => 'The life of Jesus';

  @override
  String get canonEvangelhosTitle => 'Gospels';

  @override
  String get canonGeraisBlurb => 'Hebrews to Jude';

  @override
  String get canonGeraisTitle => 'General letters';

  @override
  String get canonHistoriaNtBlurb => 'Acts of the Apostles';

  @override
  String get canonHistoriaNtTitle => 'History';

  @override
  String get canonHistoricosBlurb => 'The history of Israel';

  @override
  String get canonHistoricosTitle => 'Historical';

  @override
  String get canonPaulinasBlurb => 'Romans to Philemon';

  @override
  String get canonPaulinasTitle => 'Pauline letters';

  @override
  String get canonPentateucoBlurb => 'The Law';

  @override
  String get canonPentateucoTitle => 'Pentateuch';

  @override
  String get canonPoeticosBlurb => 'Job to Song of Songs';

  @override
  String get canonPoeticosTitle => 'Poetic and wisdom';

  @override
  String get canonProfeciaBlurb => 'Revelation';

  @override
  String get canonProfeciaTitle => 'Prophecy';

  @override
  String get canonProfetasMaioresBlurb => 'Isaiah to Daniel';

  @override
  String get canonProfetasMaioresTitle => 'Major prophets';

  @override
  String get canonProfetasMenoresBlurb => 'Hosea to Malachi';

  @override
  String get canonProfetasMenoresTitle => 'Minor prophets';

  @override
  String get caravanAlbumOnTheWay => 'On the way';

  @override
  String caravanAnanArrived(String month) {
    return 'We made it! The $month postcard is yours.';
  }

  @override
  String caravanAnanArrivedNeed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'We made it! $count more scenes and the postcard is yours.',
      one: 'We made it! 1 more scene and the postcard is yours.',
    );
    return '$_temp0';
  }

  @override
  String caravanAnanFast(int day) {
    return 'What a pace! At this rate we arrive on day $day, well before the month ends.';
  }

  @override
  String caravanAnanFinal(int days, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last $days days!',
      one: 'Last day!',
    );
    String _temp1 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left scenes',
      one: '1 scene',
    );
    return '$_temp0 $_temp1 to the arrival — let\'s go together.';
  }

  @override
  String caravanAnanNeedYou(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more scenes and the $month postcard is yours too.',
      one: '1 more scene and the $month postcard is yours too.',
    );
    return '$_temp0';
  }

  @override
  String get caravanAnanSaying1 => 'No one walks alone around here.';

  @override
  String get caravanAnanSaying2 => 'One step at a time is still a road.';

  @override
  String get caravanAnanSaying3 =>
      'I\'ll lead the way — just follow the cloud.';

  @override
  String get caravanAnanSaying4 =>
      'Every scene of yours is part of everyone\'s road.';

  @override
  String get caravanAnanSaying5 => 'Those who walk together go farther.';

  @override
  String caravanAnanStalled(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'The caravan has been resting for $days days.',
      one: 'The caravan stopped yesterday.',
    );
    return '$_temp0 One scene of yours gets everyone moving again.';
  }

  @override
  String get caravanAnanStart =>
      'The stage has begun! Every scene you walk lights up part of the road.';

  @override
  String get caravanArrival => 'Arrival';

  @override
  String get caravanBoardBibleHidden => 'Reading kept private';

  @override
  String get caravanBoardChallenge => 'Challenge';

  @override
  String get caravanBoardChallengeCta => 'Challenge someone';

  @override
  String caravanBoardChallenges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count challenges',
      one: '1 challenge',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChaseChallenges(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count challenges to $name',
      one: '1 challenge to $name',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChaseChapters(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters to $name',
      one: '1 chapter to $name',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChaseDays(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days to $name',
      one: '1 day to $name',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChaseSteps(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps to $name',
      one: '1 step to $name',
    );
    return '$_temp0';
  }

  @override
  String caravanBoardChaseTogether(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days together to $name',
      one: '1 day together to $name',
    );
    return '$_temp0';
  }

  @override
  String get caravanBoardCompanion => 'Company';

  @override
  String get caravanBoardCompanionCta => 'Invite to walk together';

  @override
  String get caravanBoardDays => 'Days';

  @override
  String get caravanBoardEmpty =>
      'No one is on this board yet. The month is open.';

  @override
  String get caravanBoardEmptyChallenge =>
      'No one has finished a Challenge yet this month. Call someone.';

  @override
  String get caravanBoardEmptyCompanion =>
      'No pair has walked together yet this month. Invite someone to walk with you.';

  @override
  String get caravanBoardEmptyReading =>
      'No one has read a chapter yet this month.';

  @override
  String get caravanBoardError => 'Couldn\'t load this board.';

  @override
  String get caravanBoardLeading => 'You\'re in the lead';

  @override
  String caravanBoardPairAnd(String a, String b) {
    return '$a & $b';
  }

  @override
  String get caravanBoardPrizePodium =>
      'When the month closes, the top 3 of each mode reach the podium.';

  @override
  String caravanBoardPrizeTitle(String title) {
    return 'When the month closes, whoever is ahead takes the title $title.';
  }

  @override
  String get caravanBoardReading => 'Reading';

  @override
  String get caravanBoardReadingCta => 'Open the Bible';

  @override
  String get caravanBoardSteps => 'Steps';

  @override
  String get caravanBoardTiedLead => 'Tied for the lead: one more decides it';

  @override
  String caravanBoardTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days together',
      one: '1 day together',
    );
    return '$_temp0';
  }

  @override
  String get caravanBoardYouOut => 'You are not on this board yet.';

  @override
  String get caravanClaimedAnan => 'Thus far the Lord has helped us.';

  @override
  String get caravanGoalClaim => 'Reveal the postcard';

  @override
  String caravanGoalCount(int done, int goal, int mine) {
    String _temp0 = intl.Intl.pluralLogic(
      mine,
      locale: localeName,
      other: '$mine are yours',
      one: '1 is yours',
      zero: 'none of yours yet',
    );
    return '$done of $goal scenes · $_temp0';
  }

  @override
  String caravanGoalHeadline(String month) {
    return 'Together to the $month postcard';
  }

  @override
  String caravanGoalHeadlineShort(String month) {
    return 'Group Goal: $month Postcard';
  }

  @override
  String caravanGoalProgress(int done, int goal, int mine) {
    String _temp0 = intl.Intl.pluralLogic(
      mine,
      locale: localeName,
      other: '$mine are yours',
      one: '1 is yours',
      zero: 'none of yours yet',
    );
    return 'Total progress: $done / $goal scenes · $_temp0';
  }

  @override
  String caravanGoalTitle(String month) {
    return '$month stage';
  }

  @override
  String caravanHereToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count here today',
      one: '1 here today',
    );
    return '$_temp0';
  }

  @override
  String caravanHiddenRanks(int count, int from, int to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilgrims (#$from–#$to)',
      one: '1 pilgrim (#$from)',
    );
    return '$_temp0';
  }

  @override
  String get caravanLeading => 'You\'re leading the caravan';

  @override
  String caravanNextToPass(int steps, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps steps to $name',
      one: '1 step to $name',
    );
    return '$_temp0';
  }

  @override
  String get caravanPostcardArrived => 'Thus far the Lord has helped us';

  @override
  String caravanPostcardInsight(int count) {
    return 'No one walks alone: the caravan walked $count scenes together.';
  }

  @override
  String caravanPostcardTitle(String month) {
    return '$month caravan';
  }

  @override
  String get caravanPostcardsSection => 'Caravan';

  @override
  String get caravanPreviewBody =>
      'Tap the eye on each card to show or hide it. Faded cards are only visible to you.';

  @override
  String get caravanPreviewCardCaption =>
      'See your profile the way others do and choose what shows.';

  @override
  String get caravanPreviewTitle => 'How your caravan sees you';

  @override
  String get caravanSeeAll => 'See the whole caravan';

  @override
  String get caravanSeePostcard => 'See the postcard';

  @override
  String get caravanStop1 => '1st rest';

  @override
  String get caravanStop2 => '2nd rest';

  @override
  String caravanStopToast(String stop) {
    return '$stop! Part of the postcard appeared.';
  }

  @override
  String get caravanWholeEnd => 'End of the caravan';

  @override
  String get caravanWholeTitle => 'This month\'s caravan';

  @override
  String get categoryApocalipseBlurb =>
      'The book of Revelation, written by John the Evangelist.';

  @override
  String get categoryApocalipseTitle => 'Revelation';

  @override
  String get categoryConhecerADeusBlurb =>
      'God comes first: the Creator, the name I AM, holiness, the shepherd, and the Word made flesh. Five scenes to draw near to him.';

  @override
  String get categoryConhecerADeusTitle => 'Know God';

  @override
  String get categoryCristologiaBlurb =>
      'Who Jesus is: God and man, prophet, priest, and king. The trail walks through his person and his work — incarnation, cross, resurrection, and lordship.';

  @override
  String get categoryCristologiaTitle => 'Christology';

  @override
  String get categoryDiscipuladoBlurb =>
      'Following Jesus day by day: the Sermon on the Mount, family, mission and starting over. Faith that becomes a path.';

  @override
  String get categoryDiscipuladoTitle => 'Discipleship';

  @override
  String get categoryEntenderABibliaBlurb =>
      'A panorama of the Bible\'s story: creation, fall, promise, deliverance, the Servant, the resurrection, and new creation — seven scenes of the whole arc.';

  @override
  String get categoryEntenderABibliaTitle => 'Understand the Bible';

  @override
  String get categoryEpistolasBlurb =>
      'Twenty-one letters to the early churches — thirteen by Paul and eight by other authors.';

  @override
  String get categoryEpistolasTitle => 'Epistles or apostolic letters';

  @override
  String get categoryEvangelhosBlurb =>
      'Birth, ministry, death, resurrection, and ascension of Jesus — Matthew to John.';

  @override
  String get categoryEvangelhosTitle => 'Gospels';

  @override
  String get categoryHermeneuticaBlurb =>
      'How to read the Bible with care and faithfulness. The text in its context, the kind of book it is, and Christ\'s place in the whole story — without forcing a verse on its own.';

  @override
  String get categoryHermeneuticaTitle => 'Hermeneutics';

  @override
  String get categoryHistoriaIgrejaBlurb =>
      'How the faith reached us: shared life in Acts, persecution, the councils and creeds, and the Reformation that returned to the Gospel.';

  @override
  String get categoryHistoriaIgrejaTitle => 'Church history';

  @override
  String get categoryHistoricosAtBlurb =>
      'The history of Israel from the conquest of the Promised Land to the Babylonian exile.';

  @override
  String get categoryHistoricosAtTitle => 'Historical books';

  @override
  String get categoryHistoricosNtBlurb =>
      'Acts of the Apostles — the outpouring of the Spirit and the spread of the Gospel.';

  @override
  String get categoryHistoricosNtTitle => 'Early church history';

  @override
  String get categoryIntertestamentarioBlurb =>
      'About 400 years of silence between the Old and New Testaments.';

  @override
  String get categoryIntertestamentarioTitle => 'Intertestamental period';

  @override
  String get categoryLinguasBlurb =>
      'A first path into biblical Hebrew and Greek: the alphabet, root words, and how a translation is made. The aim is to read more carefully, not to replace the Bible in your own language.';

  @override
  String get categoryLinguasTitle => 'Original languages';

  @override
  String get categoryOracaoBlurb =>
      'The Lord\'s Prayer as a school of prayer, perseverance and the help of the Spirit. And fasting as a way to surrender desire before the Father.';

  @override
  String get categoryOracaoTitle => 'Prayer';

  @override
  String get categoryPanoramaBlurb =>
      'The high points of each book in a few scenes. Get to know the whole book before going chapter by chapter.';

  @override
  String get categoryPanoramaTitle => 'Overview';

  @override
  String get categoryParabolasMilagresBlurb =>
      'The teaching and the signs of Jesus. The parables show what the kingdom is like; the miracles reveal who he is — bread, sight, the storm, life — echoing the Old Testament.';

  @override
  String get categoryParabolasMilagresTitle => 'Parables and miracles';

  @override
  String get categoryPazNoDiaBlurb =>
      'A breath in the middle of the day: cast anxiety on the Father and walk in trust. Five short scenes for a restless heart.';

  @override
  String get categoryPazNoDiaTitle => 'Peace in your day';

  @override
  String get categoryPentateucoBlurb =>
      'The first five books of the Bible — the Torah, the Book of the Law, in chronological order.';

  @override
  String get categoryPentateucoTitle => 'Pentateuch';

  @override
  String get categoryPersonagensBlurb =>
      'Lives that carry the story: Abraham, Moses, David, the prophets, Mary, Peter, Paul. Each trail follows one person across several books, including their failures, and how that life points to Christ.';

  @override
  String get categoryPersonagensTitle => 'Bible characters';

  @override
  String get categoryPoeticosBlurb =>
      'Poetry, wisdom, proverbs, and songs — arranged by relevance.';

  @override
  String get categoryPoeticosTitle => 'Poetic books';

  @override
  String get categoryProfetasMaioresBlurb =>
      'Isaiah to Daniel — the longer works among the prophetic writings.';

  @override
  String get categoryProfetasMaioresTitle => 'Major prophets';

  @override
  String get categoryProfetasMenoresBlurb =>
      'Hosea to Malachi — twelve books; the name refers to length, not importance.';

  @override
  String get categoryProfetasMenoresTitle => 'Minor prophets';

  @override
  String get categoryPromessaCumprimentoBlurb =>
      'Promises God makes in the Old Testament and the way Jesus fulfills them. Offspring, Passover, the son of David, the suffering servant, and the new covenant, read beside the Gospel.';

  @override
  String get categoryPromessaCumprimentoTitle => 'Promise and fulfillment';

  @override
  String get categorySistematicaBlurb =>
      'Doctrine gathered from the whole Bible: God, humanity, salvation, the Spirit, the church, and the end of the story — and the thread that ties it all together, from creation to new creation.';

  @override
  String get categorySistematicaTitle => 'Systematic and dogmatic theology';

  @override
  String get categoryTemasBiblicosBlurb =>
      'Threads that run through all of Scripture: covenant, kingdom, God\'s presence, holiness, justice, exile and return. Each trail follows one theme from Genesis to Revelation.';

  @override
  String get categoryTemasBiblicosTitle => 'Bible themes';

  @override
  String get celebrationBackHome => 'Back to home';

  @override
  String get celebrationBackToMap => 'Back to map';

  @override
  String celebrationConstancy(int days, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days in a row this month',
      one: 'first scene day this month',
    );
    return 'Day secured · $_temp0 · +$steps steps';
  }

  @override
  String get celebrationEchoKicker => 'Today you saw';

  @override
  String get celebrationHelpContinue => 'Help keep it going';

  @override
  String get celebrationInviteSubtitle =>
      'One companion. No ranking — just presence.';

  @override
  String get celebrationInviteTitle => 'A companion on the trail';

  @override
  String celebrationModeDone(String mode) {
    return '$mode mode complete';
  }

  @override
  String celebrationModeRetryPrompt(String mode, String subtitle) {
    return 'How about answering again in $mode? $subtitle';
  }

  @override
  String celebrationModeReviewCta(String mode) {
    return 'Review a scene in $mode';
  }

  @override
  String celebrationModeSwitchCta(String mode) {
    return 'Switch to $mode';
  }

  @override
  String celebrationModeTryCta(String mode) {
    return 'Try in $mode';
  }

  @override
  String celebrationModeTryPrompt(String mode) {
    return 'Want to try this scene\'s questions in $mode?';
  }

  @override
  String get celebrationOtherPaths => 'Other paths';

  @override
  String celebrationRhythmLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes today',
      one: '1 scene today',
    );
    return '$_temp0. How about another path?';
  }

  @override
  String celebrationSceneDoneIn(String mode) {
    return 'Scene complete in $mode';
  }

  @override
  String get celebrationSealKicker => 'Encounter';

  @override
  String celebrationSeeYouTomorrow(int hour) {
    return 'See you tomorrow at $hour:00';
  }

  @override
  String get celebrationStatAccuracy => 'Accuracy';

  @override
  String get celebrationStatSteps => 'Steps';

  @override
  String get celebrationStatStepsReplay => 'Replay · 35%';

  @override
  String get celebrationStatStepsReplayDone => 'Today\'s replays already paid';

  @override
  String get celebrationStatStepsReview => 'Mistake review';

  @override
  String get celebrationStatStreak => 'Streak';

  @override
  String celebrationStatStreakValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get celebrationTomorrowKicker => 'Tomorrow';

  @override
  String get challengeSoonBody =>
      'We\'re getting challenges ready: you call someone and you both play the same scene by Sunday. Hang on: when it opens, you\'ll hear about it here.';

  @override
  String get challengeSoonItemCall => 'Call someone from the Caravan';

  @override
  String get challengeSoonItemScene => 'The same scene for both, by Sunday';

  @override
  String get challengeSoonItemWin => 'Whoever gets more right wins';

  @override
  String get challengeSoonJoined =>
      'Done! We\'ll let you know when challenges open.';

  @override
  String get challengeSoonTitle => 'Challenges are on the way';

  @override
  String get chestBencaoMessage =>
      '\"The Lord bless you and keep you\" — Numbers 6:24.';

  @override
  String get chestBencaoTitle => 'Rare blessing';

  @override
  String get chestDailyTitle => 'Daily chest';

  @override
  String get chestGraoMessage =>
      'Small today, a seed of something greater tomorrow.';

  @override
  String get chestGraoTitle => 'Grain of wheat';

  @override
  String get chestGuardadaMessage =>
      'This moment is worth a verse kept in the heart today.';

  @override
  String get chestGuardadaTitle => 'Word kept';

  @override
  String get chestLampadaMessage =>
      '\"Your word is a lamp to my feet\" — Psalm 119:105.';

  @override
  String get chestLampadaTitle => 'Lit lamp';

  @override
  String get chestLockedShort => 'Locked';

  @override
  String get chestMapaMessage =>
      'A kept curiosity: every chapter you read adds to your trail.';

  @override
  String get chestMapaTitle => 'Map of the day';

  @override
  String get chestOfferBody =>
      'You finished today\'s scene. Open it and see what the path kept for you.';

  @override
  String get chestOfferTitle => 'Your daily chest is here';

  @override
  String get chestOpen => 'Open the chest';

  @override
  String get chestOpenShort => 'Open';

  @override
  String get chestOpened => 'Opened';

  @override
  String get chestPassoMessage =>
      'One more day walking — that is what forms a pilgrim.';

  @override
  String get chestPassoTitle => 'Steady step';

  @override
  String get chestRarityCommon => 'Common';

  @override
  String get chestRarityRare => 'Rare';

  @override
  String get chestRarityUltra => 'Ultra rare';

  @override
  String get chestRarityUncommon => 'Uncommon';

  @override
  String get chestRarityVeryRare => 'Very rare';

  @override
  String get chestReadyShort => 'Ready to open';

  @override
  String get chestRewards => 'Rewards';

  @override
  String get chestTapHint =>
      'Tap again and again until the bar fills and the chest opens';

  @override
  String get chestVozMessage =>
      'Your streak already speaks louder than any word.';

  @override
  String get chestVozTitle => 'Voice of the caravan';

  @override
  String get comebackEyebrow => 'The pilgrim';

  @override
  String comebackSubtitle(String name) {
    return '$name, the trail is waiting for you. One scene restarts your streak.';
  }

  @override
  String comebackSubtitleGap(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$name, it\'s been $count days without a scene. Just one is enough to get back on the path.',
      one:
          '$name, it\'s been 1 day without a scene. Just one is enough to get back on the path.',
    );
    return '$_temp0';
  }

  @override
  String get comebackTitle => 'Your streak is waiting';

  @override
  String get comingSoonComingHeader => 'What\'s coming';

  @override
  String get comingSoonEyebrow => 'Coming soon';

  @override
  String get comingSoonMeanwhileCaravan =>
      'Meanwhile, keep going in the Caravan: every scene counts steps this week.';

  @override
  String get comingSoonMeanwhileCompanion =>
      'Meanwhile, invite someone to walk with you in Companion and keep going in the Caravan.';

  @override
  String get comingSoonNotifyMe => 'Notify me';

  @override
  String get comingSoonSaving => 'Saving…';

  @override
  String get commonActive => 'Active';

  @override
  String get commonBack => 'Back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonCollect => 'Collect';

  @override
  String get commonComingSoon => 'Coming soon';

  @override
  String get commonContinue => 'Continue';

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: '0 days',
    );
    return '$_temp0';
  }

  @override
  String get commonGotIt => 'Got it';

  @override
  String get commonModule => 'Module';

  @override
  String get commonNextScene => 'Next scene';

  @override
  String get commonNotNow => 'Not now';

  @override
  String get commonOff => 'Off';

  @override
  String commonPlusSteps(int count) {
    return '+$count steps';
  }

  @override
  String get commonSave => 'Save';

  @override
  String get commonScene => 'Scene';

  @override
  String commonScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes',
      one: '1 scene',
    );
    return '$_temp0';
  }

  @override
  String get commonSendWhatsApp => 'Send on WhatsApp';

  @override
  String get commonShare => 'Share';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonStart => 'Start';

  @override
  String get commonToday => 'Today';

  @override
  String get commonTrail => 'Trail';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get commonYou => 'You';

  @override
  String get companionAwaitingCode =>
      'Waiting for someone to join with the code';

  @override
  String get companionCallSubtitle =>
      'One spot only: inviting someone else undoes the previous invite.';

  @override
  String get companionCallTitle => 'Invite to walk together';

  @override
  String companionDaysTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days walking together',
      one: '1 day walking together',
    );
    return '$_temp0';
  }

  @override
  String companionDaysWithoutStudy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days behind on the journey',
      one: '1 day behind on the journey',
    );
    return '$_temp0';
  }

  @override
  String get companionDelayDustyHeadline => 'Missing you on the trail';

  @override
  String get companionDelayDustyInsight => 'Dust has already covered the path';

  @override
  String get companionDelayFreshHeadline => 'Falling behind';

  @override
  String get companionDelayFreshInsight =>
      'Falling behind in our companionship';

  @override
  String get companionDelayLostHeadline => 'There\'s still room by my side';

  @override
  String get companionDelayLostInsight => 'But we can keep going together';

  @override
  String get companionErrorAlreadyHave => 'You already have a companion.';

  @override
  String get companionErrorCreateInvite => 'Couldn\'t create the invite.';

  @override
  String get companionErrorInvalidCode =>
      'Invalid code or the companion pair is already full.';

  @override
  String get companionErrorLeave =>
      'Couldn\'t leave the companionship. Check your connection.';

  @override
  String get companionErrorLoad =>
      'Couldn\'t update your companion. Check your connection.';

  @override
  String get companionErrorSignInCreate =>
      'Sign in with Google to create a companion.';

  @override
  String get companionErrorSignInJoin =>
      'Sign in with Google to join a companion.';

  @override
  String get companionErrorSignInWave => 'Sign in to wave in the app.';

  @override
  String get companionErrorWave => 'Couldn\'t send the wave.';

  @override
  String get companionFallbackName => 'Companion';

  @override
  String companionInviteBody(String name) {
    return '$name invited you to walk together';
  }

  @override
  String companionInviteCalled(String name) {
    return 'You invited $name. Once they accept, you start walking together.';
  }

  @override
  String get companionInviteGone => 'This invite is no longer open.';

  @override
  String get companionInviteLabel => 'Companion invite';

  @override
  String get companionNextStepTogether =>
      'Shall we take the next step together?';

  @override
  String companionPartnerAway(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days without walking — the trail misses $name',
      one: '1 day without walking — the trail misses $name',
    );
    return '$_temp0';
  }

  @override
  String companionPartnerAwayAfterStep(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'You already took your step — $name is $_temp0 behind';
  }

  @override
  String companionPartnerNotYet(String name) {
    return 'You already took your step — $name hasn\'t shown up yet';
  }

  @override
  String get companionPresetComeBack =>
      'I\'m waiting for you to clear the trail';

  @override
  String get companionPresetMissed => 'I missed you on the trail';

  @override
  String get companionPresetOnTrail => 'I\'m waiting for you on the trail';

  @override
  String get companionPresetResume => 'We can pick it up — I\'m here';

  @override
  String get companionPresetStepCome => 'I took my step today. Coming?';

  @override
  String get companionPresetWalkToday => 'Let\'s walk together today';

  @override
  String get companionPresetYoursNext =>
      'I already took my step — yours is next';

  @override
  String companionShareDefault(String name) {
    return 'Hey $name 👋\nI already took my steps today in Stway — I\'m waiting for you!\nComing?';
  }

  @override
  String companionShareDusty(String name, int days) {
    return 'Hey $name 👋\nIt\'s been $days days since we last walked together in Stway.\nThe path stays open — I\'m waiting for you!\nComing?';
  }

  @override
  String get companionShareFallbackName => 'you';

  @override
  String companionShareFresh(String name) {
    return 'Hey $name 👋\nI missed you on our walk in Stway.\nI already took my steps today and I\'m waiting for you!\nComing?';
  }

  @override
  String companionShareLost(String name, int days) {
    return 'Hey $name 👋\nThere\'s still room by my side!\nIt\'s been $days days since we last walked together in Stway.\n\nBut we can pick it up — I already took my steps today.\nComing?';
  }

  @override
  String get companionSheetEyebrow => 'Companion';

  @override
  String companionSheetFormedBody(int steps) {
    return 'You walk together now.\nEvery day you both do the scene, the cord grows and you both earn steps: +$steps a day, with a bonus every month.';
  }

  @override
  String companionSheetFormedBodyNamed(String name, int steps) {
    return 'Now you and $name walk together.\nEvery day you both do the scene, the cord grows and you both earn steps: +$steps a day, with a bonus every month.';
  }

  @override
  String get companionSheetFormedCta => 'Walk together';

  @override
  String get companionSheetFormedTitle => 'Companion joined';

  @override
  String get companionSheetInviteConfirmSubtitle =>
      'Someone invited you to walk together.\nOne tap — no code to type.';

  @override
  String get companionSheetInviteConfirmTitle => 'Companion invite';

  @override
  String get companionSheetInviteCta => 'Invite a companion';

  @override
  String companionSheetPromptBody(int steps) {
    return 'One companion. Every day you both do the scene, the cord grows — and so do the steps: +$steps a day, with a bonus every month.';
  }

  @override
  String companionSheetPromptBodyDay2(int steps) {
    return 'Two streak days. Walk with one person — not three hundred. Every day together the cord grows: +$steps steps a day for both, with a bonus every month.';
  }

  @override
  String get companionSheetPromptTitle => 'Invite someone to walk with you';

  @override
  String get companionSheetPromptTitleDay2 => 'Walk with someone';

  @override
  String get companionSoonBody =>
      'We\'re getting study partners ready: someone to walk with you, one day at a time. Hang on: when it opens, you\'ll hear about it here.';

  @override
  String get companionSoonItemNudge =>
      'A wave reminds whoever hasn\'t walked yet';

  @override
  String get companionSoonItemPair => 'One person walks with you';

  @override
  String get companionSoonItemToday => 'You both see who has walked today';

  @override
  String get companionSoonJoined =>
      'Done! We\'ll let you know when study partners open.';

  @override
  String get companionSoonTitle => 'Study partners are on the way';

  @override
  String get companionWalkedTogetherToday => 'You walked together today';

  @override
  String companionWaveFor(String name) {
    return 'You already took your step — wave to $name';
  }

  @override
  String get companionWeekClosed => 'Week closed together';

  @override
  String companionWeekDays(int count) {
    return '$count of 7 days together this week';
  }

  @override
  String companionYourTurn(String name) {
    return '$name already walked — your turn';
  }

  @override
  String get contentNameNotAllowed =>
      'That name can\'t be used. Pick another one.';

  @override
  String get contentTextNotAllowed =>
      'That note has words that can\'t be used.';

  @override
  String cordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get cordLookGoldCord => 'Golden cord';

  @override
  String get cordLookGoldThread => 'One week';

  @override
  String get cordLookRadiant => 'Shining cord';

  @override
  String get cordLookTwo => 'New cord';

  @override
  String cordNextGoldCord(int count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days to the golden cord: + $steps steps',
      one: '1 day to the golden cord: + $steps steps',
    );
    return '$_temp0';
  }

  @override
  String cordNextGoldThread(int count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days to a week of cord: + $steps steps',
      one: '1 day to a week of cord: + $steps steps',
    );
    return '$_temp0';
  }

  @override
  String cordNextRadiant(int count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days to the shining cord: + $steps steps',
      one: '1 day to the shining cord: + $steps steps',
    );
    return '$_temp0';
  }

  @override
  String cordNextYear(int count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days to a year of cord: + $steps steps',
      one: '1 day to a year of cord: + $steps steps',
    );
    return '$_temp0';
  }

  @override
  String cordPayout(int days, int steps) {
    return '$days-day cord: + $steps steps';
  }

  @override
  String cordPayoutMilestone(int days, int steps, int bonus) {
    return '$days-day cord: + $steps steps and + $bonus for the milestone';
  }

  @override
  String cordStateBroken(int steps) {
    return 'The cord snapped. The next day together starts it again: + $steps steps each.';
  }

  @override
  String cordStateFirm(int steps) {
    return 'Cord holding today. You both earned + $steps steps.';
  }

  @override
  String cordStateFraying(int steps) {
    return 'The cord is fraying. There\'s still time today: + $steps steps each.';
  }

  @override
  String cordStateNone(int steps) {
    return 'Do the scene on the same day to start the cord: + $steps steps each.';
  }

  @override
  String cordStateRepairable(int days, int steps) {
    return 'The cord snapped yesterday. If you both do the scene today, it comes back with $days days (1 mend a month): + $steps steps each.';
  }

  @override
  String cordStateWaitingBoth(int steps) {
    return 'You both still have today\'s scene to do. Together, the cord grows: + $steps steps each.';
  }

  @override
  String cordStateWaitingMe(int steps) {
    return 'You\'re missing. Do the scene and the cord grows: + $steps steps each.';
  }

  @override
  String cordStateWaitingThem(String name, int steps) {
    return '$name is missing. When $name does the scene, the cord grows: + $steps steps each.';
  }

  @override
  String get cordTitle => 'Cord';

  @override
  String get cordVerse =>
      'A cord of three strands is not quickly broken. (Eccl 4:12)';

  @override
  String cornerAcceptedBy(String name) {
    return '$name accepted the challenge';
  }

  @override
  String get cornerActionFailed => 'Couldn\'t finish that. Try again.';

  @override
  String get cornerArrivedMark => 'Played';

  @override
  String get cornerAskRevenge => 'Ask for a rematch';

  @override
  String get cornerBoardEmptyBody =>
      'Pick someone from the caravan in the same mode and invite them to the challenge. Each of you does the next scene of your own trail; whoever arrives by Sunday doubles the scene\'s steps (once a week).';

  @override
  String get cornerBoardEmptyTitle => 'No challenges yet';

  @override
  String get cornerBoardFilterEmpty => 'None yet';

  @override
  String get cornerBoardIdle =>
      'No challenge this week. Invite someone from the caravan.';

  @override
  String get cornerBoardPickCta => 'Pick who to challenge';

  @override
  String get cornerBurstAccepted => 'Challenge accepted';

  @override
  String get cornerBurstLeft => 'You left the challenge';

  @override
  String get cornerBurstSent => 'Invite sent';

  @override
  String get cornerBusyAccept =>
      'You already have a challenge. Finish it or leave it to accept.';

  @override
  String get cornerBusyWeek => 'You already have a challenge this week.';

  @override
  String get cornerCancelled => 'Challenge cancelled';

  @override
  String cornerChallengeWith(String name) {
    return 'Challenge with $name';
  }

  @override
  String get cornerClosesToday => 'Closes today';

  @override
  String get cornerCtaInvite => 'Invite to the challenge';

  @override
  String cornerDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get cornerDeadline => 'By Sunday.';

  @override
  String get cornerDeclinedAnon => 'The invite wasn\'t accepted.';

  @override
  String cornerDeclinedBy(String name) {
    return '$name didn\'t accept this time.';
  }

  @override
  String get cornerDidNotPlay => 'Didn\'t play';

  @override
  String get cornerDifferentMode => 'You\'re not in the same mode.';

  @override
  String get cornerFornalhaBusy =>
      'You already have a Furnace challenge waiting.';

  @override
  String get cornerFornalhaInvite =>
      'Tomorrow\'s Furnace: most right answers doubles, the loser gives back half';

  @override
  String get cornerFornalhaNeedsUpdate =>
      'Needs to update the app for the Furnace';

  @override
  String get cornerFornalhaPlay => 'Enter the Furnace';

  @override
  String get cornerFornalhaPlayedAccept =>
      'You already played this day\'s Fornalha. The challenge only counts if you accept before playing.';

  @override
  String cornerFornalhaScore(int mine, int theirs) {
    return 'You $mine × $theirs';
  }

  @override
  String cornerFornalhaStakeRule(int tie) {
    return 'Bet: most right answers doubles the day\'s steps. The loser gives back half. Tie, +$tie each. Skip it and you lose by walkover.';
  }

  @override
  String cornerFornalhaTheyWon(String name) {
    return '$name won in the Furnace';
  }

  @override
  String get cornerFornalhaTie => 'Furnace tie';

  @override
  String get cornerFornalhaToday => 'Today\'s Furnace';

  @override
  String get cornerFornalhaTomorrow => 'Tomorrow\'s Furnace';

  @override
  String get cornerFornalhaYouWon => 'You won in the Furnace';

  @override
  String get cornerHoldAccept => 'Hold to accept';

  @override
  String get cornerHoldInvite => 'Hold to invite';

  @override
  String cornerIncomingFrom(String name) {
    return '$name invited you to a challenge.';
  }

  @override
  String get cornerIncomingFromAnon => 'Someone invited you to a challenge.';

  @override
  String get cornerIncomingTitle => 'Challenge invite';

  @override
  String cornerInviteTitle(String mission) {
    return 'Challenge: $mission';
  }

  @override
  String get cornerKicker => 'Challenge';

  @override
  String get cornerKindFornalha => 'Furnace';

  @override
  String get cornerKindScenes => 'Scenes';

  @override
  String get cornerLeftMark => 'Left';

  @override
  String cornerMinusSteps(int count) {
    return '−$count steps';
  }

  @override
  String get cornerNeedsCloud => 'Sign in with Google to invite someone.';

  @override
  String get cornerNoCorner => 'No trail in progress for the challenge.';

  @override
  String get cornerNoneHeadline => 'Nobody arrived this time';

  @override
  String get cornerNoneLine => 'The challenge closed on Sunday.';

  @override
  String get cornerOnTheWay => 'Yet to play';

  @override
  String get cornerOtherPerson => 'The other person';

  @override
  String get cornerOtherPersonLower => 'the other person';

  @override
  String get cornerPickBlockedOpen =>
      'You already have an open challenge. Finish it or leave it to invite someone else.';

  @override
  String get cornerPickCta => 'Challenge';

  @override
  String get cornerPickEmpty => 'No one in the caravan yet.';

  @override
  String get cornerPickSearching => 'Checking their scene…';

  @override
  String get cornerPickSubtitle =>
      'You can only challenge someone in the same mode as you. Each of you does your own next scene.';

  @override
  String get cornerPickTitle => 'Who will you challenge?';

  @override
  String get cornerPlayNow => 'Play now';

  @override
  String cornerRecordArrived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completed',
      one: '1 completed',
    );
    return '$_temp0';
  }

  @override
  String get cornerRecordChapter => 'Challenges';

  @override
  String cornerRecordTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count together',
      one: '1 together',
    );
    return '$_temp0';
  }

  @override
  String get cornerResultLeft => 'You left · without the scene prize';

  @override
  String cornerResultNone(String name) {
    return 'With $name · nobody arrived';
  }

  @override
  String cornerResultTheyArrived(String name) {
    return '$name arrived · you didn\'t';
  }

  @override
  String cornerResultTheyLeftMissed(String name) {
    return '$name left · you didn\'t arrive';
  }

  @override
  String cornerResultTogether(String name) {
    return 'With $name · you both arrived';
  }

  @override
  String cornerResultWon(String name, int count) {
    return 'With $name · +$count steps';
  }

  @override
  String get cornerRevenge => 'Rematch';

  @override
  String cornerRevengeTitle(String title) {
    return 'Rematch: $title';
  }

  @override
  String cornerRivalry(int mine, int theirs) {
    return 'Head-to-head $mine × $theirs';
  }

  @override
  String get cornerSameStretch =>
      'Each on your own next scene by Sunday. Whoever arrives doubles the scene\'s steps (once a week).';

  @override
  String get cornerScoreMine => 'Your challenges';

  @override
  String get cornerSendFailed => 'Couldn\'t send the invite. Try again.';

  @override
  String get cornerSomeone => 'Someone';

  @override
  String get cornerStripIdle => 'None this week';

  @override
  String cornerStripInvitedYou(String name) {
    return '$name invited you';
  }

  @override
  String cornerStripLost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lost',
    );
    return '$_temp0';
  }

  @override
  String cornerStripWaiting(String name) {
    return 'Waiting for $name';
  }

  @override
  String cornerStripWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count won',
    );
    return '$_temp0';
  }

  @override
  String get cornerTallyLost => 'Lost';

  @override
  String get cornerTallyTogether => 'Together';

  @override
  String get cornerTallyWon => 'Won';

  @override
  String cornerTheyAhead(String name) {
    return '$name already played. Your move.';
  }

  @override
  String cornerTheyArrived(String name) {
    return '$name arrived';
  }

  @override
  String cornerTheyLeft(String name) {
    return '$name left. You can still arrive.';
  }

  @override
  String cornerTheyLeftClosed(String name) {
    return '$name left the challenge.';
  }

  @override
  String get cornerTogether => 'You arrived together';

  @override
  String get cornerTogetherLine => 'You both did the scene in time.';

  @override
  String cornerWaitingArrival(String name) {
    return 'You played · waiting for $name.';
  }

  @override
  String cornerWaitingOn(String name) {
    return 'Waiting for $name to accept.';
  }

  @override
  String get cornerWaitingOnAnon => 'Waiting for them to accept.';

  @override
  String get cornerWalk => 'Do the scene';

  @override
  String get cornerWhisperEach => 'Every scene you do counts.';

  @override
  String get cornerWhisperTogether => 'Scenes done side by side.';

  @override
  String cornerWithPeer(String name) {
    return 'With $name · by Sunday';
  }

  @override
  String get cornerWithdraw => 'Leave the challenge';

  @override
  String cornerWithdrawBody(String name) {
    return '$name keeps going and can still arrive. You won\'t get the scene prize.';
  }

  @override
  String get cornerWithdrawConfirm => 'Leave';

  @override
  String cornerWithdrawPending(String name) {
    return 'The invite disappears for $name.';
  }

  @override
  String get cornerWithdrawTitle => 'Leave the challenge?';

  @override
  String get cornerYouArrived => 'You arrived';

  @override
  String get cornerYouLeft => 'You left the challenge.';

  @override
  String get cornerYourTurn => 'Your move';

  @override
  String get crossingChip => 'Crossing';

  @override
  String get deleteAccountAwareness =>
      'I understand my account and data will be deleted';

  @override
  String get deleteAccountBody =>
      'Your account, the progress saved in the cloud and your place in rankings, groups and companions will be deleted. The app may ask you to sign in again to confirm it\'s you. This can\'t be undone.';

  @override
  String get deleteAccountDone => 'Account deleted';

  @override
  String get deleteAccountFailed => 'Couldn\'t delete your account. Try again.';

  @override
  String get deleteAccountSubscriptionNote =>
      'Deleting your account doesn\'t cancel your Peregrino+ subscription. Cancel it in the App Store or Google Play.';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountWrongUser =>
      'Sign in with the same account you want to delete.';

  @override
  String get dustHeroGapFreeze =>
      'Good to see you back. Do today\'s scene and freeze covers yesterday.';

  @override
  String get dustHeroGapNoFreeze =>
      'Good to see you back. Today\'s scene picks up where you left off.';

  @override
  String dustHeroRiskFreeze(int streak, String countdown) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other:
          '$countdown until the $streak-day streak drops. Freeze still saves 1 day.',
      one: '$countdown until the streak drops. Freeze still saves 1 day.',
      zero: '$countdown until the streak drops. Freeze still saves 1 day.',
    );
    return '$_temp0';
  }

  @override
  String dustHeroRiskNoFreeze(int streak, String countdown) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$countdown until the $streak-day streak drops.',
      one: '$countdown until the streak drops.',
      zero: '$countdown until the streak drops.',
    );
    return '$_temp0';
  }

  @override
  String get dustUiFreeze1 => 'Streak at risk · freeze still covers 1 day';

  @override
  String get dustUiFreeze2 => 'There\'s still time · freeze ready';

  @override
  String get dustUiFreeze3 => 'Walk today · freeze covers 1 miss';

  @override
  String get dustUiNoFreeze1 => 'Streak at risk · walk now';

  @override
  String get dustUiNoFreeze2 => 'No freeze · one scene protects';

  @override
  String get dustUiNoFreeze3 => 'The streak is waiting · one scene catches up';

  @override
  String entryForkFree(String trail) {
    return 'Continue for free through $trail';
  }

  @override
  String get entryMissionDorAnsia01CentralInsight => 'Treasure pulls the heart';

  @override
  String get entryMissionDorAnsia01HookNote =>
      'The Father\'s care is the argument against anxiety — not the absence of need.';

  @override
  String get entryMissionDorAnsia01Intro =>
      'Where the treasure is, the heart is. Jesus joins Mammon and tomorrow.';

  @override
  String get entryMissionDorAnsia01Objective =>
      'See how Jesus links treasure, lordship, and anxiety.';

  @override
  String get entryMissionDorAnsia01Title => 'Treasures and anxiety';

  @override
  String get entryMissionDorAnsia02CentralInsight =>
      'Christ is enough in hunger and plenty';

  @override
  String get entryMissionDorAnsia02HookNote =>
      'Paul\'s contentment is not stoicism: it is Christ in hunger and plenty.';

  @override
  String get entryMissionDorAnsia02Intro =>
      'Paul learned to be content in every circumstance — in Christ.';

  @override
  String get entryMissionDorAnsia02Objective =>
      'Trade anxiety about having for contentment in Christ.';

  @override
  String get entryMissionDorAnsia02Title => 'Contentment';

  @override
  String get entryMissionDorAnsia03CentralInsight =>
      'There is a shepherd in the valley';

  @override
  String get entryMissionDorAnsia03HookNote =>
      'The shepherd leads — even in the valley. What fades is not the struggle; it is fear and the sense of loneliness.';

  @override
  String get entryMissionDorAnsia03Intro =>
      'I shall not want — Psalm 23 is trust, not magic.';

  @override
  String get entryMissionDorAnsia03Objective =>
      'Read Psalm 23 as care, not as a charm.';

  @override
  String get entryMissionDorAnsia03Title => 'The Lord is my shepherd';

  @override
  String get entryMissionDorAnsia04CentralInsight => 'The bread is for today';

  @override
  String get entryMissionDorAnsia04HookNote =>
      'Jesus teaches asking for the day — not the stockpile. The Kingdom comes before the bread.';

  @override
  String get entryMissionDorAnsia04Intro =>
      'Asking for daily bread is the opposite of anticipating the whole month.';

  @override
  String get entryMissionDorAnsia04Objective =>
      'Pray the day, not the census of fear.';

  @override
  String get entryMissionDorAnsia04Title => 'Our Father';

  @override
  String get entryMissionDorAnsia05CentralInsight => 'The inheritance is kept';

  @override
  String get entryMissionDorAnsia05HookNote =>
      'Hope does not deny suffering. It anchors it in the resurrection. Continue in the Sermon on the Mount.';

  @override
  String get entryMissionDorAnsia05Intro =>
      'Peter anchors sufferers in a kept inheritance — then, the canon.';

  @override
  String get entryMissionDorAnsia05Objective =>
      'Leave the pain trail for the curriculum: Sermon on the Mount.';

  @override
  String get entryMissionDorAnsia05Title => 'Living hope';

  @override
  String get entryMissionEntradaBiblia01CentralInsight =>
      'The story begins with God';

  @override
  String get entryMissionEntradaBiblia01HookNote =>
      'The whole Bible starts here: one God, a world made by him.';

  @override
  String get entryMissionEntradaBiblia01Intro =>
      'The story begins with God making a good world.';

  @override
  String get entryMissionEntradaBiblia01Objective =>
      'See creation as the starting point of the whole Bible.';

  @override
  String get entryMissionEntradaBiblia01Title => 'Creation';

  @override
  String get entryMissionEntradaBiblia02CentralInsight =>
      'The break begins with distrust';

  @override
  String get entryMissionEntradaBiblia02HookNote =>
      'The Bible\'s problem begins with doubting God\'s word.';

  @override
  String get entryMissionEntradaBiblia02Intro =>
      'One question from the serpent, and everything breaks.';

  @override
  String get entryMissionEntradaBiblia02Objective =>
      'Understand the fall as the problem the rest of the Bible resolves.';

  @override
  String get entryMissionEntradaBiblia02Title => 'The fall';

  @override
  String get entryMissionEntradaBiblia03CentralInsight =>
      'God answers with a promise';

  @override
  String get entryMissionEntradaBiblia03HookNote =>
      'After the fall, God does not give up: he starts the answer with one family.';

  @override
  String get entryMissionEntradaBiblia03Intro =>
      'God calls one man to bless every family.';

  @override
  String get entryMissionEntradaBiblia03Objective =>
      'See in Abraham the start of God\'s plan for every people.';

  @override
  String get entryMissionEntradaBiblia03Title => 'Promise';

  @override
  String get entryMissionEntradaBiblia04CentralInsight =>
      'Salvation comes from the Lord';

  @override
  String get entryMissionEntradaBiblia04HookNote =>
      'The exodus becomes the Bible\'s pattern of salvation: God rescues those who cannot save themselves.';

  @override
  String get entryMissionEntradaBiblia04Intro =>
      'Between the army and the sea, God opens a way.';

  @override
  String get entryMissionEntradaBiblia04Objective =>
      'Understand the exodus as the picture of salvation the Bible repeats.';

  @override
  String get entryMissionEntradaBiblia04Title => 'Rescue';

  @override
  String get entryMissionEntradaBiblia05CentralInsight =>
      'Someone carries the guilt in our place';

  @override
  String get entryMissionEntradaBiblia05HookNote =>
      'Centuries before Jesus, Isaiah describes a Servant who carries the people\'s guilt.';

  @override
  String get entryMissionEntradaBiblia05Intro =>
      'A prophet sees someone wounded in the place of others.';

  @override
  String get entryMissionEntradaBiblia05Objective =>
      'See how the prophets point to a Savior who suffers.';

  @override
  String get entryMissionEntradaBiblia05Title => 'The Servant';

  @override
  String get entryMissionEntradaBiblia06CentralInsight =>
      'Death does not have the last word';

  @override
  String get entryMissionEntradaBiblia06HookNote =>
      'Everything before meets here: Jesus defeats the death that came in with the fall.';

  @override
  String get entryMissionEntradaBiblia06Intro =>
      'The tomb is empty. The story turns.';

  @override
  String get entryMissionEntradaBiblia06Objective =>
      'Understand the resurrection as the center of the Bible\'s story.';

  @override
  String get entryMissionEntradaBiblia06Title => 'Resurrection';

  @override
  String get entryMissionEntradaBiblia07CentralInsight =>
      'God makes all things new';

  @override
  String get entryMissionEntradaBiblia07HookNote =>
      'The Bible opens with a garden and closes with a city. God remakes what the fall broke.';

  @override
  String get entryMissionEntradaBiblia07Intro =>
      'The story ends where it began: God with his people.';

  @override
  String get entryMissionEntradaBiblia07Objective =>
      'See the end of the Bible as the restoring of the beginning.';

  @override
  String get entryMissionEntradaBiblia07Title => 'New creation';

  @override
  String get entryMissionEntradaDeus01CentralInsight =>
      'God comes before everything';

  @override
  String get entryMissionEntradaDeus01HookNote =>
      'The Bible\'s first sentence is not about us: it is about God, who creates.';

  @override
  String get entryMissionEntradaDeus01Intro =>
      'Before everything, God. The Bible starts with who he is.';

  @override
  String get entryMissionEntradaDeus01Objective =>
      'See that knowing God starts with him, not with us.';

  @override
  String get entryMissionEntradaDeus01Title => 'In the beginning, God';

  @override
  String get entryMissionEntradaDeus02CentralInsight =>
      'God makes himself known by name';

  @override
  String get entryMissionEntradaDeus02HookNote =>
      'Moses asks who is sending him. God answers with a name that depends on no one.';

  @override
  String get entryMissionEntradaDeus02Intro =>
      'At the bush, God tells a fugitive his name.';

  @override
  String get entryMissionEntradaDeus02Objective =>
      'Understand what the name I AM reveals about God.';

  @override
  String get entryMissionEntradaDeus02Title => 'I AM';

  @override
  String get entryMissionEntradaDeus03CentralInsight => 'God is holy';

  @override
  String get entryMissionEntradaDeus03HookNote =>
      'God is not a bigger version of us. Holiness is what sets him apart from everything.';

  @override
  String get entryMissionEntradaDeus03Intro =>
      'Isaiah sees the Lord on the throne, and the temple shakes.';

  @override
  String get entryMissionEntradaDeus03Objective =>
      'See why God\'s holiness changes whoever comes near him.';

  @override
  String get entryMissionEntradaDeus03Title => 'Holy, holy, holy';

  @override
  String get entryMissionEntradaDeus04CentralInsight =>
      'The Holy One cares up close';

  @override
  String get entryMissionEntradaDeus04HookNote =>
      'David calls the God of the throne a shepherd. The Holy One does not stay far away.';

  @override
  String get entryMissionEntradaDeus04Intro =>
      'The holy God also cares up close.';

  @override
  String get entryMissionEntradaDeus04Objective =>
      'Connect God\'s holiness to his care in everyday life.';

  @override
  String get entryMissionEntradaDeus04Title => 'The Lord is my shepherd';

  @override
  String get entryMissionEntradaDeus05CentralInsight =>
      'In Jesus, God came near';

  @override
  String get entryMissionEntradaDeus05HookNote =>
      'John starts like Genesis: “In the beginning”. Now the Creator comes to live among us.';

  @override
  String get entryMissionEntradaDeus05Intro =>
      'In Jesus, God comes closer than ever.';

  @override
  String get entryMissionEntradaDeus05Objective =>
      'See in Jesus the clearest way to know God.';

  @override
  String get entryMissionEntradaDeus05Title => 'The Word became flesh';

  @override
  String get entryTrailAnsiedadeDescription =>
      'Five scenes to cast tomorrow on the Father — then continue in the canon.';

  @override
  String get entryTrailAnsiedadeModuleTitle => 'Casting anxiety';

  @override
  String get entryTrailAnsiedadeTitle => 'Anxiety';

  @override
  String get entryTrailConhecerADeusDescription =>
      'Five scenes from the Creator to the Word made flesh — then on to the Gospels.';

  @override
  String get entryTrailConhecerADeusModuleTitle => 'God comes near';

  @override
  String get entryTrailConhecerADeusTitle => 'Know God';

  @override
  String get entryTrailEntenderABibliaDescription =>
      'Seven scenes from creation to new creation — and back to Genesis 1–11.';

  @override
  String get entryTrailEntenderABibliaModuleTitle => 'One story';

  @override
  String get entryTrailEntenderABibliaTitle => 'Understand the Bible';

  @override
  String get eraChurchBlurb => 'Acts, epistles, and the consummation';

  @override
  String get eraChurchTitle => 'Church and letters';

  @override
  String get eraConquestBlurb => 'Promised land and the cycle of the judges';

  @override
  String get eraConquestTitle => 'Conquest and judges';

  @override
  String get eraDividedBlurb => 'Israel, Judah, and the voice of the prophets';

  @override
  String get eraDividedTitle => 'Kingdoms and prophets';

  @override
  String get eraExileBlurb => 'Babylon and the hope of return';

  @override
  String get eraExileTitle => 'Exile';

  @override
  String get eraExodusBlurb => 'Exit from Egypt, Sinai, and the wilderness';

  @override
  String get eraExodusTitle => 'Exodus and Law';

  @override
  String get eraGospelsBlurb => 'The four Gospels';

  @override
  String get eraGospelsTitle => 'Life of Jesus';

  @override
  String get eraOriginsBlurb => 'Creation, the Flood, and Abraham\'s family';

  @override
  String get eraOriginsTitle => 'Origins and patriarchs';

  @override
  String get eraReturnBlurb => 'Temple, walls, and the last of the prophets';

  @override
  String get eraReturnTitle => 'Return and restoration';

  @override
  String get eraUnitedBlurb => 'Saul, David, and Solomon';

  @override
  String get eraUnitedTitle => 'United monarchy';

  @override
  String exerciseBridgeContextCue(String ref) {
    return 'Given this, what does $ref show?';
  }

  @override
  String get exerciseBridgeLink => 'What links the two';

  @override
  String get exerciseCheck => 'Check';

  @override
  String get exerciseCueMatch => 'Link each pair.';

  @override
  String get exerciseCueOrder => 'Build the sequence.';

  @override
  String get exerciseCueTap => 'Tap the passage that answers.';

  @override
  String get exerciseFalse => 'False';

  @override
  String get exerciseHint => 'Hint';

  @override
  String get exerciseHintShowHint => 'Tap to see the hint';

  @override
  String get exerciseHintShowQuestion => 'Tap to see the question';

  @override
  String get exerciseLabelBridge => 'Bridge';

  @override
  String get exerciseLabelClaim => 'Statement';

  @override
  String get exerciseLabelPairs => 'Pairs';

  @override
  String get exerciseLabelQuestion => 'Question';

  @override
  String get exerciseLabelSequence => 'Sequence';

  @override
  String get exerciseLabelWord => 'Word';

  @override
  String get exerciseMatchPair => 'Pair';

  @override
  String get exerciseMatchPick => 'Pick';

  @override
  String get exerciseNoteLabel => 'Context';

  @override
  String get exercisePairsCue => 'Stamp each name on the right phrase';

  @override
  String get exercisePairsUndo => 'Tap a pair to undo it';

  @override
  String get exerciseTitleChoose => 'Choose the answer';

  @override
  String get exerciseTitleComplete => 'Complete the verse';

  @override
  String get exerciseTitleConnect => 'Connect the passages';

  @override
  String get exerciseTitleOrder => 'Put the facts in order';

  @override
  String get exerciseTitleTap => 'Tap the word';

  @override
  String get exerciseTitleTrueFalse => 'Judge the verse';

  @override
  String get exerciseTrue => 'True';

  @override
  String get exerciseTypeBestInterpretation => 'Interpretation';

  @override
  String get exerciseTypeChoice => 'Choose';

  @override
  String get exerciseTypeClassify => 'Classify';

  @override
  String get exerciseTypeComplete => 'Complete';

  @override
  String get exerciseTypeConnect => 'Connect';

  @override
  String get exerciseTypeExplain => 'Explain';

  @override
  String get exerciseTypeFindInText => 'In the text';

  @override
  String get exerciseTypeInsight => 'Insight';

  @override
  String get exerciseTypeMatch => 'Match';

  @override
  String get exerciseTypeOrder => 'Order';

  @override
  String get exerciseTypeReview => 'Review';

  @override
  String get exerciseTypeTap => 'Tap';

  @override
  String get exerciseTypeTextSupported => 'The text says';

  @override
  String get exerciseTypeTrueFalse => 'True / False';

  @override
  String get exerciseVerbAnswer => 'Answer';

  @override
  String get exerciseVerbJudge => 'Judge';

  @override
  String get exerciseWordBridgeAsk => 'What does this bridge show?';

  @override
  String get exerciseWordBridgeCue => 'Tap one word in each passage';

  @override
  String get exerciseZoomLarger => 'Larger text';

  @override
  String get exerciseZoomSmaller => 'Smaller text';

  @override
  String get exerciseZoomStage => 'Enlarge text';

  @override
  String get explainAnswerLabel => 'Right answer';

  @override
  String get explainErrorsEmptyBody =>
      'When you miss a question, it shows up here with the right answer and why.';

  @override
  String get explainErrorsEmptyTitle => 'No saved mistakes';

  @override
  String explainErrorsEntry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved mistakes, explained',
      one: '1 saved mistake, explained',
    );
    return '$_temp0';
  }

  @override
  String get explainErrorsTitle => 'Mistakes, explained';

  @override
  String explainYourAnswer(String text) {
    return 'Your answer: $text';
  }

  @override
  String get exploreSoonBody =>
      'People and places are already in the Atlas. Next come the timeline and maps. Pick what you want most: it decides what comes first.';

  @override
  String get exploreSoonItemAtlas =>
      'Maps and places: cities, journeys and where each scene happened';

  @override
  String get exploreSoonItemTimeline =>
      'Timeline: kings, prophets and empires side by side';

  @override
  String get exploreSoonJoined => 'Done! We\'ll let you know when it opens.';

  @override
  String get exploreSoonMeanwhile =>
      'Meanwhile, in the Bible, tap a verse to see who and where it names, or open the Atlas to look up a name.';

  @override
  String get exploreSoonPickHeader => 'What would you use?';

  @override
  String get exploreSoonTitle => 'Timeline and maps are on the way';

  @override
  String get familyAllWalkedToday => 'The whole house walked today!';

  @override
  String get familyAlreadyIn => 'You are already in this plan.';

  @override
  String get familyEmptySeat => 'Open spot';

  @override
  String get familyErrorFailed => 'That didn’t work. Try again.';

  @override
  String get familyErrorFull => 'All spots in this plan are taken.';

  @override
  String get familyErrorHasPlus =>
      'You already subscribe to Peregrino+. Cancel your subscription in the store before joining, so you don’t pay twice.';

  @override
  String get familyErrorInactive => 'This family plan is paused.';

  @override
  String get familyErrorInvalid =>
      'This invite is no longer valid. Ask for a new link.';

  @override
  String get familyErrorNeedsAccount =>
      'Sign in to accept the invite. It will wait for you.';

  @override
  String get familyErrorOther =>
      'You are already in another family plan. Leave it in your Profile first.';

  @override
  String get familyErrorOwn => 'This is your own plan.';

  @override
  String get familyInvite => 'Invite with the link';

  @override
  String familyInviteMessage(String link) {
    return 'No googling: who was the older brother, Moses or Aaron?\n\nIf you said Moses… wrong. Aaron was 3 years older. 😏 (Exodus 7:7)\n\nI added you to my Stway family plan 🎁 Every trail unlocked, and you pay nothing.\n\nTap here to join: $link';
  }

  @override
  String get familyInviteShort => 'Invite';

  @override
  String familyJoinBody(String name) {
    return '$name invited you to the family plan. You get Peregrino+ while the plan is active, with your own account and your own path.';
  }

  @override
  String get familyJoinCta => 'Join the plan';

  @override
  String familyJoinDone(String name) {
    return 'Done! You are in $name’s family.';
  }

  @override
  String get familyJoinTitle => 'Family Peregrino+';

  @override
  String get familyLeave => 'Leave the plan';

  @override
  String get familyLeaveConfirm =>
      'Leave the family plan? You lose the Peregrino+ that comes with it.';

  @override
  String get familyLeft => 'You left the family plan.';

  @override
  String get familyManage => 'Manage';

  @override
  String get familyManageDone => 'Done';

  @override
  String get familyMemberYou => 'You';

  @override
  String familyMissingToday(String names) {
    return 'Still to walk today: $names';
  }

  @override
  String get familyNewLink => 'New link';

  @override
  String get familyNewLinkDone =>
      'New link ready. The old one no longer works.';

  @override
  String get familyNoStreak => 'No streak right now';

  @override
  String familyOwnerNamed(String name) {
    return '$name · plan owner';
  }

  @override
  String get familyOwnerYou => 'You · plan owner';

  @override
  String get familyPaused =>
      'Plan paused: the owner’s subscription is not active. When it comes back, everyone gets Peregrino+ again.';

  @override
  String familyPlanOf(String name) {
    return '$name’s family';
  }

  @override
  String get familyPreparing =>
      'Setting up your plan. It takes a few seconds after the purchase.';

  @override
  String get familyRemove => 'Remove from plan';

  @override
  String familyRemoveConfirm(String name) {
    return 'Remove $name from the plan? They lose the family Peregrino+ right away and the spot opens up.';
  }

  @override
  String familyRemoved(String name) {
    return '$name left the plan.';
  }

  @override
  String familySeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots open',
      one: '1 spot open',
      zero: 'All spots are in use',
    );
    return '$_temp0';
  }

  @override
  String get familySomeone => 'Pilgrim';

  @override
  String get familyStatToday => 'Today';

  @override
  String get familyStatTogether => 'Days together';

  @override
  String get familyStatWalks => 'Walks';

  @override
  String familyStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get familyTitle => 'My family';

  @override
  String get familyTogetherHint =>
      'When everyone walks on the same day, that column lights up in gold.';

  @override
  String get familyWalkPrivate => 'Week kept private';

  @override
  String get feedbackAlmost => 'Almost';

  @override
  String get feedbackAnswer => 'Answer';

  @override
  String get feedbackAutoAdvance => 'Advance automatically';

  @override
  String get feedbackCheer1 => 'That\'s it.';

  @override
  String get feedbackCheer2 => 'Correct.';

  @override
  String get feedbackCheer3 => 'Well done.';

  @override
  String get feedbackCheer4 => 'Right.';

  @override
  String get feedbackCorrect => 'Correct';

  @override
  String feedbackCorrection(String expected, String got) {
    return '$expected, not $got';
  }

  @override
  String get feedbackEndPartial => 'Finish with partial steps';

  @override
  String get feedbackFollow => 'Go on.';

  @override
  String get feedbackNotYet => 'Not yet';

  @override
  String get feedbackOutOfLamps => 'No lamps left';

  @override
  String get feedbackReadPassage => 'Read the scene text';

  @override
  String get feedbackReportLabel => 'Report';

  @override
  String get feedbackReportSent => 'Report sent. Thank you.';

  @override
  String get feedbackReportTooltip => 'Report a problem with this question';

  @override
  String get feedbackRequeueHint =>
      'Try again or leave it for the end of the scene.';

  @override
  String get feedbackRereadHint => 'Reread the text and try again.';

  @override
  String get feedbackSeeRightWord => 'See the right word';

  @override
  String get feedbackSeeText => 'See it in the text';

  @override
  String get feedbackSkipToEnd => 'Skip and try at the end';

  @override
  String get feedbackTryAgain => 'Try again.';

  @override
  String fornalhaAct2Line(String ref, int count) {
    return '$ref · $count questions, one shot each';
  }

  @override
  String fornalhaAct2LineNoRef(int count) {
    return '$count questions, one shot each';
  }

  @override
  String get fornalhaBack => 'Back to home';

  @override
  String fornalhaBodyBack(int heat, int goal, int next) {
    return 'Yesterday your Sunday multiplier dropped to $heat×. Get $goal right and it goes back to $next×.';
  }

  @override
  String fornalhaBodyStart(int goal, int total) {
    return 'Get $goal of $total right and earn 1× of Sunday multiplier.';
  }

  @override
  String fornalhaBodyUp(int heat, int goal, int next) {
    return 'Your Sunday multiplier is at $heat×. Get $goal right and it goes up to $next×.';
  }

  @override
  String fornalhaBonus(int bonus) {
    return '🔥 Fire question: +$bonus steps';
  }

  @override
  String get fornalhaCardBody => 'Universal challenge';

  @override
  String get fornalhaCardCta => 'Enter the Furnace on STWAY';

  @override
  String get fornalhaCardFirst => 'No one has stepped in yet. Be the first.';

  @override
  String fornalhaCardGoal(int goal) {
    return 'Get $goal+ right';
  }

  @override
  String get fornalhaCardGoalDetail =>
      'Lights the day and raises your multiplier *(+1×)*.';

  @override
  String get fornalhaCardKicker => 'Furnace · one shot a day';

  @override
  String fornalhaCardNext(String time) {
    return 'The next one lights in $time';
  }

  @override
  String fornalhaCardPlayers(int count) {
    return '$count people already went in today';
  }

  @override
  String fornalhaCardQuestions(int count) {
    return '$count Questions';
  }

  @override
  String get fornalhaCardQuestionsDetail =>
      '*1 try* each. Same daily passage for everyone.';

  @override
  String get fornalhaCardRewards => 'Rewards';

  @override
  String fornalhaCardRewardsDetail(int steps, int fire) {
    return '*+$steps steps* per right answer. Sunday is worth *$fire×*.';
  }

  @override
  String fornalhaCardRewardsDetailHot(int steps, int fire) {
    return '*+$steps steps* per right answer. Today the fire question is worth *$fire×*.';
  }

  @override
  String fornalhaCardRule(int total) {
    return '7 days of trial · $total questions · 1 shot · closes at midnight';
  }

  @override
  String fornalhaCardTeaser(String ref) {
    return 'Today: $ref. The same questions for everyone.';
  }

  @override
  String get fornalhaCardTitle => 'Today\'s Furnace';

  @override
  String get fornalhaChallengeCta => 'Challenge someone';

  @override
  String fornalhaDayLine(String ref) {
    return '$ref · get 2 of 3';
  }

  @override
  String get fornalhaDoneLit => 'Day lit';

  @override
  String fornalhaDoneMarks(int score, int total) {
    return '$score of $total right.';
  }

  @override
  String fornalhaDoneNext(String time) {
    return 'The next furnace opens in $time';
  }

  @override
  String get fornalhaDoneOut => 'It didn\'t light today';

  @override
  String fornalhaDoneSteps(int steps) {
    return '+$steps steps';
  }

  @override
  String get fornalhaEshHello =>
      'I\'m Esh, Hebrew for fire, like the fire in which God lit His people\'s way at night. Here there are no lamps and no second tries.';

  @override
  String fornalhaFireAt(int next, int steps) {
    return 'At $next×, the fire question is worth +$steps steps.';
  }

  @override
  String fornalhaFireEach(int steps) {
    return 'Each multiplier is worth +$steps steps on the fire question.';
  }

  @override
  String get fornalhaFireHalf => 'Miss it? You keep half.';

  @override
  String get fornalhaFireKicker => 'FIRE QUESTION';

  @override
  String fornalhaFireValue(int x, int steps) {
    return 'Worth $x× · $steps steps';
  }

  @override
  String get fornalhaFriendsTitle => 'Your people in the furnace';

  @override
  String fornalhaFriendsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of your people have not stepped in today',
      one: '1 of your people has not stepped in today',
    );
    return '$_temp0';
  }

  @override
  String get fornalhaHeatHint => 'Get 2 of 3 right to light the day.';

  @override
  String get fornalhaHoldEnter => 'Hold to step into the furnace';

  @override
  String fornalhaHotBody(int heat) {
    return 'You arrived at $heat×. 6 questions at 20 steps; get 4 right to go up 1× more. Then comes the fire question: worth 20 × your multiplier. Missed it? You keep half.';
  }

  @override
  String get fornalhaHotKicker => 'Sunday · the hottest furnace';

  @override
  String fornalhaHotSundays(int count, int total) {
    return '$count of $total Sundays in a row at 7×';
  }

  @override
  String get fornalhaHotTitle => 'Sunday Furnace';

  @override
  String fornalhaIntroBody(int steps) {
    return 'The same questions for everyone today. One shot per question, no lamps. Each right answer is worth $steps steps. Get 2 of 3 and the day lights up: your multiplier goes up 1×. Sunday counts double.';
  }

  @override
  String get fornalhaIntroHeadline => 'Can you take the heat?';

  @override
  String get fornalhaIntroHeadlineHot => 'Can you take the hottest one?';

  @override
  String get fornalhaIntroLead =>
      'A new passage every day, the same questions for everyone.';

  @override
  String get fornalhaIntroLeadHot =>
      'Sunday counts double: 6 questions and the fire question, the same for everyone.';

  @override
  String get fornalhaIntroShort =>
      '3 questions a day. Get 2 right and the day lights up: +1×.';

  @override
  String get fornalhaIntroTitle => 'Read before you step in';

  @override
  String get fornalhaLightSunday => 'Light Sunday';

  @override
  String get fornalhaLightToday => 'Light today';

  @override
  String get fornalhaMedalBody =>
      '7 Sundays in a row with the furnace at 7×. \"There was no smell of fire on them.\" (Daniel 3:27)';

  @override
  String get fornalhaMedalTitle => 'No smell of smoke';

  @override
  String get fornalhaNewBadge => 'New';

  @override
  String get fornalhaNewKicker => 'The Furnace is lit';

  @override
  String get fornalhaNotifyBody =>
      'One reminder a day, together with your scene reminder.';

  @override
  String get fornalhaNotifyCta => 'Remind me';

  @override
  String get fornalhaNotifyDone => 'Deal. We will let you know.';

  @override
  String get fornalhaNotifyTitle => 'Want to know when the next one lights up?';

  @override
  String get fornalhaPending =>
      'No connection right now: your result goes up as soon as it can.';

  @override
  String fornalhaPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people faced the furnace today',
      one: '1 person faced the furnace today',
    );
    return '$_temp0';
  }

  @override
  String get fornalhaRefused =>
      'This Furnace closed before your result arrived. It stays here, but it doesn\'t count steps or the day.';

  @override
  String get fornalhaRefusedTitle => 'Not checked';

  @override
  String get fornalhaResultGood =>
      'You made it out of the furnace. Another one tomorrow.';

  @override
  String get fornalhaResultLow =>
      'The furnace ran hot today. Reread the passage and come back tomorrow.';

  @override
  String get fornalhaResultPerfect => 'You walked out of the furnace unburned.';

  @override
  String fornalhaRowMarks(int score, int total) {
    return '$score right out of $total';
  }

  @override
  String get fornalhaRowTomorrow => 'Another one lights tomorrow';

  @override
  String fornalhaScore(int score, int total) {
    return '$score of $total';
  }

  @override
  String get fornalhaSeeResult => 'See result';

  @override
  String get fornalhaShare => 'Share result';

  @override
  String get fornalhaShareBragGood => 'I passed the furnace test.';

  @override
  String get fornalhaShareBragLow => 'Today\'s fire got me.';

  @override
  String get fornalhaShareBragPerfect => 'Came out without the smell of smoke.';

  @override
  String get fornalhaShareCloses => '⏳ Closes at midnight';

  @override
  String get fornalhaShareDareGood => 'Come take on today\'s too.';

  @override
  String get fornalhaShareDareLow => 'There\'s another tomorrow. Join me?';

  @override
  String get fornalhaShareDarePerfect => 'Come take today\'s with me.';

  @override
  String get fornalhaShareDays => '📅 7 days of trial';

  @override
  String fornalhaShareHeader(String date) {
    return '🔥 FURNACE · $date';
  }

  @override
  String get fornalhaShareHeat => 'Can you take the heat?';

  @override
  String get fornalhaShareOneShot => '🎯 1 shot';

  @override
  String fornalhaShareQuestions(int total) {
    return '❓ $total questions';
  }

  @override
  String get fornalhaShareWeek =>
      'On Sunday it gets 7× hotter and is worth more points.';

  @override
  String get fornalhaShareWeekHot =>
      'It\'s Sunday: 7× hotter and worth more points.';

  @override
  String get fornalhaStakesLabel => 'What\'s at stake';

  @override
  String get fornalhaStart => 'Step into the furnace';

  @override
  String fornalhaStoryKicker(String date) {
    return 'FURNACE · $date';
  }

  @override
  String fornalhaStoryKickerHot(String date) {
    return '7× HOTTER · $date';
  }

  @override
  String fornalhaSundayBodyBack(int heat, int goal, int total, int next) {
    return 'Yesterday your multiplier dropped to $heat×. Get $goal of $total right and it goes back to $next×.';
  }

  @override
  String fornalhaSundayBodyStart(int goal, int total) {
    return 'You arrive with no multiplier. Get $goal of $total right and earn 1×.';
  }

  @override
  String fornalhaSundayBodyUp(int heat, int goal, int total, int next) {
    return 'You arrive at $heat×. Get $goal of $total right and it goes up to $next×.';
  }

  @override
  String get fornalhaSundayLabelHot => 'Your multiplier this week';

  @override
  String get fornalhaSundayLine =>
      '6 questions and the fire question. Sunday counts double.';

  @override
  String fornalhaSundayTotal(int steps) {
    return 'Today: up to +$steps steps';
  }

  @override
  String get fornalhaTileFire => 'Fire question';

  @override
  String fornalhaTileFireDetail(int fire) {
    return '$fire steps × your multiplier. Missed? Half.';
  }

  @override
  String fornalhaTileGoal(int goal) {
    return 'Get $goal right';
  }

  @override
  String get fornalhaTileGoalDetail => 'and the day lights up';

  @override
  String fornalhaTileGoalLine(int goal) {
    return 'Get $goal right and the day lights up';
  }

  @override
  String fornalhaTileQuestions(int count) {
    return '$count questions';
  }

  @override
  String get fornalhaTileQuestionsDetail => 'One try each';

  @override
  String get fornalhaTileSteps => 'Steps';

  @override
  String fornalhaTileStepsDetail(int steps) {
    return '+$steps steps per right answer';
  }

  @override
  String get fornalhaTitle => 'Furnace';

  @override
  String get fornalhaTitleFriday => 'Sunday is warming up';

  @override
  String get fornalhaTitleMonday => 'The week starts in the fire';

  @override
  String get fornalhaTitleSaturday => 'Last chance before Sunday';

  @override
  String get fornalhaTitleSunday => 'Fire question day';

  @override
  String get fornalhaTitleThursday => 'More wood on the furnace';

  @override
  String get fornalhaTitleTuesday => 'The heat is rising';

  @override
  String get fornalhaTitleWednesday => 'Halfway to Sunday';

  @override
  String get fornalhaUnavailableBody =>
      'Today\'s couldn\'t load. Check your connection and try again.';

  @override
  String get fornalhaUnavailableTitle => 'The Furnace is still heating up';

  @override
  String fornalhaWeekDemoFull(int max) {
    return 'Whole week: +$max steps';
  }

  @override
  String get fornalhaWeekDemoLabel => 'Your week in the furnace';

  @override
  String get fornalhaWeekTileFull => 'Whole week';

  @override
  String fornalhaWeekTileFullDetail(int max) {
    return '7 lit days: +$max steps';
  }

  @override
  String get fornalhaWeekTileLit => 'Day lit';

  @override
  String get fornalhaWeekTileLitDetail =>
      'multiplier goes up 1×. Missed all 3? Down 1×.';

  @override
  String get fornalhaWeekTileSunday => 'Sunday';

  @override
  String fornalhaWeekTileSundayDetail(int fire) {
    return 'the fire question is worth $fire steps × multiplier';
  }

  @override
  String get fornalhaYou => 'You';

  @override
  String get groupCallEmpty => 'No one from the caravan to invite right now.';

  @override
  String groupCallFull(int count) {
    return 'This group already has $count people.';
  }

  @override
  String get groupCallSearchEmpty => 'No one by that name in the caravan.';

  @override
  String get groupCallSearchHint => 'Search by name';

  @override
  String get groupCallShareCta => 'Share · QR code and code';

  @override
  String get groupCallSubtitle =>
      'The invite shows up in the app. Or share the QR code and the code.';

  @override
  String get groupCallTitle => 'Invite people';

  @override
  String get groupCreateCta => 'Create group';

  @override
  String groupDaysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'walked $count days ago',
      one: 'walked yesterday',
    );
    return '$_temp0';
  }

  @override
  String get groupEmptyLeaderBody =>
      'Everyone gets the same scene — even those who haven\'t reached it on the trail yet.';

  @override
  String get groupEmptyLeaderTitle =>
      'Which scene will the group do this week?';

  @override
  String groupEmptyMemberBody(String leader) {
    return '$leader picks the scene the group does together.';
  }

  @override
  String get groupEmptyMemberTitle =>
      'This week\'s passage hasn\'t arrived yet.';

  @override
  String get groupInviteAccept => 'Accept';

  @override
  String groupInviteBody(String name, String kind) {
    return '$name invited you to the group · $kind.';
  }

  @override
  String get groupInviteCta => 'Invite';

  @override
  String get groupInviteLabel => 'Invite';

  @override
  String get groupInviteSendFailed => 'Couldn\'t send the invite. Try again.';

  @override
  String get groupInviteSending => 'Sending…';

  @override
  String get groupInviteSent => 'Invite sent';

  @override
  String get groupInviteUndo => 'Undo';

  @override
  String get groupInviteUndoFailed => 'Couldn\'t undo the invite. Try again.';

  @override
  String groupLeaderNoteTitle(String title, String name) {
    return '$title $name';
  }

  @override
  String get groupMemberDidStudy => 'Did this week\'s scene';

  @override
  String get groupMenuClearStudy => 'Remove scene of the week';

  @override
  String get groupMenuClose => 'Close the group';

  @override
  String get groupMenuEdit => 'Edit name and type';

  @override
  String groupMenuGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Weekly goal · $count steps',
      one: 'Weekly goal · 1 step',
    );
    return '$_temp0';
  }

  @override
  String get groupMenuLeadSection => 'Lead the group';

  @override
  String get groupMenuLeave => 'Leave the group';

  @override
  String get groupMenuPickStudy => 'Choose scene of the week';

  @override
  String get groupMenuSetGoal => 'Set weekly goal';

  @override
  String get groupMenuSwapStudy => 'Change scene of the week';

  @override
  String get groupMenuTransfer => 'Hand over leadership';

  @override
  String get groupNewTitle => 'New group';

  @override
  String get groupPickStudyCta => 'Choose the scene';

  @override
  String get groupPickerConfirmCta => 'Set for the group';

  @override
  String get groupPickerIntro =>
      'Everyone in the group gets the same scene, even those who haven\'t reached it yet.';

  @override
  String get groupPickerMarkScene => 'Set the scene';

  @override
  String get groupPickerNoteHint =>
      'Optional. E.g.: Read by Wednesday, we\'ll talk on Thursday.';

  @override
  String get groupPickerNoteLabel => 'Note for the group';

  @override
  String get groupPickerPreviewLabel => 'The group will see';

  @override
  String get groupPickerSearchEmpty => 'No trail with that name.';

  @override
  String get groupPickerSearchHint => 'Search a trail or book';

  @override
  String get groupPickerTabMine => 'Your trails';

  @override
  String groupRosterSemantics(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name, $count days this week',
      one: '$name, 1 day this week',
    );
    return '$_temp0';
  }

  @override
  String groupSeatAlreadyWaved(String name) {
    return 'You already waved to $name today.';
  }

  @override
  String get groupSeatDaysInWeek => 'Days this week';

  @override
  String get groupSeatIdle => 'hasn\'t walked this week yet';

  @override
  String groupSeatMakeLeader(String name) {
    return 'Hand leadership to $name';
  }

  @override
  String groupSeatMakeLeaderBody(String name) {
    return '$name will set the scene and goal and wave to the group. You stay on the list.';
  }

  @override
  String get groupSeatNever => 'hasn\'t walked yet';

  @override
  String get groupSeatSteps => 'Steps';

  @override
  String get groupSeatStudyDone => 'Done';

  @override
  String get groupSeatStudyNotYet => 'Not yet';

  @override
  String get groupSeatToday => 'walked today';

  @override
  String get groupSeatViewProfile => 'View profile';

  @override
  String get groupSeatWeek => 'walked this week';

  @override
  String get groupSetupKindLabel => 'What the group is for';

  @override
  String groupSetupLimitHint(int limit) {
    return 'Up to $limit people. Big group? Start another — discipleship happens in small groups.';
  }

  @override
  String get groupSetupNameLabel => 'Name';

  @override
  String groupSetupRoleLine(String title) {
    return 'In the group, you show up as $title.';
  }

  @override
  String get groupStudyDoneTapAgain => 'You\'ve done it · tap to review';

  @override
  String get groupStudySwap => 'Change';

  @override
  String get groupStudyTapToOpen => 'Tap to do the scene';

  @override
  String groupStudyTrailLine(String trail, int n, int total) {
    return '$trail · scene $n of $total';
  }

  @override
  String get groupWeekStudy => 'Scene of the week';

  @override
  String get groupsSoonBody =>
      'We\'re getting groups ready for small groups, discipleship and Sunday school. Hang on: when they open, you\'ll hear about it here.';

  @override
  String get groupsSoonItemLeader => 'The leader sees who\'s done it';

  @override
  String get groupsSoonItemStudy => 'One scene a week for the group';

  @override
  String get groupsSoonItemTogether =>
      'Everyone walks together, with a weekly goal';

  @override
  String get groupsSoonJoined => 'Done! We\'ll let you know when groups open.';

  @override
  String get groupsSoonTitle => 'Groups are on the way';

  @override
  String growthDayUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days ',
      one: 'day ',
    );
    return '$_temp0';
  }

  @override
  String growthDaysToStage(int count, String stage) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count streak days left to reach $stage',
      one: '1 streak day left to reach $stage',
    );
    return '$_temp0';
  }

  @override
  String growthFreezeUsed(String subtitle) {
    return '$subtitle · freeze already used this week';
  }

  @override
  String growthFruitSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count streak days · it bore fruit',
      one: '1 streak day · it bore fruit',
    );
    return '$_temp0';
  }

  @override
  String get growthHintDayZero => 'day 0';

  @override
  String growthNextIn(String stage, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Next: $stage · $count streak days to go',
      one: 'Next: $stage · 1 streak day to go',
    );
    return '$_temp0';
  }

  @override
  String growthNextMilestone(String stage) {
    return 'Next milestone: $stage';
  }

  @override
  String get growthPerfect => 'Perfect scene';

  @override
  String growthPerfectWith(String subtitle) {
    return 'Perfect scene · $subtitle';
  }

  @override
  String get growthSeedSubtitle => 'Do 1 scene today to become a Sprout';

  @override
  String get growthStageBranch => 'Branch';

  @override
  String get growthStageFruit => 'Fruit';

  @override
  String get growthStageSeed => 'Seed';

  @override
  String get growthStageSprout => 'Sprout';

  @override
  String get growthStageTree => 'Tree';

  @override
  String get growthWhisper =>
      'Each streak day climbs a milestone: Seed, Sprout, Branch, Tree and Fruit.';

  @override
  String get guidedPlanActsSubtitle => 'The church is born, one chapter a day';

  @override
  String get guidedPlanActsTitle => 'Acts in 28 days';

  @override
  String get guidedPlanComfortSubtitle => '7 chapters for grief and loss';

  @override
  String get guidedPlanComfortTitle => 'Comfort in grief';

  @override
  String guidedPlanDayOf(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String guidedPlanFinished(String plan) {
    return 'You finished “$plan”.';
  }

  @override
  String guidedPlanFreeNote(int count) {
    return 'The first $count days are free; then Pilgrim+.';
  }

  @override
  String get guidedPlanFreshStartSubtitle => '7 chapters about coming back';

  @override
  String get guidedPlanFreshStartTitle => 'A fresh start';

  @override
  String get guidedPlanGenesisSubtitle =>
      'From creation to Joseph, two chapters a day';

  @override
  String get guidedPlanGenesisTitle => 'Genesis in 25 days';

  @override
  String get guidedPlanGospelsSubtitle => 'Matthew, Mark, Luke and John';

  @override
  String get guidedPlanGospelsTitle => 'Gospels in 30 days';

  @override
  String get guidedPlanJohnSubtitle => 'One chapter a day, to know Jesus';

  @override
  String get guidedPlanJohnTitle => 'John in 21 days';

  @override
  String get guidedPlanNewTestamentSubtitle =>
      'From Matthew to Revelation, about 3 chapters a day';

  @override
  String get guidedPlanNewTestamentTitle => 'New Testament in 90 days';

  @override
  String get guidedPlanPeaceSubtitle => '7 chapters for heavy days';

  @override
  String get guidedPlanPeaceTitle => 'Peace in anxiety';

  @override
  String guidedPlanPerDay(int minutes) {
    return '~$minutes min/day';
  }

  @override
  String get guidedPlanProverbsSubtitle =>
      'One chapter for each day of the month';

  @override
  String get guidedPlanProverbsTitle => 'Proverbs in 31 days';

  @override
  String get guidedPlanPsalmsSubtitle =>
      'A chapter of Proverbs and a few Psalms a day';

  @override
  String get guidedPlanPsalmsTitle => 'Psalms and Proverbs in 31 days';

  @override
  String get guidedPlanRomansSubtitle => 'The gospel explained, step by step';

  @override
  String get guidedPlanRomansTitle => 'Romans in 16 days';

  @override
  String get guidedPlanYearSubtitle =>
      'Genesis to Revelation, about 3 chapters a day';

  @override
  String get guidedPlanYearTitle => 'Bible in a year';

  @override
  String get heroEndAllBody =>
      'New trails are coming soon. Meanwhile, review what\'s left or read the Bible.';

  @override
  String get heroEndAllTitle => 'You\'ve walked every trail';

  @override
  String get heroEndPlusBody =>
      'The next trails are in Peregrino+. The Bible stays open to read.';

  @override
  String get heroEndPlusCta => 'See Peregrino+';

  @override
  String get heroEndPlusTitle => 'You\'ve walked every open trail';

  @override
  String get homeAddName => 'Add your name';

  @override
  String get homeAlsoToday => 'Also for today';

  @override
  String get homeBibleOfflineSubtitle => 'Read without internet';

  @override
  String homeCarouselPosition(int index, int total) {
    return '$index of $total';
  }

  @override
  String get homeCatalogDownloading => 'Downloading…';

  @override
  String get homeCatalogEmptyBody =>
      'Scenes download on first open. If the connection fails, tap to try again.';

  @override
  String get homeCatalogEmptyTitle => 'The scenes haven\'t arrived yet';

  @override
  String homeCompanionSteps(int steps) {
    return '+$steps steps if you both walk today';
  }

  @override
  String homeCompanionWith(String name) {
    return 'You and $name';
  }

  @override
  String get homeDefaultName => 'Pilgrim';

  @override
  String get homeFreezeSheetBody =>
      'You missed a day, but your streak continues. A freeze covers one miss per week — walk today to keep going.';

  @override
  String get homeFreezeSheetTitle => 'A freeze covered yesterday';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String homeGroupWalkedToday(int done, int total) {
    return '$done of $total have walked today';
  }

  @override
  String get homeGroupWeek => 'This week';

  @override
  String get homeGroupYours => 'Your group';

  @override
  String get homeHeroEcho => 'Echo of yesterday';

  @override
  String get homeHeroFrozenLine => 'A freeze covered yesterday · streak kept';

  @override
  String get homeHeroMinutes => '~3 min';

  @override
  String get homeHeroPlusLine => 'This trail continues in Peregrino+';

  @override
  String get homeHeroProtect => 'Protects your streak · ~3 min';

  @override
  String get homeHeroReady => 'Scene ready';

  @override
  String get homeHeroSceneLeft => 'Today\'s scene is waiting';

  @override
  String homeHeroSceneOf(int number, int total) {
    return 'Scene $number of $total';
  }

  @override
  String homeHeroScenesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes today',
      one: '1 scene today',
    );
    return '$_temp0 · day secured';
  }

  @override
  String homeHeroSteps(int count) {
    return 'up to +$count steps';
  }

  @override
  String get homeHeroTomorrow => 'Tomorrow';

  @override
  String get homeLampsHint => 'A mistake puts one out · none left ends it';

  @override
  String homeLampsSemantics(int current, int max) {
    return '$current of $max lamps. Each mistake puts one out.';
  }

  @override
  String get homeLampsTitle => 'Lamps';

  @override
  String homeLiturgyReadCaption(String ref) {
    return 'Read $ref';
  }

  @override
  String get homeMoodAlive => 'On track';

  @override
  String get homeMoodDusty => 'Streak at risk';

  @override
  String get homeMoodFrozen => 'Protected by a freeze';

  @override
  String get homeMoreSeeLess => 'See less';

  @override
  String homeMoreSeeMore(int count) {
    return 'See more · $count';
  }

  @override
  String get homeMoreToday => 'Still on the way';

  @override
  String homeOpenProfile(String name) {
    return 'Open $name\'s profile';
  }

  @override
  String get homePathAllDone => 'All done for today';

  @override
  String homePathLanterns(int done, int total) {
    return '$done of $total paths done today';
  }

  @override
  String get homePathNext => 'Up next';

  @override
  String get homePlanKind => 'Reading';

  @override
  String get homePlanPick => 'Pick a plan at your own pace';

  @override
  String homeReviewMistakesCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions to retry',
      one: '1 question to retry',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewTitle => 'Review mistakes';

  @override
  String get homeSeeTrails => 'See trails';

  @override
  String get homeStatAtRisk => 'at risk';

  @override
  String get homeStatFreeze => 'freeze';

  @override
  String get homeStatFreezeUsed => 'freeze used';

  @override
  String get homeSupportAgainBody =>
      'Your badge stays. Supporting again helps keep Stway free.';

  @override
  String get homeSupportAgainCta => 'Give again';

  @override
  String get homeSupportAgainTitle => 'Support again';

  @override
  String get homeSupportBody =>
      'Your support keeps Stway free for those who can\'t pay.';

  @override
  String get homeSupportCta => 'Support Stway';

  @override
  String get homeSupportTitle => 'Help keep it going';

  @override
  String get homeTrailDoneBody => 'Pick the next one and keep learning.';

  @override
  String get homeTrailDoneTitle => 'Trail complete';

  @override
  String homeWeeklyReviewCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes to look back on',
      one: '1 scene to look back on',
    );
    return '$_temp0';
  }

  @override
  String get homeWordInScene => 'In this scene';

  @override
  String homeWordRead(String reference) {
    return 'Read $reference';
  }

  @override
  String get homeWordWord => 'Word';

  @override
  String get intentBadgeHere => 'You are here';

  @override
  String get intentBannerHint => 'Tap to change reason';

  @override
  String intentBannerSemantics(String name, String tagline) {
    return 'Your reason: $name. $tagline.';
  }

  @override
  String intentCtaChoose(String name) {
    return 'Choose $name';
  }

  @override
  String intentCtaContinue(String name) {
    return 'Continue with $name';
  }

  @override
  String get intentHabitBlurb =>
      'One scene a day: the streak is born from coming back tomorrow.';

  @override
  String get intentHabitSkill1 => 'Return';

  @override
  String get intentHabitSkill2 => 'Persist';

  @override
  String get intentHabitSkill3 => 'Grow';

  @override
  String get intentKnowBlurb =>
      'Draw near: who He is, and what that changes in you.';

  @override
  String get intentKnowSkill1 => 'Draw near';

  @override
  String get intentKnowSkill2 => 'Worship';

  @override
  String get intentKnowSkill3 => 'Trust';

  @override
  String get intentNoneTagline => 'Tap to choose';

  @override
  String get intentNoneTitle => 'Not chosen yet';

  @override
  String intentOpensTrail(String trail) {
    return 'Opens: $trail';
  }

  @override
  String intentOrdinal(String ordinal) {
    return 'Reason $ordinal';
  }

  @override
  String intentOrdinalBadge(String ordinal, String badge) {
    return 'Reason $ordinal · $badge';
  }

  @override
  String get intentPeaceBlurb =>
      'A breath in the middle of the day: cast anxiety and keep going.';

  @override
  String get intentPeaceSkill1 => 'Breathe';

  @override
  String get intentPeaceSkill2 => 'Cast';

  @override
  String get intentPeaceSkill3 => 'Rest';

  @override
  String get intentRuleFootnote =>
      'Sets your entry trail · then the app follows the last one you walked';

  @override
  String get intentSheetEyebrow => 'Your reason';

  @override
  String get intentSheetTitle => 'What brings you here?';

  @override
  String get intentSwitch => 'Change';

  @override
  String get intentUnderstandBlurb =>
      'One story: from the beginning to the thread that holds the Bible.';

  @override
  String get intentUnderstandSkill1 => 'Read';

  @override
  String get intentUnderstandSkill2 => 'Connect';

  @override
  String get intentUnderstandSkill3 => 'Keep';

  @override
  String get introDontShowAgain => 'Don\'t show again';

  @override
  String get introSettingsHint =>
      'You can change this in Settings › Preferences › Intro screens.';

  @override
  String get inviteAcceptCta => 'Accept invite';

  @override
  String inviteCalledYou(String name) {
    return '$name invited you';
  }

  @override
  String inviteCardBody(String name) {
    return '$name invited you to walk together — no competition, just showing up.';
  }

  @override
  String get inviteCardHeadline => 'Walk together';

  @override
  String get inviteCardInstallHint =>
      'Have the app? Tap the invite link.\nNot yet? Download Stway and tap again.';

  @override
  String get inviteCodeCopied => 'Code copied';

  @override
  String get inviteCodeHint => 'Code';

  @override
  String inviteCompanionShareText(String link) {
    return 'No googling: who said \"where you go, I will go\"?\n\nIf you thought of a couple… wrong. It was Ruth to her mother-in-law, Naomi. 😏 (Ruth 1:16)\n\nOn Stway you read the scene, and the quiz catches you on details like that.\n\nWant to walk with me? No leaderboard: we just keep each other going. 🤝\n\nAccept here (no app yet? the link takes you to download it): $link';
  }

  @override
  String get inviteCreateFailed => 'Couldn\'t create the invite. Try again.';

  @override
  String get inviteHaveCodeSubtitle =>
      'If you copied the code on WhatsApp, it already shows up here';

  @override
  String get inviteHaveCodeTitle => 'I have a code';

  @override
  String get inviteJoinCta => 'Join';

  @override
  String get inviteLinkHint =>
      'The link opens the app and accepts without typing the code';

  @override
  String inviteLinkJoined(String name) {
    return 'You joined through $name\'s invite';
  }

  @override
  String get invitePreparing => 'Preparing…';

  @override
  String get inviteReadyTitle => 'Your invite is ready';

  @override
  String inviteRoomShareText(String code, String installUrl) {
    return 'No googling: was Jonah swallowed by a whale?\n\nIf you said yes… wrong. It was a \"great fish\". 😏 (Jonah 1:17)\n\nThat\'s Stway: you read the scene, and the quiz catches you on the detail.\n\nCome with me? My code: $code\n$installUrl';
  }

  @override
  String get inviteScanHint => 'Point at the invite QR code';

  @override
  String get inviteScanQr => 'Scan QR';

  @override
  String get inviteShareCta => 'Share invite';

  @override
  String get inviteShareSubject => 'Stway invite — walk together';

  @override
  String get inviteSheetSubtitleCompanion =>
      'Tap the link, show the QR or send the card';

  @override
  String get inviteSomeone => 'Someone';

  @override
  String get inviteTrailGiftLine =>
      'Whoever accepts picks a Peregrino+ trail and walks all of it, free. It\'s your pass for this month.';

  @override
  String get inviteTrailGiftShareLine =>
      '🎁 When you accept, you get a Peregrino+ trail on me. You pick which one.';

  @override
  String get inviteTrailGiftTitle => 'A trail as a gift';

  @override
  String get journeyAntigoTestamentoBody =>
      'From Genesis to Malachi: creation, the patriarchs, the Law, the conquest, the kings, the psalms, wisdom and the prophets. Each book is a trail, from the Pentateuch to the silence between the Testaments.';

  @override
  String journeyAt(String count) {
    return 'at $count steps';
  }

  @override
  String get journeyBeyondHorizon => 'Still beyond the horizon';

  @override
  String get journeyEyebrow => 'Journey';

  @override
  String get journeyHere => 'You are here';

  @override
  String get journeyLineAntioch =>
      'Where the disciples were first called Christians.';

  @override
  String get journeyLineBabylon => 'Where Daniel prayed with his window open.';

  @override
  String get journeyLineBeersheba =>
      'Where Abraham called on the Everlasting God.';

  @override
  String get journeyLineBethel => 'Where Jacob dreamed of the ladder.';

  @override
  String get journeyLineBethlehem => 'Where the Child was born.';

  @override
  String get journeyLineCapernaum => 'Where Jesus lived and taught.';

  @override
  String get journeyLineCarmel => 'Where fire fell on the altar.';

  @override
  String get journeyLineEden => 'Where it all began.';

  @override
  String get journeyLineEgypt => 'Where Joseph stored grain for the famine.';

  @override
  String get journeyLineElah => 'Where David faced the giant.';

  @override
  String get journeyLineGethsemane => 'Where Jesus prayed: your will be done.';

  @override
  String get journeyLineHaran => 'Where Abraham heard: leave your country.';

  @override
  String get journeyLineHebron => 'Where Abraham pitched his tents.';

  @override
  String get journeyLineJericho => 'Where the walls came down.';

  @override
  String get journeyLineJerusalem => 'Where the tomb was found empty.';

  @override
  String get journeyLineJordan => 'Where the people crossed on dry ground.';

  @override
  String get journeyLineNazareth => 'Where Jesus grew up.';

  @override
  String get journeyLineNewJerusalem => 'Where God wipes away every tear.';

  @override
  String get journeyLineNineveh =>
      'Where Jonah preached and the city listened.';

  @override
  String get journeyLinePatmos => 'Where John saw the visions of the end.';

  @override
  String get journeyLineRedSea => 'Where the sea parted.';

  @override
  String get journeyLineRome => 'Where Paul preached to the end.';

  @override
  String get journeyLineShechem => 'Where God promised Abraham the land.';

  @override
  String get journeyLineShiloh => 'Where Hannah prayed for a son.';

  @override
  String get journeyLineSinai => 'Where the Law was given.';

  @override
  String get journeyLineUr => 'Where Abraham set out from.';

  @override
  String journeyLockedFinish(String trail) {
    return 'Finish $trail to open';
  }

  @override
  String get journeyLockedHint =>
      'Complete the previous trail to unlock this one.';

  @override
  String journeyModeAhead(String mode) {
    return '$mode up next';
  }

  @override
  String journeyModeInProgress(String mode) {
    return '$mode in progress';
  }

  @override
  String journeyNext(String place, int count) {
    return 'Next: $place · $count steps to go';
  }

  @override
  String journeyNextShort(int count, String place) {
    return '$count to $place';
  }

  @override
  String get journeyNovoTestamentoBody =>
      'From Matthew to Revelation: the life of Jesus in the Gospels, the birth of the church in Acts, the letters to the first communities and the hope of Christ\'s return.';

  @override
  String get journeyNow => 'Now';

  @override
  String get journeyOpen => 'Open your journey';

  @override
  String journeyPhase(String nn) {
    return 'Phase $nn';
  }

  @override
  String get journeyPlaceAntioch => 'Antioch';

  @override
  String get journeyPlaceBabylon => 'Babylon';

  @override
  String get journeyPlaceBeersheba => 'Beersheba';

  @override
  String get journeyPlaceBethel => 'Bethel';

  @override
  String get journeyPlaceBethlehem => 'Bethlehem';

  @override
  String get journeyPlaceCapernaum => 'Capernaum';

  @override
  String get journeyPlaceCarmel => 'Carmel';

  @override
  String get journeyPlaceEden => 'Eden';

  @override
  String get journeyPlaceEgypt => 'Egypt';

  @override
  String get journeyPlaceElah => 'Valley of Elah';

  @override
  String get journeyPlaceGethsemane => 'Gethsemane';

  @override
  String get journeyPlaceHaran => 'Haran';

  @override
  String get journeyPlaceHebron => 'Hebron';

  @override
  String get journeyPlaceJericho => 'Jericho';

  @override
  String get journeyPlaceJerusalem => 'Jerusalem';

  @override
  String get journeyPlaceJordan => 'Jordan';

  @override
  String get journeyPlaceNazareth => 'Nazareth';

  @override
  String get journeyPlaceNewJerusalem => 'New Jerusalem';

  @override
  String get journeyPlaceNineveh => 'Nineveh';

  @override
  String get journeyPlacePatmos => 'Patmos';

  @override
  String get journeyPlaceRedSea => 'Red Sea';

  @override
  String get journeyPlaceRome => 'Rome';

  @override
  String get journeyPlaceShechem => 'Shechem';

  @override
  String get journeyPlaceShiloh => 'Shiloh';

  @override
  String get journeyPlaceSinai => 'Sinai';

  @override
  String get journeyPlaceUr => 'Ur';

  @override
  String get journeyPlusCtaDetail => 'with Pilgrim+';

  @override
  String journeyReadDone(String ref) {
    return 'You\'ve read $ref';
  }

  @override
  String get journeyReadLead =>
      'Every place has the chapter where it happened. Reading it lights it up in the Read tab.';

  @override
  String journeyReadRef(String ref) {
    return 'Read $ref';
  }

  @override
  String journeyScenesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes left',
      one: '1 scene left',
    );
    return '$_temp0';
  }

  @override
  String get journeySetPieceEyebrow => 'New stop on your journey';

  @override
  String get journeySheetLead =>
      'Every step takes you through a place in the Bible, from Eden to the New Jerusalem.';

  @override
  String get journeySheetTitle => 'Your journey';

  @override
  String get journeySoonHint =>
      'Coming soon · this trail is still being written.';

  @override
  String journeyStopNumber(int number) {
    return 'Stop $number';
  }

  @override
  String get juntosAccept => 'Accept';

  @override
  String get juntosBeforeLeaveBody =>
      'Choose who will lead the group after you.';

  @override
  String get juntosBeforeLeaveTitle => 'Before you leave';

  @override
  String get juntosBondNotStudying => 'Not walking';

  @override
  String get juntosBondNotYet => 'Not yet';

  @override
  String get juntosBondYourTurn => 'Your turn';

  @override
  String get juntosCallFromCaravan => 'Invite someone from the Caravan';

  @override
  String get juntosCancelInvite => 'Cancel invite';

  @override
  String get juntosCancelInviteError =>
      'Couldn\'t cancel the invite. Try again.';

  @override
  String get juntosCaravanEmptyBody =>
      'The leaderboard shows up once at least one more person is walking. Invite someone to the caravan — or start with a companion.';

  @override
  String get juntosCaravanEmptyTitle => 'The caravan is still small';

  @override
  String get juntosCaravanInviteCta => 'Invite to the caravan';

  @override
  String get juntosCaravanLoadError =>
      'Couldn\'t load the caravan. Pull to refresh.';

  @override
  String get juntosCaravanMonthBody =>
      'Every scene counts. Day 1 resets it all.';

  @override
  String get juntosCaravanMonthCloses => 'Closes in';

  @override
  String get juntosCaravanMonthTitle => 'Who leads the month?';

  @override
  String juntosCaravanPilgrimsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilgrims in the caravan',
      one: '1 pilgrim in the caravan',
    );
    return '$_temp0';
  }

  @override
  String get juntosCaravanShareSubject => 'I challenge you on Stway';

  @override
  String juntosCaravanShareText(String url) {
    return 'No googling: how many of each animal did Noah take on the ark?\n\nIf you said one pair… wrong. Of the clean animals, seven pairs. 😏 (Genesis 7:2)\n\nThat\'s Stway: you read the scene, and the quiz catches you on the detail you never noticed.\n\nI challenge you: one week walking with me, every day. You in?\n$url';
  }

  @override
  String get juntosCaravanSignInLive =>
      'Sign in with Google to see the caravan live.';

  @override
  String get juntosCaravanTimeout =>
      'The caravan took too long to respond. Pull to refresh.';

  @override
  String get juntosChallengeCtaFornalha => 'Challenge in the Furnace';

  @override
  String get juntosChallengeCtaScenes => 'Challenge in Scenes';

  @override
  String juntosChallengeExplainerBody(String reward) {
    return 'Same mode, each on your own next scene, by Sunday. Whoever gets there earns $reward — if you both do, you both earn it.';
  }

  @override
  String get juntosChallengeExplainerTitle => 'Who gets there by Sunday?';

  @override
  String get juntosChallengeFornalhaCardBody =>
      'Tomorrow\'s Furnace. Most right answers doubles the day\'s steps. The loser gives back half.';

  @override
  String get juntosChallengeFornalhaStepOne => 'Same Furnace';

  @override
  String get juntosChallengeFornalhaStepOneDetail => 'tomorrow\'s, for both';

  @override
  String get juntosChallengeFornalhaStepThree => 'Lost';

  @override
  String get juntosChallengeFornalhaStepThreeDetail =>
      'gives back half the day\'s steps';

  @override
  String juntosChallengeFornalhaStepTwo(int steps) {
    return 'doubles the day: up to + $steps steps';
  }

  @override
  String get juntosChallengeFornalhaStepTwoTitle => 'Most right';

  @override
  String get juntosChallengePickBody => 'One on one. Pick the arena.';

  @override
  String get juntosChallengePickTitle => 'Who will you take on?';

  @override
  String get juntosChallengeScenesCardBody =>
      'You both have until Sunday to do your next scene. Whoever arrives doubles the scene\'s steps.';

  @override
  String juntosChallengeScenesCardBodyUsed(int steps) {
    return 'Next scene by Sunday. This week\'s double is used; make it, +$steps steps. Monday the double is back.';
  }

  @override
  String get juntosChallengeScenesStepOne => 'Same mode';

  @override
  String get juntosChallengeScenesStepOneDetail =>
      'each plays their own next scene';

  @override
  String juntosChallengeScenesStepThree(int steps) {
    return 'doubles the scene: up to + $steps steps';
  }

  @override
  String get juntosChallengeScenesStepThreeTitle => 'Who gets there';

  @override
  String juntosChallengeScenesStepThreeUsed(int steps) {
    return 'weekly double used: + $steps steps';
  }

  @override
  String get juntosChallengeScenesStepTwo => 'By Sunday';

  @override
  String get juntosChallengeScenesStepTwoDetail => 'to do the next scene';

  @override
  String get juntosChallengeStepOne => 'One on one';

  @override
  String get juntosChallengeStepOneDetail =>
      'you and whoever you call, same mode';

  @override
  String get juntosChallengeStepThree => 'The winner';

  @override
  String get juntosChallengeStepThreeDetail =>
      'earns steps in the scene or the Furnace';

  @override
  String get juntosChallengeStepTwo => 'One at a time';

  @override
  String get juntosChallengeStepTwoDetail => 'finish it to open another';

  @override
  String get juntosChoose => 'Choose';

  @override
  String juntosChromeTabAlert(String label) {
    return '$label, new';
  }

  @override
  String get juntosCloseConfirm => 'Close';

  @override
  String get juntosCloseRoomBody =>
      'The group becomes inactive for everyone: the code stops working and nothing else is recorded. Members, purpose and answers stay saved, and you can reopen it later.';

  @override
  String get juntosCloseRoomTitle => 'Close the group?';

  @override
  String get juntosCompanionEmptyBody =>
      'Invite someone to walk with you. On the days you both do the scene, the cord grows.';

  @override
  String get juntosCompanionEmptyTitle => 'No companion yet';

  @override
  String get juntosCompanionExplainerRule =>
      'You both do the scene every day. If one misses, the cord snaps for both.';

  @override
  String get juntosCompanionExplainerTitle => 'Who walks with you?';

  @override
  String get juntosCompanionFallback => 'Companion';

  @override
  String juntosCompanionTileCordDetail(int count) {
    return '+ $count steps a day together, and more at 7, 30 and 100 days';
  }

  @override
  String get juntosCompanionTileCordTitle => 'Cord';

  @override
  String get juntosCompanionTilePlusDetail =>
      '1 free month of Peregrino+ for you';

  @override
  String get juntosCompanionTilePlusTitle => 'Got Plus';

  @override
  String juntosCompanionTileSceneDetail(int count) {
    return 'of whoever you invite: + $count steps for you';
  }

  @override
  String get juntosCompanionTileSceneTitle => 'First scene';

  @override
  String juntosCompanionYourTurn(String name) {
    return '$name already did the scene. You\'re missing.';
  }

  @override
  String get juntosCompanionYourTurnCta => 'Do the scene now';

  @override
  String get juntosCompanionsOfflineBody =>
      'Sign in with Google to walk with a real person.';

  @override
  String get juntosCompanionsOfflineTitle => 'Companion needs the cloud';

  @override
  String get juntosConnecting => 'Connecting…';

  @override
  String get juntosCreateInviteError =>
      'Couldn\'t create the invite. Try again.';

  @override
  String get juntosCreateRoom => 'Create group';

  @override
  String get juntosDeclineInviteError =>
      'Couldn\'t decline the invite. Try again.';

  @override
  String get juntosEditRoomTitle => 'Edit group';

  @override
  String juntosFirstMilestone(int count) {
    return 'First milestone: $count days together';
  }

  @override
  String get juntosGuestBody =>
      'The Caravan, companions and groups live in your account. Sign in to see who is on the way with you.';

  @override
  String get juntosGuestCta => 'Sign in';

  @override
  String get juntosGuestTitle => 'Walk together';

  @override
  String get juntosHaveCode => 'I have a code';

  @override
  String juntosInboxNews(int count) {
    return 'What\'s new · $count';
  }

  @override
  String get juntosIntroCaravanDemoLabel => 'The month\'s stage';

  @override
  String get juntosIntroCaravanHeadline => 'No one walks alone';

  @override
  String get juntosIntroCaravanLead =>
      'The caravan is everyone walking on Stway this month. Every scene you do counts for you and pushes everyone toward the month\'s postcard.';

  @override
  String get juntosIntroCaravanTileLevel => 'Your level';

  @override
  String juntosIntroCaravanTileLevelDetail(int scenes, int weeks) {
    return '$scenes new scenes in a week is a steady week; $weeks steady weeks and you move up';
  }

  @override
  String get juntosIntroCaravanTilePostcard => 'Month postcard';

  @override
  String juntosIntroCaravanTilePostcardDetail(int count) {
    return 'the caravan hits the goal and everyone with $count scenes that month gets the postcard';
  }

  @override
  String get juntosIntroCaravanTileRank => 'Month ranking';

  @override
  String get juntosIntroCaravanTileRankDetail =>
      'your steps this month; on day 1 everyone starts from zero';

  @override
  String get juntosIntroChallengeAnan =>
      'You invite, pick the arena and we\'ll see who wins.';

  @override
  String get juntosIntroChallengeDemoLabel => 'Scenes · by Sunday';

  @override
  String get juntosIntroChallengeHeadline => 'One on one';

  @override
  String get juntosIntroChallengeLead =>
      'Invite someone who plays the same mode as you and pick the arena: Scenes, by Sunday, or tomorrow\'s Furnace.';

  @override
  String get juntosIntroChallengeTileFornalha => 'Furnace';

  @override
  String juntosIntroChallengeTileFornalhaDetail(int steps) {
    return 'tomorrow\'s: more right answers doubles the steps (up to + $steps steps); the loser gives back half';
  }

  @override
  String get juntosIntroChallengeTileScenes => 'Scenes';

  @override
  String juntosIntroChallengeTileScenesDetail(int steps) {
    return 'next scene by Sunday; make it and double the steps: up to + $steps steps (once a week)';
  }

  @override
  String get juntosIntroChallengeTileWho => 'With whom';

  @override
  String get juntosIntroChallengeTileWhoDetail =>
      'someone from the Caravan who plays your mode';

  @override
  String get juntosIntroCompanionAnan =>
      '“A cord of three strands is not quickly broken.” Ecclesiastes 4:12';

  @override
  String get juntosIntroCompanionDemoLabel =>
      'Days in a row together · extra steps';

  @override
  String get juntosIntroCompanionHeadline => 'A cord of three strands';

  @override
  String get juntosIntroCompanionLead =>
      'Invite someone to walk with you. You both do the scene every day and the cord grows. If one misses, it snaps for both. Both back the next day? The cord is tied again (once a month).';

  @override
  String get juntosIntroCompanionTileDay => 'Every day';

  @override
  String juntosIntroCompanionTileDayDetail(int count) {
    return 'you both did the scene: + $count steps each';
  }

  @override
  String get juntosIntroCompanionTileLong => 'Days together';

  @override
  String juntosIntroCompanionTileLongDetail(int max) {
    return 'at 7, 30, 100 and 365 days in a row: up to + $max steps';
  }

  @override
  String get juntosIntroCompanionTileMonth => 'Every month';

  @override
  String juntosIntroCompanionTileMonthDetail(int first, int second, int max) {
    return 'a bonus that grows: + $first, + $second… up to + $max steps';
  }

  @override
  String get juntosIntroCta => 'Let\'s go together';

  @override
  String juntosIntroDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get juntosIntroGroupsAnan =>
      'Small group, discipleship, Sunday school or family: walking together, no one is left behind.';

  @override
  String get juntosIntroGroupsDemoLabel =>
      'Half did the scene, the chest opens';

  @override
  String get juntosIntroGroupsLead =>
      'A closed group, with a leader who sets the week\'s scene and reading; each one goes at their own pace and the group sees who has made it.';

  @override
  String get juntosIntroGroupsTileSeal => 'Steady seal';

  @override
  String get juntosIntroGroupsTileSealDetail =>
      'whoever did everything the leader set gets the week\'s seal';

  @override
  String get juntosIntroGroupsTileWeek => 'Group week';

  @override
  String get juntosIntroGroupsTileWeekDetail =>
      'the leader sets the scene and the reading before the meeting';

  @override
  String juntosIntroStepsShort(int count) {
    return '+ $count';
  }

  @override
  String get juntosInviteAdventBody =>
      'Together, the gift grows. Whoever finishes the scenes gets Peregrino+:';

  @override
  String get juntosInviteAdventTitle => 'Bring someone into Advent';

  @override
  String get juntosInviteCompanion => 'Invite a companion';

  @override
  String get juntosInviteReferralCap =>
      'Each person who subscribes is 1 more month, up to 12 months a year.';

  @override
  String get juntosInviteReferralEyebrow => 'An invite that becomes a gift';

  @override
  String get juntosInviteReferralHow =>
      'Companion and group invites both count.';

  @override
  String get juntosInviteReferralTitle => 'Invite someone to walk with you';

  @override
  String get juntosInviteShort => 'Invite';

  @override
  String get juntosJoin => 'Join';

  @override
  String get juntosJoinError => 'Couldn\'t join. Try again.';

  @override
  String get juntosJoinRoomHint => 'Code you received';

  @override
  String get juntosJoinRoomTitle => 'Join a group';

  @override
  String get juntosLeader => 'Leader';

  @override
  String juntosLeaveAllCompanionsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count companionships end. You\'ll have no companion.',
      one: 'The companionship ends. You\'ll have no companion.',
    );
    return '$_temp0';
  }

  @override
  String get juntosLeaveAllCompanionsCta => 'End all companionships';

  @override
  String get juntosLeaveAllCompanionsTitle => 'End all companionships?';

  @override
  String get juntosLeaveAllConfirm => 'End all';

  @override
  String get juntosLeaveCompanionBody =>
      'Your companionship with this person ends. The caravan goes on.';

  @override
  String get juntosLeaveCompanionCta => 'Leave companionship';

  @override
  String get juntosLeaveCompanionTitle => 'Leave the companionship?';

  @override
  String get juntosLeaveConfirm => 'Leave';

  @override
  String get juntosLeaveRoomBody =>
      'You\'ll leave the list. To come back, use the code again.';

  @override
  String get juntosLeaveRoomTitle => 'Leave the group?';

  @override
  String juntosLevelSteady(int count, int total, String next) {
    return '$count of $total steady weeks to $next';
  }

  @override
  String juntosLevelTitle(String tier) {
    return 'Your level · $tier';
  }

  @override
  String get juntosLevelTop => 'You reached the top level';

  @override
  String juntosLevelWeek(int count, int goal) {
    return 'This week: $count of $goal new scenes';
  }

  @override
  String get juntosLevelWeekDone => 'Steady week secured';

  @override
  String juntosMilestoneLeft(int count, int next) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to go to the $next milestone',
      one: '1 to go to the $next milestone',
    );
    return '$_temp0';
  }

  @override
  String juntosNextMilestone(int count) {
    return 'Next milestone: $count days';
  }

  @override
  String juntosOnlineSemantics(String countLabel) {
    return '$countLabel. See who\'s here';
  }

  @override
  String get juntosOpenInvite => 'Open invite';

  @override
  String get juntosOpenInviteMissing => 'Someone\'s missing on the other side';

  @override
  String get juntosOrInviteCompanion => 'Or invite a companion';

  @override
  String get juntosRoomBenefitChest => 'Group chest';

  @override
  String juntosRoomBenefitChestDetail(int count) {
    return 'half the group did the scene: + $count steps for you';
  }

  @override
  String get juntosRoomBenefitList => 'List';

  @override
  String get juntosRoomBenefitListDetail =>
      'who did the scene, and you wave to who went quiet';

  @override
  String get juntosRoomBenefitStudy => 'Same scene';

  @override
  String get juntosRoomBenefitStudyDetail =>
      'the same scene of the week for the whole group';

  @override
  String get juntosRoomChestAlready => 'Chest already collected this week';

  @override
  String juntosRoomChestClaimed(int count) {
    return 'Group chest · +$count steps';
  }

  @override
  String juntosRoomChestOpen(int count) {
    return 'Open the group chest · +$count steps';
  }

  @override
  String get juntosRoomFull =>
      'Group full. For more people, start another group.';

  @override
  String get juntosRoomGoalHint =>
      'Weekly total. Leave blank to remove the goal.';

  @override
  String get juntosRoomGoalLabel => 'Group goal';

  @override
  String juntosRoomGoalProgress(int sum, int goal) {
    return '$sum / $goal steps';
  }

  @override
  String get juntosRoomGoalTitle => 'Group steps goal';

  @override
  String get juntosRoomJoinError => 'Couldn\'t join the group. Try again.';

  @override
  String juntosRoomJoined(String name) {
    return 'You joined $name.';
  }

  @override
  String get juntosRoomJoinedGeneric => 'You joined the group.';

  @override
  String get juntosRoomOptions => 'Group options';

  @override
  String juntosRoomShareText(
    String name,
    String url,
    String code,
    String storeUrl,
  ) {
    return 'No googling: what fruit did Eve eat?\n\nIf you said an apple… the Bible doesn\'t say. 😏 (Genesis 3:6)\n\nThat\'s Stway: you read the scene, and the quiz catches you on the detail.\n\nJoin our group \"$name\"? We\'ll see who doesn\'t let the week slip by 👀\n$url\n(or use the code $code)\n\nDon\'t have the app yet? $storeUrl';
  }

  @override
  String get juntosRoomStudySet => 'Scene set for the group';

  @override
  String get juntosRoomStudySetError => 'Couldn\'t set the scene. Try again.';

  @override
  String juntosRoomTodayCount(int done, int total) {
    return '$done of $total did the scene today';
  }

  @override
  String get juntosRoomTodayMissingYou => 'You\'re missing';

  @override
  String get juntosRoomWeekLabel => 'Group week';

  @override
  String get juntosRoomsEmptyBody =>
      'A closed group: small group, discipleship or Sunday school. Set the scene of the week and see who has made it — invite in the app or on WhatsApp.';

  @override
  String get juntosRoomsEmptyEyebrow =>
      'Small group · Discipleship · Sunday school';

  @override
  String get juntosRoomsEmptyTitle => 'Your group on the same path';

  @override
  String get juntosRoomsOfflineBody =>
      'The group lives in your account. Sign in with Google to create one or use a code.';

  @override
  String get juntosRoomsOfflineFoot =>
      'Without signing in, the code won\'t work';

  @override
  String get juntosRoomsOfflineTitle => 'Sign in to create the group';

  @override
  String get juntosSeenToday => 'Seen today';

  @override
  String get juntosShowQrShare => 'Share';

  @override
  String get juntosSomeone => 'Someone';

  @override
  String get juntosStudyToday => 'Walk today';

  @override
  String get juntosStudyingNow => 'Here today';

  @override
  String get juntosSwitchRoomBody => 'You\'ll leave the group you\'re in now.';

  @override
  String juntosSwitchRoomTitle(String name) {
    return 'Join $name?';
  }

  @override
  String get juntosTabCaravan => 'Caravan';

  @override
  String get juntosTabChallenge => 'Challenge';

  @override
  String get juntosTabCompanion => 'Companion';

  @override
  String get juntosTabGroups => 'Groups';

  @override
  String get juntosThisWeek => 'This week';

  @override
  String get juntosTogetherLegend => 'together';

  @override
  String juntosTogetherOfSeven(int count) {
    return '$count of 7 together';
  }

  @override
  String get juntosTransferBody =>
      'Whoever takes over sets the scene and the goal, and waves to the group. You stay on the list.';

  @override
  String juntosTransferDone(String name) {
    return '$name now leads the group';
  }

  @override
  String get juntosTransferError =>
      'Couldn\'t hand over leadership. Try again.';

  @override
  String get juntosTransferTitle => 'Hand over leadership';

  @override
  String get juntosWaiting => 'Waiting';

  @override
  String get juntosWalkedToday => 'Walked today';

  @override
  String juntosWaveAt(String name) {
    return 'Wave at $name';
  }

  @override
  String get juntosWaveError => 'Couldn\'t wave. Try again.';

  @override
  String juntosWavedAt(String name) {
    return 'You waved at $name';
  }

  @override
  String juntosWavedAtYou(String name) {
    return '$name waved at you';
  }

  @override
  String get juntosWho => 'Who?';

  @override
  String get languageCaptionDevice => 'Uses your device language.';

  @override
  String get languageCaptionEn => 'English (United States).';

  @override
  String get languageCaptionEs => 'Spanish (Spain).';

  @override
  String get languageCaptionPt => 'Brazilian Portuguese.';

  @override
  String get languageDevice => 'Device';

  @override
  String get languageHint =>
      'Trail content and the Bible are still in Portuguese for now.';

  @override
  String get languageSheetTitle => 'Which language should we speak?';

  @override
  String get languageShortDevice => 'Auto';

  @override
  String get languageShortEn => 'EN';

  @override
  String get languageShortEs => 'ES';

  @override
  String get languageShortPt => 'PT';

  @override
  String get languageTitle => 'Language';

  @override
  String layerCount(int done) {
    return '$done of 3 readings';
  }

  @override
  String get layerDeeperCta => 'Go further';

  @override
  String layerDeeperHint(String name) {
    return 'The same scene, now in $name';
  }

  @override
  String layerDescend(String name) {
    return 'Continue in $name';
  }

  @override
  String get layerDone => 'Read';

  @override
  String layerEarnedSteps(int steps) {
    return 'You earned $steps steps in this reading.';
  }

  @override
  String layerLockedAfter(String name) {
    return 'Opens after $name';
  }

  @override
  String get layerOpen => 'Open';

  @override
  String layerReplay(String name) {
    return 'Continue in $name';
  }

  @override
  String layerReplaySteps(int steps) {
    return 'up to $steps steps';
  }

  @override
  String get layerSheetEyebrow => 'Readings of this scene';

  @override
  String layerWorthSteps(int steps) {
    return 'up to $steps steps';
  }

  @override
  String get leagueActiveToday => 'Walked · here';

  @override
  String leagueBonusEncourage(int count) {
    return '+$count encouragement steps';
  }

  @override
  String leagueDriftUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved up $count places today',
      one: 'Moved up 1 place today',
    );
    return '$_temp0';
  }

  @override
  String leagueLevelUpBodyOnly(String tier) {
    return 'Now you walk in the\n$tier level';
  }

  @override
  String get leagueLevelUpTitle => 'You leveled up';

  @override
  String leaguePromotedLevelOnly(String tier) {
    return 'Now in the $tier level';
  }

  @override
  String leaguePromotedTitle(String tier) {
    return 'You rose to $tier';
  }

  @override
  String get leagueRoleLeader => 'Leader';

  @override
  String get leagueRolePodium => 'Podium';

  @override
  String get leagueRoleVice => 'Runner-up';

  @override
  String leagueSeenDate(String date) {
    return 'Seen $date';
  }

  @override
  String leagueSeenOn(String date) {
    return 'Seen on $date';
  }

  @override
  String get leagueSeenToday => 'Seen today';

  @override
  String leagueSeenTodayWalked(String date) {
    return 'Seen today · walked $date';
  }

  @override
  String leagueStudying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count here',
      one: '1 here',
      zero: '0 here',
    );
    return '$_temp0';
  }

  @override
  String get leagueTierCedro => 'Cedar';

  @override
  String get leagueTierEstrela => 'Star';

  @override
  String get leagueTierOliveira => 'Olive';

  @override
  String get leagueTierSemente => 'Seed';

  @override
  String get leagueTierVideira => 'Vine';

  @override
  String leagueWalkedDate(String date) {
    return 'Walked $date';
  }

  @override
  String leagueWalkedSeen(String walk, String seen) {
    return 'Walked $walk · seen $seen';
  }

  @override
  String get leagueWalkedToday => 'Walked today';

  @override
  String get legalPrivacy => 'Privacy';

  @override
  String get legalTerms => 'Terms of use';

  @override
  String get lessonAnanBubbleInvite => 'Tap me: I have help and much more';

  @override
  String get lessonAnanHelpLabel => 'Ask Anan for help';

  @override
  String get lessonAnanHelpSeal => 'Help';

  @override
  String get lessonAnanHintCta => 'See the hint';

  @override
  String get lessonAnanStuck => 'Help?';

  @override
  String get lessonAnanTeach => 'Tap me';

  @override
  String get lessonBackToQuestion => 'Back to question';

  @override
  String get lessonBonus => 'Bonus';

  @override
  String lessonBonusMultiplierHint(int n) {
    return 'Bonus ×$n';
  }

  @override
  String lessonBonusValue(int steps) {
    return 'Bonus · worth $steps steps';
  }

  @override
  String get lessonBoss => 'Crossing';

  @override
  String get lessonDuration => '~3 min';

  @override
  String get lessonExitAnyway => 'Leave anyway';

  @override
  String lessonExitBody(int act, int total) {
    return 'You\'re on question $act of $total. When you come back, the scene picks up from here. Steps count only when you finish.';
  }

  @override
  String lessonExitBodyFresh(int act, int total) {
    return 'You\'re on question $act of $total. If you leave now, you\'ll start over next time.';
  }

  @override
  String get lessonExitTitle => 'Leave the scene?';

  @override
  String get lessonFactsLabel => 'What the text says';

  @override
  String get lessonGuideAnswersChoice =>
      'Answer here. In this one, pick one of the options and tap Check.';

  @override
  String get lessonGuideAnswersClassify =>
      'Answer here. In this one, put each item in the right group and tap Check.';

  @override
  String get lessonGuideAnswersOrder =>
      'Answer here. In this one, drag the items into the right order and tap Check.';

  @override
  String get lessonGuideAnswersPairs =>
      'Answer here. In this one, link each item to its pair and tap Check.';

  @override
  String get lessonGuideAnswersTrueFalse =>
      'Answer here. In this one, is the statement True or False? Pick one and tap Check.';

  @override
  String get lessonGuideAnswersWord =>
      'Answer here. In this one, pick the right word and tap Check.';

  @override
  String get lessonGuideBar =>
      'Up here are your steps in the scene and your lamps. Each mistake puts one out.';

  @override
  String get lessonGuideBoard =>
      'The stage stays here. The answer is always in the text: read calmly before you choose.';

  @override
  String get lessonGuideHello =>
      'Remember me? Now I\'ll show you how a scene works.';

  @override
  String get lessonGuideHelp =>
      'If you get stuck, give me a tap. I have a hint and other options. And a hint doesn\'t cost a lamp.';

  @override
  String get lessonGuideListen =>
      'Rather listen? Tap here and the passage is read to you.';

  @override
  String get lessonGuideStage =>
      'This is the stage: the Bible passage for this scene. The questions come from here. Tap it and it flips.';

  @override
  String get lessonGuideStart =>
      'When you\'re ready, tap Start. Inside, I\'ll show you the rest.';

  @override
  String get lessonGuideStudy =>
      'In Original you see the words of this verse in Hebrew or Greek, without leaving the scene.';

  @override
  String get lessonInsightSubtitle => 'What stayed with you';

  @override
  String lessonIntroBossPulse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Crossing · $count questions',
      one: 'Crossing · 1 question',
    );
    return '$_temp0';
  }

  @override
  String lessonLampsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lamps left — each mistake puts one out.',
      one: '1 lamp left — each mistake puts one out.',
      zero: 'No lamps left — each mistake puts one out.',
    );
    return '$_temp0';
  }

  @override
  String get lessonLifeDone => 'Done';

  @override
  String get lessonLifeEyebrow => 'Today\'s practice';

  @override
  String get lessonLifeLater => 'Later';

  @override
  String get lessonLifeSubtitle => 'Live the text outside the app';

  @override
  String get lessonListen => 'Listen to the text';

  @override
  String get lessonListenStop => 'Stop';

  @override
  String get lessonLoadError =>
      'Couldn\'t load this scene\'s questions. Try again.';

  @override
  String get lessonLocked => 'This scene is still locked.';

  @override
  String get lessonPassageTitle => 'Scene text';

  @override
  String lessonPlusGrantedBy(String name) {
    return '$name unlocked this Peregrino+ scene for you.';
  }

  @override
  String get lessonPractice => 'Practice';

  @override
  String lessonQuestionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String lessonRateExtra(int steps, int pct) {
    return 'Extra scene · up to $steps steps ($pct%)';
  }

  @override
  String lessonRateReplay(int steps, int pct) {
    return 'Replayed scene · up to $steps steps ($pct%)';
  }

  @override
  String lessonRateReplayDone(int count) {
    return 'Replayed scene · today\'s $count paid replays are used. Tomorrow it pays again.';
  }

  @override
  String lessonRateReview(int steps, int left) {
    return 'Mistake review · +$steps per right answer · $left paid today';
  }

  @override
  String lessonRateReviewDone(int count) {
    return 'Mistake review · today\'s $count paid answers are used. Tomorrow it pays again.';
  }

  @override
  String lessonResumeToast(int act, int total) {
    return 'Picking up from question $act of $total.';
  }

  @override
  String lessonStepsSoFar(int steps) {
    return '+$steps steps';
  }

  @override
  String get lessonStrongTeachBody =>
      'Tap Original on the stage verse: the word in Hebrew or Greek, without leaving the scene.';

  @override
  String get lessonStrongTeachCta => 'See in the original';

  @override
  String get lessonStrongTeachTitle => 'Tap the reference';

  @override
  String get lessonStudyRefCta => 'Original';

  @override
  String get lessonVerseFallback => 'Verse';

  @override
  String get liturgyAdvent => 'Advent';

  @override
  String get liturgyAdventSubtitle => 'A season of waiting and preparing';

  @override
  String get liturgyChristmas => 'Christmas';

  @override
  String get liturgyChristmasSubtitle => 'The Word became flesh';

  @override
  String get liturgyEaster => 'Easter';

  @override
  String get liturgyEasterSubtitle => 'Christ is risen';

  @override
  String get liturgyHolyWeek => 'Holy Week';

  @override
  String get liturgyHolyWeekSubtitle =>
      'From the cross to awaiting the resurrection';

  @override
  String get liturgyLent => 'Lent';

  @override
  String get liturgyLentSubtitle => 'Desert, fasting and return';

  @override
  String get liturgyOrdinary => 'Ordinary Time';

  @override
  String get liturgyOrdinarySubtitle => 'Growing in the Word, day by day';

  @override
  String get liturgyPentecost => 'Pentecost';

  @override
  String get liturgyPentecostSubtitle => 'The Spirit is poured out';

  @override
  String get loginAppleError => 'Apple sign-in failed';

  @override
  String get loginEntering => 'Signing in…';

  @override
  String get loginGoogleError => 'Google sign-in failed';

  @override
  String get loginGuestBody =>
      'Your first scene is done. Sign in to keep your steps and go on to the next one.';

  @override
  String get loginGuestGateBody =>
      'With an account your steps are kept, and you can subscribe and walk together with others.';

  @override
  String get loginGuestTitle => 'Save your journey';

  @override
  String get loginHydrateError =>
      'Couldn\'t load your progress. Check your connection and try again.';

  @override
  String get loginLoadingBody => 'Loading your steps, streak and scenes…';

  @override
  String get loginReconnect => 'Try reconnecting';

  @override
  String get loginTermsNotice =>
      'By signing in, you accept the terms of use and the privacy policy.';

  @override
  String get loginTitle => 'Sign in to continue';

  @override
  String get loginWithApple => 'Continue with Apple';

  @override
  String get loginWithGoogle => 'Continue with Google';

  @override
  String get mascotAllClear => 'All clear. Come back tomorrow to continue.';

  @override
  String get mascotBossHigh => 'The crossing is behind you. Follow the map.';

  @override
  String get mascotBossLow =>
      'Crossing done. Worth reinforcing what still shook.';

  @override
  String get mascotCaravanDetailLead =>
      'Hold 1st until Sunday and you advance caravans.';

  @override
  String get mascotCaravanDetailOut =>
      'Every scene moves the caravan. Keep going this week.';

  @override
  String mascotCaravanDetailZone(int rank) {
    return '#$rank now · the top advance on Sunday.';
  }

  @override
  String get mascotCaravanLead => 'You lead the caravan';

  @override
  String mascotCaravanRank(int rank) {
    return '#$rank in the caravan';
  }

  @override
  String get mascotCaravanZone => 'Promotion zone';

  @override
  String get mascotFailedDetail =>
      'The lamps ran out before the end. The scene waits for you — again, slowly.';

  @override
  String get mascotFailedKicker => 'Lights out';

  @override
  String get mascotGood => 'Good scene. The trail waits for you tomorrow.';

  @override
  String get mascotHeadlineBoss => 'Crossing complete';

  @override
  String get mascotHeadlinePerfect => 'All correct · step bonus';

  @override
  String get mascotHeadlineReplay => 'You returned to the text';

  @override
  String get mascotHeadlineScene => 'Scene complete';

  @override
  String get mascotKickerBoss => 'Final crossing';

  @override
  String get mascotKickerPerfect => 'Clean scene';

  @override
  String get mascotKickerReplay => 'Review';

  @override
  String get mascotKickerScene => 'One more scene';

  @override
  String get mascotModeHint =>
      'Felt easy? This is Observation, the first reading. Understanding and Interpretation come next.';

  @override
  String get mascotModeHintMastered =>
      'You\'re reading closely. On your next trail, you can start in Understanding.';

  @override
  String get mascotPerfect => 'No lamps lost. That stays.';

  @override
  String get mascotReinforce =>
      'Scene done. Reinforce what was missing — memory thanks you.';

  @override
  String get mascotReplay =>
      'Returning to the text strengthens what you already walked.';

  @override
  String get medalAccuracyEliteHint =>
      'Kept 95%+ accuracy over 150 questions or more';

  @override
  String get medalAccuracyEliteTitle => 'Sharp aim';

  @override
  String get medalAdventDoorTitle => 'Open door';

  @override
  String get medalAdventHalfHint => 'Walk half the days of Advent';

  @override
  String get medalAdventHalfTitle => 'Halfway there';

  @override
  String get medalAdventLivedTitle => 'Season lived';

  @override
  String get medalAdventSubtitle => 'Waiting and preparation';

  @override
  String get medalAdventTitle => 'Advent';

  @override
  String medalAdventTrackSubtitle(String year) {
    return 'Waiting and preparation — $year';
  }

  @override
  String medalAdventVaultTitle(String year) {
    return 'Advent $year';
  }

  @override
  String get medalAdventWeekHint => 'A seven-day streak in Advent';

  @override
  String get medalAdventWeekTitle => 'Week of waiting';

  @override
  String get medalAllLevelsDone => 'All levels complete.';

  @override
  String get medalBibleBeforeHint =>
      'Read a chapter the same day, before the scene';

  @override
  String get medalBibleBeforeTitle => 'Word first';

  @override
  String get medalComebackHint =>
      'The door was open — you came back after 21 days or more';

  @override
  String get medalComebackTitle => 'Steady return';

  @override
  String get medalFormationPerfect10Title => 'Steady eye';

  @override
  String get medalFormationPerfect25Hint => '25 scenes with 100% accuracy';

  @override
  String get medalFormationPerfect25Title => 'Spot on';

  @override
  String get medalFormationPerfect3Title => 'Clear steps';

  @override
  String get medalFornalhaFireHint =>
      'Reached 7× in the Furnace for 7 Sundays in a row (Dn 3:27)';

  @override
  String get medalFornalhaFireTitle => 'No smell of smoke';

  @override
  String get medalFounderHint => 'Tested Stway before launch';

  @override
  String get medalFounderTitle => 'Trailblazer';

  @override
  String get medalHeadlineDiscovery => 'Discovery';

  @override
  String get medalHeadlineJourney => 'Journey medal';

  @override
  String get medalHeadlineLevelUp => 'Level up';

  @override
  String get medalHeadlineLit => 'Medal lit';

  @override
  String get medalHeadlineLocked => 'To unlock';

  @override
  String get medalHeadlineNew => 'New medal';

  @override
  String get medalHeadlineRare => 'Rare';

  @override
  String get medalHeadlineTrail => 'Trail medal';

  @override
  String medalHintAdventDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Walk $count days in Advent',
      one: 'Walk 1 day in Advent',
    );
    return '$_temp0';
  }

  @override
  String medalHintBringPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bring $count new people with your invite',
      one: 'Bring 1 new person with your invite',
    );
    return '$_temp0';
  }

  @override
  String medalHintLentDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Walk $count days in Lent',
      one: 'Walk 1 day in Lent',
    );
    return '$_temp0';
  }

  @override
  String medalHintMemorizeVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Master $count verses in memorization',
      one: 'Master 1 verse in memorization',
    );
    return '$_temp0';
  }

  @override
  String medalHintPerfectScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finish $count scenes with 100% accuracy',
      one: 'Finish a scene with 100% accuracy',
    );
    return '$_temp0';
  }

  @override
  String medalHintReadChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Read $count chapters',
      one: 'Read 1 chapter in the Bible',
    );
    return '$_temp0';
  }

  @override
  String medalHintShareVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Share $count verses',
      one: 'Share 1 verse',
    );
    return '$_temp0';
  }

  @override
  String medalHintStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Keep a $count-day streak',
      one: 'Keep a 1-day streak',
    );
    return '$_temp0';
  }

  @override
  String medalHowToEarn(String hint) {
    return 'How to earn: $hint';
  }

  @override
  String get medalInvite100Title => 'Fisher of people';

  @override
  String get medalInvite10Title => 'Full house';

  @override
  String get medalInvite1Title => 'Open door';

  @override
  String get medalJourneyVaultSubtitle =>
      'The spark lights up; the medal stays';

  @override
  String get medalJourneyVaultTitle => 'Journey vault';

  @override
  String get medalLeaderHint => 'Ranked 1st overall for a day';

  @override
  String get medalLeaderTitle => 'Caravan leader';

  @override
  String get medalLentFirstStepTitle => 'First step in the desert';

  @override
  String get medalLentHalfHint => 'Walk half the days of Lent';

  @override
  String get medalLentHalfTitle => 'Middle of the desert';

  @override
  String get medalLentLivedTitle => 'Lent lived';

  @override
  String get medalLentSubtitle => 'Desert, fasting and return';

  @override
  String get medalLentTitle => 'Lent';

  @override
  String medalLentTrackSubtitle(String year) {
    return 'Desert, fasting and return — $year';
  }

  @override
  String medalLentVaultTitle(String year) {
    return 'Lent $year';
  }

  @override
  String get medalMemoryVerse15Title => 'Word kept';

  @override
  String get medalMemoryVerse3Title => 'Verses in the heart';

  @override
  String get medalMemoryVerse50Title => 'Living Scripture';

  @override
  String get medalMysteryHint =>
      'They reveal themselves along the way — no hints in the vault.';

  @override
  String medalMysteryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count discoveries',
      one: 'One discovery',
    );
    return '$_temp0';
  }

  @override
  String medalNowTier(String tier) {
    return 'Now at $tier';
  }

  @override
  String get medalPathStreak14Title => 'Two weeks';

  @override
  String get medalPathStreak30Title => 'Steady month';

  @override
  String get medalPathStreak7Title => 'Steady week';

  @override
  String get medalPerfectBossHint => 'Won a crossing with 100% accuracy';

  @override
  String get medalPerfectBossTitle => 'Flawless test';

  @override
  String medalProximityAction(int count, String units, String track) {
    return '$units to go · $track';
  }

  @override
  String medalProximityLeft(
    int count,
    String units,
    String tier,
    String track,
  ) {
    return '$units left for $tier in $track';
  }

  @override
  String medalProximityRemaining(int count, String units) {
    return '$units to go';
  }

  @override
  String medalProximityShortLeft(int count, String tier) {
    return '$count left for $tier';
  }

  @override
  String medalProximityShortToward(int current, int target, String tier) {
    return '$current/$target toward $tier';
  }

  @override
  String medalProximityToward(String units, String tier, String track) {
    return '$units toward $tier in $track';
  }

  @override
  String get medalRareVaultSubtitle =>
      'Exceptional medals — they only appear once you earn them';

  @override
  String get medalRareVaultTitle => 'Rare';

  @override
  String get medalReflectionDeepHint =>
      'Wrote 40 reflections in the scene journal';

  @override
  String get medalReflectionDeepTitle => 'Deep journal';

  @override
  String get medalSeasonFirstWeekTitle => 'First week';

  @override
  String get medalTierAurora => 'Ultra rare';

  @override
  String get medalTierBronze => 'Bronze';

  @override
  String get medalTierDiamond => 'Diamond';

  @override
  String get medalTierGold => 'Gold';

  @override
  String get medalTierIron => 'Iron';

  @override
  String get medalTierMirra => 'Myrrh';

  @override
  String get medalTierPlatinum => 'Platinum';

  @override
  String get medalTierSilver => 'Silver';

  @override
  String get medalTrackComplete => 'Complete';

  @override
  String get medalTrackFormationSubtitle => 'Accuracy and mastery in scenes';

  @override
  String get medalTrackFormationTitle => 'Formation';

  @override
  String get medalTrackInviteSubtitle =>
      'New people who came through your invite';

  @override
  String get medalTrackInviteTitle => 'Invites';

  @override
  String get medalTrackMemorySubtitle => 'Verses kept in your heart';

  @override
  String get medalTrackMemoryTitle => 'Memory';

  @override
  String get medalTrackPathSubtitle => 'Streak on your journey';

  @override
  String get medalTrackPathTitle => 'Path';

  @override
  String get medalTrackUnlit => 'Not lit yet';

  @override
  String get medalTrackWitnessSubtitle => 'Sharing the Word';

  @override
  String get medalTrackWitnessTitle => 'Witness';

  @override
  String get medalTrackWordSubtitle => 'Bible reading on your journey';

  @override
  String get medalTrackWordTitle => 'Word';

  @override
  String medalTrailFinalModeHint(String mode) {
    return 'Finish the trail in $mode mode';
  }

  @override
  String get medalTrailFirstSceneHint => 'Finish 1 scene on this trail';

  @override
  String get medalTrailFirstSceneTitle => 'First scene';

  @override
  String get medalTrailFlawlessHint =>
      'Finished a whole trail with 100% in every scene';

  @override
  String get medalTrailFlawlessTitle => 'Flawless trail';

  @override
  String medalTrailModeHint(String mode) {
    return 'Finish $mode mode';
  }

  @override
  String get medalTrailTrackSubtitle => 'Progress on this trail';

  @override
  String medalUnitAdventDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in Advent',
      one: '1 day in Advent',
    );
    return '$_temp0';
  }

  @override
  String medalUnitBroughtPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people brought',
      one: '1 person brought',
    );
    return '$_temp0';
  }

  @override
  String medalUnitChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String medalUnitLentDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in Lent',
      one: '1 day in Lent',
    );
    return '$_temp0';
  }

  @override
  String medalUnitMemorizedVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count memorized verses',
      one: '1 memorized verse',
    );
    return '$_temp0';
  }

  @override
  String medalUnitPerfectScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perfect scenes',
      one: '1 perfect scene',
    );
    return '$_temp0';
  }

  @override
  String medalUnitSharedVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shared verses',
      one: '1 shared verse',
    );
    return '$_temp0';
  }

  @override
  String medalUnitStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count streak days',
      one: '1 streak day',
    );
    return '$_temp0';
  }

  @override
  String medalVaultAllMedals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count medals',
      one: '1 medal',
    );
    return '$_temp0';
  }

  @override
  String get medalVaultCompleteBody =>
      'You lit every medal in this vault. Keep walking in the Word.';

  @override
  String get medalVaultCompleteLabel => 'Vault complete';

  @override
  String get medalVaultDiscoveries => 'Discoveries';

  @override
  String get medalVaultEmptyHint =>
      'Every scene you finish brings you closer to a medal. The first one is near.';

  @override
  String get medalVaultMysteryEmpty =>
      'They reveal themselves along the way — no hints.';

  @override
  String get medalVaultMysteryMore => 'Others reveal themselves along the way.';

  @override
  String medalVaultNextSemantics(String message) {
    return 'Next medal: $message';
  }

  @override
  String get medalVaultTitle => 'Medals';

  @override
  String get medalWalkingInLightHint =>
      'Kept 85%+ accuracy (min. 50 questions)';

  @override
  String get medalWalkingInLightTitle => 'Walking in the light';

  @override
  String get medalWitnessShare10Title => 'Sower';

  @override
  String get medalWitnessShare3Title => 'Word carried';

  @override
  String get medalWitnessShare50Title => 'Voice in the caravan';

  @override
  String get medalWordChapters100Title => 'Steady reader';

  @override
  String get medalWordChapters25Title => 'Attentive reader';

  @override
  String get medalWordChapters3Title => 'Open Word';

  @override
  String get memoryCard => 'Verse';

  @override
  String memoryCaughtUpBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Next review in $days days.',
      one: 'Next review tomorrow.',
      zero: 'No verses to review right now.',
    );
    return '$_temp0';
  }

  @override
  String get memoryCaughtUpTitle => 'All caught up';

  @override
  String get memoryDoneCapReached =>
      'Today\'s Memorize steps are all in. It pays again tomorrow.';

  @override
  String memoryDoneHeld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses held',
      one: '1 verse held',
    );
    return '$_temp0';
  }

  @override
  String memoryDoneLearning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count come back tomorrow',
      one: '1 comes back tomorrow',
    );
    return '$_temp0';
  }

  @override
  String memoryDoneNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tomorrow: $count verses to review',
      one: 'Tomorrow: 1 verse to review',
      zero: 'Tomorrow: nothing to review',
    );
    return '$_temp0';
  }

  @override
  String memoryDoneStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak kept',
      one: '1-day streak kept',
    );
    return '$_temp0';
  }

  @override
  String get memoryDoneTitle => 'Session complete';

  @override
  String get memoryEntryDoneToday => 'Done today';

  @override
  String memoryEntryDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses to review today',
      one: '1 verse to review today',
    );
    return '$_temp0';
  }

  @override
  String memoryEntryReward(int steps) {
    return 'up to +$steps';
  }

  @override
  String get memoryEntrySubtitle => 'Verses to keep in your heart';

  @override
  String get memoryFinish => 'Finish';

  @override
  String get memoryFrontHint => 'Say it from memory. Then reveal.';

  @override
  String get memoryKnown => 'I know it';

  @override
  String get memoryListen => 'Listen';

  @override
  String get memoryMore => 'More verses';

  @override
  String get memoryNotYet => 'Not yet';

  @override
  String get memoryPractice => 'Practice anyway';

  @override
  String get memoryPracticeNote =>
      'Free practice: it does not change reviews or earn steps.';

  @override
  String get memoryReveal => 'Reveal';

  @override
  String get memoryRungFew => 'Now, with little help';

  @override
  String get memoryRungFill => 'Build the verse, word by word';

  @override
  String get memoryRungInitials => 'Just the first letters';

  @override
  String get memoryRungRead => 'Read it slowly';

  @override
  String get memorySubtitle => 'Commit it to memory';

  @override
  String get memoryTagNew => 'New verse';

  @override
  String get memoryTagPractice => 'Practice';

  @override
  String get memoryTagReview => 'Review';

  @override
  String get memoryTitle => 'Memorize';

  @override
  String get modeBadgeCleared => 'Complete';

  @override
  String get modeBadgeCurrent => 'Current';

  @override
  String get modeBadgeHere => 'You are here';

  @override
  String get modeBadgeInProgress => 'In progress';

  @override
  String get modeBadgeLocked => 'Locked';

  @override
  String get modeBadgeRecommended => 'Recommended for you';

  @override
  String get modeBadgeReview => 'Review';

  @override
  String get modeBannerHint => 'Tap to change mode';

  @override
  String modeBannerSemantics(String name, String tagline) {
    return 'Mode: $name. $tagline.';
  }

  @override
  String get modeCaminhadaBlurb =>
      'Connect the facts: causes, context, and the thread of the story.';

  @override
  String get modeCaminhadaExample =>
      'Why does light come before the sun, which only appears on the fourth day?';

  @override
  String get modeCaminhadaLabel => 'Understanding';

  @override
  String get modeCaminhadaShort => 'Causes, context and the story\'s thread';

  @override
  String get modeCaminhadaSkill1 => 'Relate';

  @override
  String get modeCaminhadaSkill2 => 'Compare';

  @override
  String get modeCaminhadaSkill3 => 'Connect';

  @override
  String get modeCaminhadaTagline => 'What the text conveys';

  @override
  String get modeCaptionCleared => 'complete';

  @override
  String get modeCaptionCurrent => 'current';

  @override
  String get modeCaptionLocked => 'locked';

  @override
  String modeCleared(String name) {
    return '$name complete';
  }

  @override
  String get modeClearedReview => 'Complete · review anytime';

  @override
  String modeCtaContinue(String name) {
    return 'Continue in $name';
  }

  @override
  String modeCtaReview(String name) {
    return 'Review $name';
  }

  @override
  String modeCtaStart(String name) {
    return 'Start in $name';
  }

  @override
  String modeCtaStudy(String name) {
    return 'Walk in $name';
  }

  @override
  String modeCurrent(String name) {
    return '$name, current';
  }

  @override
  String modeDescentSemantics(
    String name,
    String ordinal,
    String tagline,
    String status,
  ) {
    return '$name, mode $ordinal. $tagline. $status';
  }

  @override
  String get modeExampleLabel => 'Example · Gen 1:3';

  @override
  String modeLockHint(String name) {
    return 'Finish $name to unlock';
  }

  @override
  String modeLocked(String name) {
    return '$name locked';
  }

  @override
  String modeNamed(String name) {
    return '$name mode';
  }

  @override
  String modeOrdinal(String ordinal) {
    return 'Mode $ordinal';
  }

  @override
  String modeOrdinalBadge(String ordinal, String badge) {
    return 'Mode $ordinal · $badge';
  }

  @override
  String get modePickerTitle => 'How do you want\nto walk?';

  @override
  String get modePickerTopBar => 'Before you set out';

  @override
  String modePlacementLine(int pct) {
    return 'You got $pct% right on the first try in Observation. On this trail, you can start in Understanding.';
  }

  @override
  String modePrevAlmostDone(String name) {
    return '$name almost complete';
  }

  @override
  String get modeProfundezasBlurb =>
      'Look for the meaning: what the text reveals about God and for you.';

  @override
  String get modeProfundezasExample =>
      'What does light before the sun reveal about who sustains creation?';

  @override
  String get modeProfundezasLabel => 'Interpretation';

  @override
  String get modeProfundezasShort => 'What it reveals of God and for you';

  @override
  String get modeProfundezasSkill1 => 'Interpret';

  @override
  String get modeProfundezasSkill2 => 'Support';

  @override
  String get modeProfundezasSkill3 => 'Apply';

  @override
  String get modeProfundezasTagline => 'What the text means';

  @override
  String get modeRuleFootnote =>
      'Three readings of the same text · finish a mode to unlock the next';

  @override
  String get modeRuleShort => 'Finish a mode to unlock the next';

  @override
  String modeScenesLeft(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $name scenes left',
      one: '1 $name scene left',
    );
    return '$_temp0';
  }

  @override
  String modeScenesProgress(int done, int total) {
    return '$done of $total scenes';
  }

  @override
  String get modeSementeBlurb =>
      'Notice the words, the facts, and the order they happen in.';

  @override
  String get modeSementeExample => 'What did God say on the first day?';

  @override
  String get modeSementeLabel => 'Observation';

  @override
  String get modeSementeShort => 'Words, facts and their order';

  @override
  String get modeSementeSkill1 => 'Recognize';

  @override
  String get modeSementeSkill2 => 'Identify';

  @override
  String get modeSementeSkill3 => 'Sequence';

  @override
  String get modeSementeTagline => 'What the text says';

  @override
  String modeSessionFootnote(String mode) {
    return 'This session only · when you close the app, it goes back to $mode';
  }

  @override
  String get modeSheetEyebrow => 'Mode';

  @override
  String get modeSheetTitle => 'How do you want to walk?';

  @override
  String get modeStartFirstScene => 'Start with the first scene';

  @override
  String get modeSwitch => 'Change';

  @override
  String get moderationAlsoBlock => 'Also block';

  @override
  String get moderationBlock => 'Block';

  @override
  String moderationBlockConfirm(String name) {
    return 'Block $name';
  }

  @override
  String get moderationBlockFailed => 'Couldn\'t block. Try again.';

  @override
  String moderationBlockHint(String name) {
    return '$name disappears from your rankings and can no longer invite, challenge or recognize you.';
  }

  @override
  String moderationBlocked(String name) {
    return 'You blocked $name.';
  }

  @override
  String get moderationCommentHint => 'Tell us what happened (optional)';

  @override
  String get moderationMenuLabel => 'Report or block';

  @override
  String get moderationMenuSubtitle => 'What do you want to do?';

  @override
  String get moderationReasonHarassment => 'Harassment or threat';

  @override
  String get moderationReasonOffensiveName => 'Offensive name';

  @override
  String get moderationReasonOffensivePhoto => 'Inappropriate photo';

  @override
  String get moderationReasonOther => 'Something else';

  @override
  String get moderationReasonSpam => 'Spam or scam';

  @override
  String get moderationReport => 'Report';

  @override
  String get moderationReportFailed => 'Couldn\'t send it. Try again.';

  @override
  String get moderationReportHint =>
      'Inappropriate name, photo or behavior. Our team reviews it within 24 hours.';

  @override
  String get moderationReportSent =>
      'Report sent. Thanks for looking out for the caravan.';

  @override
  String moderationReportTitle(String name) {
    return 'Report $name';
  }

  @override
  String get moderationSend => 'Send report';

  @override
  String get moderationUnblock => 'Unblock';

  @override
  String moderationUnblockHint(String name) {
    return '$name shows up for you again.';
  }

  @override
  String moderationUnblocked(String name) {
    return 'You unblocked $name.';
  }

  @override
  String get moderationUnknownName => 'Pilgrim';

  @override
  String get monthCloseCardCta => 'See';

  @override
  String get monthCloseCompanheiro => 'Companions of the month';

  @override
  String monthCloseCompanheiroLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days walking together',
      one: '1 day walking together',
    );
    return '$_temp0';
  }

  @override
  String monthCloseConstanteLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days with a scene or the Furnace',
      one: '1 day with a scene or the Furnace',
    );
    return '$_temp0';
  }

  @override
  String monthCloseCoverScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'scenes walked together',
      one: 'scene walked together',
    );
    return '$_temp0';
  }

  @override
  String monthCloseCoverTitle(String month) {
    return 'The road of $month';
  }

  @override
  String monthCloseDesafianteLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count challenges finished',
      one: '1 challenge finished',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseEyebrow => 'Caravan';

  @override
  String monthCloseGoalBeyond(int percent) {
    return 'And the Caravan kept walking: $percent% of the goal.';
  }

  @override
  String get monthCloseGoalEyebrow => 'The Caravan goal';

  @override
  String monthCloseGoalMet(int day) {
    return 'Goal reached on day $day';
  }

  @override
  String monthCloseGoalMissed(int percent) {
    return 'We reached $percent% of the goal';
  }

  @override
  String get monthCloseGoalMissedLine =>
      'Every scene counted. Next month starts together.';

  @override
  String monthCloseGoalOf(int goal) {
    return 'of $goal scenes';
  }

  @override
  String monthCloseGuardiao(String book) {
    return 'Keeper of $book';
  }

  @override
  String monthCloseGuardiaoLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters read',
      one: '1 chapter read',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseGuardiaoPlain => 'Keeper of the Word';

  @override
  String monthCloseNextCta(String month) {
    return 'Walk in $month';
  }

  @override
  String monthCloseNextEyebrow(String month) {
    return '$month has begun';
  }

  @override
  String monthCloseNextGoal(int goal) {
    return 'New Caravan goal: $goal scenes';
  }

  @override
  String get monthCloseNextLine =>
      'Podium and titles start from zero. Everyone sets out together.';

  @override
  String get monthClosePodium => 'Podium';

  @override
  String monthClosePodiumMode(String mode) {
    return 'Podium · $mode';
  }

  @override
  String get monthClosePodiumYou => 'You';

  @override
  String monthClosePosterCaravan(int scenes, int walkers) {
    return '$scenes scenes · $walkers people';
  }

  @override
  String monthClosePosterEyebrow(String month, String year) {
    return 'Caravan · $month $year';
  }

  @override
  String get monthClosePosterWalked => 'I walked';

  @override
  String monthCloseShareText(String month, String url) {
    return 'The $month Caravan on STWAY. $url';
  }

  @override
  String get monthCloseSheetBody =>
      'See the podium and who earned Steadfast, Keeper, Companions and Challenger.';

  @override
  String monthCloseSheetBodyWon(String titles) {
    return 'You earned: $titles.';
  }

  @override
  String get monthCloseSheetCta => 'See the close';

  @override
  String monthCloseSheetTitle(String month) {
    return 'The $month Caravan closed';
  }

  @override
  String monthCloseSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseTie => 'A tie: everyone takes it';

  @override
  String get monthCloseUnnamed => 'Pilgrim';

  @override
  String monthCloseWalkers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people walked together',
      one: '1 person walked in the Caravan',
    );
    return '$_temp0';
  }

  @override
  String monthCloseYouDaysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String monthCloseYouEyebrowMonth(String month) {
    return 'Your $month';
  }

  @override
  String get monthCloseYouNone =>
      'This month went by without a scene from you. The next one starts now, and the Caravan is waiting for you.';

  @override
  String monthCloseYouPart(String mine, int total) {
    return 'Your $mine are among the Caravan\'s $total scenes.';
  }

  @override
  String monthCloseYouScenesShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes',
      one: '1 scene',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseYouWon => 'You earned';

  @override
  String get monthTitleCompanheiro => 'Companion';

  @override
  String get monthTitleCompanheiroWhat =>
      'The pair who walked together the most';

  @override
  String get monthTitleConstante => 'Steadfast';

  @override
  String get monthTitleConstanteWhat => 'Who showed up on the road the most';

  @override
  String get monthTitleDesafiante => 'Challenger';

  @override
  String get monthTitleDesafianteWhat => 'Who took on the most Challenges';

  @override
  String get monthTitleGuardiao => 'Keeper';

  @override
  String get monthTitleGuardiaoWhat => 'Who read the Bible the most';

  @override
  String monthTitlePodium(int place) {
    return '#$place on the podium';
  }

  @override
  String get morphAbsolute => 'absolute';

  @override
  String get morphAdjective => 'adjective';

  @override
  String get morphAdverb => 'adverb';

  @override
  String get morphAdverbConjAc => 'adverb/conj. (ac)';

  @override
  String get morphArticle => 'article';

  @override
  String get morphBoth => 'both';

  @override
  String get morphCaseAccusative => 'accusative';

  @override
  String get morphCaseDative => 'dative';

  @override
  String get morphCaseGenitive => 'genitive';

  @override
  String get morphCaseNominative => 'nominative';

  @override
  String get morphCaseVocative => 'vocative';

  @override
  String get morphConjConsecutive => 'consecutive conjunction';

  @override
  String get morphConjunction => 'conjunction';

  @override
  String get morphConstruct => 'construct';

  @override
  String get morphDemonstrativeArticle => 'demonstrative article';

  @override
  String get morphDetermined => 'determined';

  @override
  String get morphDivineName => 'divine name';

  @override
  String get morphDual => 'dual';

  @override
  String get morphExplainAbsolute =>
      'Absolute = free form of the noun, without a bound “of…”.';

  @override
  String get morphExplainAdjective =>
      'Adjective = qualifies the noun (“good”, “great”, “holy”).';

  @override
  String get morphExplainAdverb =>
      'Adverb = modifies the action (“still”, “very”, “there”).';

  @override
  String get morphExplainAorist =>
      'Aorist = action viewed as a point (without duration).';

  @override
  String get morphExplainArticle =>
      'Article = marks the definite (“the”) in Hebrew.';

  @override
  String get morphExplainCohortative =>
      'Cohortative = “let us…” / 1st-person wish (“let us make”).';

  @override
  String get morphExplainConjunction =>
      'Conjunction = joins clauses or words (“and”, “but”, “that”).';

  @override
  String get morphExplainConstruct =>
      'Construct = “of…” — links two nouns (house of David).';

  @override
  String get morphExplainDetermined =>
      'Determined = form marked as definite (“the”).';

  @override
  String get morphExplainDivineName =>
      'Divine name = a reference to God in the original.';

  @override
  String get morphExplainDual => 'Dual = exactly two (eyes, hands, or a pair).';

  @override
  String get morphExplainFem =>
      'Feminine = grammatical gender in the original (not “female” in English).';

  @override
  String get morphExplainFuture => 'Future = action yet to come.';

  @override
  String get morphExplainHifil =>
      'Hiphil = causative (“make someone do”, “cause to happen”).';

  @override
  String get morphExplainHitpael =>
      'Hithpael = reflexive or reciprocal (“do to oneself”, “to each other”).';

  @override
  String get morphExplainHofal =>
      'Hophal = passive of hiphil (“was caused to”).';

  @override
  String get morphExplainImperative =>
      'Imperative = direct command or request.';

  @override
  String get morphExplainImperfectGk =>
      'Greek imperfect = continuous or repeated past action.';

  @override
  String get morphExplainImperfectHeb =>
      'Imperfect = ongoing, habitual, or future action.';

  @override
  String get morphExplainInfAbsolute =>
      'Infinitive absolute = emphasis (“will surely do”, “indeed do”).';

  @override
  String get morphExplainInfConstruct =>
      'Infinitive construct = verbal form that binds to another word (“in doing”).';

  @override
  String get morphExplainJussive =>
      'Jussive = wish or soft command in the 3rd person (“let him…”).';

  @override
  String get morphExplainMasc =>
      'Masculine = grammatical gender in the original (not “male” in English).';

  @override
  String get morphExplainNeuter =>
      'Neuter = grammatical gender that is neither masculine nor feminine (common in Greek).';

  @override
  String get morphExplainNifal =>
      'Niphal = passive or reflexive voice (“was done”, “did itself”).';

  @override
  String get morphExplainNoun =>
      'Noun = names a person, place, thing, or idea.';

  @override
  String get morphExplainObjectMarker =>
      'Object marker = marks the direct object in Hebrew (often untranslated).';

  @override
  String get morphExplainParticiple =>
      'Participle = action as a quality or ongoing state (“the one who does”).';

  @override
  String get morphExplainParticle =>
      'Particle = small word that ties the sense together (not the core of the verse).';

  @override
  String get morphExplainPerfect =>
      'Perfect = action viewed as complete (often past).';

  @override
  String get morphExplainPerson1 => '1st person = I / we — the one speaking.';

  @override
  String get morphExplainPerson2 => '2nd person = you — the one spoken to.';

  @override
  String get morphExplainPerson3 =>
      '3rd person = he / she / they — the one spoken about.';

  @override
  String get morphExplainPiel =>
      'Piel = intensive or causative action (“really do”, “intensify”).';

  @override
  String get morphExplainPl =>
      'Plural = more than one. In some names (like Elohim), it can mark majesty, not quantity.';

  @override
  String get morphExplainPrep =>
      'Preposition = links the sense (“in”, “to”, “with”, “upon”).';

  @override
  String get morphExplainPresent => 'Present = action now or habitual.';

  @override
  String get morphExplainPronominal =>
      'Pronominal = the suffix acts like a pronoun (“my”, “our”, “their”).';

  @override
  String get morphExplainProper =>
      'Proper = name of a specific person, place, or title.';

  @override
  String get morphExplainPual =>
      'Pual = passive of piel (“was done intensively”).';

  @override
  String get morphExplainQal =>
      'Qal = simple action, the basic sense of the verb.';

  @override
  String get morphExplainSing =>
      'Singular = just one — one person, thing, or action.';

  @override
  String get morphExplainSuffix =>
      'Suffix = ending attached to the word (often “my”, “your”, “his”).';

  @override
  String get morphExplainVerb => 'Verb = the action or state in the verse.';

  @override
  String get morphExplainWayyiqtol =>
      'Wayyiqtol = sequential narrative (“and then…”), typical of stories.';

  @override
  String get morphExplainWeqatal =>
      'Weqatal = perfect sequence — continues the narrative or instructional line.';

  @override
  String get morphExtraGentilic => 'gentilic';

  @override
  String get morphExtraLocal => 'local';

  @override
  String get morphExtraProper => 'proper name';

  @override
  String get morphExtraTitle => 'title';

  @override
  String get morphFem => 'fem.';

  @override
  String get morphGenderFeminine => 'feminine';

  @override
  String get morphGenderMasculine => 'masculine';

  @override
  String get morphInConstruct => 'in construct';

  @override
  String get morphInterjection => 'interjection';

  @override
  String get morphLangAramaic => 'Aramaic';

  @override
  String get morphLangGreek => 'Greek';

  @override
  String get morphLangHebrew => 'Hebrew';

  @override
  String get morphMasc => 'masc.';

  @override
  String get morphMoodImperative => 'imperative';

  @override
  String get morphMoodIndicative => 'indicative';

  @override
  String get morphMoodInfinitive => 'infinitive';

  @override
  String get morphMoodOptative => 'optative';

  @override
  String get morphMoodParticiple => 'participle';

  @override
  String get morphMoodSubjunctive => 'subjunctive';

  @override
  String get morphNegativeParticle => 'negative particle';

  @override
  String get morphNeuter => 'neuter';

  @override
  String get morphNoun => 'noun';

  @override
  String get morphNounCommon => 'common';

  @override
  String get morphNounGentilic => 'gentilic';

  @override
  String get morphNounPlace => 'place';

  @override
  String get morphNounProper => 'proper';

  @override
  String get morphNounTitle => 'title';

  @override
  String get morphNumberDual => 'dual';

  @override
  String get morphNumberPlural => 'plural';

  @override
  String get morphNumberSingular => 'singular';

  @override
  String get morphObjectMarker => 'object marker';

  @override
  String get morphParticle => 'particle';

  @override
  String get morphParticleInterrogative => 'interrogative particle';

  @override
  String get morphPerson1 => '1st person';

  @override
  String get morphPerson1p => '1st pl.';

  @override
  String get morphPerson1s => '1st sg.';

  @override
  String get morphPerson2 => '2nd person';

  @override
  String get morphPerson2p => '2nd pl.';

  @override
  String get morphPerson2s => '2nd sg.';

  @override
  String get morphPerson3 => '3rd person';

  @override
  String get morphPerson3p => '3rd pl.';

  @override
  String get morphPerson3s => '3rd sg.';

  @override
  String get morphPhraseConj => 'Conjunction.';

  @override
  String morphPhraseConjGloss(String gloss) {
    return 'Conjunction — $gloss.';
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
    return '$person $number';
  }

  @override
  String get morphPhrasePrep => 'Preposition.';

  @override
  String morphPhrasePrepGloss(String gloss) {
    return 'Preposition — $gloss.';
  }

  @override
  String get morphPhrasePrepSuffix => 'Preposition with pronominal suffix.';

  @override
  String morphPhrasePrepSuffixGloss(String gloss) {
    return 'Preposition with suffix — $gloss.';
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
  String get morphPrep => 'preposition';

  @override
  String get morphPronominalSuffix => 'pronominal suffix';

  @override
  String get morphPronounDemonstrative => 'demonstrative pronoun';

  @override
  String get morphPronounPersonal => 'personal pronoun';

  @override
  String get morphPronounPossessive => 'possessive pronoun';

  @override
  String get morphPronounReciprocal => 'reciprocal/correlative pronoun';

  @override
  String get morphPronounReflexive => 'reflexive pronoun';

  @override
  String get morphPronounRelative => 'relative pronoun';

  @override
  String get morphRelativeParticle => 'relative particle';

  @override
  String get morphSing => 'sg.';

  @override
  String get morphStemHifil => 'hiphil';

  @override
  String get morphStemHitpael => 'hithpael';

  @override
  String get morphStemHofal => 'hophal';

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
  String get morphSuffix => 'suffix';

  @override
  String get morphSuffixDirectional => 'directional';

  @override
  String get morphSuffixNunParagogic => 'paragogic nun';

  @override
  String get morphSuffixParagogic => 'paragogic';

  @override
  String get morphSuffixPronominal => 'pronominal';

  @override
  String get morphTenseAorist => 'aorist';

  @override
  String get morphTenseCohortative => 'cohortative';

  @override
  String get morphTenseFuture => 'future';

  @override
  String get morphTenseImperative => 'imperative';

  @override
  String get morphTenseImperfectGk => 'imperfect';

  @override
  String get morphTenseImperfectHeb => 'imperfect';

  @override
  String get morphTenseInfAbsolute => 'infinitive absolute';

  @override
  String get morphTenseInfConstruct => 'infinitive construct';

  @override
  String get morphTenseJussive => 'jussive';

  @override
  String get morphTenseParticiple => 'participle';

  @override
  String get morphTenseParticiplePassive => 'passive participle';

  @override
  String get morphTensePerfect => 'perfect';

  @override
  String get morphTensePluperfect => 'pluperfect';

  @override
  String get morphTensePresent => 'present';

  @override
  String get morphTenseSecondAorist => '2nd aorist/future';

  @override
  String get morphTenseUndefined => 'undefined tense';

  @override
  String get morphTenseWayyiqtol => 'sequential imperfect (wayyiqtol)';

  @override
  String get morphTenseWeqatal => 'sequential perfect (weqatal)';

  @override
  String get morphVerb => 'verb';

  @override
  String get morphVoiceActive => 'active';

  @override
  String get morphVoiceImpersonal => 'impersonal';

  @override
  String get morphVoiceMidPassDeponent => 'middle-passive deponent';

  @override
  String get morphVoiceMiddle => 'middle';

  @override
  String get morphVoiceMiddleDeponent => 'middle deponent';

  @override
  String get morphVoiceMiddlePassive => 'middle-passive';

  @override
  String get morphVoicePassive => 'passive';

  @override
  String get morphVoicePassiveDeponent => 'passive deponent';

  @override
  String get motiveComfortLabel => 'Comfort in grief';

  @override
  String get motiveComfortLine => 'For days of grief, loss or weariness.';

  @override
  String get motiveFaithLabel => 'Grow firm in faith';

  @override
  String get motiveFaithLine => 'Understand what you believe, and why.';

  @override
  String get motiveFreshStartLabel => 'Start again';

  @override
  String get motiveFreshStartLine => 'Come back to God, or back to reading.';

  @override
  String get motiveJesusLabel => 'Know Jesus';

  @override
  String get motiveJesusLine =>
      'See who he is, told by those who walked with him.';

  @override
  String get motivePeaceLabel => 'Peace in anxiety';

  @override
  String get motivePeaceLine =>
      'Trade the weight of the day for words that calm.';

  @override
  String get motiveWholeLabel => 'The whole story';

  @override
  String get motiveWholeLine => 'Beginning to end, to see the whole thread.';

  @override
  String get motiveWisdomLabel => 'Wisdom';

  @override
  String get motiveWisdomLine => 'Old counsel for today\'s choices.';

  @override
  String get myTrailsGift => 'Gift';

  @override
  String get myTrailsPrincipal => 'Main';

  @override
  String get myTrailsSecondary => 'Secondary';

  @override
  String get nameSheetSubtitle =>
      'It shows in your greeting and to those who walk with you.';

  @override
  String get nameSheetTitle => 'What should we call you?';

  @override
  String get navBible => 'Bible';

  @override
  String navTabWithNews(String tab) {
    return '$tab, has updates';
  }

  @override
  String get navTogether => 'Together';

  @override
  String get navTrails => 'Explore';

  @override
  String newTrailEyebrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new trails',
      one: 'New trail',
    );
    return '$_temp0';
  }

  @override
  String get newTrailOpen => 'See the trail';

  @override
  String get newTrailPlusChip => 'Pilgrim+';

  @override
  String newTrailScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes',
      one: '1 scene',
    );
    return '$_temp0';
  }

  @override
  String get newTrailsPick => 'Where will you start?';

  @override
  String get nextStepDeepenCta => 'Start';

  @override
  String nextStepDeepenLineCaminhada(int percent) {
    return 'You stood firm: $percent% on the first try. Now the same scenes ask why.';
  }

  @override
  String nextStepDeepenLineProfundezas(int percent) {
    return 'You stood firm: $percent% on the first try. Now the same scenes ask what the text reveals.';
  }

  @override
  String nextStepDeepenTitle(String trail, String mode) {
    return '$trail in $mode';
  }

  @override
  String get nextStepEyebrow => 'Your next step';

  @override
  String get nextStepLater => 'Not now';

  @override
  String get nextStepReinforceCta => 'Practice';

  @override
  String nextStepReinforceLine(int correct, int total) {
    return 'You got $correct of $total. 5 questions from your latest scenes.';
  }

  @override
  String get nextStepReinforcePlusCta => 'Practice with Peregrino+';

  @override
  String get nextStepWeakChoice => 'Practice choosing the best answer';

  @override
  String get nextStepWeakComplete => 'Practice completing the verse';

  @override
  String get nextStepWeakConnect => 'Practice linking texts';

  @override
  String get nextStepWeakInterpret => 'Practice interpreting the text';

  @override
  String get nextStepWeakOrder => 'Practice the order of events';

  @override
  String nextStepWeakOther(String gesture) {
    return 'Practice “$gesture”';
  }

  @override
  String get nextStepWeakTap => 'Practice the exact word';

  @override
  String get nextStepWeakText => 'Practice finding the answer in the text';

  @override
  String get nextStepWeakTrueFalse => 'Practice checking statements';

  @override
  String get noticeOk => 'Got it';

  @override
  String noticeRenameBody(String name) {
    return 'Your name is now $name, because the previous one broke the community rules. This is how the Caravan, groups and companions see you.';
  }

  @override
  String get noticeRenameTitle => 'We changed your name';

  @override
  String get noticeWarningTitle => 'Notice from the STWAY team';

  @override
  String get notifChannelDesc =>
      'Daily goal, scenes, practice, memorization and favorites';

  @override
  String get notifChannelName => 'Stway reminders';

  @override
  String get notifContinueTitle => 'Continue where you left off';

  @override
  String notifCordBody(int steps) {
    return 'Do today\'s scene: the cord grows and you both earn + $steps steps.';
  }

  @override
  String notifCordFrayTitle(String name) {
    return 'Your cord with $name is fraying';
  }

  @override
  String notifCordRepairTitle(String name) {
    return 'Your cord with $name snapped yesterday. You can mend it today';
  }

  @override
  String notifFavoritesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count favorites. Reread one and train your memory.',
      one: 'You saved a verse. Want to review it now?',
    );
    return '$_temp0';
  }

  @override
  String get notifFavoritesTitle => 'Your favorites';

  @override
  String get notifFornalhaAlso => 'Today\'s Furnace is lit too.';

  @override
  String get notifFornalhaBody =>
      'The same questions for everyone. Every day you light raises your multiplier.';

  @override
  String get notifFornalhaTitle => 'Today\'s Furnace is lit';

  @override
  String get notifFornalhaTomorrowAlso => 'And there\'s a new Furnace.';

  @override
  String get notifLastCallBody =>
      'We\'ll pause scene reminders until you\'re back. Your next scene stays right where it is.';

  @override
  String get notifLastCallTitle => 'The path stays here';

  @override
  String get notifMedalNearTitle => 'A medal is close';

  @override
  String notifMemoryBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses in the deck. Memorizing locks in what you read.',
      one: 'A verse is waiting for you. Two minutes is enough.',
    );
    return '$_temp0';
  }

  @override
  String notifMistakesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You have $count mistakes to reinforce. A short review locks in what you saw.',
      one:
          'You have 1 mistake to reinforce. A short review locks in what you saw.',
    );
    return '$_temp0';
  }

  @override
  String notifPlanDayBody(String title) {
    return '$title: the group starts the day together.';
  }

  @override
  String notifPlanDayTitle(int n, int total) {
    return 'Day $n of $total is open';
  }

  @override
  String notifPlanEveningBody(String title) {
    return '$title: there\'s still time today.';
  }

  @override
  String notifPlanEveningTitle(int n) {
    return 'Day $n of the purpose is still open';
  }

  @override
  String get notifPracticeTitle => 'Time to practice';

  @override
  String get notifQuietBody => 'A few minutes in today\'s passage.';

  @override
  String get notifReadingPlanBody => 'Today\'s Bible reading is waiting.';

  @override
  String notifReadingPlanGuidedBody(int day, String plan) {
    return 'Day $day of “$plan” is waiting.';
  }

  @override
  String get notifReadingPlanTitle => 'Time to read';

  @override
  String get notifSceneLeftBody =>
      'Today\'s scene is still waiting to keep your streak.';

  @override
  String get notifSceneWaitingTitle => 'Your scene is waiting';

  @override
  String notifSceneWaitsBody(String name, String title) {
    return '$name, $title is waiting.';
  }

  @override
  String get notifSignature => 'The Pilgrim';

  @override
  String get notifTodaySceneTitle => 'Today\'s scene';

  @override
  String get notifTrialEndingBody =>
      'Manage your Pilgrim+ subscription in settings if you don\'t want to continue.';

  @override
  String get notifTrialEndingTitle => 'Your free trial ends tomorrow';

  @override
  String notifWalkStartsBody(int total) {
    return 'Day 1 of $total: today the season opens for everyone.';
  }

  @override
  String notifWalkStartsTitle(String title) {
    return '$title has begun';
  }

  @override
  String get notifWeeklyReviewBody =>
      'Look back at the “Today:” of the scenes you did.';

  @override
  String get notifWeeklyReviewTitle => 'Your weekly review is ready';

  @override
  String get nudgeAlreadySubtitle =>
      'You already waved today. Send it on WhatsApp too, if you like.';

  @override
  String get nudgeCardCta => 'Come back and walk with me on Stway';

  @override
  String nudgeCardDaysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days without walking',
      one: '1 day without walking',
    );
    return '$_temp0';
  }

  @override
  String get nudgeCardHeadline => 'Missed you today';

  @override
  String get nudgeCardWaiting => 'Waiting for you';

  @override
  String nudgeCardWalked(String name) {
    return '$name already walked';
  }

  @override
  String get nudgeCompanionFallback => 'Companion';

  @override
  String get nudgeDefaultMessage => 'I\'m waiting for you on the trail';

  @override
  String nudgeInAppSubtitle(String name) {
    return 'A wave in the app — $name sees it when they open Stway.';
  }

  @override
  String get nudgeSendFailed => 'Couldn\'t send the wave.';

  @override
  String nudgeSent(String name) {
    return 'Wave sent. $name will see it when they open Stway.';
  }

  @override
  String get nudgeShareSubject => 'Shall we walk together?';

  @override
  String get nudgeSignInSubtitle =>
      'Sign in to wave in the app, or send it on WhatsApp.';

  @override
  String nudgeTitle(String name) {
    return 'Wave to $name';
  }

  @override
  String nudgeWriteHint(String name) {
    return 'Write to $name';
  }

  @override
  String get nudgeWriteOwn => 'Write my own';

  @override
  String get offlineBody =>
      'The first time you open it, Stway downloads the curriculum from the cloud. It needs internet once — then it stays on your device.';

  @override
  String get offlineDownloadFailed =>
      'Couldn\'t download the scenes. Try again in a moment.';

  @override
  String get offlineDownloading => 'Downloading…';

  @override
  String get offlineNoInternet =>
      'No internet right now. Turn on Wi‑Fi or mobile data and try again.';

  @override
  String get offlineTitle => 'The scenes haven\'t arrived yet';

  @override
  String get onboardingDarkVerse =>
      'In the beginning… darkness was over the surface of the deep.';

  @override
  String get onboardingDemoAnswer => 'beginning';

  @override
  String get onboardingDemoAnswerConfused => 'minds';

  @override
  String get onboardingDemoAnswerFar => 'ran';

  @override
  String get onboardingDemoAnswerPeace => 'rest';

  @override
  String get onboardingDemoOthers => 'God|earth';

  @override
  String get onboardingDemoOthersConfused => 'opened|Scriptures';

  @override
  String get onboardingDemoOthersFar => 'saw|embraced';

  @override
  String get onboardingDemoOthersPeace => 'weary|burdened';

  @override
  String get onboardingDemoQuestion =>
      'When did God create the heavens and the earth?';

  @override
  String get onboardingDemoQuestionConfused =>
      'What did Jesus open in the disciples?';

  @override
  String get onboardingDemoQuestionFar =>
      'What did the father do when he saw his son?';

  @override
  String get onboardingDemoQuestionPeace =>
      'What does Jesus promise the weary?';

  @override
  String get onboardingDemoRef => 'Genesis 1:1';

  @override
  String get onboardingDemoRefConfused => 'Luke 24:45';

  @override
  String get onboardingDemoRefFar => 'Luke 15:20';

  @override
  String get onboardingDemoRefPeace => 'Matthew 11:28';

  @override
  String get onboardingDemoRight =>
      'That\'s it! You read looking for something, and the text stuck. Every scene is like this: 3 minutes.';

  @override
  String get onboardingDemoRightConfused =>
      'That\'s it! Understanding is His gift, and reading to find something opens the way. Every scene is like this.';

  @override
  String get onboardingDemoRightFar =>
      'Yes. The father didn\'t wait for his son to arrive: he ran. He is the one who comes to meet you.';

  @override
  String get onboardingDemoRightPeace =>
      'Yes. Rest is His promise, not a prize for those who hold out. Every scene is a 3-minute breath.';

  @override
  String get onboardingDemoStart => 'Start my first scene';

  @override
  String get onboardingDemoVerse =>
      'In the beginning God created the heavens and the earth.';

  @override
  String get onboardingDemoVerseConfused =>
      'Then he opened their minds to understand the Scriptures.';

  @override
  String get onboardingDemoVerseFar =>
      'While he was still far off, his father saw him, was filled with compassion, ran and embraced him.';

  @override
  String get onboardingDemoVersePeace =>
      'Come to me, all who are weary and burdened, and I will give you rest.';

  @override
  String get onboardingDemoWrong => 'Almost! Read it again slowly.';

  @override
  String get onboardingHaveAccount => 'I already have an account';

  @override
  String get onboardingIntentHabitCaption => 'every day';

  @override
  String get onboardingIntentHabitTitle => 'Build a streak';

  @override
  String get onboardingIntentKnowCaption => 'up close';

  @override
  String get onboardingIntentKnowTitle => 'Know God';

  @override
  String get onboardingIntentPeaceCaption => 'a breath';

  @override
  String get onboardingIntentPeaceTitle => 'Peace in your day';

  @override
  String get onboardingIntentUnderstandCaption => 'for real';

  @override
  String get onboardingIntentUnderstandTitle => 'Understand the Bible';

  @override
  String get onboardingLetThereBeLight => 'And God said, “Let there be light.”';

  @override
  String get onboardingLightAnan => 'I\'m Anan. I\'ll walk with you.';

  @override
  String get onboardingLightRef => 'Psalm 119:105';

  @override
  String get onboardingLightVerse =>
      'Your word is a lamp to my feet and a light to my path.';

  @override
  String get onboardingNameHint => 'your name';

  @override
  String get onboardingOpening => 'Opening…';

  @override
  String get onboardingPainConfused => 'I read it, but I don\'t understand';

  @override
  String get onboardingPainConfusedDetail =>
      'How the Bible is put together and how to read each part. Then Genesis with new eyes.';

  @override
  String get onboardingPainFar => 'I\'ve drifted away from God';

  @override
  String get onboardingPainFarDetail =>
      'Who God is, through what He Himself reveals. Then Jesus in the Gospels. A first step back toward Him.';

  @override
  String get onboardingPainHint =>
      'Pick the one that sounds most like you. We\'ll start there.';

  @override
  String get onboardingPainHintAccountReady =>
      'Your account is ready. Pick the one that sounds most like you, and we\'ll start there.';

  @override
  String onboardingPainOpens(String trail) {
    return 'You start with the $trail trail';
  }

  @override
  String get onboardingPainPeace => 'Anxiety takes my peace away';

  @override
  String get onboardingPainPeaceDetail =>
      'The Word for anxious days: short scenes to breathe and trust Him with your day. Then the Sermon on the Mount.';

  @override
  String get onboardingPainQuestion => 'So where are you today?';

  @override
  String get onboardingPainStops => 'I start the Bible and stop halfway';

  @override
  String get onboardingPainStopsDetail =>
      'From Creation to Babel, in 3-minute scenes. One step a day, no marathon.';

  @override
  String get onboardingTurnConfused =>
      'Here you read by answering, and every mistake comes explained.';

  @override
  String get onboardingTurnFar =>
      'Here you get to know who He is again, one scene a day.';

  @override
  String get onboardingTurnPeace =>
      'Here there\'s a trail made for anxious days.';

  @override
  String get onboardingTurnStops =>
      'Here it\'s one 3-minute scene a day, and another tomorrow.';

  @override
  String get onboardingTurnTitleConfused =>
      'Not understanding isn\'t a lack of faith.';

  @override
  String get onboardingTurnTitleFar => 'He never moved.';

  @override
  String get onboardingTurnTitlePeace => 'Anxiety isn\'t a lack of faith.';

  @override
  String get onboardingTurnTitleStops => 'Stopping isn\'t a lack of faith.';

  @override
  String get onboardingTurnWhyConfused =>
      'The Bible is a library of 66 books, and nobody showed you where to walk in.';

  @override
  String get onboardingTurnWhyFar =>
      'In the parable, the father sees his son still far off and runs to meet him (Luke 15:20).';

  @override
  String get onboardingTurnWhyPeace =>
      'The Word itself tells you to cast all your anxiety on Him (1 Peter 5:7).';

  @override
  String get onboardingTurnWhyStops =>
      'A one-year plan is a marathon.\nAnd nobody runs a marathon on day one.\nFaith is built step by step.';

  @override
  String oneTrailBody(String walking, String target) {
    return 'You\'re walking $walking. To start $target, finish $walking or leave it.';
  }

  @override
  String get oneTrailEyebrow => 'One trail at a time';

  @override
  String oneTrailKeep(String trail) {
    return 'Keep going in $trail';
  }

  @override
  String oneTrailLeave(String trail) {
    return 'Leave $trail';
  }

  @override
  String get oneTrailPlusLine =>
      'With Pilgrim+, you walk several trails at once, without losing what you\'ve done.';

  @override
  String get oneTrailTitle => 'You\'re already on a trail';

  @override
  String panoramaMoveBody(String plusTrail, String freeTrail) {
    return '$plusTrail is now part of the Panorama, with Pilgrim+. Your progress and steps stay saved. For free, you go on through the whole Bible chapter by chapter, with $freeTrail.';
  }

  @override
  String get panoramaMoveEyebrow => 'Panorama in Pilgrim+';

  @override
  String panoramaMoveFree(String trail) {
    return 'Go on with $trail';
  }

  @override
  String panoramaMovePlus(String trail) {
    return 'Keep going in $trail with Pilgrim+';
  }

  @override
  String get panoramaMoveTitle => 'Your reading goes on for free';

  @override
  String pausedSceneBody(int act, int total) {
    return 'You stopped at question $act of $total. Pick up where you left off: your lamps and right answers are saved.';
  }

  @override
  String pausedSceneBodyTrail(int act, int total, String trail) {
    return 'In $trail, you stopped at question $act of $total. Pick up where you left off: your lamps and right answers are saved.';
  }

  @override
  String pausedSceneCardSemantics(String title) {
    return 'Continue the scene $title';
  }

  @override
  String pausedSceneCardSubtitle(int act, int total, String trail) {
    return 'Question $act of $total · $trail';
  }

  @override
  String get pausedSceneCta => 'Continue the scene';

  @override
  String get pausedSceneEyebrow => 'Scene left halfway';

  @override
  String get paywallAlreadyPlus => 'You\'re already Pilgrim+';

  @override
  String get paywallAppleEula => 'Apple terms (EULA)';

  @override
  String get paywallAutoRenew =>
      'Renews automatically at the same price until you cancel. Cancel anytime in the App Store or Google Play, at least 24 hours before renewal.';

  @override
  String get paywallBestValue => 'Best value';

  @override
  String get paywallBillingIssue =>
      'There was a payment problem. Update it in the store to keep access.';

  @override
  String get paywallBuyLifetime => 'Get lifetime access';

  @override
  String get paywallBuyOnce => 'Buy';

  @override
  String get paywallCancelAnytime => 'Cancel anytime.';

  @override
  String paywallCtaNoteTrial(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days free, then $price',
      one: '1 day free, then $price',
    );
    return '$_temp0';
  }

  @override
  String paywallEndsOn(String date) {
    return 'Canceled. Your access lasts until $date.';
  }

  @override
  String get paywallFamilyHow =>
      'Everyone uses their own account. You subscribe and send the link; whoever joins through it gets Peregrino+ while your plan is active. You can remove or swap people in your Profile.';

  @override
  String get paywallFamilyIntro =>
      'The same Peregrino+ for the people who walk with you at home. Each person has their own account and their own path.';

  @override
  String paywallFamilyPerPerson(String price) {
    return '$price per person a year';
  }

  @override
  String paywallFamilySeatsLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You + $count people',
      one: 'You + 1 person',
    );
    return '$_temp0';
  }

  @override
  String get paywallForFamily => 'Family';

  @override
  String get paywallForSolo => 'Just me';

  @override
  String get paywallFounderBadge => 'Launch';

  @override
  String paywallFounderBody(String price) {
    return 'A launch price for those who arrive first at Stway. You pay $price once and keep Peregrino+ forever, with no renewal.';
  }

  @override
  String paywallFounderDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'last day',
    );
    return '$_temp0';
  }

  @override
  String paywallFounderLimitCap(int cap) {
    return 'Only for the first $cap people.';
  }

  @override
  String paywallFounderLimitUntil(String date, int cap) {
    return 'Only until $date or until the $cap spots run out.';
  }

  @override
  String get paywallFounderNote => 'Pay once. Yours forever.';

  @override
  String paywallFounderRemaining(int cap) {
    return 'of $cap spots left';
  }

  @override
  String get paywallFounderTitle => 'Launch lifetime';

  @override
  String get paywallFreeForever =>
      'The whole Bible, chapter by chapter, and the entry trails stay free — one trail at a time. Always.';

  @override
  String get paywallHeadline => 'Keep your pace';

  @override
  String get paywallHeroBody =>
      'Every trail open, at your own pace. And your support keeps Stway free for those who can\'t pay.';

  @override
  String get paywallHeroTitle => 'Walk without limits';

  @override
  String paywallLaunchFreeBody(String date) {
    return 'Everything in Pilgrim+ is open until $date. After that, you decide whether to continue.';
  }

  @override
  String get paywallLaunchFreeTitle => 'Free at launch';

  @override
  String get paywallLifetimeActive => 'Lifetime: it never expires.';

  @override
  String paywallLifetimeNote(String price) {
    return '$price once · lifetime access, no renewal';
  }

  @override
  String get paywallManage => 'Manage subscription';

  @override
  String get paywallManageHint =>
      'Change plan or cancel in the App Store or Google Play.';

  @override
  String get paywallMoreComing => 'And many more perks are on the way.';

  @override
  String get paywallOffersFailed =>
      'We couldn\'t load the plans. Check your connection and try again.';

  @override
  String get paywallOnceShort => 'one-time';

  @override
  String paywallPerPersonShort(String price) {
    return '$price per person';
  }

  @override
  String get paywallPerkBadgeBody =>
      'An exclusive badge on your profile and in the Caravan.';

  @override
  String get paywallPerkBadgeTitle => 'Pilgrim badge on your profile';

  @override
  String get paywallPerkGiftBody =>
      'Every month, give 1 whole Peregrino+ trail to anyone you choose. They pay nothing.';

  @override
  String get paywallPerkGiftTitle => 'A trail to give every month';

  @override
  String get paywallPerkGroupsBody =>
      'As a leader, you take your group through any theme trail or season.';

  @override
  String get paywallPerkGroupsTitle => 'Groups with every trail';

  @override
  String get paywallPerkManyTrailsBody =>
      'Free is one trail at a time. With Pilgrim+, open as many as you like, each at its own pace.';

  @override
  String get paywallPerkManyTrailsTitle => 'Unlimited trails';

  @override
  String get paywallPerkPanoramaBody =>
      'The high points of every book, guided scene by scene. The Bible chapter by chapter stays free.';

  @override
  String get paywallPerkPanoramaTitle => 'Bible Panorama';

  @override
  String get paywallPerkPlansBody =>
      'The Gospels in 30 days, the New Testament in 90, and other paths.';

  @override
  String get paywallPerkPlansTitle => 'Reading plans';

  @override
  String get paywallPerkPostcardsBody =>
      'Share your postcard reveal as a video, ready for status and stories.';

  @override
  String get paywallPerkPostcardsTitle => 'Animated postcard';

  @override
  String get paywallPerkRecognitionBody =>
      'See who recognized your journey and your medals.';

  @override
  String get paywallPerkRecognitionTitle => 'Who recognized your journey';

  @override
  String get paywallPerkReinforceBody =>
      'You see where you stumble. Then a practice round made just for you.';

  @override
  String get paywallPerkReinforceTitle => 'Practice what you miss most';

  @override
  String get paywallPerkSeasonBody =>
      'Advent, Christmas, Easter and the next seasons as they come: one scene a day and a review each week.';

  @override
  String get paywallPerkSeasonTitle => 'Full seasons';

  @override
  String get paywallPerkThemesBody =>
      'Christian Life, Theology, Prayer, Family, Church History and more, whole from the first scene.';

  @override
  String get paywallPerkThemesTitle => 'Every theme trail';

  @override
  String get paywallPerkYearReviewBody =>
      'The year in review is for everyone. With Peregrino+, it becomes a video to share.';

  @override
  String get paywallPerkYearReviewTitle => 'Your year as a video';

  @override
  String get paywallPerksHeader => 'What Peregrino+ includes';

  @override
  String get paywallPitch =>
      'Your support keeps Stway free for those who can\'t pay.\nAnd you also get the benefits below.';

  @override
  String get paywallPlanAnnual => 'Annual';

  @override
  String get paywallPlanCouple => 'Couple';

  @override
  String paywallPlanFamilyOf(int count) {
    return 'Family · $count people';
  }

  @override
  String get paywallPlanFounder => 'Pioneer';

  @override
  String get paywallPlanLifetime => 'Lifetime';

  @override
  String get paywallPlanMonthly => 'Monthly';

  @override
  String paywallPriceAnnual(String price) {
    return '$price per year';
  }

  @override
  String paywallPriceLifetime(String price) {
    return '$price one-time payment';
  }

  @override
  String paywallPriceMonthly(String price) {
    return '$price per month';
  }

  @override
  String paywallPriceMonths(int months, String price) {
    return '$price per $months months';
  }

  @override
  String paywallPricePerMonthShort(String price) {
    return '$price/mo';
  }

  @override
  String paywallPricePerYearShort(String price) {
    return '$price/yr';
  }

  @override
  String paywallPriceWeekly(String price) {
    return '$price per week';
  }

  @override
  String paywallPromoSubscribeNote(String date) {
    return 'You can subscribe right away: the plan starts today, under the store\'s terms, without waiting for $date.';
  }

  @override
  String get paywallPurchaseAlreadyOwned =>
      'This store account already has Pilgrim+. Tap Restore purchase.';

  @override
  String get paywallPurchaseFailed => 'Couldn\'t complete the purchase.';

  @override
  String get paywallPurchaseNoAccess =>
      'The purchase went through, but Pilgrim+ didn\'t reach this account. Tap Restore purchase.';

  @override
  String get paywallPurchasePending =>
      'Payment is processing. Pilgrim+ opens as soon as the store confirms it.';

  @override
  String paywallRenewsOn(String date) {
    return 'Renews on $date.';
  }

  @override
  String get paywallRestore => 'Restore purchase';

  @override
  String get paywallRestoreDone => 'Subscription restored. Welcome back!';

  @override
  String get paywallRestoreFailed => 'Couldn\'t restore the purchase.';

  @override
  String get paywallRestoreNone =>
      'No active subscription on this store account.';

  @override
  String paywallSave(int percent) {
    return 'Save $percent%';
  }

  @override
  String get paywallSeeAllPerks => 'See all perks';

  @override
  String get paywallSeeFewerPerks => 'See less';

  @override
  String paywallStartTrial(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Start $count free days',
      one: 'Start 1 free day',
    );
    return '$_temp0';
  }

  @override
  String get paywallSubscribe => 'Subscribe';

  @override
  String get paywallThanks => 'Thank you for supporting Stway.';

  @override
  String paywallTimelineChargeBody(String price) {
    return 'Billing starts: $price. Cancel before and pay nothing.';
  }

  @override
  String paywallTimelineDay(int day, String date) {
    return 'Day $day · $date';
  }

  @override
  String get paywallTimelineReminderBody =>
      'We remind you the trial is ending.';

  @override
  String paywallTimelineTitle(int days) {
    return 'How the $days-day free trial works';
  }

  @override
  String get paywallTimelineToday => 'Today';

  @override
  String get paywallTimelineTodayBody =>
      'Everything in Pilgrim+ unlocked, nothing to pay.';

  @override
  String get paywallTitheBody =>
      'of Peregrino+ net revenue goes to missions and Bible translation.';

  @override
  String get paywallTitheField =>
      'Your subscription supports the mission field.';

  @override
  String get paywallTitheLink => 'Read the manifesto';

  @override
  String get paywallTitheTitle => 'Stway\'s tithe';

  @override
  String get paywallTitle => 'Pilgrim+';

  @override
  String paywallTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days free',
      one: '1 day free',
    );
    return '$_temp0';
  }

  @override
  String paywallTrialUntil(String date) {
    return 'Free trial until $date. Then it renews automatically.';
  }

  @override
  String get paywallUnavailable =>
      'Subscription isn\'t available in this version yet.';

  @override
  String get paywallWelcomeBody =>
      'Your support keeps Stway free for those who can\'t pay.';

  @override
  String get paywallWelcomeTitle => 'You\'re Pilgrim+!';

  @override
  String get paywallYourPlan => 'Your plan';

  @override
  String get pilgrimAccuracyForming => 'Still growing';

  @override
  String get pilgrimAccuracyGood => 'Good understanding in the scenes';

  @override
  String get pilgrimAccuracySharp => 'A sharp reader of Scripture';

  @override
  String get pilgrimAccuracySteady => 'Walking steadily';

  @override
  String get pilgrimAccuracyTitle => 'Accuracy';

  @override
  String get pilgrimBadge => 'Pilgrim';

  @override
  String pilgrimBooksDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count finished',
      one: '1 finished',
    );
    return '$_temp0';
  }

  @override
  String pilgrimChaptersBooks(int chapters, int books) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters chapters',
      one: '1 chapter',
    );
    String _temp1 = intl.Intl.pluralLogic(
      books,
      locale: localeName,
      other: '$books books',
      one: '1 book',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String pilgrimChaptersWordMedal(int chapters) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters chapters',
      one: '1 chapter',
    );
    return '$_temp0 · Word medal';
  }

  @override
  String get pilgrimCollections => 'Vault';

  @override
  String pilgrimCompletedOn(String date) {
    return 'Completed on $date';
  }

  @override
  String pilgrimCorrectOf(int correct, int total) {
    return '$correct of $total';
  }

  @override
  String get pilgrimCorrectOnJourney => 'questions right on the journey';

  @override
  String pilgrimCorrectRatio(int correct, int total) {
    return '$correct/$total right';
  }

  @override
  String get pilgrimFallbackName => 'Pilgrim';

  @override
  String pilgrimLastSeen(String when) {
    return 'Last seen · $when';
  }

  @override
  String get pilgrimLastStudyDay => 'Last time on the path';

  @override
  String get pilgrimLedOverall => 'Has led the overall ranking';

  @override
  String pilgrimMoreBooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count books',
      one: '+1 book',
    );
    return '$_temp0';
  }

  @override
  String pilgrimMoreTrails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count trails',
      one: '+1 trail',
    );
    return '$_temp0';
  }

  @override
  String get pilgrimNoReadingYet => 'No reading logged yet';

  @override
  String get pilgrimNoTrailYet => 'No trail in progress yet.';

  @override
  String get pilgrimOnTheJourney => 'on the journey';

  @override
  String get pilgrimPrivacyBody =>
      'Tap the eye on each card to choose what the caravan sees.';

  @override
  String get pilgrimPrivacyTitle => 'Profile privacy';

  @override
  String get pilgrimPrivateBody =>
      'Chose not to share details with the caravan.';

  @override
  String get pilgrimPrivateTitle => 'Private profile';

  @override
  String pilgrimRank(int rank) {
    return '#$rank in the ranking';
  }

  @override
  String get pilgrimRankLeader => 'Ranking leader';

  @override
  String get pilgrimRankListed => 'In the ranking';

  @override
  String get pilgrimRankPodium => 'On the podium';

  @override
  String get pilgrimRankRunnerUp => 'Runner-up';

  @override
  String get pilgrimSceneFallback => 'Scene';

  @override
  String pilgrimScenesOf(int done, int total) {
    return '$done of $total scenes';
  }

  @override
  String get pilgrimScriptures => 'Scriptures';

  @override
  String get pilgrimSealsAndTrails => 'Seals and trails';

  @override
  String get pilgrimStatScenes => 'Scenes';

  @override
  String get pilgrimStatSteps => 'Steps';

  @override
  String get pilgrimStreak => 'Streak';

  @override
  String get pilgrimStreakOngoing => 'Ongoing';

  @override
  String get pilgrimTrail => 'Trail';

  @override
  String get pilgrimTrails => 'Trails';

  @override
  String pilgrimTrailsInProgress(int count) {
    return '$count in progress';
  }

  @override
  String get pilgrimYourTrail => 'Your trail';

  @override
  String get pilgrimYourTrails => 'Your trails';

  @override
  String get pioneerBadge => 'Pioneer';

  @override
  String get planAllRead => 'All read';

  @override
  String get planAlreadyRead => 'Already read';

  @override
  String get planAlreadyReadMark => 'Already read, mark the day';

  @override
  String get planAnswerCta => 'Answer';

  @override
  String get planAnswerDelete => 'Delete';

  @override
  String get planAnswerDeleteBody => 'It disappears for the whole group.';

  @override
  String get planAnswerDeleteTitle => 'Delete this answer?';

  @override
  String get planAnswerEmpty =>
      'You started the circle. Now it\'s the group\'s turn.';

  @override
  String get planAnswerError => 'Couldn\'t send. Try again.';

  @override
  String get planAnswerHint =>
      'Press and hold an answer to report or delete it.';

  @override
  String get planAnswerSaved => 'Answer sent.';

  @override
  String get planAnswerSend => 'Send';

  @override
  String get planAnswerSheetHint =>
      'Write a few lines. Only the group sees it.';

  @override
  String planAnswersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people have answered.',
      one: '1 person has answered.',
      zero: 'No one has answered yet.',
    );
    return '$_temp0';
  }

  @override
  String get planAnswersLocked => 'Answer to see what the group wrote.';

  @override
  String get planAnswersLockedPrivate =>
      'Your answer stays between you and the leader.';

  @override
  String get planAnswersNowOpen => 'Whoever answers sees the group\'s answers.';

  @override
  String get planAnswersNowPrivate => 'Now only you see the answers.';

  @override
  String get planAnswersPrivateNote =>
      'In this group, answers stay with the leader.';

  @override
  String planApproxDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$count days',
      one: '~1 day',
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
      other: '~$count months',
      one: '~1 month',
    );
    return '$_temp0';
  }

  @override
  String get planAtYourPace => 'At your pace';

  @override
  String planAutoTitle(String what, int count) {
    return '$what in $count days';
  }

  @override
  String get planBibleFinished => 'You finished the Bible on this plan.';

  @override
  String get planCardDoneToday => 'Today\'s reading done';

  @override
  String get planCardIdle => 'Canonical or chronological, on your time';

  @override
  String planCardToday(int minutes, String order) {
    return '$minutes min today · $order';
  }

  @override
  String planCatchUpHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days to catch up',
      one: '1 day to catch up',
    );
    return '$_temp0';
  }

  @override
  String get planCatchUpTag => 'Catch up';

  @override
  String planChain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day chain',
      one: '1-day chain',
    );
    return '$_temp0';
  }

  @override
  String get planChainBody =>
      'When half the group completes the day on its date, the chain grows.';

  @override
  String get planChainZero => 'Start the chain';

  @override
  String planChaptersReadOnDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters read',
      one: '1 chapter read',
      zero: 'No reading this day',
    );
    return '$_temp0';
  }

  @override
  String planChaptersSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters skipped',
      one: '1 chapter skipped',
    );
    return '$_temp0';
  }

  @override
  String get planCloseReveal => 'Close and reveal';

  @override
  String get planClosing => 'Closing…';

  @override
  String get planClosingBannerTitle => 'The group\'s purpose was closed';

  @override
  String planCoverDay(int n, int total) {
    return 'Day $n of $total';
  }

  @override
  String get planCoverNoneToday => 'No one has gone today yet';

  @override
  String planCoverStarts(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Starts in $days days',
      one: 'Starts tomorrow',
      zero: 'Starts today',
    );
    return '$_temp0';
  }

  @override
  String planCoverToday(int done, int total) {
    return '$done of $total went today';
  }

  @override
  String planCoverTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count walk together',
      one: '1 walks here',
    );
    return '$_temp0';
  }

  @override
  String get planDailyReading => 'Reading per day';

  @override
  String planDateRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0 · $from to $to';
  }

  @override
  String get planDayAhead => 'Coming up';

  @override
  String planDayDate(int n, String date) {
    return 'Day $n · $date';
  }

  @override
  String planDayDone(int n) {
    return 'Day $n done';
  }

  @override
  String planDayDoneToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Today\'s reading done · $count chapters',
      one: 'Today\'s reading done · 1 chapter',
    );
    return '$_temp0';
  }

  @override
  String get planDayEditNote => 'Note from the leader (optional)';

  @override
  String get planDayEditQuestion => 'Question';

  @override
  String get planDayEmpty => 'No scene or chapter this day';

  @override
  String planDayNoteLine(String text) {
    return 'Note: $text';
  }

  @override
  String planDayNumber(int day) {
    return 'Day $day';
  }

  @override
  String planDayQuestionLine(String text) {
    return 'Question: $text';
  }

  @override
  String get planDaysRead => 'Days read';

  @override
  String get planDeadlineBody =>
      'We split what\'s left into equal daily portions until the deadline — in Bible order or in the order events happened. Chapters you\'ve already read are skipped.';

  @override
  String planDeadlineMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get planDeadlineQuestion =>
      'How long do you want to take to read the Bible?';

  @override
  String planDeadlineYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String planDeadlineYearsMonths(String years, String months) {
    return '$years and $months';
  }

  @override
  String get planDecreaseTime => 'Less time';

  @override
  String get planDone => 'Done';

  @override
  String planEditorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days with something to do',
      one: '1 day with something to do',
      zero: 'No days in this period',
    );
    return '$_temp0';
  }

  @override
  String get planEditorDayOpen => 'Already open';

  @override
  String planEditorDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get planEditorDuration => 'Length';

  @override
  String get planEditorDurationBody =>
      'How many weeks the group walks together. You pick the start day; the end closes the last week.';

  @override
  String planEditorDurationSeason(String name) {
    return 'Follows the dates of $name: one plan day for each day of the season.';
  }

  @override
  String planEditorDurationTrail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes',
      one: '1 scene',
    );
    return '$_temp0 from the $name trail, one a day. Rest days don\'t count.';
  }

  @override
  String get planEditorEnd => 'Ends';

  @override
  String get planEditorHideDays => 'Hide the days';

  @override
  String get planEditorHowLong => 'For how long';

  @override
  String planEditorNameDefault(int count) {
    return '$count-day purpose';
  }

  @override
  String get planEditorNeedContent =>
      'Pick the trail scene or the Bible chapter to start.';

  @override
  String get planEditorQuestion => 'Question of the day';

  @override
  String planEditorReadingEnds(int n) {
    return 'The book ends on day $n; after that, no chapter.';
  }

  @override
  String planEditorReadingPreview(String first, String last) {
    return 'Day 1: $first · last day: $last';
  }

  @override
  String get planEditorRename => 'Edit the name';

  @override
  String get planEditorRestHint =>
      'Tap a day to make it a rest day: nothing opens on it.';

  @override
  String get planEditorRestShort => 'Weekdays with purpose';

  @override
  String get planEditorSave => 'Save';

  @override
  String get planEditorSaveError => 'Couldn\'t save the purpose.';

  @override
  String get planEditorSaveNew => 'Start the purpose';

  @override
  String get planEditorSaved => 'Purpose saved. The group can see it.';

  @override
  String planEditorScenesAll(int count) {
    return 'All ($count)';
  }

  @override
  String planEditorShowDays(int count) {
    return 'See each day\'s question ($count)';
  }

  @override
  String get planEditorStart => 'Starts';

  @override
  String get planEditorTitleEdit => 'Edit purpose';

  @override
  String get planEditorTitleNew => 'New purpose';

  @override
  String planEditorWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String get planEditorWhatDaily => 'What the group does each day';

  @override
  String get planEmptyCta => 'Create the purpose';

  @override
  String get planEmptyLabel => 'Group purpose';

  @override
  String get planEmptyLeaderBody =>
      'Pick the trail, the book and the dates. Every day the group gets a scene, a chapter and a question.';

  @override
  String get planEmptyLeaderTitle => 'What will the group\'s purpose be?';

  @override
  String planEmptyMemberBody(String leader) {
    return '$leader picks the trail, the book and the dates. Then each day shows up here.';
  }

  @override
  String get planEmptyMemberTitle => 'The purpose hasn\'t started yet';

  @override
  String get planEndBody =>
      'The remaining days are removed and the purpose ends today. What the group already did still counts.';

  @override
  String get planEndConfirm => 'End';

  @override
  String get planEndConfirmAction => 'End';

  @override
  String get planEndConfirmBody =>
      'Your plan progress will be reset. Chapters already marked as read in the Bible stay marked.';

  @override
  String get planEndConfirmTitle => 'End plan?';

  @override
  String get planEndCta => 'End plan';

  @override
  String get planEndTitle => 'End the purpose?';

  @override
  String get planEstimate => 'Estimate';

  @override
  String get planFinished => 'Plan complete';

  @override
  String planFirstDay(String items) {
    return 'On day 1: $items';
  }

  @override
  String get planGoScene => 'Open the scene';

  @override
  String get planHearthEnds => 'Ends in';

  @override
  String planHearthEndsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ends in $days days',
      one: 'Ends tomorrow',
      zero: 'Ends today',
    );
    return '$_temp0';
  }

  @override
  String get planHearthLabel => 'Who walks together';

  @override
  String get planHearthStarts => 'Starts in';

  @override
  String get planIncreaseTime => 'More time';

  @override
  String get planInviteBody =>
      'You choose when it starts and ends. Every day the group gets something to do together: a chapter, a scene and a question.';

  @override
  String get planInviteTitle => 'Create a purpose';

  @override
  String get planItemManual => 'Mark the day as done';

  @override
  String get planItemManualBody =>
      'Today it\'s just you and God. Mark it when you\'re done.';

  @override
  String get planItemQuestion => 'Question of the day';

  @override
  String planItemRead(String ref) {
    return 'Read $ref';
  }

  @override
  String planItemScene(String title) {
    return 'Scene: $title';
  }

  @override
  String get planJoin => 'I\'m in';

  @override
  String get planJoined => 'You\'re in';

  @override
  String planJoinedCount(int count, int total) {
    return '$count of $total are in';
  }

  @override
  String planJoinedToast(String when) {
    return 'You\'re in. Day 1 opens $when.';
  }

  @override
  String planLabelDay(int n, int total) {
    return 'Purpose · Day $n of $total';
  }

  @override
  String get planLabelEnded => 'Purpose finished';

  @override
  String planLabelStartsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Purpose · starts in $days days',
      one: 'Purpose · starts tomorrow',
      zero: 'Purpose · starts today',
    );
    return '$_temp0';
  }

  @override
  String get planLastDayDone => 'That was the last day of the purpose.';

  @override
  String get planLockedGuidedBody =>
      'Your 3 free days on this plan are over. It continues with Pilgrim+; the whole Bible stays free.';

  @override
  String get planMarkDayRead => 'Mark today\'s reading';

  @override
  String get planMenuAnswersOpen => 'Open answers to the group';

  @override
  String get planMenuAnswersPrivate => 'Close answers (only the leader sees)';

  @override
  String get planMenuCreate => 'Create purpose';

  @override
  String get planMenuEdit => 'Edit purpose';

  @override
  String get planMenuEnd => 'End the purpose';

  @override
  String planMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get planModeDaily => 'Time per day';

  @override
  String get planModeDeadline => 'Deadline';

  @override
  String planNextOpens(int n, String when) {
    return 'Day $n opens $when.';
  }

  @override
  String get planNextReading => 'Next reading';

  @override
  String planNotStartedBody(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'It starts in $days days, $date.',
      one: 'It starts tomorrow, $date.',
    );
    return '$_temp0 On the first day, the group\'s scene and chapter show up here.';
  }

  @override
  String get planNotStartedTitle => 'The plan hasn\'t started yet';

  @override
  String get planOrderAlphabetical => 'Alphabetical order';

  @override
  String get planOrderAlphabeticalShort => 'Alphabetical';

  @override
  String get planOrderCanonical => 'Bible order';

  @override
  String get planOrderCanonicalShort => 'Canonical';

  @override
  String get planOrderChronological => 'Chronological order';

  @override
  String get planOrderChronologicalShort => 'Chronological';

  @override
  String get planPendingChapters => 'Chapters left';

  @override
  String planPerDay(int count) {
    return '$count a day';
  }

  @override
  String get planPickReadingChapter => 'Chapter';

  @override
  String get planPickReadingSave => 'Start here';

  @override
  String get planPickReadingSubtitle => 'The group reads in order from here.';

  @override
  String get planPickReadingTitle => 'Starting book and chapter';

  @override
  String get planPickSceneTitle => 'Starting scene';

  @override
  String planPortionMeta(int minutes, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$minutes min · $count chapters',
      one: '~$minutes min · 1 chapter',
    );
    return '$_temp0';
  }

  @override
  String planProgressBible(int percent) {
    return '$percent% of the Bible read';
  }

  @override
  String planProgressGuided(int percent) {
    return '$percent% of the plan';
  }

  @override
  String planPulseDone(int done, int total, int n) {
    return '$done of $total have completed day $n';
  }

  @override
  String planPulseNone(int n) {
    return 'No one has completed day $n yet. Be the first.';
  }

  @override
  String get planPulseTitle => 'Today in the group';

  @override
  String planQ1(String ref) {
    return 'What does $ref show about who God is?';
  }

  @override
  String planQ10(String ref) {
    return 'What promise or warning shows up in $ref?';
  }

  @override
  String planQ2(String ref) {
    return 'Which line from $ref stayed with you today?';
  }

  @override
  String planQ3(String ref) {
    return 'What does $ref ask of you this week?';
  }

  @override
  String planQ4(String ref) {
    return 'Where do you see yourself in $ref?';
  }

  @override
  String planQ5(String ref) {
    return 'What surprised you in $ref?';
  }

  @override
  String planQ6(String ref) {
    return 'What does $ref make you thankful for?';
  }

  @override
  String planQ7(String ref) {
    return 'What question would you bring to the group about $ref?';
  }

  @override
  String planQ8(String ref) {
    return 'How does $ref point to Jesus?';
  }

  @override
  String planQ9(String ref) {
    return 'What do you want to ask God after reading $ref?';
  }

  @override
  String planQuestionDayTitle(int n) {
    return 'Question for day $n';
  }

  @override
  String get planQuestionTodayTitle => 'Today\'s question';

  @override
  String planReadChapter(String chapter) {
    return 'Read $chapter';
  }

  @override
  String planReadingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days of reading',
      one: '1 day of reading',
    );
    return '$_temp0';
  }

  @override
  String get planRemaining => 'Remaining';

  @override
  String get planReminderBody =>
      'One nudge a day, at the time you choose, until today\'s reading.';

  @override
  String get planReminderHeader => 'Daily reminder';

  @override
  String planReminderHour(String hour) {
    return '$hour:00';
  }

  @override
  String get planReminderOff => 'Off';

  @override
  String get planRestToday => 'Today is a rest day';

  @override
  String get planReveal => 'See the reveal';

  @override
  String get planRevealConstantBody => 'Completed the most days on their date.';

  @override
  String planRevealEyebrow(String room) {
    return 'Purpose · $room';
  }

  @override
  String get planRevealFaithfulBody =>
      'They completed every day. Each one earns the seal.';

  @override
  String planRevealFaithfulCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people completed every day of the purpose.',
      one: '1 person completed every day of the purpose.',
    );
    return '$_temp0';
  }

  @override
  String get planRevealFaithfulNone =>
      'This time no one completed every day. The next purpose is a new chance.';

  @override
  String get planRevealFaithfulTitle => 'Steady in the purpose';

  @override
  String planRevealGroupLine(int pct) {
    return 'The group completed $pct% of the purpose\'s days.';
  }

  @override
  String get planRevealGroupPct =>
      'of the purpose\'s days, the group completed together';

  @override
  String get planRevealYourSeal =>
      'You earned the Steady seal. It sits next to your name in the group.';

  @override
  String planSeatAnswerDay(int n) {
    return 'Day $n';
  }

  @override
  String planSeatAnswersHidden(String name) {
    return 'Answer the same days to see what $name wrote.';
  }

  @override
  String get planSeatAnswersLabel => 'Answers';

  @override
  String get planSeatDays => 'Plan days';

  @override
  String get planSeatIn => 'In';

  @override
  String get planSeatLabel => 'Plan';

  @override
  String get planSeatNotIn => 'Not yet';

  @override
  String get planSectionDeadline => 'Finish in';

  @override
  String get planSectionOrder => 'Order';

  @override
  String get planSectionTime => 'Time available';

  @override
  String get planSetupBody =>
      'We build a daily portion that fits that time — in Bible order or in the order events happened. Chapters you\'ve already read are skipped.';

  @override
  String get planSetupQuestion => 'How much time do you have each day?';

  @override
  String planSkippedChaptersToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skipped $count chapters you already read',
      one: 'Skipped 1 chapter you already read',
    );
    return '$_temp0';
  }

  @override
  String planSourceChangedFollows(String name, int now) {
    return '$name: $now days. The length and questions follow the new choice.';
  }

  @override
  String planSourceChangedLonger(String name, int now, int before) {
    return '$name is longer than the previous choice: $now days instead of $before. The length and questions follow the new choice.';
  }

  @override
  String planSourceChangedSame(String name, int now) {
    return '$name has the same length as the previous choice: $now days. The questions follow the new choice.';
  }

  @override
  String planSourceChangedShorter(String name, int now, int before) {
    return '$name is shorter than the previous choice: $now days instead of $before. The length and questions follow the new choice.';
  }

  @override
  String get planSourceFromTomorrow =>
      'The plan has started: the change applies from tomorrow.';

  @override
  String get planSourcePick => 'Choose';

  @override
  String get planSourceQuestionBody =>
      'Each day the group answers one question, taken from the day\'s scene or, with no scene, from the chapter. Choose to see each day and change any.';

  @override
  String get planSourceQuestionNone =>
      'Pick the scene or the chapter: the question comes from them.';

  @override
  String get planSourceQuestionOff =>
      'Off: the group does the scene and reads the chapter, with no question to answer.';

  @override
  String get planSourceReading => 'Bible chapter';

  @override
  String get planSourceReadingEmpty =>
      'The group has no reading yet. Pick a book and a starting chapter.';

  @override
  String planSourceReadingFrom(String book, int from) {
    return '$book, from chapter $from';
  }

  @override
  String get planSourceReadingScenes =>
      'Follows the scenes: each day brings the chapter of that day\'s scene passage.';

  @override
  String get planSourceRemove => 'Remove';

  @override
  String planSourceRestart(String date) {
    return 'The plan starts over on day 1, on $date. Whoever joined stays in.';
  }

  @override
  String get planSourceScene => 'Trail scene';

  @override
  String planSourceSceneCount(int scenes, int days) {
    return 'One scene a day: $scenes of $days days have a scene.';
  }

  @override
  String get planSourceSceneEmpty =>
      'The group has no scene set yet. Pick the trail scene to start from.';

  @override
  String planSourceSceneFrom(String trail, String title) {
    return '$trail · from “$title”';
  }

  @override
  String planSourceSeason(String name) {
    return '$name · each day brings the season\'s scene for that date.';
  }

  @override
  String get planStartAnother => 'Start another purpose';

  @override
  String planStartCta(String duration) {
    return 'Start plan · $duration/day';
  }

  @override
  String get planStepRead => 'Reading';

  @override
  String get planStepScene => 'Scene';

  @override
  String planStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
      zero: 'Start your streak today',
    );
    return '$_temp0';
  }

  @override
  String get planSuggestGeneral => 'General';

  @override
  String get planSuggestLife => 'For life';

  @override
  String get planSuggestText => 'About the text';

  @override
  String get planSuggestTitle => 'Suggestions';

  @override
  String get planSwitchBody =>
      'Your current plan will end. Chapters you\'ve read stay marked in the Bible.';

  @override
  String get planSwitchTitle => 'Switch plans?';

  @override
  String get planThisWeek => 'This week';

  @override
  String get planTimePerDay => 'Time per day';

  @override
  String get planTitle => 'Reading plan';

  @override
  String get planTodayDoneBody =>
      'Today\'s portion is done. Come back tomorrow — or keep exploring the Bible freely.';

  @override
  String get planTomorrow => 'tomorrow';

  @override
  String get planWaitReveal => 'Your leader will reveal how the group did.';

  @override
  String planYouDid(int done, int total) {
    return 'You completed $done of $total days';
  }

  @override
  String get planYourTurn => 'Your turn';

  @override
  String get planYourTurnHint => 'Tap and write yours.';

  @override
  String get plansChooseNext => 'Choose the next plan';

  @override
  String get plansContinueWithPlus => 'Continue with Pilgrim+';

  @override
  String plansDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String plansFinishDaily(String date) {
    return 'Reading daily, you finish on $date';
  }

  @override
  String plansFinishPace(String date, int days) {
    return 'At your pace (${days}x a week), you finish around $date';
  }

  @override
  String plansFreeDaysShort(int days) {
    return '$days free days';
  }

  @override
  String get plansGuidedFreeShort => 'Guided: 3 free days, then Pilgrim+';

  @override
  String get plansIntroBody =>
      'Pick your reason below. The plan comes ready: a little each day, start to finish.';

  @override
  String plansIntroDays(int min, int max) {
    return '$min to $max days';
  }

  @override
  String get plansIntroTitle => 'Why do you want to read?';

  @override
  String get plansInviteCta => 'Invite to this plan';

  @override
  String get plansInviteSubject => 'Read with me?';

  @override
  String plansInviteText(String plan, String link) {
    return 'I started “$plan” on Stway, a little each day. Read with me? Each on our own phone, and we can talk about what we read: $link';
  }

  @override
  String get plansMapCaption =>
      'Every chapter read in the app, in a plan or not';

  @override
  String plansMapCount(int read, int total) {
    return '$read of $total chapters read';
  }

  @override
  String get plansMapEmpty => 'Read a chapter and it lights up here.';

  @override
  String get plansMapTitle => 'Your Bible';

  @override
  String plansMotiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans',
      one: '1 plan',
    );
    return '$_temp0';
  }

  @override
  String plansMotivePlansLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans for this',
      one: '1 plan for this',
    );
    return '$_temp0';
  }

  @override
  String plansNextMilestone(int left, String book) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left chapters left to finish $book',
      one: '1 chapter left to finish $book',
    );
    return '$_temp0';
  }

  @override
  String get plansOpenPlan => 'Open the plan';

  @override
  String get plansOtherWhyTitle => 'Read for another why';

  @override
  String plansPercentDone(int percent) {
    return '$percent% done';
  }

  @override
  String get plansPreviewFirstDays => 'First days';

  @override
  String get plansPreviewLengthTitle => 'Length';

  @override
  String plansPreviewReplaces(String plan) {
    return 'Starting this plan ends “$plan”. What you already read still counts.';
  }

  @override
  String plansPreviewRhythm(int goal) {
    return 'Reading $goal days a week is already a good pace. No falling behind: the day only moves when you read.';
  }

  @override
  String plansPreviewRhythmDetail(int goal) {
    return '$goal days a week';
  }

  @override
  String get plansPreviewRhythmTitle => 'Your pace';

  @override
  String plansRangeShort(int min, int max) {
    return '$min to $max';
  }

  @override
  String get plansResumeCta => 'Resume plan';

  @override
  String get plansShareAchievement => 'Share';

  @override
  String plansShareCardBibleTitle(int percent) {
    return '$percent% of the Bible read';
  }

  @override
  String get plansShareCardEyebrowBible => 'My Bible';

  @override
  String get plansShareCardEyebrowPlan => 'My reading plan';

  @override
  String plansShareCardMapLine(int read, int total) {
    return '$read of $total chapters';
  }

  @override
  String plansShareCardWhy(String why) {
    return 'Why: $why';
  }

  @override
  String get plansShareCta => 'Share my progress';

  @override
  String plansShareTextBible(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I\'ve read $count chapters of the Bible on Stway.',
      one: 'I\'ve read 1 chapter of the Bible on Stway.',
    );
    return '$_temp0';
  }

  @override
  String plansShareTextPlan(String plan) {
    return 'I\'m reading “$plan” on Stway.';
  }

  @override
  String get plansStartCta => 'Start plan';

  @override
  String get plansStatusActive => 'In progress';

  @override
  String get plansStatusDone => 'Finished';

  @override
  String plansStatusResume(int day) {
    return 'Resume on day $day';
  }

  @override
  String get plansTileEndTitle => 'With an end';

  @override
  String get plansTileFreeBadge => 'Free';

  @override
  String plansTileFreeDetail(int days) {
    return '$days free days on each guided plan';
  }

  @override
  String get plansTileFreeTitle => 'To try';

  @override
  String plansTileMinutesDetail(int min, int max) {
    return '$min to $max min of reading';
  }

  @override
  String get plansTileMinutesTitle => 'Per day';

  @override
  String get plansTilePlusBadge => 'Pilgrim+';

  @override
  String get plansTileWhyDetail => 'On top of each day\'s reading';

  @override
  String get plansTileWhyTitle => 'Your why';

  @override
  String get plansTogetherBody =>
      'People who read with someone come back more. Invite someone to the same plan: each on their own phone, and you talk about what you read.';

  @override
  String get plansTogetherBodyNoPlan =>
      'Show how much of the Bible you have read and invite someone to read too.';

  @override
  String get plansTogetherTitle => 'Read together';

  @override
  String get plansWholeBibleMeta => 'You choose the minutes per day';

  @override
  String get plansWholeBibleSubtitle =>
      'Canonical or chronological, in the time you have';

  @override
  String get plansWholeBibleTitle => 'Whole Bible';

  @override
  String get plansWhyAskBody => 'A why helps you come back on hard days.';

  @override
  String get plansWhyAskTitle => 'Why do you want to read?';

  @override
  String get plansWhyEyebrow => 'Your why';

  @override
  String get plansWhyOwnHint => 'E.g. I want to read with my daughter';

  @override
  String get plansWhyOwnLabel => 'In your own words (optional)';

  @override
  String get plansWhySave => 'Save';

  @override
  String get plansWhySheetBody =>
      'It stays at the top of your plan, every day.';

  @override
  String get plansWhySheetTitle => 'Your why';

  @override
  String get plusBillingHomeAction => 'See my plan';

  @override
  String get plusBillingHomeBody =>
      'The store couldn\'t charge you. Update your payment so you don\'t lose access when the plan ends.';

  @override
  String get plusBillingHomeTitle => 'Payment problem with Pilgrim+';

  @override
  String get plusCodeAlready =>
      'You already redeemed a code from this giveaway.';

  @override
  String get plusCodeCancelled => 'This code is no longer valid.';

  @override
  String get plusCodeCta => 'Use code';

  @override
  String get plusCodeDoneBody =>
      'It\'s a gift: no card needed, and it won\'t renew on its own.';

  @override
  String get plusCodeDoneTitle => 'Peregrino+ unlocked';

  @override
  String plusCodeDoneTitleUntil(String date) {
    return 'Peregrino+ unlocked until $date';
  }

  @override
  String get plusCodeExpired => 'This code has expired.';

  @override
  String plusCodeExpiredOn(String date) {
    return 'This code expired on $date.';
  }

  @override
  String get plusCodeFailed =>
      'Couldn\'t unlock it right now. Try again with the same code.';

  @override
  String get plusCodeHasPlus =>
      'You already have Peregrino+. The code still works for someone else.';

  @override
  String get plusCodeInvalid => 'Code not found. Check the letters.';

  @override
  String get plusCodeNeedsAccount => 'Sign in to use the code.';

  @override
  String get plusCodeProfileCaption => 'Trail pass or Peregrino+';

  @override
  String get plusCodeSheetSubtitle =>
      'Paste the message you received or type the code.';

  @override
  String get plusCodeTooMany =>
      'Too many attempts. Wait an hour and try again.';

  @override
  String get plusCodeUsed => 'This code has already been used.';

  @override
  String get plusEndedHomeBody =>
      'Your reviews, guided plans, the Panorama and season trails are waiting. The whole Bible, chapter by chapter, stays free, as always.';

  @override
  String get plusEndedHomeTitle => 'Your Pilgrim+ has ended';

  @override
  String get plusGraceHomeBody =>
      'You still have a few days of access while the store confirms. Open to check your plan.';

  @override
  String get plusGraceHomeTitle => 'Your Pilgrim+ just ended';

  @override
  String get plusLockedSheetBody =>
      'This trail is part of Pilgrim+. The whole Bible, chapter by chapter, and the entry trails stay free — one trail at a time.';

  @override
  String get plusLockedSheetCta => 'See Pilgrim+';

  @override
  String get plusNoticeContinue => 'Continue with Pilgrim+';

  @override
  String plusNoticeEndedBody(String date) {
    return 'Launch ended on $date. Thank you for walking with us from the start.';
  }

  @override
  String get plusNoticeEndedTitle => 'Free Pilgrim+ has ended';

  @override
  String plusNoticeEndingBody(String date) {
    return 'It lasts until $date. After that, you choose whether to continue.';
  }

  @override
  String get plusNoticeEndingTitle => 'Your free Pilgrim+ is ending';

  @override
  String get plusNoticeFreeBible => 'The Bible, book by book';

  @override
  String get plusNoticeFreeHeader => 'Still free, always';

  @override
  String get plusNoticeFreeLearning =>
      'Weekly review, explained mistakes and how your reading grows';

  @override
  String get plusNoticeFreeScenes =>
      'One trail at a time, in all 3 modes — plus the entry trails';

  @override
  String get plusNoticeFreeSocial => 'Caravan and study partner';

  @override
  String get plusNoticeFreeSocialCaravan => 'Caravan';

  @override
  String get plusNoticeFreeStreak => 'Your daily streak and reminders';

  @override
  String get plusNoticeLockedHeader => 'Only with Pilgrim+';

  @override
  String plusNoticeLockedHeaderSoon(String date) {
    return 'From $date, only with Pilgrim+';
  }

  @override
  String plusOfferDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String plusOfferFromPrice(String price) {
    return 'Then from $price/month. Cancel anytime.';
  }

  @override
  String get plusOfferScenesBody =>
      'You\'re building a habit. Pilgrim+ helps you keep going and keeps Stway free for those who can\'t pay.';

  @override
  String plusOfferScenesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes completed',
      one: '1 scene completed',
    );
    return '$_temp0';
  }

  @override
  String plusOfferTryFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Try $count days free',
      one: 'Try 1 day free',
    );
    return '$_temp0';
  }

  @override
  String get plusOfferWinbackBody =>
      'Your Pilgrim+ ended, but your reviews, plans and season trails are still here. Coming back is one tap — and keeps Stway free for those who can\'t pay.';

  @override
  String get plusOfferWinbackTitle => 'Your Pilgrim+ misses you';

  @override
  String get plusPerksHeader => 'With Pilgrim+';

  @override
  String plusPerksMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'And $count more benefits',
      one: 'And 1 more benefit',
    );
    return '$_temp0';
  }

  @override
  String get portraitAvatar => 'Avatar';

  @override
  String get portraitAvatarHint => 'An illustrated pilgrim';

  @override
  String get portraitEyebrow => 'Portrait';

  @override
  String get portraitLetter => 'Letter';

  @override
  String get portraitLetterHint => 'Your name\'s initials';

  @override
  String get portraitNoPhoto => 'No photo on this account';

  @override
  String get portraitPhoto => 'Photo';

  @override
  String get portraitPhotoHint => 'Your account photo';

  @override
  String get portraitTitle => 'How you appear on your profile';

  @override
  String get postcardEyebrow => 'New postcard';

  @override
  String get postcardRedo => 'Replay the scene';

  @override
  String get postcardReveal => 'Reveal the postcard';

  @override
  String get postcardSavedNew => 'New postcard saved';

  @override
  String postcardShareChip(int index, int total, String trail) {
    return 'Postcard $index of $total · $trail';
  }

  @override
  String postcardShareFrom(String name) {
    return 'From: $name';
  }

  @override
  String get postcardShareImage => 'Image';

  @override
  String get postcardShareRendering => 'Preparing the video…';

  @override
  String get postcardShareSheetTitle => 'How do you want to send it?';

  @override
  String get postcardShareTagline => 'A postcard from my walk';

  @override
  String postcardShareText(String insight, String ref) {
    return '$insight\n$ref\n\nA postcard from my walk on Stway.';
  }

  @override
  String get postcardShareTo => 'To: you';

  @override
  String get postcardShareVideo => 'Animated postcard';

  @override
  String get postcardShareVideoFailed =>
      'Couldn\'t make the video. Sent the image instead.';

  @override
  String get postcardShareVideoPlus => 'Peregrino+';

  @override
  String get postcardTapHint => 'Tap the postcard to reveal it';

  @override
  String get postcardYouWereHere => 'You were here';

  @override
  String postcardsCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String get postcardsEmptyBody => 'Finish a scene to reveal your first one.';

  @override
  String get postcardsEmptyTitle => 'Your postcards live here';

  @override
  String get postcardsTitle => 'Postcards';

  @override
  String get practiceEmptyBody =>
      'Keep going with the scenes. When you miss one, the question comes back here.';

  @override
  String get practiceEmptyTitle => 'No saved mistakes yet';

  @override
  String get practiceIntro =>
      'Go back to the questions you missed. Each right answer clears it from the queue.';

  @override
  String get practiceSubtitle => 'Reinforce the passages';

  @override
  String get practiceTitle => 'Review mistakes';

  @override
  String get profileAccuracyBody =>
      'Answers right on the first try, by mode and gesture.';

  @override
  String get profileAccuracyEmpty =>
      'Answer a few scenes to see your accuracy by mode and gesture here.';

  @override
  String profileAccuracyFewGestures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'With $count answers in at least two gestures, your strong point and what to strengthen show up.',
      one:
          'With 1 answer in at least two gestures, your strong point and what to strengthen show up.',
    );
    return '$_temp0';
  }

  @override
  String profileAccuracyLine(int percent, int correct, int total) {
    return '$percent% · $correct of $total';
  }

  @override
  String get profileAccuracyNoAnswers => 'No answers yet';

  @override
  String get profileAccuracyStrongest => 'Strong point';

  @override
  String get profileAccuracyToStrengthen => 'To strengthen';

  @override
  String profileBestStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Best streak: $count days',
      one: 'Best streak: 1 day',
    );
    return '$_temp0';
  }

  @override
  String profileBooksFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'books finished',
      one: 'book finished',
    );
    return '$_temp0';
  }

  @override
  String get profileCoverBody =>
      'Pick the painting of a scene you\'ve done. Anyone who opens your profile sees this cover.';

  @override
  String get profileCoverChange => 'Change cover';

  @override
  String get profileCoverEmpty =>
      'Finish your first scene to earn a cover painting.';

  @override
  String get profileCoverLatest => 'Most recent';

  @override
  String get profileCoverTitle => 'Profile cover';

  @override
  String profileDaysOnTop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days on top',
      one: '1 day on top',
    );
    return '$_temp0';
  }

  @override
  String get profileDaysPerWeek => 'days per week';

  @override
  String get profileGroupSealsBody =>
      'Earned at your group\'s week close, in weeks you did everything the leader set.';

  @override
  String profileGrowthSteady(String mode, int pct) {
    return 'Your reading is steady: $pct% right in $mode.';
  }

  @override
  String profileGrowthUp(String mode, int from, int to) {
    return 'Your reading grew: in $mode you got $from% right, now $to%.';
  }

  @override
  String get profileGrowthWaiting =>
      'Keep walking: in a few weeks you\'ll see here how your reading has grown.';

  @override
  String get profileInTheWord => 'In the Word';

  @override
  String get profileInTheWordWhisper =>
      'Verses you save, annotate and the ones you\'ve sent.';

  @override
  String get profileLampHelp =>
      'Each lamp is a week: the oil rises with every day walked and the flame grows.';

  @override
  String get profileLastThreeMonths => 'Last 3 months';

  @override
  String profileMonthRank(int rank) {
    return '#$rank in this month\'s ranking';
  }

  @override
  String profileMonthWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days this month',
      one: '1 day this month',
      zero: 'No days this month',
    );
    return '$_temp0';
  }

  @override
  String profileNearAlbum(String trail) {
    return '$trail album';
  }

  @override
  String profileNearAlbumLine(int done, int total, int left) {
    return '$done of $total postcards · $left to go';
  }

  @override
  String profileNearSeal(String name) {
    return '$name seal';
  }

  @override
  String profileNearSealLine(String trail) {
    return 'In the next scene of $trail';
  }

  @override
  String get profileNearTitle => 'Almost there';

  @override
  String get profileNotes => 'Notes';

  @override
  String get profileNotesAll => 'All';

  @override
  String get profileNumbersPrivacyLabel =>
      'Your scoreboard (rank, days on top and accuracy)';

  @override
  String profileOfSevenDays(int count) {
    return '$count of 7 days';
  }

  @override
  String get profileOpenBible => 'Open the Bible';

  @override
  String profileOpenRef(String ref) {
    return 'Open $ref';
  }

  @override
  String get profilePlusGestureNudge =>
      'Strengths, what to reinforce and tailored practice are in Peregrino+.';

  @override
  String get profilePlusGestureNudgeCta => 'Learn more';

  @override
  String profilePrivacyHiddenSemantics(String label) {
    return '$label hidden from the caravan';
  }

  @override
  String profilePrivacyHiddenToast(String label) {
    return '$label stays with you only.';
  }

  @override
  String profilePrivacyShownSemantics(String label) {
    return '$label visible to the caravan';
  }

  @override
  String profilePrivacyShownToast(String label) {
    return '$label shows on your caravan profile.';
  }

  @override
  String get profileSavedVerses => 'Saved';

  @override
  String get profileSavedVersesEmpty =>
      'While reading, tap a verse and choose Save to come back to it later.';

  @override
  String get profileSectionAccuracy => 'Accuracy';

  @override
  String get profileSectionAccuracyHint => 'Share of right answers in scenes';

  @override
  String get profileSectionBibleHint => 'Books and chapters read';

  @override
  String get profileSectionDaysOnTop => 'Days on top';

  @override
  String get profileSectionDaysOnTopHint =>
      'How many days you were #1 in the overall ranking';

  @override
  String get profileSectionGroupSeals => 'Group seals';

  @override
  String get profileSectionGroupSealsHint =>
      '\"Steady this week\" seals from groups';

  @override
  String get profileSectionLastScene => 'Last scene';

  @override
  String get profileSectionLastSceneHint => 'Name of the last scene completed';

  @override
  String get profileSectionMedals => 'Medals';

  @override
  String get profileSectionMedalsHint => 'Journey medals';

  @override
  String get profileSectionPresence => 'Presence';

  @override
  String get profileSectionPresenceHint =>
      'Week, streak and milestones, from Seed to Fruit';

  @override
  String get profileSectionRanking => 'Ranking and steps';

  @override
  String get profileSectionRankingHint => 'Position and total steps';

  @override
  String get profileSectionStudyHint => 'Accuracy by depth, weeks and gestures';

  @override
  String get profileSectionTrailsHint => 'Trail progress and seals earned';

  @override
  String get profileSectionWordHint =>
      'How many favorites and notes (the text stays with you)';

  @override
  String get profileSharedVerses => 'Sent';

  @override
  String get profileSharedVersesEmpty =>
      'Verses you share show up here — just the reference.';

  @override
  String profileSince(String month, int year) {
    return 'Pilgrim since $month $year';
  }

  @override
  String get profileStatStreak => 'Day streak';

  @override
  String profileStreakGoalDone(int goal) {
    return '$goal-day commitment met. Keep going.';
  }

  @override
  String profileStreakOf(int streak, int goal) {
    return 'Streak of $streak of $goal days';
  }

  @override
  String profileStreakOfGoal(int goal) {
    return 'of $goal';
  }

  @override
  String profileStreakRemaining(int left, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left days left to keep your $goal-day commitment.',
      one: '1 day left to keep your $goal-day commitment.',
    );
    return '$_temp0';
  }

  @override
  String get profileStreakStart => 'One scene today lights the first day.';

  @override
  String profileStudyErrors(int count) {
    return 'See mistakes ($count)';
  }

  @override
  String get profileStudyErrorsNone => 'Explained mistakes';

  @override
  String get profileStudyTitle => 'My path';

  @override
  String get profileThisWeek => 'This week';

  @override
  String profileThisWeekSemantics(int count) {
    return 'This week: $count of 7 days walked';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileTitlesHeading => 'Caravan titles';

  @override
  String get profileTodayLower => 'today';

  @override
  String get profileWeekHistory => 'Week history';

  @override
  String profileWeeksWalkedSemantics(int walked, int weeks) {
    return '$walked days walked in the last $weeks weeks';
  }

  @override
  String profileWordFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorites',
      one: '1 favorite',
    );
    return '$_temp0';
  }

  @override
  String profileWordNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return '$_temp0';
  }

  @override
  String profileWordShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shared',
      one: '1 shared',
    );
    return '$_temp0';
  }

  @override
  String get profileYourJourney => 'Your journey';

  @override
  String get promiseTrail01Intro =>
      'It all starts with a promise: land, offspring, and blessing for all the families of the earth. Follow that thread from Abraham to Christ.';

  @override
  String get promiseTrail01Note =>
      'God promises a childless man that through him all the families of the earth will be blessed.';

  @override
  String get promiseTrail01Title => 'In you, all the families';

  @override
  String get promiseTrail02Intro =>
      'Abram still has no son. God takes him outside and tells him to look at the sky.';

  @override
  String get promiseTrail02Note =>
      'Abram believed, and it was counted to him as righteousness. Paul will come back to this verse.';

  @override
  String get promiseTrail02Title => 'Count the stars';

  @override
  String get promiseTrail03Intro =>
      'The son of the promise climbs the mountain. The promise seems at risk.';

  @override
  String get promiseTrail03Note =>
      'On Moriah, God provides the lamb in the son\'s place and confirms the promise with an oath.';

  @override
  String get promiseTrail03Title => 'The Lord will provide';

  @override
  String get promiseTrail04Intro =>
      'Centuries later, Abraham\'s family is an enslaved people in Egypt. The promise seems dead. God has not forgotten.';

  @override
  String get promiseTrail04Note =>
      'God introduces himself as the God of Abraham, Isaac, and Jacob: the old promise drives the rescue.';

  @override
  String get promiseTrail04Title => 'God remembers';

  @override
  String get promiseTrail05Intro =>
      'Free from Egypt, the people reach Sinai. The promise takes the shape of a covenant.';

  @override
  String get promiseTrail05Note =>
      'Israel will be a kingdom of priests: Abraham\'s blessing passes through a people to reach the nations.';

  @override
  String get promiseTrail05Title => 'A people for the nations';

  @override
  String get promiseTrail06Intro =>
      'Now in the land, Joshua retells the story and calls the people to choose whom they will serve.';

  @override
  String get promiseTrail06Note =>
      'The land was given; the people\'s faithfulness will fail. The promise will need someone greater than Israel.';

  @override
  String get promiseTrail06Title => 'In the promised land';

  @override
  String get promiseTrail07Intro =>
      'The people fail, but God does not give up. Now the promise narrows to a king: David.';

  @override
  String get promiseTrail07Note =>
      'God chooses the youngest of Jesse\'s sons. From David\'s line will come the king whose throne will have no end (2 Samuel 7).';

  @override
  String get promiseTrail07Title => 'The chosen king';

  @override
  String get promiseTrail08Intro =>
      'The prophets announce someone who carries the guilt of others.';

  @override
  String get promiseTrail08Note =>
      'As on Moriah, someone takes another\'s place: the Servant is wounded for our transgressions.';

  @override
  String get promiseTrail08Title => 'The wounded Servant';

  @override
  String get promiseTrail09Intro =>
      'The Sinai covenant was broken. God promises another.';

  @override
  String get promiseTrail09Note =>
      'God promises to write the law on the heart and forgive sin. Jesus will call the cup of the supper the new covenant.';

  @override
  String get promiseTrail09Title => 'A new covenant';

  @override
  String get promiseTrail10Intro =>
      'Matthew opens the New Testament with Jesus, son of David, son of Abraham. The thread reaches a person.';

  @override
  String get promiseTrail10Note =>
      'Immanuel, God with us: the son promised to Abraham and the king promised to David are the same.';

  @override
  String get promiseTrail10Title => 'Son of David, son of Abraham';

  @override
  String get promiseTrail11Intro =>
      'The fulfillment arrives small: in a manger, announced to shepherds.';

  @override
  String get promiseTrail11Note =>
      'The great joy is for all the people: an echo of the blessing promised to all the families of the earth.';

  @override
  String get promiseTrail11Title => 'Joy for all the people';

  @override
  String get promiseTrail12Intro =>
      'Paul ties the thread: the promise made to Abraham reaches those who believe.';

  @override
  String get promiseTrail12Note =>
      'In Christ, Abraham\'s blessing reaches the nations by faith. And the promise still points to the new creation.';

  @override
  String get promiseTrail12Title => 'The blessing reaches you';

  @override
  String get promiseTrailMapCardBody =>
      'See what stood firm in each part of the thread and what needs review.';

  @override
  String get promiseTrailMapFirm => 'Firm';

  @override
  String promiseTrailMapReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes to review',
      one: '1 mistake to review',
    );
    return '$_temp0';
  }

  @override
  String get promiseTrailMapReviewCta => 'Review';

  @override
  String get promiseTrailMapReviewIntro =>
      'This block\'s mistakes, once more. No rush.';

  @override
  String promiseTrailMapReviewTitle(String block) {
    return 'Review: $block';
  }

  @override
  String get promiseTrailMapSheetBody =>
      'Each block shows the mistakes still in your review. Review them and the block stands firm.';

  @override
  String get promiseTrailMapSynthesis => 'Synthesis';

  @override
  String get promiseTrailMapTitle => 'Map of the Promise';

  @override
  String get promiseTrailModule1 => 'The promise made';

  @override
  String get promiseTrailModule2 => 'The promise kept';

  @override
  String get promiseTrailModule3 => 'The promise announced';

  @override
  String get promiseTrailModule4 => 'The promise fulfilled';

  @override
  String get promiseTrailQ1A => 'The lamb God provides';

  @override
  String get promiseTrailQ1B => 'The obedience that saves';

  @override
  String get promiseTrailQ1C => 'The mountain as a place of worship';

  @override
  String get promiseTrailQ1Correct =>
      'God provides the lamb on Moriah; John points to Jesus as the Lamb.';

  @override
  String get promiseTrailQ1Hint => 'Look at who provides and what is provided.';

  @override
  String get promiseTrailQ1Question =>
      'What does Genesis 22:8 say that links to John 1:29?';

  @override
  String get promiseTrailQ1WrongB =>
      'Abraham obeys, but God is the one who provides the lamb.';

  @override
  String get promiseTrailQ1WrongC =>
      'John doesn\'t speak of the mountain: he speaks of the Lamb who takes away sin.';

  @override
  String get promiseTrailQ2A => 'The Sinai law repeated';

  @override
  String get promiseTrailQ2B => 'The new covenant in Jesus\' blood';

  @override
  String get promiseTrailQ2C => 'A covenant only for the prophets';

  @override
  String get promiseTrailQ2Correct =>
      'Jeremiah promises a new covenant; at the supper, Jesus says it comes in his blood.';

  @override
  String get promiseTrailQ2Hint => 'Look for the word both texts repeat.';

  @override
  String get promiseTrailQ2Question =>
      'What does Jeremiah 31:31 say that links to Luke 22:20?';

  @override
  String get promiseTrailQ2WrongA =>
      'Jeremiah says it will not be like the covenant made with the fathers.';

  @override
  String get promiseTrailQ2WrongC =>
      'The covenant is with the house of Israel; Jesus gives it to the disciples in the cup.';

  @override
  String get promiseTrailQ3A => 'The blessing stays with Israel only';

  @override
  String get promiseTrailQ3B => 'The blessing comes through circumcision';

  @override
  String get promiseTrailQ3C => 'The gospel reaches the nations by faith';

  @override
  String get promiseTrailQ3Correct =>
      'Paul reads Genesis 12 as the gospel announced to Abraham: the nations blessed by faith.';

  @override
  String get promiseTrailQ3Hint => 'See who is blessed and by what path.';

  @override
  String get promiseTrailQ3Question =>
      'What does Genesis 12:3 say that links to Galatians 3:8?';

  @override
  String get promiseTrailQ3WrongA =>
      'The promise already said all the families of the earth.';

  @override
  String get promiseTrailQ3WrongB =>
      'Paul says God justifies the nations by faith.';

  @override
  String get promiseTrailSynthIntro =>
      'Three bridges linking what was promised to what was fulfilled.';

  @override
  String get promiseTrailSynthNote =>
      'From the start, the blessing promised to Abraham was for all nations.';

  @override
  String get promiseTrailSynthObjective =>
      'Link the promise to Abraham to its fulfillment in Christ.';

  @override
  String get promiseTrailSynthTitle => 'Crossing: the whole promise';

  @override
  String get promiseTrailTrailDescription =>
      'From Abraham to Christ in 12 scenes: the thread that sews the Bible together. Each scene also counts in its home trail.';

  @override
  String get promiseTrailTrailTitle => 'The Promise';

  @override
  String get questDone => 'Done';

  @override
  String get questDoneLower => 'done';

  @override
  String get questMilestone100Subtitle => '100% — keep walking';

  @override
  String get questMilestone100Title => 'Journey complete';

  @override
  String get questMilestone25Subtitle => '25% of the trail';

  @override
  String get questMilestone25Title => 'Good start';

  @override
  String get questMilestone50Subtitle => '50% of the trail';

  @override
  String get questMilestone50Title => 'Halfway';

  @override
  String get questMilestone75Subtitle => '75% of the trail';

  @override
  String get questMilestone75Title => 'Almost there';

  @override
  String get realmAntigoTestamento => 'Old Testament';

  @override
  String get realmEyebrowAntigoTestamento => 'The promise';

  @override
  String get realmEyebrowNovoTestamento => 'The fulfillment';

  @override
  String get realmEyebrowTeologia => 'The foundation';

  @override
  String get realmEyebrowVidaCrista => 'The walk';

  @override
  String get realmNovoTestamento => 'New Testament';

  @override
  String get realmOther => 'Other';

  @override
  String get realmTaglineAntigoTestamento =>
      'From creation to the prophets — the way of the covenant';

  @override
  String get realmTaglineNovoTestamento =>
      'Christ, the Church and the hope that does not fail';

  @override
  String get realmTaglineTeologia =>
      'Hermeneutics, languages and the doctrine of faith';

  @override
  String get realmTaglineVidaCrista =>
      'Discipleship, prayer and the history of faith';

  @override
  String get realmTeologia => 'Theology';

  @override
  String get realmVidaCrista => 'Christian life';

  @override
  String get recognitionAMedal => 'A medal';

  @override
  String get recognitionAlready => 'You already recognized this';

  @override
  String recognitionCardHearts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hearts on your journey',
      one: '1 heart on your journey',
    );
    return '$_temp0';
  }

  @override
  String recognitionDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get recognitionEmptySheet =>
      'Nobody has recognized your journey yet.\nIn the caravan, others can tap the heart.';

  @override
  String get recognitionFailedGive => 'Couldn\'t recognize';

  @override
  String get recognitionFailedWithdraw => 'Couldn\'t remove it';

  @override
  String get recognitionGivenTapWithdraw => 'Recognized · tap to remove';

  @override
  String recognitionHeadlineMedal(String name, String title) {
    return '$name recognized $title';
  }

  @override
  String recognitionHeadlineMedalUnknown(String name) {
    return '$name recognized one of your medals';
  }

  @override
  String recognitionHeadlineWalk(String name) {
    return '$name recognized your scene';
  }

  @override
  String recognitionHeartOnMedal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hearts on this medal',
      one: '1 heart on this medal',
    );
    return '$_temp0';
  }

  @override
  String get recognitionHomeSeeWho => 'See who recognized you';

  @override
  String get recognitionHomeTitleAnonymous => 'Someone recognized your journey';

  @override
  String get recognitionHomeTitleMany => 'People recognized your journey';

  @override
  String recognitionHomeTitleSingle(String name) {
    return '$name recognized your journey';
  }

  @override
  String get recognitionMedalDone => 'Medal recognized';

  @override
  String get recognitionMedalFirstScene => 'First scene';

  @override
  String get recognitionMedalInterpretation => 'Interpretation';

  @override
  String get recognitionMedalObservation => 'Observation';

  @override
  String get recognitionMedalUnderstanding => 'Understanding';

  @override
  String get recognitionRecognizeScene => 'Recognize the scene';

  @override
  String get recognitionRemoved => 'Recognition removed';

  @override
  String get recognitionSceneDone => 'Scene recognized';

  @override
  String recognitionSceneOf(String date) {
    return 'Scene of $date';
  }

  @override
  String get recognitionSummaryEmpty =>
      'Today\'s scene and medals others saw in you.';

  @override
  String get recognitionTapToWithdraw => 'Tap again to remove';

  @override
  String get recognitionWhichMedal => 'Which medal did you see?';

  @override
  String get recognitionWhoLockedBody => 'Pilgrim+ shows who it was.';

  @override
  String get recognitionWhoTitle => 'Who recognized you';

  @override
  String get recognitionYesterday => 'Yesterday';

  @override
  String get recognitionYourScene => 'Your scene';

  @override
  String referralBankedLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months of Plus saved from invites',
      one: '1 month of Plus saved from invites',
    );
    return '$_temp0';
  }

  @override
  String get referralInviteLine =>
      'If they subscribe to Peregrino+, you get 1 month of Peregrino+ free.';

  @override
  String referralRewardGranted(String name) {
    return '$name subscribed to Peregrino+ through your invite. You got 1 month of Plus!';
  }

  @override
  String get referralRewardGrantedAnon =>
      'Someone subscribed to Peregrino+ through your invite. You got 1 month of Plus!';

  @override
  String referralRewardKept(String name) {
    return '$name subscribed to Peregrino+ through your invite. Your free month is saved for when your Plus ends.';
  }

  @override
  String get referralRewardKeptAnon =>
      'Someone subscribed to Peregrino+ through your invite. Your free month is saved for when your Plus ends.';

  @override
  String reinforceCta(String gesture) {
    return 'Practice $gesture';
  }

  @override
  String get reinforceEmpty =>
      'There are no questions of this gesture in the scenes you\'ve done yet.';

  @override
  String reinforceMissionIntro(String gesture) {
    return '$gesture questions from scenes you\'ve already done.';
  }

  @override
  String reinforceMissionTitle(String gesture) {
    return 'Practice: $gesture';
  }

  @override
  String get reminderDailyEyebrow => 'Daily reminder';

  @override
  String reminderHour(int hour) {
    return '$hour:00';
  }

  @override
  String get reminderMorning => 'Morning';

  @override
  String get reminderNight => 'Evening';

  @override
  String get reminderNoon => 'Noon';

  @override
  String reminderPathDay(int day, int goal) {
    return 'Day $day of $goal done  ·  1 scene a day';
  }

  @override
  String get reminderPathEyebrow => 'Your path';

  @override
  String get reminderPromptEyebrow => 'See you tomorrow';

  @override
  String reminderRemindAt(int hour) {
    return 'Remind me at $hour:00';
  }

  @override
  String get reminderSubtitle =>
      'A fixed time makes the habit stick. Tomorrow we\'ll let you know about the next scene.';

  @override
  String get reminderSubtitleSettings =>
      'One reminder a day, at the time you choose.';

  @override
  String get reminderTitle => 'What time should we remind you?';

  @override
  String get reportCategoryFeedback => 'Confusing feedback';

  @override
  String get reportCategoryInterpretation => 'Questionable interpretation';

  @override
  String get reportCategoryOther => 'Other';

  @override
  String get reportCategoryTheological => 'Theological error';

  @override
  String get reportCategoryTypo => 'Spelling / text';

  @override
  String get reportCategoryWrongAnswer => 'Marked answer is wrong';

  @override
  String get reportCommentHint => 'Optional: tell us what seems wrong…';

  @override
  String get reportHintFeedback =>
      'The explanation after the answer is confusing or wrong';

  @override
  String get reportHintInterpretation =>
      'The reading of the biblical text seems forced or imprecise';

  @override
  String get reportHintOther => 'Something else that doesn\'t fit above';

  @override
  String get reportHintTheological =>
      'The doctrine, stated or implied, seems incorrect';

  @override
  String get reportHintTypo => 'Typo, reference, or formatting error';

  @override
  String get reportHintWrongAnswer =>
      'The option marked as correct seems wrong';

  @override
  String get reportIntro =>
      'Help improve the trail — theological error, interpretation, answer, or text.';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportSendError => 'Couldn\'t send. Try again.';

  @override
  String get reportSending => 'Sending…';

  @override
  String get reportSignInRequired => 'Sign in with Google to send the report.';

  @override
  String get reportTitle => 'Report';

  @override
  String get resetAwareness => 'I understand I\'ll lose my progress';

  @override
  String get resetBody =>
      'All your steps, your streak and your progress will be erased. The intro will show again. This can\'t be undone.';

  @override
  String get resetConfirm => 'Confirm';

  @override
  String resetConfirmCountdown(int seconds) {
    return 'Confirm · ${seconds}s';
  }

  @override
  String get resetTitle => 'Erase progress';

  @override
  String get reviewSlotTaken =>
      'Today\'s review is already done — this one waits until tomorrow.';

  @override
  String get roomCloseWeek => 'Close the week and reveal';

  @override
  String get roomCloseWeekBusy => 'Closing…';

  @override
  String get roomCloseWeekConfirmBody =>
      'Whoever did everything so far gets the seal. You can close again before Sunday if more people finish.';

  @override
  String get roomCloseWeekConfirmTitle => 'Close the week now?';

  @override
  String get roomCloseWeekFailed => 'Couldn\'t close the week. Try again.';

  @override
  String get roomCloseWeekHint =>
      'Do it at the meeting: the group sees together who walked the whole week.';

  @override
  String roomClosedNotice(String room, String name, String date) {
    return 'The group “$room” was closed by $name on $date.';
  }

  @override
  String roomClosedNoticeAnon(String room, String date) {
    return 'The group “$room” was closed by the leader on $date.';
  }

  @override
  String roomClosedNoticeMine(String room, String date) {
    return 'You closed the group “$room” on $date. Everything is still saved.';
  }

  @override
  String get roomClosingBannerBody =>
      'See how the group did and who earned the seal.';

  @override
  String get roomClosingBannerTitle => 'The group week was closed';

  @override
  String get roomErrorClosedJoin => 'This group was closed by the leader.';

  @override
  String get roomErrorCreate => 'Couldn\'t create the group. Try again.';

  @override
  String get roomErrorCreateFirst =>
      'Create the group before inviting someone.';

  @override
  String roomErrorFull(int limit) {
    return 'This group already has $limit people.';
  }

  @override
  String roomErrorFullAskLeader(int limit) {
    return 'This group already has $limit people. Ask the leader to open another group.';
  }

  @override
  String get roomErrorInvalidCode => 'Invalid code or group not found.';

  @override
  String get roomErrorLoad =>
      'Couldn\'t open your group. Check your connection.';

  @override
  String get roomErrorLostGroup => 'We couldn\'t find the group you were in.';

  @override
  String get roomErrorRemovedJoin =>
      'The leader removed you from this group. Ask for an invite to come back.';

  @override
  String get roomErrorSignInCreate => 'Sign in with Google to create a group.';

  @override
  String get roomErrorSignInJoin => 'Sign in with Google to join a group.';

  @override
  String get roomFallbackName => 'Group';

  @override
  String roomFormingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more people',
      one: '1 more person',
    );
    return '$_temp0 and the group begins. Until then, purpose, week and group gifts wait.';
  }

  @override
  String get roomFormingCompanion => 'Just the two of you? Walk as Companions';

  @override
  String get roomFormingInvite => 'Invite people';

  @override
  String roomFormingTitle(int count) {
    return 'A group starts with $count';
  }

  @override
  String get roomKindAmigos => 'Circle';

  @override
  String get roomKindCelula => 'Cell group';

  @override
  String get roomKindDiscipulado => 'Discipleship';

  @override
  String get roomKindEbd => 'Sunday school';

  @override
  String get roomKindFamilia => 'Family';

  @override
  String get roomKindOutro => 'Other';

  @override
  String get roomLeaderAmigos => 'Host';

  @override
  String get roomLeaderCelula => 'Leader';

  @override
  String get roomLeaderDiscipulado => 'Mentor';

  @override
  String get roomLeaderEbd => 'Teacher';

  @override
  String get roomLeaderFamilia => 'Host';

  @override
  String get roomLeaderOutro => 'Leader';

  @override
  String roomLeaderWeekDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get roomLeaderWeekScene => 'scene';

  @override
  String get roomLeaderWeekTitle => 'Weekly check-in';

  @override
  String get roomLeaveAloneBody =>
      'You\'re the only one in the group. When you leave, it closes. Nothing is deleted.';

  @override
  String get roomLeaveAloneTitle => 'Leave and close the group?';

  @override
  String get roomNameHintAmigos => 'E.g. College circle';

  @override
  String get roomNameHintCelula => 'E.g. North cell';

  @override
  String get roomNameHintDiscipulado => 'E.g. Thursday discipleship';

  @override
  String get roomNameHintEbd => 'E.g. Youth class';

  @override
  String get roomNameHintFamilia => 'E.g. Souza family';

  @override
  String get roomNameHintOutro => 'E.g. Prayer group';

  @override
  String get roomReadingBook => 'Book';

  @override
  String get roomReadingChange => 'Change';

  @override
  String get roomReadingDone => 'Reading done this week · tap to read again';

  @override
  String get roomReadingFrom => 'From chapter';

  @override
  String get roomReadingLabel => 'This week\'s reading';

  @override
  String get roomReadingOrOther => 'Or pick another text';

  @override
  String get roomReadingPickBody =>
      'Pick Bible chapters for the group to read before you meet.';

  @override
  String get roomReadingPickTitle => 'Set this week\'s reading';

  @override
  String roomReadingPickerSubtitle(int max) {
    return 'Up to $max chapters from one book.';
  }

  @override
  String roomReadingProgressTap(int done, int total) {
    return '$done of $total read this week · tap to read';
  }

  @override
  String get roomReadingSameAsStudy => 'Same text as the scene';

  @override
  String roomReadingSameAsStudyBody(String reading, String study) {
    return '$reading — the passage of “$study”. The group reads the chapter and does the scene.';
  }

  @override
  String get roomReadingSave => 'Set for the group';

  @override
  String get roomReadingSaved => 'Reading set for the group';

  @override
  String get roomReadingTo => 'To chapter';

  @override
  String roomReadingTooFast(int minutes) {
    return 'Chapter marked. To count for the group reading, read it calmly (about $minutes min) or listen to the audio, then finish again.';
  }

  @override
  String get roomRemoveMemberAction => 'Remove from group';

  @override
  String roomRemoveMemberBody(String name) {
    return '$name leaves the list and can\'t come back with the code. To bring $name back, send an invite.';
  }

  @override
  String get roomRemoveMemberConfirm => 'Remove';

  @override
  String roomRemoveMemberDone(String name) {
    return '$name is no longer in the group.';
  }

  @override
  String roomRemoveMemberTitle(String name) {
    return 'Remove $name from the group?';
  }

  @override
  String get roomRemovedNotice =>
      'The leader removed you from the group. You can create a group or join another.';

  @override
  String get roomReopen => 'Reopen the group';

  @override
  String get roomReopenFailed => 'Couldn\'t reopen the group. Try again.';

  @override
  String get roomRevealAgain => 'See the reveal again';

  @override
  String get roomRevealAnanHigh =>
      'What a walk! The group stood firm together, start to finish.';

  @override
  String get roomRevealAnanLow =>
      'Every step counts. A new chance to walk together is coming.';

  @override
  String get roomRevealAnanMid =>
      'We walked together. Now let\'s take the next step.';

  @override
  String get roomRevealAnanSeal =>
      'The Steady seal is yours! It already shines next to your name.';

  @override
  String get roomRevealConstantBody => 'Spent the most days with the Word.';

  @override
  String get roomRevealConstantTitle => 'Most consistent';

  @override
  String get roomRevealDone => 'Amen';

  @override
  String roomRevealEyebrow(String room) {
    return 'Week close · $room';
  }

  @override
  String get roomRevealFaithfulBody =>
      'They did everything the leader set. Each one earns the seal.';

  @override
  String roomRevealFaithfulCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people did everything the leader set.',
      one: '1 person did everything the leader set.',
    );
    return '$_temp0';
  }

  @override
  String get roomRevealFaithfulNone =>
      'No one finished everything this time. Next week starts Monday.';

  @override
  String get roomRevealFaithfulSeal =>
      'Each one takes the Steady seal to their profile.';

  @override
  String get roomRevealFaithfulTitle => 'Steady this week';

  @override
  String get roomRevealGiftCta => 'Give someone a trail pass';

  @override
  String get roomRevealGiftHint =>
      'Your monthly pass unlocks a whole Pilgrim+ trail for whoever you choose.';

  @override
  String get roomRevealGiftPickBody =>
      'Pick the trail. Then send the link to whoever you want to reward.';

  @override
  String get roomRevealGiftPickTitle => 'Which trail?';

  @override
  String get roomRevealGroupHigh => 'What a walk!';

  @override
  String roomRevealGroupLine(int pct) {
    return 'The group did $pct% of what the leader set this week.';
  }

  @override
  String get roomRevealGroupLow => 'Every step counts';

  @override
  String get roomRevealGroupMid => 'We walked together';

  @override
  String get roomRevealGroupPct =>
      'of what the leader set, the group did together';

  @override
  String get roomRevealGrownBody =>
      'Got more right this week than in their own previous weeks.';

  @override
  String get roomRevealGrownTitle => 'Grew the most';

  @override
  String get roomRevealShareCta => 'Send the summary to the group';

  @override
  String get roomRevealTapHint => 'Tap to reveal';

  @override
  String get roomRevealTitle => 'The group\'s week';

  @override
  String get roomRevealYourSeal =>
      'You earned the Steady this week seal. It shows next to your name in the group.';

  @override
  String roomSealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Steady seals',
      one: '1 Steady seal',
    );
    return '$_temp0';
  }

  @override
  String roomShareConstant(String names) {
    return 'Most consistent: $names';
  }

  @override
  String roomShareFaithful(String names) {
    return 'Steady (earned the seal): $names';
  }

  @override
  String roomShareFooter(String link) {
    return 'We walk together on STWAY: $link';
  }

  @override
  String roomShareGrown(String names) {
    return 'Grew the most: $names';
  }

  @override
  String get roomStudyFallbackTitle => 'This week\'s scene';

  @override
  String sceneAddress(String collection, String trail, int number) {
    return '$collection › $trail › Scene $number';
  }

  @override
  String get sceneStudyCta => 'Go deeper';

  @override
  String get sceneStudyKeyword => 'Key word';

  @override
  String get sceneStudyLinks => 'Links in the Bible';

  @override
  String get sceneStudyThink => 'To think about';

  @override
  String sealsAllRevealed(int done, int total) {
    return '$done of $total — all seals revealed.';
  }

  @override
  String sealsCountFact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seals — fact and verse, in the text.',
      one: '1 seal — fact and verse, in the text.',
    );
    return '$_temp0';
  }

  @override
  String get sealsEmptyHint =>
      'Fact and verse of those the text has already shown.';

  @override
  String get sealsSemanticsLocked => 'Seal still locked';

  @override
  String sealsSemanticsNamed(String name) {
    return 'Seal $name';
  }

  @override
  String sealsStartsAt(String name) {
    return 'Still in the text — starts at $name.';
  }

  @override
  String sealsStillInText(int done, int total, String name) {
    return '$done of $total — still in the text: $name';
  }

  @override
  String get sealsTitle => 'Seals';

  @override
  String get seasonCandleHope => 'Hope';

  @override
  String get seasonCandleJoy => 'Joy';

  @override
  String get seasonCandleLove => 'Love';

  @override
  String get seasonCandlePeace => 'Peace';

  @override
  String seasonCardJoined(int count) {
    return '$count pilgrims already joined';
  }

  @override
  String seasonCardWalkedToday(int count) {
    return '$count today';
  }

  @override
  String seasonCardWalking(int count) {
    return '$count pilgrims walking';
  }

  @override
  String seasonChristCandle(int total) {
    return 'Walk all $total days and light the Christmas candle.';
  }

  @override
  String get seasonChristCandleLit => 'The Christmas candle is lit.';

  @override
  String seasonDayLine(int day, String title) {
    return 'Day $day · $title';
  }

  @override
  String get seasonDayMissed => 'You can still walk it';

  @override
  String seasonDayOf(String day, int total) {
    return 'Day $day of $total';
  }

  @override
  String seasonDayTrailLocked(int day, String trail) {
    return 'Day $day · $trail';
  }

  @override
  String seasonDaysWalked(int done, int total) {
    return '$done / $total days walked';
  }

  @override
  String get seasonEnded => 'Season ended';

  @override
  String get seasonGiftTag => 'Launch gift';

  @override
  String get seasonHowItWorks => 'How it works';

  @override
  String seasonOpensIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Opens in $days days',
      one: 'Opens tomorrow',
      zero: 'Opens today',
    );
    return '$_temp0';
  }

  @override
  String seasonPlusFromDay(int day) {
    return 'Pilgrim+ from day $day.';
  }

  @override
  String get seasonReviewEmpty =>
      'There are no questions from this week on the device yet. Open a day first.';

  @override
  String get seasonReviewMissionIntro =>
      'Three questions from the passages you\'ve already walked through.';

  @override
  String get seasonReviewMissionTitle => 'Week review';

  @override
  String get seasonReviewPreparing => 'Preparing…';

  @override
  String get seasonReviewStart => '3 review questions';

  @override
  String seasonStartsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Starts in $count days',
      one: 'Starts in 1 day',
    );
    return '$_temp0';
  }

  @override
  String seasonTodayInsight(String insight) {
    return 'Today: $insight';
  }

  @override
  String get seasonWaitingBody =>
      'Stay tuned: it will show up here when it\'s close to opening.';

  @override
  String get seasonWaitingTitle => 'A new special trail is on the way';

  @override
  String get seasonWalkAdvento2026Day01Insight => 'God drew near';

  @override
  String get seasonWalkAdvento2026Day01Title => 'The Word became flesh';

  @override
  String get seasonWalkAdvento2026Day02Insight => 'God is the center, not me';

  @override
  String get seasonWalkAdvento2026Day02Title => 'In the beginning';

  @override
  String get seasonWalkAdvento2026Day03Insight => 'We were made to reflect';

  @override
  String get seasonWalkAdvento2026Day03Title => 'Image';

  @override
  String get seasonWalkAdvento2026Day04Insight => 'Faith walks when God calls';

  @override
  String get seasonWalkAdvento2026Day04Title => 'Call';

  @override
  String get seasonWalkAdvento2026Day05Insight =>
      'The promise is bigger than fear';

  @override
  String get seasonWalkAdvento2026Day05Title => 'Stars';

  @override
  String get seasonWalkAdvento2026Day06Insight => 'God will provide the lamb';

  @override
  String get seasonWalkAdvento2026Day06Title => 'Moriah';

  @override
  String get seasonWalkAdvento2026Day07Insight => 'God raises a deliverer';

  @override
  String get seasonWalkAdvento2026Day07Title => 'Moses';

  @override
  String get seasonWalkAdvento2026Day08Insight => 'The blood guards the house';

  @override
  String get seasonWalkAdvento2026Day08Title => 'Passover';

  @override
  String get seasonWalkAdvento2026Day09Insight => 'The Kingdom has a voice';

  @override
  String get seasonWalkAdvento2026Day09Title => 'The King on the mount';

  @override
  String get seasonWalkAdvento2026Day10Insight =>
      'The Kingdom fits in emptiness';

  @override
  String get seasonWalkAdvento2026Day10Title => 'Poor in spirit';

  @override
  String get seasonWalkAdvento2026Day11Insight =>
      'There is comfort for those who mourn';

  @override
  String get seasonWalkAdvento2026Day11Title => 'Those who mourn';

  @override
  String get seasonWalkAdvento2026Day12Insight => 'Shalom is a mission';

  @override
  String get seasonWalkAdvento2026Day12Title => 'Peacemakers';

  @override
  String get seasonWalkAdvento2026Day13Insight => 'Heaven opens over the Son';

  @override
  String get seasonWalkAdvento2026Day13Title => 'Baptism';

  @override
  String get seasonWalkAdvento2026Day14Insight =>
      'The mount teaches the Kingdom';

  @override
  String get seasonWalkAdvento2026Day14Title => 'Sermon';

  @override
  String get seasonWalkAdvento2026Day15Insight =>
      'To pray is to ask for the Kingdom';

  @override
  String get seasonWalkAdvento2026Day15Title => 'Our Father';

  @override
  String get seasonWalkAdvento2026Day16Insight => 'I shall not want';

  @override
  String get seasonWalkAdvento2026Day16Title => 'My shepherd';

  @override
  String get seasonWalkAdvento2026Day17Insight =>
      'Christ went down to the cross';

  @override
  String get seasonWalkAdvento2026Day17Title => 'Humility';

  @override
  String get seasonWalkAdvento2026Day18Insight =>
      'The Kingdom is heard in story';

  @override
  String get seasonWalkAdvento2026Day18Title => 'Parables';

  @override
  String get seasonWalkAdvento2026Day19Insight =>
      'The Kingdom touches the body';

  @override
  String get seasonWalkAdvento2026Day19Title => 'Miracles';

  @override
  String get seasonWalkAdvento2026Day20Insight => 'Treasure pulls the heart';

  @override
  String get seasonWalkAdvento2026Day20Title => 'Anxiety';

  @override
  String get seasonWalkAdvento2026Day21Insight =>
      'The bread anticipates the giving';

  @override
  String get seasonWalkAdvento2026Day21Title => 'Supper';

  @override
  String get seasonWalkAdvento2026Day22Insight =>
      'The King reigns while nailed';

  @override
  String get seasonWalkAdvento2026Day22Title => 'Cross';

  @override
  String get seasonWalkAdvento2026Day23Insight => 'The wait was not in vain';

  @override
  String get seasonWalkAdvento2026Day23Title => 'Resurrection';

  @override
  String get seasonWalkAdvento2026Day24Insight => 'The seventh day is a gift';

  @override
  String get seasonWalkAdvento2026Day24Title => 'Rest';

  @override
  String get seasonWalkAdvento2026Day25Insight => 'Rejoice in the Lord';

  @override
  String get seasonWalkAdvento2026Day25Title => 'Joy';

  @override
  String get seasonWalkAdvento2026Day26Insight =>
      'The promised King is born small';

  @override
  String get seasonWalkAdvento2026Day26Title => 'Little Bethlehem';

  @override
  String get seasonWalkAdvento2026Subtitle =>
      'Waiting for the Word · one scene a day';

  @override
  String seasonWeek(int week) {
    return 'Week $week';
  }

  @override
  String seasonWeekCandle(int week, String candle) {
    return 'Week $week · $candle';
  }

  @override
  String get seasonWeekInsightsHeader => 'This week\'s 7 “Today:” lines';

  @override
  String get seasonWeekReview => 'Week review';

  @override
  String seasonWeekReviewTitle(int week) {
    return 'Week $week review';
  }

  @override
  String get setPieceCrossingEyebrow => 'Crossing';

  @override
  String get setPieceSeasonEyebrow => 'New season';

  @override
  String get setPieceStreakEyebrow => 'Streak';

  @override
  String get setPieceStreakGoalLine => 'Commitment kept. Now keep walking.';

  @override
  String setPieceStreakLine(int count) {
    return '$count streak days on the path.';
  }

  @override
  String setPieceStreakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get setPieceTrailEyebrow => 'Trail complete';

  @override
  String setPieceTrailLine(String mode) {
    return 'You reached the end in $mode mode.';
  }

  @override
  String get setPieceTrailLineBase => 'You reached the end of this trail.';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutPage => 'About Stway';

  @override
  String get settingsAboutPageSubtitle => 'Name, mission, vision, and values';

  @override
  String get settingsAboutSubtitle =>
      'Learn the Bible in short scenes, at your own pace.';

  @override
  String get settingsAboutTitle => 'About Stway';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAppearanceTitle => 'Appearance';

  @override
  String get settingsAutoAdvance => 'Advance automatically';

  @override
  String settingsAutoAdvanceOn(int seconds) {
    return 'In scenes, after a right answer, the next question opens on its own in $seconds s.';
  }

  @override
  String get settingsAutoAdvancePreview =>
      'THIS IS HOW IT LOOKS AFTER A RIGHT ANSWER';

  @override
  String settingsAutoAdvanceSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get settingsAutoAdvanceTimeLabel => 'Countdown time';

  @override
  String get settingsBackupInvalid => 'Invalid backup.';

  @override
  String get settingsBackupSheetBody =>
      'Export your progress as text, or copy a backup and tap restore.';

  @override
  String get settingsBackupSubject => 'Stway backup';

  @override
  String get settingsBlockedEmpty => 'You haven\'t blocked anyone.';

  @override
  String get settingsBlockedPeople => 'Blocked people';

  @override
  String settingsBlockedPeopleSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
      zero: 'No one blocked',
    );
    return '$_temp0';
  }

  @override
  String get settingsCheckUpdate => 'Check for updates';

  @override
  String get settingsCheckingUpdate => 'Checking for updates…';

  @override
  String get settingsCreditsRowSubtitle => 'Bible texts and tools';

  @override
  String get settingsCreditsSubtitle => 'Bible texts and tools used in Stway.';

  @override
  String get settingsCreditsTitle => 'Translations and credits';

  @override
  String get settingsDailyReminder => 'Daily reminder';

  @override
  String get settingsDangerSubtitle => 'This can\'t be undone.';

  @override
  String get settingsDangerTitle => 'Delete data';

  @override
  String get settingsDataTitle => 'Your data';

  @override
  String settingsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Deletes your account and cloud data · asks to confirm';

  @override
  String get settingsDeleteProgress => 'Delete progress';

  @override
  String get settingsDeleteProgressSubtitle =>
      'Deletes your progress for good · asks to confirm';

  @override
  String settingsDeviceId(String id) {
    return 'Device · $id';
  }

  @override
  String get settingsDeviceOnly => 'Only on this device';

  @override
  String get settingsExport => 'Export';

  @override
  String get settingsFontExtra => 'Extra large';

  @override
  String get settingsFontLarge => 'Large';

  @override
  String get settingsFontMedium => 'Medium';

  @override
  String get settingsFontSmall => 'Small';

  @override
  String get settingsGenesisTitle => 'Genesis 1–11';

  @override
  String get settingsGuestSignIn => 'Sign in and save my journey';

  @override
  String get settingsHelpSubtitle =>
      'See again how it all works, or tell us what went wrong.';

  @override
  String get settingsHelpTitle => 'Help';

  @override
  String get settingsInCloud => 'In the cloud';

  @override
  String get settingsIntentHint =>
      'Sets your entry trail. After that, the app follows the last trail you walked.';

  @override
  String get settingsIntentLabel => 'Your reason';

  @override
  String get settingsIntentNone => 'Not chosen yet';

  @override
  String get settingsIntros => 'Intro screens';

  @override
  String get settingsIntrosSubtitle =>
      'Together and Furnace explain the rules when you open them';

  @override
  String settingsLastBackup(String date) {
    return 'Last backup · $date';
  }

  @override
  String settingsLastShort(String date) {
    return 'Last · $date';
  }

  @override
  String get settingsManifesto => 'Our manifesto';

  @override
  String get settingsManifestoSubtitle => 'What we believe and Stway\'s tithe';

  @override
  String get settingsManualBackup => 'Manual backup';

  @override
  String get settingsManualBackupSubtitle => 'Export or restore your progress';

  @override
  String get settingsPasteBackupFirst =>
      'Copy a backup to the clipboard first.';

  @override
  String get settingsPlusFreeBadge => 'Free';

  @override
  String settingsPlusLaunchFree(String date) {
    return 'Free at launch until $date';
  }

  @override
  String get settingsPlusSubscribe => 'Get Pilgrim+';

  @override
  String get settingsPlusTeaser =>
      'Season trails, reading plans and the weekly review';

  @override
  String get settingsProgressInCloud => 'Progress in the cloud';

  @override
  String get settingsProgressRestored => 'Progress restored.';

  @override
  String get settingsRateApp => 'Rate STWAY';

  @override
  String get settingsRateAppSubtitle => 'Leave your rating in the store';

  @override
  String settingsReminderAt(int hour) {
    return 'At $hour:00 · tap to change';
  }

  @override
  String get settingsRemindersTitle => 'Reminders';

  @override
  String get settingsReplayIntro => 'Replay intro';

  @override
  String get settingsReplayIntroSubtitle => 'The opening walkthrough, again';

  @override
  String get settingsReplaySceneGuide => 'Replay the scene guide';

  @override
  String get settingsReplaySceneGuideSubtitle =>
      'Anan shows again how a scene works';

  @override
  String get settingsReplaySceneGuideToast =>
      'In your next scene, Anan will guide you again.';

  @override
  String get settingsReportProblem => 'Report a problem';

  @override
  String get settingsReportProblemSubtitle =>
      'Something didn\'t work? Let us know';

  @override
  String get settingsRestoreFromClipboard => 'Restore from clipboard';

  @override
  String get settingsSampleVerse =>
      'In the beginning, God created the heavens and the earth.';

  @override
  String get settingsSaveName => 'Save name';

  @override
  String settingsSavedInCloud(String date) {
    return 'Saved to the cloud · $date';
  }

  @override
  String settingsScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes',
      one: '1 scene',
    );
    return '$_temp0';
  }

  @override
  String settingsScenesPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes a day',
      one: '1 scene a day',
    );
    return '$_temp0';
  }

  @override
  String get settingsSignInAgain => 'Sign in again to sync your progress.';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutFailed => 'Couldn\'t sign out. Try again.';

  @override
  String get settingsSignOutSubtitle =>
      'Clears this device · your progress stays in the cloud';

  @override
  String settingsSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get settingsSounds => 'Sounds';

  @override
  String get settingsSoundsSubtitle => 'Effects in scenes';

  @override
  String get settingsStreakGoalHint =>
      'How many days you want to keep your streak going.';

  @override
  String get settingsStreakGoalLabel => 'Streak commitment';

  @override
  String settingsStudyAttribution(String attribution) {
    return 'Original (Strong\'s) — $attribution';
  }

  @override
  String get settingsStudySubtitle => 'Your scene mode and your reason.';

  @override
  String get settingsStudyTitle => 'How you walk';

  @override
  String get settingsSubscriptionActive => 'Subscription active';

  @override
  String get settingsSubtitle => 'Account, appearance and reminders';

  @override
  String get settingsSupport => 'Help keep it going';

  @override
  String get settingsTabAbout => 'About';

  @override
  String get settingsTabAccount => 'Account';

  @override
  String get settingsTabPreferences => 'Preferences';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get settingsTextSizeHint => 'The verse below changes with it.';

  @override
  String get settingsThemeAuto => 'Automatic';

  @override
  String get settingsThemeBlurbAuto =>
      'Morning, afternoon and night follow the time of your day.';

  @override
  String get settingsThemeBlurbDark =>
      'Night sky: less glare for reading before bed.';

  @override
  String get settingsThemeBlurbLight =>
      'Light paper and a morning sky — easy reading by day.';

  @override
  String get settingsThemeBlurbMedium =>
      'Blue half-light: easy on the eyes without dimming the screen.';

  @override
  String get settingsThemeCaptionAuto => 'Changes with the time of day';

  @override
  String get settingsThemeCaptionDark => 'Always dark';

  @override
  String get settingsThemeCaptionLight => 'Always light';

  @override
  String get settingsThemeCaptionMedium => 'Always dim';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeHint => 'A fixed theme, or automatic by time of day.';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeMedium => 'Medium';

  @override
  String settingsThemeOrdinal(String ordinal) {
    return 'Theme $ordinal';
  }

  @override
  String get settingsThemeSheetTitle => 'How should the app look?';

  @override
  String get settingsTitle => 'Settings';

  @override
  String settingsUpToDate(String version) {
    return 'You\'re on the latest version · $version';
  }

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsWhatsNew => 'What\'s new';

  @override
  String get settingsWhatsNewSubtitle => 'What came in this version';

  @override
  String get settingsYourName => 'Your name';

  @override
  String shellReferralBonus(int count, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your invites earned +$steps steps',
      one: 'Your invite earned +$steps steps',
    );
    return '$_temp0';
  }

  @override
  String get shellTogetherSubtitle =>
      'Companion · Challenge · Caravan · Groups';

  @override
  String get shellTrailsSubtitle => 'The map of your journey';

  @override
  String get splashPreparing => 'Preparing your journey…';

  @override
  String get stageListenShort => 'Listen';

  @override
  String get storeRatingBody =>
      'Your store rating helps other people find the path. It takes less than a minute.';

  @override
  String get storeRatingCta => 'Rate in the store';

  @override
  String get storeRatingEyebrow => 'Rate';

  @override
  String get storeRatingOpenFailed => 'Couldn\'t open the store right now.';

  @override
  String get storeRatingTitle => 'Would you rate STWAY?';

  @override
  String get streakDayEmpty => 'no scene';

  @override
  String get streakDayFrozen => 'protected by a freeze';

  @override
  String get streakDayRepaired => 'brought back';

  @override
  String streakDaySemantics(String day, String status) {
    return '$day: $status';
  }

  @override
  String streakDayTodaySemantics(String day, String status) {
    return 'Today, $day: $status';
  }

  @override
  String get streakRepairAction => 'Bring it back';

  @override
  String streakRepairBody(int broken, int restored) {
    String _temp0 = intl.Intl.pluralLogic(
      broken,
      locale: localeName,
      other:
          'Your $broken-day streak restarted, and that\'s okay. If you want, it goes back to $restored days. You can do this once a month.',
      one:
          'Your 1-day streak restarted, and that\'s okay. If you want, it goes back to $restored days. You can do this once a month.',
    );
    return '$_temp0';
  }

  @override
  String streakRepairCanReturn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days can still come back',
      one: '1 day can still come back',
    );
    return '$_temp0';
  }

  @override
  String streakRepairContinueWith(int count) {
    return 'Keep going with $count · once this month';
  }

  @override
  String streakRepairDismiss(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Keep $count days',
      one: 'Keep 1 day',
    );
    return '$_temp0';
  }

  @override
  String streakRepairDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Streak is back · $count days',
      one: 'Streak is back · 1 day',
    );
    return '$_temp0';
  }

  @override
  String get streakRepairTitle => 'Good to see you back';

  @override
  String streakShareDays(int count, int steps, String signature) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '🔥 $count days on Stway!\n\nI\'m learning the Bible in short scenes — $steps steps so far.$signature\n\nGet Stway and come along.',
      one:
          '🔥 1 day on Stway!\n\nI\'m learning the Bible in short scenes — $steps steps so far.$signature\n\nGet Stway and come along.',
    );
    return '$_temp0';
  }

  @override
  String streakShareStart(String signature) {
    return '🔥 I started learning the Bible with Stway.$signature\n\nGet Stway and come along.';
  }

  @override
  String streakShareSteps(int steps, String signature) {
    return '🔥 I\'m learning the Bible on Stway — $steps steps so far.$signature\n\nGet Stway and come along.';
  }

  @override
  String get streakShareSubject => 'My streak on Stway';

  @override
  String get streakShareTooltip => 'Share streak';

  @override
  String get strongKindConjunction => 'Conjunction';

  @override
  String get strongKindGreek => 'Greek';

  @override
  String get strongKindHebrew => 'Hebrew';

  @override
  String get strongKindParticle => 'Particle';

  @override
  String get strongKindPrefix => 'Prefix';

  @override
  String get strongKindPronoun => 'Pronoun';

  @override
  String get strongKindPunctuation => 'Punctuation';

  @override
  String get strongKindSuffix => 'Suffix';

  @override
  String get strongNoteConjunction =>
      'Prefixed conjunction (vav). The meaning sits in the verb or noun it joins.';

  @override
  String get strongNoteParticle =>
      'A STEP grammatical particle, not a classic Strong number.';

  @override
  String get strongNotePrefix =>
      'Inseparable preposition or article — it attaches to the next word. Not a classic Strong entry.';

  @override
  String get strongNotePronoun =>
      'Suffixed pronoun: who receives or owns what the word says.';

  @override
  String get strongNotePunctuation =>
      'A reading mark in the Hebrew text, not a word.';

  @override
  String get strongNoteSuffix =>
      'A grammatical ending, not a dictionary entry.';

  @override
  String studyAnswersOf(int correct, int total) {
    return '$correct of $total answers';
  }

  @override
  String studyDepthAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count answers',
      one: '1 answer',
    );
    return '$_temp0';
  }

  @override
  String get studyDepthNext => 'your next step';

  @override
  String get studyDepthNone => 'none yet';

  @override
  String get studyDepthTitle => 'Depth';

  @override
  String get studyDepthToExplore => 'to explore';

  @override
  String get studyFirstTry => 'first try';

  @override
  String get studyGesturesTapHint => 'Tap a gesture to practice just that one.';

  @override
  String get studyGesturesTitle => 'Your gestures';

  @override
  String get studyWeeksEmpty =>
      'Play a scene and this week\'s bar lights up here.';

  @override
  String get studyWeeksTitle => 'Last weeks';

  @override
  String get suggestionAuthorEmail => 'Email';

  @override
  String get suggestionAuthorEmailHint => 'name@email.com';

  @override
  String get suggestionAuthorHintContact => 'Add a phone, email or Instagram.';

  @override
  String get suggestionAuthorHintEmail => 'Check the email.';

  @override
  String get suggestionAuthorHintInstagram => 'Check the Instagram.';

  @override
  String get suggestionAuthorHintName => 'Write the name — at least 2 letters.';

  @override
  String get suggestionAuthorHintPhone =>
      'Check the phone number, with area code.';

  @override
  String get suggestionAuthorInstagramHint => '@username';

  @override
  String get suggestionAuthorName => 'Name';

  @override
  String get suggestionAuthorNameHint => 'How the person introduces themselves';

  @override
  String get suggestionAuthorPhone => 'Phone';

  @override
  String get suggestionAuthorSent =>
      'Suggestion sent. Thanks for recommending the author.';

  @override
  String get suggestionAuthorSubtitle => 'Who\'s still missing from the map?';

  @override
  String get suggestionAuthorTitle => 'Suggest an author';

  @override
  String get suggestionHintAntigoTestamento =>
      'E.g.: Psalms, Exodus, the prophets…';

  @override
  String get suggestionHintNovoTestamento =>
      'E.g.: the Sermon on the Mount, Romans, Acts…';

  @override
  String get suggestionHintOther =>
      'E.g.: a topic, a book or a question that\'s still missing…';

  @override
  String get suggestionHintTeologia =>
      'E.g.: the Trinity, hermeneutics, Hebrew…';

  @override
  String get suggestionHintVidaCrista =>
      'E.g.: prayer, fasting, church history…';

  @override
  String get suggestionSend => 'Send suggestion';

  @override
  String get suggestionSendError => 'Couldn\'t send. Try again.';

  @override
  String get suggestionSending => 'Sending…';

  @override
  String get suggestionSignInToSend => 'Sign in to send the suggestion.';

  @override
  String get suggestionTrailHintBoth =>
      'Choose a collection and describe the trail.';

  @override
  String get suggestionTrailHintRealm => 'Choose where this trail fits.';

  @override
  String get suggestionTrailHintText =>
      'Describe the trail — at least 4 letters.';

  @override
  String get suggestionTrailPlaceholder =>
      'Choose a collection and describe the trail…';

  @override
  String get suggestionTrailRealmLabel => 'Where it fits';

  @override
  String get suggestionTrailSent => 'Suggestion sent. Thank you.';

  @override
  String get suggestionTrailSubtitle => 'What\'s still missing from the map?';

  @override
  String get suggestionTrailTextLabel => 'The trail';

  @override
  String get suggestionTrailTitle => 'Suggest a trail';

  @override
  String supportAmount(String price) {
    return 'Give $price';
  }

  @override
  String get supportBody =>
      'Stway is free for everyone. Your support pays for servers and new trails. It doesn\'t unlock anything in the app: it\'s a gift, and you get the supporter badge.';

  @override
  String get supportFinePrint =>
      'One-time payment through the App Store or Google Play. Not a subscription.';

  @override
  String get supportHeadline => 'Help Stway keep going';

  @override
  String get supportThanksBody =>
      'Your support helps more people walk in the Word. The supporter badge is already on your profile.';

  @override
  String get supportThanksTitle => 'Thank you!';

  @override
  String get supportTitle => 'Support Stway';

  @override
  String get supporterBadge => 'Supporter';

  @override
  String takeawaysReadChapter(String chapter) {
    return 'Read all of $chapter';
  }

  @override
  String get takeawaysReviewLabel => 'To review';

  @override
  String takeawaysRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You found $count things in the text',
      one: 'You found 1 thing in the text',
    );
    return '$_temp0';
  }

  @override
  String get takeawaysRowReviewOnly => 'See what to review in the text';

  @override
  String get takeawaysSubtitle => 'Tap a line to study the verse.';

  @override
  String get takeawaysTitle => 'What you saw in the text';

  @override
  String get todayPostcardSlideHint => 'Your postcard';

  @override
  String get todayShareInsight => 'Share this line';

  @override
  String get todayShareNudgeA => 'Someone near you needs to hear this.';

  @override
  String get todayShareNudgeB => 'Share the Word. It changes lives.';

  @override
  String get todayShareNudgeC => 'Take this line to someone today.';

  @override
  String get todayShareNudgeMark => 'Word';

  @override
  String get todaySharePostcard => 'Share postcard';

  @override
  String tomorrowDayOf(int streak, int goal) {
    return 'Day $streak of $goal';
  }

  @override
  String tomorrowLine(String title) {
    return 'Tomorrow: $title';
  }

  @override
  String get tomorrowNextTrail => 'Next trail';

  @override
  String get tomorrowNextTrailOnMap => 'The next trail is already on the map.';

  @override
  String get tomorrowSevenDays => 'Seven days. The habit stuck.';

  @override
  String get tomorrowStoryContinues => 'The story continues in the text.';

  @override
  String get tomorrowTodayYouSaw => 'Today you saw';

  @override
  String tomorrowYesterday(String text) {
    return 'Yesterday: $text';
  }

  @override
  String get trailGiftCardBody =>
      'Your monthly pass unlocks all of it for whoever you choose.';

  @override
  String get trailGiftCardTitle => 'Give this trail to someone';

  @override
  String get trailGiftCodeSubtitle =>
      'Paste the message with the pass link or type the 8-letter code.';

  @override
  String get trailGiftEyebrow => 'Trail pass';

  @override
  String get trailGiftFailed => 'Couldn\'t open the pass. Try again.';

  @override
  String get trailGiftGivePickSubtitle =>
      'Whoever gets it walks the whole trail, free and with no time limit.';

  @override
  String get trailGiftGivePickTitle => 'Which trail will you give?';

  @override
  String get trailGiftInvalid => 'This pass doesn\'t exist. Check the link.';

  @override
  String get trailGiftMonthChoose => 'Pick the trail myself';

  @override
  String get trailGiftMonthOpen =>
      'You invited someone to walk with you, and this month\'s pass went along with the invite. Whoever accepts gets a Peregrino+ trail and picks which one. If you prefer, pick the trail yourself now.';

  @override
  String get trailGiftMonthOpenLink =>
      'This month\'s pass is ready and nobody has received it yet. Whoever opens the link picks the trail.';

  @override
  String get trailGiftMonthPick => 'Pick the trail for them';

  @override
  String get trailGiftMonthReady =>
      'You have 1 pass this month. Send it to someone: they pick a Peregrino+ trail and walk the whole of it, free and with no time limit.';

  @override
  String trailGiftMonthReserved(String trail) {
    return 'This month\'s pass is saved for $trail. Nobody has received it yet.';
  }

  @override
  String get trailGiftMonthReshare => 'Share again';

  @override
  String get trailGiftMonthSend => 'Send the pass';

  @override
  String get trailGiftMonthSwap => 'Change the trail';

  @override
  String get trailGiftMonthTitle =>
      'Your subscription opens the way for someone';

  @override
  String get trailGiftMonthTrial =>
      'After the free trial, you can give 1 Peregrino+ trail a month to anyone you choose.';

  @override
  String get trailGiftNeedsAccount =>
      'Sign in to receive the pass. It opens by itself right after.';

  @override
  String get trailGiftNotNeeded =>
      'You already have this trail. The pass stays for someone else.';

  @override
  String get trailGiftOwn => 'This pass is yours. Share it with someone.';

  @override
  String trailGiftPending(String trail) {
    return 'Finish $trail, which you received, to get another pass. This pass stays with whoever sent it.';
  }

  @override
  String get trailGiftPickSubtitle =>
      'Choose which Peregrino+ trail is yours. It stays open, whole, with no deadline.';

  @override
  String trailGiftPickTitle(String name) {
    return '$name gave you a trail';
  }

  @override
  String get trailGiftProfileCaption =>
      'Paste the link or type the 8-letter code';

  @override
  String get trailGiftProfileTitle => 'Got a trail pass?';

  @override
  String trailGiftReceivedBody(String name) {
    return '$name unlocked this trail for you. It\'s yours, whole and with no deadline.';
  }

  @override
  String get trailGiftSendFailed => 'Couldn\'t create the pass. Try again.';

  @override
  String get trailGiftShareCta => 'Share the pass';

  @override
  String trailGiftShareOpenText(String link, String code) {
    return 'No googling: what did the Magi give Jesus?\n\nGold, frankincense and myrrh. Did you get it? 😏 (Matthew 2:11)\n\nNow it\'s my turn: I gave you a Stway trail, and you pick which one 🎁 It\'s yours, the whole thing.\n\nOpen it here: $link\nDon\'t have the app yet? Install it, sign in and tap “Got a trail pass?” in your Profile. Code: $code';
  }

  @override
  String get trailGiftShareSubject => 'A Stway trail for you';

  @override
  String trailGiftShareText(String trail, String link, String code) {
    return 'No googling: what did the Magi give Jesus?\n\nGold, frankincense and myrrh. Did you get it? 😏 (Matthew 2:11)\n\nNow it\'s my turn: I gave you the $trail trail on Stway 🎁 The whole thing, it\'s yours.\n\nOpen it here: $link\nDon\'t have the app yet? Install it, sign in and tap “Got a trail pass?” in your Profile. Code: $code';
  }

  @override
  String get trailGiftSheetBody =>
      'Whoever receives it walks this whole trail, free and with no deadline. You have 1 pass a month.';

  @override
  String trailGiftSheetSwap(String trail) {
    return 'This month\'s pass is set for $trail and nobody has received it yet. Share this trail instead?';
  }

  @override
  String get trailGiftSheetSwapOpen =>
      'This month\'s pass is in your companion invite and nobody has accepted yet. Share this trail instead?';

  @override
  String trailGiftSheetUsed(String trail, String name) {
    return 'This month you gave $trail to $name. A new pass arrives on the 1st.';
  }

  @override
  String get trailGiftSomeone => 'Someone';

  @override
  String get trailGiftTaken => 'Someone else already received this pass.';

  @override
  String get trailMapCrossing => 'Crossing';

  @override
  String trailMapGoToScene(String scene) {
    return 'Go to $scene';
  }

  @override
  String trailMapSceneLockedBody(String scene) {
    return 'Finish “$scene” to open this scene. They go in order: each one prepares the next.';
  }

  @override
  String get trailsCleared => 'Complete';

  @override
  String trailsContinueSemantics(String title) {
    return 'Continue · $title';
  }

  @override
  String get trailsDonateBody =>
      'A voluntary contribution toward the next trails.';

  @override
  String get trailsDonateCta => 'Donate';

  @override
  String get trailsDonateTitle => 'Help keep it going';

  @override
  String trailsDoneOfTotal(int done, int total) {
    return '$done of $total';
  }

  @override
  String get trailsDoorIntroBible =>
      'The whole Bible, book by book. The Old Testament holds the promise; the New shows its fulfillment in Jesus. In the Overview, the high points of each book in a few scenes.';

  @override
  String get trailsDoorIntroHowItWorks =>
      'Each trail is made of stages and short scenes. When you finish a trail, the next one opens.';

  @override
  String get trailsDoorIntroLabel => 'Before you start';

  @override
  String get trailsDoorIntroLife =>
      'Faith in everyday life. Discipleship, prayer, and church history: how to follow Jesus today, how to pray, and how the faith reached us.';

  @override
  String get trailsDoorIntroStudy =>
      'Tools to read the Bible more carefully: hermeneutics, Hebrew and Greek, doctrine, and the person of Christ, always starting from the text itself.';

  @override
  String get trailsDoorIntroThemes =>
      'The Bible read by threads, not by books: the people who carry it, promise and fulfillment, the great themes and the parables. Each trail follows one thread across many books.';

  @override
  String get trailsDownloading => 'Downloading…';

  @override
  String get trailsEmptyBody =>
      'The curriculum downloads the first time you open the app. If the connection drops, tap to try again.';

  @override
  String get trailsEmptyTitle => 'The scenes haven\'t arrived yet';

  @override
  String get trailsHorizonBody => 'New trails are being prepared.';

  @override
  String get trailsHorizonEyebrow => 'On the horizon';

  @override
  String get trailsHubBibleBody => 'Old and New Testament, and the Overview.';

  @override
  String get trailsHubStudy => 'Foundations';

  @override
  String get trailsHubStudyBody => 'Hermeneutics, languages, and doctrine.';

  @override
  String get trailsHubThemes => 'Themes';

  @override
  String get trailsHubThemesBody => 'Wisdom and the Bible\'s threads.';

  @override
  String get trailsInProgress => 'In progress';

  @override
  String get trailsJourneySoonBody => 'These trails are still being prepared.';

  @override
  String trailsLabeledScenesOf(String label, int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$label · $done of $total scenes',
      one: '$label · $done of 1 scene',
    );
    return '$_temp0';
  }

  @override
  String get trailsLeaveAllAwareness =>
      'I understand I\'ll lose the progress, medals and seals of my open trails';

  @override
  String get trailsLeaveAllBody =>
      'Everything on your open trails goes — scenes, modes, chests, medals, seals and postcards. Finished trails, your steps and streak stay. This can\'t be undone.';

  @override
  String get trailsLeaveAllCta => 'Leave all trails';

  @override
  String get trailsLeaveAllDone => 'Done. Pick a trail to start again.';

  @override
  String get trailsLeaveAllTitle => 'Leave all trails?';

  @override
  String get trailsLeaveAwareness =>
      'I understand I\'ll lose this trail\'s progress, medals and seals';

  @override
  String get trailsLeaveBody =>
      'Everything on this trail goes — scenes, modes, chests, medals, seals and postcards. Your steps and streak stay. This can\'t be undone.';

  @override
  String get trailsLeaveCta => 'Leave trail';

  @override
  String get trailsLeaveTitle => 'Leave this trail?';

  @override
  String trailsModeAllSealed(String mode) {
    return '$mode complete · all three modes of this trail are sealed';
  }

  @override
  String trailsModeChip(String mode) {
    return '$mode mode';
  }

  @override
  String trailsModeCleared(String mode) {
    return '$mode complete';
  }

  @override
  String trailsModeNextHint(String mode, String next) {
    return '$mode complete · the next mode is $next';
  }

  @override
  String trailsModeReplayHint(String cleared, String active) {
    return '$cleared complete · progress below is for $active mode';
  }

  @override
  String trailsModesCleared(String modes) {
    return '$modes complete';
  }

  @override
  String trailsOpenMore(String first, int count) {
    return '$first and $count more';
  }

  @override
  String get trailsOpenSubtitle => 'Choose where to pick up.';

  @override
  String get trailsOpenTitle => 'Your open trails';

  @override
  String trailsRealmTrailCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trails',
      one: '1 trail',
    );
    return '$_temp0';
  }

  @override
  String trailsRealmTrailsDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total trails',
      one: '$done of 1 trail',
    );
    return '$_temp0';
  }

  @override
  String trailsScenesOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total scenes',
      one: '$done of 1 scene',
    );
    return '$_temp0';
  }

  @override
  String trailsScenesShort(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total scenes',
      one: '$done/1 scene',
    );
    return '$_temp0';
  }

  @override
  String get trailsShelfBible => 'Bible';

  @override
  String get trailsShelfThemes => 'Themes';

  @override
  String trailsStage(String roman) {
    return 'Stage $roman';
  }

  @override
  String get trailsSuggestedStart => 'Suggested start';

  @override
  String trailsTrailNumber(String roman) {
    return 'Trail $roman';
  }

  @override
  String ttsNoVoices(String language) {
    return 'No $language voice installed. Install one in the device\'s text-to-speech settings.';
  }

  @override
  String get ttsSectionVoice => 'Reading voice';

  @override
  String get ttsSpeedFast => 'Fast';

  @override
  String get ttsSpeedNormal => 'Normal';

  @override
  String get ttsSpeedSlow => 'Slow';

  @override
  String get ttsTest => 'Test voice';

  @override
  String get ttsTestStop => 'Stop';

  @override
  String get ttsVoiceAuto => 'Automatic';

  @override
  String get ttsVoiceFemale => 'female';

  @override
  String ttsVoiceHint(String language) {
    return 'Voices installed on this device for $language.';
  }

  @override
  String get ttsVoiceMale => 'male';

  @override
  String ttsVoiceNumbered(int number) {
    return 'Voice $number';
  }

  @override
  String get updateCheckFailed => 'Couldn\'t check right now.';

  @override
  String get updateDefaultMessage =>
      'A new version of STWAY is waiting for you, with new features and fixes. Update to see everything that arrived.';

  @override
  String get updateEyebrow => 'Update';

  @override
  String get updateInStore => 'In the store';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateSoftTitle => 'New version available';

  @override
  String get updateStoreOpenFailed => 'Couldn\'t open the store. Try again.';

  @override
  String get vaultSeeAll => 'See full collection';

  @override
  String get verseStudyAttribution =>
      'Lexicon and tagged text: STEPBible / Tyndale House Cambridge (CC BY 4.0). Portuguese lexicon translation: A soma da Palavra (somadapalavra.com.br), CC BY 4.0. Cross-references: openbible.info (CC BY).';

  @override
  String get verseStudyCopied => 'Copied';

  @override
  String get verseStudyCrossRefs => 'Cross-references';

  @override
  String get verseStudyDefinition => 'Definition';

  @override
  String get verseStudyEmptyBody =>
      'The Strong\'s lexicon, the grammar and every place it appears in the Scriptures open here.';

  @override
  String get verseStudyEmptyTitle => 'Tap an original word';

  @override
  String get verseStudyEyebrow => 'In the original';

  @override
  String get verseStudyFirst => 'first';

  @override
  String verseStudyGlossCount(String gloss, int count) {
    return '$gloss · $count×';
  }

  @override
  String get verseStudyGoToText => 'Go to text';

  @override
  String get verseStudyInThisBook => 'In this book — in canonical order.';

  @override
  String get verseStudyInThisVerse => 'In this verse';

  @override
  String get verseStudyLast => 'last';

  @override
  String get verseStudyLemma => 'Lemma';

  @override
  String get verseStudyListenLemma => 'Hear the original';

  @override
  String get verseStudyLoadFailed => 'Couldn\'t load the original.';

  @override
  String get verseStudyLoading => 'Opening the lexicon…';

  @override
  String get verseStudyMorphTap => 'Tap a term to explain it';

  @override
  String get verseStudyNeedsRestart =>
      'Close and reopen the app to load the original.';

  @override
  String get verseStudyNoCrossRefs =>
      'No catalogued connections for this verse.';

  @override
  String get verseStudyNoData => 'No original-language data for this verse.';

  @override
  String get verseStudyNoOtherHits => 'No other occurrences in this range.';

  @override
  String get verseStudyNotLiteral =>
      'The Tradução Brasileira doesn\'t render this form literally in this verse.';

  @override
  String verseStudyOccurrencesIn(String book) {
    return 'Occurrences in $book';
  }

  @override
  String get verseStudyOnlyHere => 'Only in this verse in the index.';

  @override
  String verseStudyOriginalForm(String lang) {
    return 'Form in $lang';
  }

  @override
  String get verseStudyOtherBooks => 'In other books';

  @override
  String get verseStudyOtherBooksBody =>
      'The first appearance in each book, in canonical order.';

  @override
  String get verseStudyParticleNearby =>
      'This particle appears thousands of times. Below are the forms near this verse.';

  @override
  String verseStudyParticleNote(int count) {
    return 'Grammatical particle · $count forms in the canon. The meaning lies in the noun or verb it goes with.';
  }

  @override
  String verseStudySpan(int count, String first, String last) {
    return '$count places · from $first to $last';
  }

  @override
  String get verseStudyTabLinks => 'Links';

  @override
  String verseStudyTabLinksCount(int count) {
    return 'Links · $count';
  }

  @override
  String get verseStudyTabUses => 'Uses';

  @override
  String verseStudyTabUsesCount(int count) {
    return 'Uses · $count';
  }

  @override
  String get verseStudyTabWord => 'Word';

  @override
  String get verseStudyThisForm => 'This form';

  @override
  String get verseStudyTranslations => 'How the TB translates it';

  @override
  String verseStudyTranslationsAlso(String list) {
    return 'Also: $list';
  }

  @override
  String get verseStudyTranslationsBody =>
      'The same original word shows up with these senses in the Tradução Brasileira.';

  @override
  String verseStudyTranslationsHere(String word) {
    return 'Here: $word';
  }

  @override
  String get verseStudyVerseUnavailable =>
      'This verse isn\'t available in this translation.';

  @override
  String get verseStudyViewInterlinear => 'Interlinear';

  @override
  String get verseStudyViewVerse => 'Verse';

  @override
  String get walkCountdownDays => 'days';

  @override
  String get walkCountdownHours => 'hours';

  @override
  String get walkCountdownLabel => 'Opens in';

  @override
  String get walkCountdownMinutes => 'min';

  @override
  String get walkCountdownSeconds => 'sec';

  @override
  String get walkCrowdEmpty => 'Nobody has joined yet.\nBe the first.';

  @override
  String get walkCrowdHeader => 'Who\'s walking together';

  @override
  String get walkCrowdListSubtitle => 'Tap someone to see their profile.';

  @override
  String walkTogetherDayOf(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String walkTogetherDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in the same rhythm',
      one: '1 day in the same rhythm',
    );
    return '$_temp0';
  }

  @override
  String get walkTogetherInvite => 'Invite someone';

  @override
  String get walkTogetherJoin => 'Count me in';

  @override
  String get walkTogetherKicker => 'Season';

  @override
  String get walkTogetherOpen => 'Open the calendar';

  @override
  String walkTogetherPitch(int count) {
    return '$count days · one scene a day.';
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
    return 'No googling: how many Magi visited Jesus?\n\nIf you said three… the Bible doesn\'t say. 😏 (Matthew 2:1)\n\nJoin me for $title on Stway? You read the scene, and the quiz catches you on the detail.\n$pitch\nStarts $start.\n\n$url';
  }

  @override
  String walkTogetherStartsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Starts in $days days',
      one: 'Starts tomorrow',
      zero: 'Starts today',
    );
    return '$_temp0';
  }

  @override
  String walkTogetherToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count did today\'s scene',
      one: '1 did today\'s scene',
      zero: 'nobody has done today\'s scene yet',
    );
    return '$_temp0';
  }

  @override
  String walkTogetherWalkers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilgrims',
      one: '1 pilgrim',
      zero: 'Nobody yet',
    );
    return '$_temp0';
  }

  @override
  String get waveCta => 'Wave';

  @override
  String get waveKindCheer => 'Hang in there, the group is with you';

  @override
  String get waveKindMiss => 'We miss you';

  @override
  String get waveKindPlan => 'Join the plan with us?';

  @override
  String get waveKindPray => 'I\'m praying for you';

  @override
  String get waveKindStudy => 'Come walk with the group';

  @override
  String waveSheetSubtitle(String name) {
    return 'Pick a message. It reaches $name as a notification.';
  }

  @override
  String get webRedeemDone =>
      'Peregrino+ is on. Your website subscription is now on your account.';

  @override
  String webRedeemExpired(String email) {
    return 'The link expired. A new one was sent to $email.';
  }

  @override
  String get webRedeemFailed =>
      'Couldn\'t turn on your website subscription. Try again in a moment.';

  @override
  String get webRedeemInvalid =>
      'This activation link is no longer valid. If you already used it, Peregrino+ is on your account.';

  @override
  String get webRedeemNeedsAccount =>
      'Sign in, then tap the link again to turn on your website Peregrino+.';

  @override
  String get webRedeemOtherAccount =>
      'This website subscription is already linked to another Stway account.';

  @override
  String get weeklyReviewDoneBody =>
      'Review done. There\'s another one next week.';

  @override
  String weeklyReviewEmptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Do at least $count new scenes in the week to get the review.',
      one: 'Do at least 1 new scene in the week to get the review.',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReviewEmptyTitle => 'No review yet';

  @override
  String weeklyReviewHeadline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes this week',
      one: '1 scene this week',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReviewInsightsHeader => 'Each scene\'s “Today:”';

  @override
  String get weeklyReviewIntro =>
      'Tap a scene to reread its “Today:”, then answer 3 questions about them.';

  @override
  String get weeklyReviewMissionIntro =>
      'Three questions from this week\'s scenes.';

  @override
  String get weeklyReviewMissionTitle => 'Weekly review';

  @override
  String get weeklyReviewNoQuestions =>
      'Couldn\'t find these scenes\' questions on the device. Try again online.';

  @override
  String get weeklyReviewPreparing => 'Preparing…';

  @override
  String weeklyReviewRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String weeklyReviewSceneLine(String trail, String scene) {
    return '$trail · $scene';
  }

  @override
  String get weeklyReviewSeePlus => 'See Pilgrim+';

  @override
  String get weeklyReviewStart => 'Answer 3 questions';

  @override
  String get weeklyReviewTitle => 'Weekly review';

  @override
  String weeklyReviewTodayInsight(String insight) {
    return 'Today: $insight';
  }

  @override
  String get weeklyReviewTodayNext => 'Next scene';

  @override
  String weeklyReviewTodayPage(int index, int total) {
    return '$index of $total';
  }

  @override
  String get weeklyReviewTodayPrev => 'Previous scene';

  @override
  String get whatsNew112AtlasBody =>
      'In the Bible tab, see who\'s who and where it is, with a map. Or tap a verse while you read.';

  @override
  String get whatsNew112AtlasTitle => 'Atlas: people and places';

  @override
  String get whatsNew112GesturesBody =>
      'Two new ways to answer: link the words in a scene and stamp the pairs in the Crossing.';

  @override
  String get whatsNew112GesturesTitle => 'Word bridge and Match pairs';

  @override
  String get whatsNew112JourneyBody =>
      'Each Journey stop has the chapter where it happened. Reading it lights it up in the Read tab.';

  @override
  String get whatsNew112JourneyTitle => 'Journey: read where it happened';

  @override
  String get whatsNew112MemoryBody =>
      'Build the verse piece by piece. It comes back on the right day to settle in, and each review keeps your streak.';

  @override
  String get whatsNew112MemoryTitle => 'Memorize: up to +160 steps a day';

  @override
  String get whatsNew112MonthBody =>
      'Boards for steps, days, reading, Companion and Challenge show how far you are from whoever is ahead. On the 2nd, the month becomes a story: podium, Steadfast and Keeper of each book.';

  @override
  String get whatsNew112MonthTitle => 'Caravan: boards and month\'s end';

  @override
  String get whatsNew112ReaderBody =>
      'Just the text on screen. Tap a verse to save, listen, compare or see the original. What you read lights up in the Read tab.';

  @override
  String get whatsNew112ReaderTitle => 'A cleaner Bible reader';

  @override
  String get whatsNew112ScenesBody =>
      'No goal and no daily limit. The day\'s first scene still adds +10 for each day in a row this month.';

  @override
  String get whatsNew112ScenesTitle => 'Every new scene pays in full';

  @override
  String get whatsNew114CodeBody =>
      'Got a code? In your Profile, it unlocks a trail or Peregrino+, with no card and no renewal.';

  @override
  String get whatsNew114CodeTitle => 'I have a code';

  @override
  String get whatsNew114CompanionBody =>
      'Invite someone to walk with you right after your scene. On days you both do the scene, the cord grows and you both earn.';

  @override
  String whatsNew114CompanionTitle(int steps) {
    return 'Companion: +$steps steps a day';
  }

  @override
  String get whatsNewEyebrow => 'What\'s new';

  @override
  String get whatsNewTitle => 'Look what arrived on the path';

  @override
  String get widgetBackToTrail => 'Back to the trail';

  @override
  String get widgetDayDone => 'Day secured';

  @override
  String get widgetKeepStreak => 'Keep your streak';

  @override
  String widgetScenesLeftToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes left today',
      one: '1 scene left today',
    );
    return '$_temp0';
  }

  @override
  String get widgetShortAway => 'Come back today';

  @override
  String get widgetShortSafe => 'Done today';

  @override
  String get widgetStartStreak => 'Start your streak';

  @override
  String get widgetStreakSafe => 'Streak safe today';

  @override
  String widgetTodayTitle(String title) {
    return 'Today: $title';
  }

  @override
  String widgetTomorrowTitle(String title) {
    return 'Tomorrow: $title';
  }

  @override
  String get widgetWeekdayInitials => 'M,T,W,T,F,S,S';

  @override
  String get wordStatBooks => 'Books';

  @override
  String get wordStatChapters => 'Chapters';

  @override
  String get wordStatFavorites => 'Favorites';

  @override
  String get wordStatNotes => 'Notes';

  @override
  String yearReviewAdventWord(int total) {
    return 'of $total Advent days';
  }

  @override
  String yearReviewAnanBook(String book) {
    return '$book was your home this year.';
  }

  @override
  String get yearReviewAnanDays => 'Every lit square is a day you came back.';

  @override
  String get yearReviewAnanFeats =>
      'That is the path of someone who takes the Word seriously.';

  @override
  String get yearReviewAnanGrowth =>
      'That is not luck. It is reading that stayed with you.';

  @override
  String get yearReviewAnanMap => 'Each light is a book you opened this year.';

  @override
  String get yearReviewAnanMode => 'This is where your eye is sharpest.';

  @override
  String get yearReviewAnanStanding =>
      'It is not about beating anyone. It is about not stopping.';

  @override
  String get yearReviewAnanTogether =>
      'Walking together makes the road lighter.';

  @override
  String get yearReviewBookEyebrow => 'The book you visited most';

  @override
  String yearReviewBooksFinishedWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'books finished',
      one: 'book finished',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewCardDays => 'days on the way';

  @override
  String get yearReviewCardPostcards => 'postcards';

  @override
  String get yearReviewCardStreak => 'days in a row';

  @override
  String yearReviewChaptersWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bible chapters read',
      one: 'Bible chapter read',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewCollectionEyebrow => 'Your collection';

  @override
  String yearReviewCollectionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes became postcards',
      one: '1 scene became a postcard',
    );
    return '$_temp0';
  }

  @override
  String yearReviewCompanionWord(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days side by side with $name',
      one: 'day side by side with $name',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewDaypartAfternoon => 'Walks in the afternoon';

  @override
  String get yearReviewDaypartDawn => 'Walks before dawn';

  @override
  String get yearReviewDaypartMorning => 'Walks in the morning';

  @override
  String get yearReviewDaypartNight => 'Walks at night';

  @override
  String yearReviewDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'across $_temp0 of walking';
  }

  @override
  String get yearReviewDaysEyebrow => 'Your year, day by day';

  @override
  String yearReviewDaysWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days on the way',
      one: 'day on the way',
    );
    return '$_temp0';
  }

  @override
  String yearReviewEndBody(String next) {
    return 'Every postcard keeps a passage you read. Here\'s to $next!';
  }

  @override
  String get yearReviewEyebrow => 'Year in review';

  @override
  String get yearReviewFeatsEyebrow => 'Milestones of the year';

  @override
  String get yearReviewFirst => 'The first';

  @override
  String yearReviewGroupLine(String name) {
    return 'Walking with the group $name';
  }

  @override
  String get yearReviewGrowthEyebrow => 'You grew';

  @override
  String yearReviewGrowthLine(String mode, int from, int to) {
    return 'First-try accuracy in $mode: from $from% to $to%';
  }

  @override
  String get yearReviewGrowthWord => 'more points of accuracy';

  @override
  String get yearReviewLatest => 'The latest';

  @override
  String get yearReviewMapEyebrow => 'Your Bible, lit up';

  @override
  String get yearReviewMapFinished => 'finished';

  @override
  String get yearReviewMapPostcard => 'with a postcard';

  @override
  String get yearReviewMapRead => 'read in the Bible';

  @override
  String yearReviewMapTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books lit of 66',
      one: '1 book lit of 66',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewModeEyebrow => 'Where you get it right most';

  @override
  String get yearReviewModeWord => 'right on the first try';

  @override
  String get yearReviewOpen => 'See your year in review';

  @override
  String yearReviewPerfectWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'scenes without a single miss',
      one: 'scene without a single miss',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewPersonaAdvent => 'Advent pilgrim';

  @override
  String get yearReviewPersonaAdventLine =>
      'You waited for Christmas walking, day after day.';

  @override
  String get yearReviewPersonaConstant => 'Steady pilgrim';

  @override
  String get yearReviewPersonaConstantLine =>
      'You came back day after day. That is how one walks.';

  @override
  String get yearReviewPersonaExplorer => 'Explorer of the Scriptures';

  @override
  String get yearReviewPersonaExplorerLine =>
      'You crossed the Bible from end to end.';

  @override
  String yearReviewPersonaEyebrow(String year) {
    return 'Who you were in $year';
  }

  @override
  String get yearReviewPersonaGroup => 'Steady in the group';

  @override
  String get yearReviewPersonaGroupLine =>
      'You walked with others and left no one behind.';

  @override
  String get yearReviewPersonaGrower => 'Growing learner';

  @override
  String get yearReviewPersonaGrowerLine =>
      'Today you understand what you did not at the start of the year.';

  @override
  String get yearReviewPersonaPilgrim => 'Pilgrim on the way';

  @override
  String get yearReviewPersonaPilgrimLine =>
      'Every path begins with the first steps. Yours are taken.';

  @override
  String get yearReviewPersonaReader => 'Reader of the Word';

  @override
  String get yearReviewPersonaReaderLine =>
      'You read chapter by chapter, unhurried.';

  @override
  String get yearReviewPhraseEyebrow => 'The line that stayed';

  @override
  String yearReviewPostcards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count postcards',
      one: '1 postcard',
    );
    return '$_temp0';
  }

  @override
  String yearReviewPostcardsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'postcards along the way',
      one: 'postcard along the way',
    );
    return '$_temp0';
  }

  @override
  String yearReviewRecognitionsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'times someone recognized your walk',
      one: 'time someone recognized your walk',
    );
    return '$_temp0';
  }

  @override
  String yearReviewSealsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Steady seals in the group',
      one: 'Steady seal in the group',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewShareCta => 'Share my year';

  @override
  String get yearReviewShareEyebrow => 'Your year in one card';

  @override
  String get yearReviewShareSlide => 'Share';

  @override
  String yearReviewShareText(String year, String link) {
    return 'My walk through the Bible in $year, scene by scene, on STWAY: $link';
  }

  @override
  String get yearReviewStandingEyebrow => 'In the Caravan';

  @override
  String yearReviewStandingLine(String month, int pct, int total) {
    return 'In $month, you were among the top $pct% who walked the most, out of $total pilgrims.';
  }

  @override
  String yearReviewStandingTop(int pct) {
    return 'Top $pct%';
  }

  @override
  String get yearReviewTap => 'Tap to continue';

  @override
  String yearReviewTitle(String year) {
    return 'Your walk in $year';
  }

  @override
  String get yearReviewTogetherEyebrow => 'You didn\'t walk alone';

  @override
  String yearReviewTopMonthLine(String month) {
    return 'Strongest month: $month';
  }

  @override
  String yearReviewTrailsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trails completed',
      one: 'trail completed',
    );
    return '$_temp0';
  }

  @override
  String yearReviewVersesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'verses kept by heart',
      one: 'verse kept by heart',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewVideoCta => 'Share as a video';

  @override
  String get yearReviewVideoRendering => 'Putting together your year video…';

  @override
  String yearReviewYearStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day',
    );
    return 'Longest run: $_temp0';
  }
}
