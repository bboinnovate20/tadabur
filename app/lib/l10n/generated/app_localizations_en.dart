// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get accountKeepTitle => 'Keep your goals and bookmarks';

  @override
  String get accountKeepBody => 'Sign in to keep them on any phone.';

  @override
  String get accountGoogle => 'Continue with Google';

  @override
  String get accountNotNow => 'Not now';

  @override
  String get accountSignInFailed => 'Couldn\'t sign in. Try again.';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String get accountSynced => 'Synced';

  @override
  String get accountSyncing => 'Syncing…';

  @override
  String get accountSyncFailed => 'Couldn\'t sync. Trying again soon.';

  @override
  String get accountSyncNow => 'Sync now';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountDelete => 'Delete my synced data';

  @override
  String get accountDeleteTitle => 'Delete your synced data?';

  @override
  String get accountDeleteBody =>
      'Your goals, bookmarks and reading are removed from your account. This phone keeps its own.';

  @override
  String get accountDeleteConfirm => 'Delete';

  @override
  String get appTitle => 'Tadabr';

  @override
  String get tabHome => 'Home';

  @override
  String get tabQuran => 'Quran';

  @override
  String get tabHadith => 'Hadith';

  @override
  String get tabCommunity => 'Community';

  @override
  String get onbContinue => 'Continue';

  @override
  String get onbSkip => 'Skip';

  @override
  String get onbBack => 'Back';

  @override
  String get onbNotNow => 'Not now';

  @override
  String get onbMaybeLater => 'Maybe later';

  @override
  String get onbWelcomeTagline =>
      'A little deen every day. Reflect on it, and grow with the people you love.';

  @override
  String get onbWelcomeBegin => 'Bismillah, let\'s begin';

  @override
  String get onbWelcomeHaveAccount => 'I already have an account';

  @override
  String get onbAccountsLater => 'Signing in comes in a later update.';

  @override
  String get onbNameGuide =>
      'Assalamu alaikum! I\'m here to help you build a little daily habit of deen. What should I call you?';

  @override
  String get onbNameLabel => 'What\'s your name?';

  @override
  String get onbNamePlaceholder => 'Your name';

  @override
  String get onbNameHint => 'Only used to greet you.';

  @override
  String get onbMeaningLabel => 'MEANING';

  @override
  String get onbMeaningBearers => 'RIGHTEOUS PEOPLE WHO CARRIED IT';

  @override
  String onbMeaningReviewedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Checked against $count sources',
      one: 'Checked against 1 source',
    );
    return '$_temp0';
  }

  @override
  String get onbLevelTitle => 'Where are you with the Quran right now?';

  @override
  String get onbLevelJustStarting => 'Just starting';

  @override
  String get onbLevelLearningToRead => 'Learning to read';

  @override
  String get onbLevelReadSometimes => 'I read sometimes';

  @override
  String get onbLevelReadEveryDay => 'I read every day';

  @override
  String get onbLevelMemorising => 'I\'m memorising';

  @override
  String get onbLevelRevisingHifz => 'Revising my hifz';

  @override
  String get onbGoalsTitle => 'What would you like to grow in?';

  @override
  String onbGoalsChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count goals chosen',
      one: '1 goal chosen',
      zero: 'No goals chosen',
    );
    return '$_temp0';
  }

  @override
  String onbGoalsContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continue with $count goals',
      one: 'Continue with 1 goal',
      zero: 'Pick at least one',
    );
    return '$_temp0';
  }

  @override
  String get onbGoalReadQuran => 'Read Quran every day';

  @override
  String get onbGoalReadQuranSub => 'A page, or just a few ayat';

  @override
  String get onbGoalAdhkar => 'Morning and evening adhkar';

  @override
  String get onbGoalAdhkarSub => 'From Hisn al-Muslim';

  @override
  String get onbGoalHadith => 'A hadith a day';

  @override
  String get onbGoalHadithSub => 'Sahih Bukhari, Sahih Muslim, etc';

  @override
  String get onbGoalMemorise => 'Memorise Quran';

  @override
  String get onbGoalMemoriseSub => 'Small sections, with revision first';

  @override
  String get onbGoalSunnah => 'Sunnah routines';

  @override
  String get onbGoalSunnahSub => 'Before sleep, leaving home, and more';

  @override
  String get onbTimeTitle => 'How much Quran each day?';

  @override
  String get onbTimeUnit => 'min a day';

  @override
  String onbTimeContinue(String duration) {
    return 'I\'ll do $duration';
  }

  @override
  String get onbGoalKindPages => 'Pages';

  @override
  String get onbGoalKindKhatm => 'Khatm';

  @override
  String get onbGoalKindTime => 'Time';

  @override
  String onbPagesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pages a day',
      one: 'page a day',
    );
    return '$_temp0';
  }

  @override
  String get onbKhatmUnit => 'days';

  @override
  String onbKhatmPace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages a day',
      one: '1 page a day',
    );
    return '$_temp0';
  }

  @override
  String onbGoalPagesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages a day',
      one: '1 page a day',
    );
    return '$_temp0';
  }

  @override
  String onbGoalKhatmLabel(int count) {
    return 'a khatm in $count days';
  }

  @override
  String onbIntentKhatm(int count) {
    return 'A khatm in $count days';
  }

  @override
  String onbDurationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String onbDurationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String onbDurationHoursAndHalf(int whole) {
    return '$whole½ hours';
  }

  @override
  String get onbTaskTitle => 'Your first task';

  @override
  String onbTaskPill(int count) {
    return 'Read $count ayat';
  }

  @override
  String get onbTaskReciter => 'Mahmoud Khalil al-Husary';

  @override
  String get onbTaskRead => 'I\'ve read it';

  @override
  String get onbTaskLater => 'Do this later';

  @override
  String get onbAudioLater => 'Recitation audio comes in a later update.';

  @override
  String get onbRemindTitle => 'When should I remind you?';

  @override
  String get onbRemindFajr => 'After Fajr';

  @override
  String get onbRemindModePrayers => 'After each prayer';

  @override
  String get onbRemindModeCustom => 'At times I choose';

  @override
  String get onbPrayerFajr => 'Fajr';

  @override
  String get onbPrayerDhuhr => 'Dhuhr';

  @override
  String get onbPrayerAsr => 'Asr';

  @override
  String get onbPrayerMaghrib => 'Maghrib';

  @override
  String get onbPrayerIsha => 'Isha';

  @override
  String get onbRemindSelectPrompt => 'Select when you\'d like a reminder.';

  @override
  String get onbRemindPickOne => 'Pick at least one to get reminders.';

  @override
  String get onbRemindAddTime => 'Add a time';

  @override
  String onbRemindRemoveTime(String time) {
    return 'Remove $time';
  }

  @override
  String get onbRemindNudge => 'Nudge me again 30 minutes later';

  @override
  String get onbRemindNudgeSub => 'Only if today\'s goals aren\'t done yet';

  @override
  String get onbRemindAllow => 'Allow notifications';

  @override
  String get onbTogetherTitle => 'Grow together?';

  @override
  String get onbCircleStart => 'Start a circle';

  @override
  String get onbCircleStartSub =>
      'Pick a shared goal, and invite people with a link.';

  @override
  String get onbCircleJoin => 'Join with a code';

  @override
  String get onbCircleJoinButton => 'Join circle';

  @override
  String get onbCirclePrivacy =>
      'Only people in a circle can see and respond to what you share there.';

  @override
  String get onbIntentTitle => 'Before we begin, set your intention';

  @override
  String onbIntentMinutes(String duration) {
    return '$duration a day';
  }

  @override
  String get onbIntentCommit => 'I\'m committed, insha\'Allah';

  @override
  String get onbIntentHold => 'Press and hold';

  @override
  String get onbIntentHolding => 'Keep holding…';

  @override
  String get onbIntentSet => 'Your intention is set';

  @override
  String get onbBadgeEarned => 'Niyyah badge earned';

  @override
  String onbAllSetTitle(String name) {
    return 'You\'re all set, $name';
  }

  @override
  String get onbAllSetIntro =>
      'Here\'s your plan for today. Small and steady, insha\'Allah.';

  @override
  String get onbPlanQuran => 'Read Quran';

  @override
  String onbPlanQuranDone(String passage) {
    return '$passage · done';
  }

  @override
  String get onbPlanAdhkar => 'Morning adhkar';

  @override
  String get onbPlanHadith => 'A hadith';

  @override
  String get onbPlanHadithSub => 'One short hadith';

  @override
  String get onbPlanMemorise => 'Memorise';

  @override
  String get onbPlanMemoriseSub => 'Choose a method when you start';

  @override
  String get onbPlanSunnah => 'Sunnah routines';

  @override
  String get onbPlanSunnahSub => 'Before sleep';

  @override
  String get onbStartDay => 'Start my day';

  @override
  String homeGreeting(String name) {
    return 'Assalamu alaikum, $name';
  }

  @override
  String get homeGreetingNoName => 'Assalamu alaikum';

  @override
  String homeDate(String date, String hijri) {
    return '$date · $hijri';
  }

  @override
  String hijriDate(int day, String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'Muharram',
      'm2': 'Safar',
      'm3': 'Rabi al-Awwal',
      'm4': 'Rabi al-Akhir',
      'm5': 'Jumada al-Ula',
      'm6': 'Jumada al-Akhirah',
      'm7': 'Rajab',
      'm8': 'Shaban',
      'm9': 'Ramadan',
      'm10': 'Shawwal',
      'm11': 'Dhu al-Qadah',
      'm12': 'Dhu al-Hijjah',
      'other': '',
    });
    return '$day $_temp0';
  }

  @override
  String get homeNextPrayer => 'Next prayer';

  @override
  String homePrayerAt(String prayer, String time) {
    return '$prayer at $time';
  }

  @override
  String homeIn(String duration) {
    return 'in $duration';
  }

  @override
  String homeHoursMinutes(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String homeMinutes(int m) {
    return '${m}m';
  }

  @override
  String get homePrayerTimes => 'Prayer times';

  @override
  String get homePrayerMethod => 'Muslim World League';

  @override
  String get homeSetLocation => 'Set location';

  @override
  String get homeDuas => 'Duas';

  @override
  String get homeQibla => 'Qibla';

  @override
  String get homeTasbih => 'Tasbih';

  @override
  String get homeNotes => 'Notes';

  @override
  String get homeMemorise => 'Memorise';

  @override
  String get homeToday => 'Today';

  @override
  String homeDoneCount(int done, int total) {
    return '$done of $total done';
  }

  @override
  String homeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      zero: 'Streak',
    );
    return '$_temp0';
  }

  @override
  String homeStreakTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in total',
      one: '1 day in total',
    );
    return '$_temp0';
  }

  @override
  String get quranTitle => 'Quran';

  @override
  String get quranContinue => 'Continue reading';

  @override
  String get ribbonTitle => 'Ribbon';

  @override
  String get ribbonPlace => 'Place ribbon';

  @override
  String get ribbonRemove => 'Remove ribbon';

  @override
  String ribbonPage(String surah, int page) {
    return '$surah · Page $page';
  }

  @override
  String ribbonAyah(String surah, int ayah) {
    return '$surah · Ayah $ayah';
  }

  @override
  String quranAyahOf(int ayah, int count) {
    return 'Ayah $ayah of $count';
  }

  @override
  String get quranYourReciter => 'Your reciter';

  @override
  String get quranMurattal => 'Murattal';

  @override
  String get quranSurah => 'Surah';

  @override
  String get quranJuz => 'Juz';

  @override
  String get quranPages => 'Pages';

  @override
  String quranAllSurahs(int count) {
    return 'All surahs ($count)';
  }

  @override
  String quranAyahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayahs',
      one: '1 ayah',
    );
    return '$_temp0';
  }

  @override
  String quranAllJuz(int count) {
    return 'All juz ($count)';
  }

  @override
  String quranJuzN(int n) {
    return 'Juz $n';
  }

  @override
  String quranPageN(int n) {
    return 'Page $n';
  }

  @override
  String quranStarts(String surah, String ref, int page) {
    return 'Starts $surah $ref · page $page';
  }

  @override
  String quranPagesCount(int count) {
    return '$count pages · Madinah mushaf';
  }

  @override
  String get quranGoToPage => 'Go to page';

  @override
  String get quranGo => 'Go';

  @override
  String quranDownloadProgress(String done, String total) {
    return '$done of $total MB';
  }

  @override
  String get quranDownloadFailed => 'Couldn\'t download';

  @override
  String get quranTryAgain => 'Try again';

  @override
  String get quranBookmarks => 'Bookmarks';

  @override
  String readerSurahMeta(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayahs',
      one: '1 ayah',
    );
    return '$name · $_temp0';
  }

  @override
  String get readerPlay => 'Play';

  @override
  String get readerSave => 'Save';

  @override
  String get readerSaved => 'Saved';

  @override
  String get readerTafsir => 'Tafsir';

  @override
  String get readerReflect => 'Reflect';

  @override
  String get readerCopy => 'Copy';

  @override
  String get readerCopied => 'Copied';

  @override
  String get readerTranslation => 'Translation';

  @override
  String get readerFontSize => 'Font size';

  @override
  String get readerCopyText => 'Copy text';

  @override
  String get readerSettings => 'Reading settings';

  @override
  String get readerDone => 'Done';

  @override
  String get readerShowTranslation => 'Show translation';

  @override
  String get readerTajweed => 'Tajweed';

  @override
  String get readerTajweedColours => 'Tajweed colours';

  @override
  String get readerColourKey => 'Colour key';

  @override
  String get readerTextSize => 'Text size';

  @override
  String get readerArabic => 'Arabic';

  @override
  String get readerTheme => 'Theme';

  @override
  String get readerLight => 'Light';

  @override
  String get readerSepia => 'Sepia';

  @override
  String get readerDark => 'Dark';

  @override
  String get readerReset => 'Reset to default';

  @override
  String get readerSettingsButton => 'Reading settings';

  @override
  String get goToTitle => 'Go to';

  @override
  String get goToCancel => 'Cancel';

  @override
  String get goToSurahAyah => 'Surah & ayah';

  @override
  String get goToAyah => 'Ayah';

  @override
  String goToButton(String ref) {
    return 'Go to $ref';
  }

  @override
  String goToInfo(String ref, int page, int juz) {
    return '$ref · page $page · Juz $juz';
  }

  @override
  String bookmarksAll(int n) {
    return 'All · $n';
  }

  @override
  String bookmarksAyahs(int n) {
    return 'Ayahs · $n';
  }

  @override
  String bookmarksPages(int n) {
    return 'Pages · $n';
  }

  @override
  String bookmarksHadithDuas(int n) {
    return 'Hadith & duas · $n';
  }

  @override
  String get bookmarksSavedToday => 'Saved today';

  @override
  String get bookmarksSavedYesterday => 'Saved yesterday';

  @override
  String bookmarksSavedOn(String date) {
    return 'Saved $date';
  }

  @override
  String get bookmarksRemove => 'Remove';

  @override
  String get tafsirMeaning => 'Meaning';

  @override
  String get tafsirTitle => 'Tafsir Ibn Kathir';

  @override
  String tafsirHeading(String name, String range) {
    return '$name · $range';
  }

  @override
  String get tafsirCredit => 'Quran Foundation';

  @override
  String get tafsirKeyPoints => 'Key points';

  @override
  String tafsirKeyPointSource(String name, String range) {
    return '$name · $range';
  }

  @override
  String get tafsirMyReflection => 'My reflection';

  @override
  String get tafsirWriteReflection => 'Write a reflection';

  @override
  String get tafsirAddKeyPoint => 'Add to key points';

  @override
  String get tafsirRemove => 'Remove';

  @override
  String get audioNowPlaying => 'Now playing';

  @override
  String audioSpeed(String speed) {
    return '$speed×';
  }

  @override
  String audioAyahOf(int ayah, int count) {
    return 'Ayah $ayah of $count';
  }

  @override
  String get audioPause => 'Pause';

  @override
  String get audioPrevious => 'Previous ayah';

  @override
  String get audioNext => 'Next ayah';

  @override
  String get audioClose => 'Close';

  @override
  String mushafPageJuz(int page, int juz) {
    return 'Page $page · Juz $juz';
  }

  @override
  String mushafPageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String mushafSurahN(int n, String name) {
    return 'Surah $n · $name';
  }

  @override
  String get mushafViewPage => 'Page';

  @override
  String get mushafViewAyah => 'Ayah';

  @override
  String get mushafColourKey => 'Tajweed colours';

  @override
  String get mushafFullScreen => 'Full screen';

  @override
  String get mushafExitFullScreen => 'Exit full screen';

  @override
  String mushafPlayPage(int page) {
    return 'Play page $page';
  }

  @override
  String get mushafBookmarkPage => 'Save page';

  @override
  String get mushafPrinting => 'Madinah mushaf, 1441 printing by DigitalKhatt';

  @override
  String get tajweedGhunnah => 'Ghunnah, ikhfāʾ';

  @override
  String get tajweedGhunnahSub => 'Nasal sound; hidden or merged noon and meem';

  @override
  String get tajweedQuranFoundation => 'Rules: Quran Foundation (quran.com)';

  @override
  String get tajweedTafkhim => 'Tafkhīm';

  @override
  String get tajweedTafkhimSub => 'Heavy letters';

  @override
  String get tajweedQalqalah => 'Qalqalah';

  @override
  String get tajweedQalqalahSub => 'Echo on ق ط ب ج د with sukun';

  @override
  String get tajweedSilent => 'Not pronounced';

  @override
  String get tajweedSilentSub =>
      'Silent letters, and letters merged without ghunnah';

  @override
  String get tajweedMadd2 => 'Madd, 2 counts';

  @override
  String get tajweedMadd2Sub => 'Natural lengthening';

  @override
  String get tajweedMadd246 => 'Madd, 2 · 4 · 6';

  @override
  String get tajweedMadd246Sub => 'Permissible lengthening';

  @override
  String get tajweedMadd45 => 'Madd, 4–5';

  @override
  String get tajweedMadd45Sub => 'Obligatory connected lengthening';

  @override
  String get tajweedMadd6 => 'Madd, 6 counts';

  @override
  String get tajweedMadd6Sub => 'Necessary lengthening';

  @override
  String get readerView => 'View';

  @override
  String get readerViewAyah => 'Ayah by ayah';

  @override
  String get readerViewPage => 'Mushaf page';

  @override
  String get mushafTajweed => 'Tajweed';

  @override
  String get readerShare => 'Share';

  @override
  String get tafsirShamela => 'Read in Shamela';

  @override
  String get discoverTitle => 'Did you know?';

  @override
  String get readerTutorial => 'Tap an ayah for options';

  @override
  String get readerTutorialDone => 'Got it';

  @override
  String get quranReciter => 'Reciter';

  @override
  String get searchHint => 'Search words in the Quran';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchTry => 'Try';

  @override
  String get searchTryPatience => 'verses about patience';

  @override
  String get searchTryRef => '18:10';

  @override
  String get searchTryParents => 'what the Quran says about parents';

  @override
  String searchGoTo(String ref) {
    return 'Go to $ref';
  }

  @override
  String searchOpenSurah(String surah) {
    return 'Open $surah';
  }

  @override
  String searchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayat',
      one: '1 ayah',
    );
    return '$_temp0';
  }

  @override
  String get searchNone => 'No ayat found';

  @override
  String get searchTranslation => 'Saheeh International';

  @override
  String get searchReadInContext => 'Read in context';

  @override
  String searchRemove(String query) {
    return 'Remove $query';
  }

  @override
  String get searchClear => 'Clear';

  @override
  String get mushafTutorial => 'Swipe to turn the page';

  @override
  String get homeRoutineDone => 'Done';

  @override
  String get memoriseMethod => 'Today\'s method';

  @override
  String get memoriseAyahByAyah => 'Ayah by ayah';

  @override
  String get memoriseForBeginners => 'For beginners';

  @override
  String get memoriseForAnyone => 'Any portion';

  @override
  String get memorisePageInThree => 'Page in 3 sections';

  @override
  String get memoriseForDailyPage => 'A steady daily page';

  @override
  String get audioMurattal => 'Murattal';

  @override
  String get audioMore => 'More';

  @override
  String get audioStop => 'Stop';

  @override
  String get readerFont => 'Font';

  @override
  String get scanTitle => 'Scan';

  @override
  String get scanRecord => 'Record';

  @override
  String get scanStop => 'Stop';

  @override
  String get scanSend => 'Send';

  @override
  String get scanDiscard => 'Discard';

  @override
  String get scanRecite => 'Recite an ayah';

  @override
  String scanDownloading(int done, int total) {
    return 'Downloading $done of $total MB';
  }

  @override
  String get scanFinding => 'Finding the ayah';

  @override
  String get scanOffline => 'Connect to the internet and try again';

  @override
  String get scanTryLater => 'Try again later';

  @override
  String get scanNotSetUp => 'Scan isn\'t set up';

  @override
  String get scanNoneFound => 'No ayah found';

  @override
  String get scanCancel => 'Cancel';

  @override
  String get scanMicOff => 'Microphone access is off';

  @override
  String scanFailed(String reason) {
    return 'Couldn\'t finish: $reason';
  }

  @override
  String homeQuranPages(int done, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$target pages',
      one: '1 page',
    );
    return '$done of $_temp0';
  }

  @override
  String homeQuranMinutes(int done, int target) {
    return '$done of $target min';
  }

  @override
  String homeQuranKhatm(int done, int target, int percent) {
    return '$done of $target pages · $percent% of the mushaf';
  }

  @override
  String homeHadithCount(int done, int target) {
    return '$done of $target hadith';
  }

  @override
  String homeThisWeek(String progress) {
    return '$progress this week';
  }

  @override
  String get goalsTitle => 'Goals';

  @override
  String get goalQuran => 'Quran';

  @override
  String get goalHadith => 'Hadith';

  @override
  String get goalNone => 'Not set';

  @override
  String get goalStartAt => 'Start at';

  @override
  String get goalSave => 'Save';

  @override
  String get goalRemove => 'Remove';

  @override
  String get goalHadithDaily => 'Read hadith daily';

  @override
  String goalPagesWeekUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pages a week',
      one: 'page a week',
    );
    return '$_temp0';
  }

  @override
  String goalPagesWeekLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages a week',
      one: '1 page a week',
    );
    return '$_temp0';
  }

  @override
  String goalStartPage(int page, String surah) {
    return 'Page $page · $surah';
  }

  @override
  String get cardsTitle => 'Dua cards';

  @override
  String cardItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get cardNew => 'New dua card';

  @override
  String get cardEdit => 'Edit';

  @override
  String get cardDelete => 'Delete';

  @override
  String cardDeleteConfirm(String name) {
    return 'Delete $name?';
  }

  @override
  String get cardGoalWhen => 'Reminder';

  @override
  String get cardStart => 'Start';

  @override
  String get cardOwnWords => 'Your own words';

  @override
  String get cardQuran => 'Quran';

  @override
  String get cardOwnWordsNote => 'Not from a source';

  @override
  String get cardOwnTitle => 'Title';

  @override
  String get cardOwnText => 'Text';

  @override
  String get cardAdd => 'Add';

  @override
  String get cardUntitled => 'My dua card';

  @override
  String get cardName => 'Name';

  @override
  String get cardItemsTitle => 'Items';

  @override
  String get cardRemoveItem => 'Remove';

  @override
  String get cardRepeat => 'Repeat';

  @override
  String get cardAddFrom => 'Add from';

  @override
  String get cardQuranSource => 'Quran';

  @override
  String get cardSave => 'Save';

  @override
  String get cardPickSurah => 'Surah';

  @override
  String get cardFromAyah => 'From ayah';

  @override
  String get cardToAyah => 'To ayah';

  @override
  String cardItemOf(int n, int total) {
    return 'Item $n of $total';
  }

  @override
  String get cardComplete => 'Complete';

  @override
  String get cardPrevious => 'Previous';

  @override
  String get cardNext => 'Next';

  @override
  String get cardAddTo => 'Add to dua card';

  @override
  String get cardNewWithAyah => 'New dua card with this';

  @override
  String cardAddToCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add to $count cards',
      one: 'Add to 1 card',
      zero: 'Add',
    );
    return '$_temp0';
  }

  @override
  String get cardOpen => 'Open card';

  @override
  String get cardSend => 'Send';

  @override
  String cardSendText(String from, String name, String link, String code) {
    return '$from sent you a dua card: $name\n$link\nOr in Tadabr, add it with the code $code';
  }

  @override
  String cardSendTextNoName(String name, String link, String code) {
    return 'A dua card for you: $name\n$link\nOr in Tadabr, add it with the code $code';
  }

  @override
  String get cardSendFailed => 'Couldn\'t send it. Check your connection.';

  @override
  String get cardSendLimit =>
      'You\'ve sent many cards today. Try again tomorrow.';

  @override
  String cardSentBy(String name) {
    return '$name sent you a dua card';
  }

  @override
  String get cardForYou => 'A dua card for you';

  @override
  String cardFrom(String name) {
    return 'From $name';
  }

  @override
  String get cardAddMine => 'Add to my cards';

  @override
  String get cardAddWithCode => 'Add with a code';

  @override
  String get cardCodeHint => 'ABCD-EFGH';

  @override
  String get cardOpenCode => 'Open';

  @override
  String get cardCodeNotFound => 'No card has this code.';

  @override
  String get cardOpenFailed =>
      'Couldn\'t open the card. Check your connection.';

  @override
  String get reminderTitle => 'Reminders';

  @override
  String get routineReminderTitle => 'Routine reminder time';

  @override
  String get routineReminderHint =>
      'When you\'ll be notified about your routine';

  @override
  String get reminderGeneral => 'Routine time';

  @override
  String get reminderOwn => 'Custom time';

  @override
  String get reminderAdd => 'Add time';

  @override
  String get reminderRemove => 'Remove';

  @override
  String get reminderAroundPrayer => 'Around a prayer';

  @override
  String get reminderAtTime => 'At a time';

  @override
  String get reminderBefore => 'Before';

  @override
  String get reminderAfterLabel => 'After';

  @override
  String reminderAfter(String prayer) {
    return 'After $prayer';
  }

  @override
  String reminderMinAfter(int minutes, String prayer) {
    return '$minutes min after $prayer';
  }

  @override
  String reminderMinBefore(int minutes, String prayer) {
    return '$minutes min before $prayer';
  }

  @override
  String get reminderSave => 'Save';

  @override
  String get hadithTab => 'Hadith';

  @override
  String get duasTab => 'Duas';

  @override
  String get hadithBooks => 'Books';

  @override
  String hadithCount(int count) {
    return '$count hadith';
  }

  @override
  String get hadithOfTheDay => 'Hadith of the day';

  @override
  String hadithRef(String book, String n) {
    return '$book $n';
  }

  @override
  String get duaTopics => 'Topics';

  @override
  String get viewAll => 'View all';

  @override
  String get duasFromHadith => 'From hadith';

  @override
  String get duasDaily => 'Daily';

  @override
  String get dailyReference => 'Reference';

  @override
  String get dailyCredit =>
      'Hisn al-Muslim, Sa\'id al-Qahtani. Arabic and English: sunnah.com';

  @override
  String get duaByBook => 'By book';

  @override
  String duaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duas',
      one: '1 dua',
    );
    return '$_temp0';
  }

  @override
  String get hadithChapters => 'Chapters';

  @override
  String hadithRange(int first, int last) {
    return 'Hadith $first–$last';
  }

  @override
  String get hadithOnSunnah => 'sunnah.com';

  @override
  String get duaNotReviewed => 'Not reviewed yet';

  @override
  String get duaFoundIn => 'Found in';

  @override
  String get tafsirWholePassage => 'Read the whole passage';

  @override
  String get searchFromBooks => 'From the books';

  @override
  String get searchBooksLoading => 'Searching the books';

  @override
  String get searchBooksBusy => 'Book search is busy. Try again later.';

  @override
  String get searchBooksOffline => 'Book search needs the internet';

  @override
  String get searchOnQaf => 'Qaf';

  @override
  String get searchPrintedPage => 'Printed page';

  @override
  String get searchBooksCredit =>
      'Passages quoted from Qaf (qaf.ai), from the books named above.';

  @override
  String get askHint => 'Ask anything';

  @override
  String askFoundOn(String kinds, String question) {
    return '$kinds on “$question”';
  }

  @override
  String askLimitReached(int count) {
    return 'You\'ve asked $count questions this week. Ask again in a few days.';
  }

  @override
  String get askKindQuran => 'Quran';

  @override
  String get askKindHadith => 'hadith';

  @override
  String get askKindBooks => 'books';

  @override
  String askAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String get hadithSearchHint => 'Search hadith';

  @override
  String get hadithNone => 'No hadith found';

  @override
  String get reminderRoutineReady => 'Today\'s routine is ready';

  @override
  String reminderPrayerTime(String prayer) {
    return 'Time for $prayer';
  }

  @override
  String get reminderBegin => 'Begin';

  @override
  String get reminderLater => 'In 10 minutes';

  @override
  String get reminderClose => 'Close';

  @override
  String get reminderPrayers => 'Prayer times';

  @override
  String get reminderFullScreen => 'Full screen';

  @override
  String get reminderFullScreenSub => 'Over the lock screen';

  @override
  String get reminderAllow => 'Allow';

  @override
  String get reminderExact => 'Alarms on the minute';

  @override
  String get reminderAskTitle => 'Full-screen reminders';

  @override
  String get reminderAskTurnOn => 'Turn on';

  @override
  String get reminderNotNow => 'Not now';

  @override
  String get widgetsTitle => 'Home-screen widgets';

  @override
  String get widgetsAdd => 'Add';

  @override
  String get widgetsByHand => 'Add it from your home screen\'s widgets';

  @override
  String get duaOfDay => 'Dua of the day';

  @override
  String get duaBismillah => 'Bismillah';

  @override
  String get lookbackTitle => 'Look-backs';

  @override
  String get lookbackOne => 'Look-back';

  @override
  String lookbackHijriYear(String year) {
    return '$year AH';
  }

  @override
  String get lookbackKindHijri => 'Hijri year';

  @override
  String get lookbackKindYear => 'Year';

  @override
  String lookbackCheck(String date) {
    return 'Check back on $date';
  }

  @override
  String lookbackMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes with the Quran',
      one: 'minute with the Quran',
    );
    return '$_temp0';
  }

  @override
  String lookbackPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pages read',
      one: 'page read',
    );
    return '$_temp0';
  }

  @override
  String lookbackGoalDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days your Quran goal was met',
      one: 'day your Quran goal was met',
    );
    return '$_temp0';
  }

  @override
  String lookbackGoalWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'weeks your Quran goal was met',
      one: 'week your Quran goal was met',
    );
    return '$_temp0';
  }

  @override
  String get lookbackKhatm => 'of your khatm';

  @override
  String get lookbackKhatmDone => 'Khatm complete';

  @override
  String get lookbackSurahs => 'Your surahs';

  @override
  String lookbackActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'active days',
      one: 'active day',
    );
    return '$_temp0';
  }

  @override
  String get lookbackStreak => 'days, your longest streak';

  @override
  String get lookbackPrayer => 'You read most after';

  @override
  String get lookbackSaved => 'Surah you saved most from';

  @override
  String lookbackSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayat saved',
      one: '1 ayah saved',
    );
    return '$_temp0';
  }

  @override
  String get lookbackBooks => 'Hadith books you read most';

  @override
  String get lookbackHadith => 'The hadith you read most';

  @override
  String lookbackHadithDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'on $count days',
      one: 'on 1 day',
    );
    return '$_temp0';
  }

  @override
  String get lookbackBadges => 'Badges earned';

  @override
  String get lookbackMonths => 'Pages each month';

  @override
  String lookbackSoFar(String year) {
    return 'So far in $year';
  }

  @override
  String lookbackHadithRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hadith',
      one: 'hadith',
    );
    return '$_temp0';
  }

  @override
  String lookbackMinutesShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes',
      one: 'minute',
    );
    return '$_temp0';
  }

  @override
  String get lookbackNext => 'Next';

  @override
  String get lookbackPrevious => 'Previous';

  @override
  String get hadithOpenChapter => 'Open chapter';

  @override
  String get hadithOpen => 'Open hadith';

  @override
  String get hadithPrevious => 'Previous';

  @override
  String get hadithNext => 'Next';

  @override
  String get hadithChapterFailed => 'This chapter couldn\'t be opened';

  @override
  String get searchTheBooks => 'Search the books';

  @override
  String get searchBooksNone => 'Nothing found in the books';

  @override
  String goalSessionPages(int done, int target) {
    return '$done of $target pages';
  }

  @override
  String goalSessionMinutes(int done, int target) {
    return '$done of $target min';
  }

  @override
  String get goalContinueLater => 'Continue later';

  @override
  String goalSessionMissed(int done, int target) {
    return 'Missed: $done of $target pages';
  }

  @override
  String get goalMissedTitle => 'Missed pages';

  @override
  String goalMissedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages from earlier days',
      one: '1 page from earlier days',
    );
    return '$_temp0';
  }

  @override
  String get goalMissedReadNow => 'Read now';

  @override
  String get goalMissedLater => 'Later';

  @override
  String get goalAlhamdulillah => 'Alhamdulillah';

  @override
  String get goalBarakallah => 'Barakallahu fihi';

  @override
  String get notifCardTitle => 'Turn on notifications';

  @override
  String notifCardPrayers(String prayers) {
    return 'Reminders after $prayers';
  }

  @override
  String get notifCardTimes => 'Reminders for your routine';

  @override
  String get notifCardTurnOn => 'Turn on';

  @override
  String ramadanTitle(int year) {
    return 'Ramadan $year';
  }

  @override
  String ramadanDaysUntil(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days until Ramadan',
      one: 'day until Ramadan',
    );
    return '$_temp0';
  }

  @override
  String get ramadanTonight => 'Begins tonight';

  @override
  String ramadanExpected(String date) {
    return 'Expected $date';
  }

  @override
  String ramadanDay(int day, int length) {
    return 'Day $day of $length';
  }

  @override
  String get ramadanLastTen => 'The last ten nights';

  @override
  String get ramadanSuhoorEnds => 'Suhoor ends';

  @override
  String get ramadanIftar => 'Iftar';

  @override
  String goalHadithRef(String book, int chapter, int n) {
    return '$book · Book $chapter, Hadith $n';
  }

  @override
  String get homeBeginReading => 'Begin your Quran reading';

  @override
  String goalSessionMinutesLabel(int count) {
    return '$count minutes a day';
  }

  @override
  String get tabRoutine => 'Routine';

  @override
  String readerPullNext(String surah) {
    return 'Pull for $surah';
  }

  @override
  String readerReleaseNext(String surah) {
    return 'Release for $surah';
  }

  @override
  String readerPageEnd(int page) {
    return 'End of page $page';
  }

  @override
  String get routineMode => 'Routine mode';

  @override
  String get routineNormalQuran => 'Normal Quran';

  @override
  String get routineContinueNormal => 'Continue in normal mode';

  @override
  String goalMissedPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return 'Missed: $_temp0';
  }

  @override
  String get readerTranslationPick => 'Translation';

  @override
  String get readerTransliteration => 'Transliteration';

  @override
  String get readerReciter => 'Reciter';

  @override
  String get readerTafsirPick => 'Tafsir';

  @override
  String get playerUnderArabic => 'Under the Arabic';

  @override
  String get playerLineNone => 'Nothing';

  @override
  String get playerSettings => 'Player settings';

  @override
  String get tafsirChange => 'Change';

  @override
  String get bookmarksLocalTitle => 'Saved on this phone';

  @override
  String get bookmarksLocalBody => 'Your bookmarks are kept on this phone.';

  @override
  String get bookmarksLocalOk => 'OK';

  @override
  String estimateDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finish in $count days',
      one: 'Finish in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get estimateOneMonth => 'Finish in 1 month';

  @override
  String estimateMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finish in about $count months',
      one: 'Finish in about 1 month',
    );
    return '$_temp0';
  }

  @override
  String estimateYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finish in about $count years',
      one: 'Finish in about 1 year',
    );
    return '$_temp0';
  }

  @override
  String estimatePagesADay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'About $count pages a day',
      one: 'About 1 page a day',
    );
    return '$_temp0';
  }

  @override
  String get cardDuaKind => 'Dua';

  @override
  String get cardDailyKind => 'Hisn al-Muslim';

  @override
  String get cardDuaSource => 'Duas';

  @override
  String get cardDailySource => 'Daily duas';

  @override
  String get cardPickDua => 'Add a dua';

  @override
  String get cardSearchDuas => 'Search duas';

  @override
  String get cardNoDuas => 'No duas found';

  @override
  String get routineAdd => 'Add to routine';

  @override
  String get routineTitle => 'Routine';

  @override
  String get yourRoutine => 'Your Routine';

  @override
  String get routineDaily => 'Daily';

  @override
  String get routineWeekly => 'Weekly';

  @override
  String get routineRemove => 'Remove from routine';

  @override
  String get routineSave => 'Save';

  @override
  String get routineNone => 'Not in a routine';

  @override
  String cardsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'cards',
      one: 'card',
      zero: 'No cards yet',
    );
    return '$_temp0';
  }

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeTahajjud => 'Tahajjud';

  @override
  String get themeFajrClay => 'Fajr Clay';

  @override
  String get communityPrivate => 'Private';

  @override
  String get communityEvents => 'Events';

  @override
  String get communityPrivateLater => 'Private circles are not here yet.';

  @override
  String get communityAll => 'All';

  @override
  String get communityThisWeek => 'This week';

  @override
  String get communityLater => 'Later';

  @override
  String get communityNoneWeek => 'Nothing this week yet.';

  @override
  String get communityShare => 'Share an event';

  @override
  String get communityPost => 'Post event';

  @override
  String get communityClose => 'Close';

  @override
  String get communityName => 'Event name';

  @override
  String get communityType => 'Type';

  @override
  String get communityDate => 'Date';

  @override
  String get communityTime => 'Time';

  @override
  String get communityAddDate => 'Add a date';

  @override
  String get communityAddTime => 'Add a time';

  @override
  String get communitySetTime => 'A set time';

  @override
  String get communityPlace => 'Place';

  @override
  String get communityPlaceHint => 'People will see this on a map.';

  @override
  String get communityAbout => 'About';

  @override
  String get communityAboutHint =>
      'What happens, who it\'s for, anything to bring…';

  @override
  String get communityLink => 'Link';

  @override
  String get communityLinkHint => 'Add a link for sign-up or details';

  @override
  String get communityLinkBad => 'Use a link that starts with https://';

  @override
  String communityNote(String country) {
    return 'Everyone in $country can see this. Keep it to Islamic events, and please be accurate.';
  }

  @override
  String communityEmpty(String country) {
    return 'No events in $country yet. Share one when you know of it.';
  }

  @override
  String get communityLocal =>
      'These stay on this phone until the community server is connected.';

  @override
  String communityGoing(int count) {
    return '$count going';
  }

  @override
  String get communityImGoing => 'I\'m going';

  @override
  String get communityGoingNow => 'Going';

  @override
  String get communityAddCalendar => 'Add to calendar';

  @override
  String get communityOpenMaps => 'Open in Maps';

  @override
  String communityPosted(String name, String when) {
    return 'Posted by $name · $when';
  }

  @override
  String get communityYou => 'you';

  @override
  String get communitySomeone => 'Someone';

  @override
  String get communityToday => 'today';

  @override
  String get communityYesterday => 'yesterday';

  @override
  String communityDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get communityReport => 'Report this event';

  @override
  String get communityReported => 'Reported. Thank you.';

  @override
  String get communityRemove => 'Remove event';

  @override
  String get communityRemoveAsk =>
      'Take this event down? People will no longer see it.';

  @override
  String get communityCancel => 'Cancel';

  @override
  String get communityRequired =>
      'Add the name, the kind of event, a date, a time and a place.';

  @override
  String get communityFailed => 'Couldn\'t reach the community server.';

  @override
  String get communityMissing => 'This event is no longer listed.';

  @override
  String get communityRetry => 'Try again';

  @override
  String get communityOtherCountry => 'Another country';

  @override
  String get communityDuplicateTitle => 'This event is already listed';

  @override
  String communityDuplicateBody(String title) {
    return '$title is already on the list for this day and place.';
  }

  @override
  String get communityOpenExisting => 'Open it';

  @override
  String communityAlsoShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other people also shared this',
      one: '1 other person also shared this',
    );
    return '$_temp0';
  }

  @override
  String get repeatTitle => 'Repeat';

  @override
  String get repeatFrom => 'From';

  @override
  String get repeatTo => 'To';

  @override
  String get repeatThisAyah => 'This ayah';

  @override
  String get repeatWholeSurah => 'Whole surah';

  @override
  String get repeatEachAyah => 'Each ayah';

  @override
  String get repeatRange => 'Whole range';

  @override
  String get repeatWaqf => 'Stop at waqf';

  @override
  String get repeatEachWaqf => 'Each waqf';

  @override
  String repeatTimes(int n) {
    return '$n×';
  }

  @override
  String repeatAyahRange(int from, int to) {
    return 'Ayah $from–$to';
  }

  @override
  String repeatOneAyah(int n) {
    return 'Ayah $n';
  }

  @override
  String audioPieceOf(int n, int total) {
    return 'waqf $n of $total';
  }

  @override
  String audioRound(int n, String total) {
    return '$n of $total';
  }

  @override
  String get tabProfile => 'Profile';

  @override
  String get profileGoals => 'Goals';

  @override
  String get profileProgress => 'Progress';

  @override
  String profileStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: 'No streak yet',
    );
    return '$_temp0';
  }

  @override
  String profileBestStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Best: $count days',
      one: 'Best: 1 day',
    );
    return '$_temp0';
  }

  @override
  String get progressStreak => 'Streak';

  @override
  String get progressCalendar => 'Reading';

  @override
  String get progressWeek => 'Week';

  @override
  String get progressMonth => 'Month';

  @override
  String progressPagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get progressTotals => 'All time';

  @override
  String get progressPagesRead => 'Quran pages read';

  @override
  String get progressTime => 'Time reading Quran';

  @override
  String get progressHadith => 'Hadith read';

  @override
  String get progressMushaf => 'Mushaf covered';

  @override
  String progressMushafValue(int count, int total) {
    return '$count of $total';
  }

  @override
  String progressHours(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String progressMinutes(int count) {
    return '${count}m';
  }

  @override
  String get progressLess => 'Less';

  @override
  String get progressMore => 'More';

  @override
  String get quranFinishedTitle => 'Quran finished';

  @override
  String get atharTitle => 'Athar';

  @override
  String atharCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits',
      one: '1 habit',
    );
    return '$_temp0';
  }

  @override
  String atharAddTitle(String name) {
    return 'Add “$name” to Athar?';
  }

  @override
  String get atharAddBody => 'It leaves your goals. Its record is kept.';

  @override
  String get atharAdd => 'Add to Athar';

  @override
  String get atharAdded => 'Added to Athar';

  @override
  String get atharTimes => 'Times done';

  @override
  String get atharBest => 'Best streak';

  @override
  String get atharVisit => 'Visit Athar';

  @override
  String get atharBackGoals => 'Back to goals';

  @override
  String get atharNone => 'None yet';

  @override
  String get quranFinishedAgain => 'Start again';

  @override
  String get goalsCompleted => 'Completed';

  @override
  String goalMushafRead(int pages, int total) {
    return '$pages of $total pages of the mushaf';
  }

  @override
  String get goalThisWeek => 'This week';

  @override
  String get goalToday => 'Today';

  @override
  String get goalHistory => 'History';

  @override
  String goalDaysMet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Met on $count days',
      one: 'Met on 1 day',
    );
    return '$_temp0';
  }

  @override
  String goalWeeksMet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Met in $count weeks',
      one: 'Met in 1 week',
    );
    return '$_temp0';
  }

  @override
  String get goalEdit => 'Edit';

  @override
  String get goalRead => 'Read';

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'Muharram',
      'm2': 'Safar',
      'm3': 'Rabi al-Awwal',
      'm4': 'Rabi al-Akhir',
      'm5': 'Jumada al-Ula',
      'm6': 'Jumada al-Akhirah',
      'm7': 'Rajab',
      'm8': 'Shaban',
      'm9': 'Ramadan',
      'm10': 'Shawwal',
      'm11': 'Dhu al-Qadah',
      'm12': 'Dhu al-Hijjah',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String shareDaysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
    );
    return '$_temp0';
  }

  @override
  String sharePagesRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pages of the Quran read',
      one: 'page of the Quran read',
    );
    return '$_temp0';
  }

  @override
  String shareOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'on $count days',
      one: 'on 1 day',
    );
    return '$_temp0';
  }

  @override
  String get shareShowName => 'Show my name';

  @override
  String get sharePreviousVerse => 'Previous verse';

  @override
  String get shareNextVerse => 'Next verse';

  @override
  String get shareImage => 'Share image';

  @override
  String get shareAsText => 'Share as text';

  @override
  String get shareLabelHadith => 'Hadith';

  @override
  String get shareLabelDua => 'Dua';

  @override
  String get shareRoutine => 'Daily routine';

  @override
  String shareIn(String period) {
    return 'in $period';
  }

  @override
  String get shareThisWeek => 'this week';

  @override
  String shareSince(String date) {
    return 'Since $date';
  }

  @override
  String get shareAllTimeSince => 'All time since';

  @override
  String get shareThisMonth => 'This month';

  @override
  String get goalsManage => 'Manage goals';

  @override
  String get goalsAdd => 'Add a goal';

  @override
  String get syncNudgeTitle => 'Saved on this phone only';

  @override
  String get syncNudgeGoals => 'Sign in to keep your goals in sync.';

  @override
  String get syncNudgeBookmarks => 'Sign in to keep your bookmarks in sync.';

  @override
  String get syncNudgeClose => 'Close';

  @override
  String get syncNudgeAll =>
      'If the app is removed, your goals, badges and Athar go with it. Sign in to keep them.';

  @override
  String get accountSoon => 'Sign-in comes in an update.';

  @override
  String get accountGuest => 'Guest';

  @override
  String get accountContinue => 'Continue with an account';

  @override
  String get badgesTitle => 'Badges';

  @override
  String badgeDays(int count) {
    return '$count days';
  }

  @override
  String get badgeSurah => 'Surah finished';

  @override
  String get badgeRamadanKhatm => 'Ramadan Khatm';

  @override
  String get badgeRamadanHadith => 'Ramadan Hadith';

  @override
  String badgeHowStreak(int count) {
    return '$count days in a row';
  }

  @override
  String get badgeHowNiyyah => 'Set your intention';

  @override
  String get badgeHowWafa => 'Complete a habit';

  @override
  String get badgeHowSurah => 'Read a surah to the end';

  @override
  String get badgeHowTadabbur => 'Write a reflection';

  @override
  String get badgeHowKhatm => 'Finish the whole Quran for the first time';

  @override
  String get badgeHowRamadanKhatm => 'Whole Quran in Ramadan';

  @override
  String get badgeHowRamadanHadith => 'A hadith every day';

  @override
  String get badgeNew => 'New badge unlocked';

  @override
  String badgeEarnedOn(String date) {
    return 'Earned · $date';
  }

  @override
  String get badgeClaim => 'Claim badge';

  @override
  String get badgeViewAll => 'View badges';

  @override
  String get badgeHabitDone => 'Habit completed';

  @override
  String get badgeHabitDoneTitle => 'Habit completed!';

  @override
  String get badgeDayStreak => 'DAY STREAK';

  @override
  String get badgeMilestones => 'Milestones';

  @override
  String get badgeQuranGroup => 'Quran';

  @override
  String badgeHabits(int count) {
    return '$count habits';
  }

  @override
  String badgeHadithCount(int count) {
    return '$count hadith';
  }

  @override
  String badgeHowHabits(int count) {
    return 'Complete habits $count times';
  }

  @override
  String badgeHowHadith(int count) {
    return 'Read $count hadith';
  }

  @override
  String get badgeJuz => 'First Juzʾ';

  @override
  String get badgeHowJuz => 'Read 20 pages of the mushaf';

  @override
  String get badgeKahf => 'Al-Kahf on Friday';

  @override
  String get badgeHowKahf => 'Read Surat al-Kahf on a Friday';

  @override
  String get badgeHowAhlQuran => 'Finish the Quran 5 times';

  @override
  String get badgeCard => 'First dua card';

  @override
  String get badgeHowCard => 'Make a dua card';

  @override
  String get badgeBack => 'Welcome back';

  @override
  String get badgeHowBack => 'Return to a habit after 7 days away';

  @override
  String get badgeBackButton => 'Back';

  @override
  String get badgeAchievements => 'Achievements';

  @override
  String get badgeRamadan => 'Ramadan';

  @override
  String get badgeOpensInRamadan => 'Opens in Ramadan';

  @override
  String badgeCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String goalDeleteTitle(String name) {
    return 'Delete “$name” permanently?';
  }

  @override
  String get goalDeleteBody =>
      'Everything recorded for it is deleted too and can\'t be recovered. Badges you\'ve earned stay.';

  @override
  String get goalDeleteConfirm => 'Yes, delete permanently';

  @override
  String get goalDeleteCancel => 'Cancel';
}
