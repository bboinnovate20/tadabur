import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @accountKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your goals and bookmarks'**
  String get accountKeepTitle;

  /// No description provided for @accountKeepBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep them on any phone.'**
  String get accountKeepBody;

  /// No description provided for @accountGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get accountGoogle;

  /// No description provided for @accountNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get accountNotNow;

  /// No description provided for @accountSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Try again.'**
  String get accountSignInFailed;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignIn;

  /// No description provided for @accountSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get accountSynced;

  /// No description provided for @accountSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get accountSyncing;

  /// No description provided for @accountSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync. Trying again soon.'**
  String get accountSyncFailed;

  /// No description provided for @accountSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get accountSyncNow;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete my synced data'**
  String get accountDelete;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your synced data?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your goals, bookmarks and reading are removed from your account. This phone keeps its own.'**
  String get accountDeleteBody;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get accountDeleteConfirm;

  /// App name shown in the task switcher.
  ///
  /// In en, this message translates to:
  /// **'Tadabr'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get tabQuran;

  /// No description provided for @tabHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get tabHadith;

  /// No description provided for @tabCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get tabCommunity;

  /// No description provided for @onbContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onbContinue;

  /// No description provided for @onbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onbSkip;

  /// No description provided for @onbBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onbBack;

  /// No description provided for @onbNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get onbNotNow;

  /// No description provided for @onbMaybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get onbMaybeLater;

  /// No description provided for @onbWelcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'A little deen every day. Reflect on it, and grow with the people you love.'**
  String get onbWelcomeTagline;

  /// No description provided for @onbWelcomeBegin.
  ///
  /// In en, this message translates to:
  /// **'Bismillah, let\'s begin'**
  String get onbWelcomeBegin;

  /// No description provided for @onbWelcomeHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get onbWelcomeHaveAccount;

  /// No description provided for @onbAccountsLater.
  ///
  /// In en, this message translates to:
  /// **'Signing in comes in a later update.'**
  String get onbAccountsLater;

  /// No description provided for @onbNameGuide.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaikum! I\'m here to help you build a little daily habit of deen. What should I call you?'**
  String get onbNameGuide;

  /// No description provided for @onbNameLabel.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get onbNameLabel;

  /// No description provided for @onbNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get onbNamePlaceholder;

  /// No description provided for @onbNameHint.
  ///
  /// In en, this message translates to:
  /// **'Only used to greet you.'**
  String get onbNameHint;

  /// No description provided for @onbMeaningLabel.
  ///
  /// In en, this message translates to:
  /// **'MEANING'**
  String get onbMeaningLabel;

  /// No description provided for @onbMeaningBearers.
  ///
  /// In en, this message translates to:
  /// **'RIGHTEOUS PEOPLE WHO CARRIED IT'**
  String get onbMeaningBearers;

  /// No description provided for @onbMeaningReviewedSources.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Checked against 1 source} other{Checked against {count} sources}}'**
  String onbMeaningReviewedSources(int count);

  /// No description provided for @onbLevelTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are you with the Quran right now?'**
  String get onbLevelTitle;

  /// No description provided for @onbLevelJustStarting.
  ///
  /// In en, this message translates to:
  /// **'Just starting'**
  String get onbLevelJustStarting;

  /// No description provided for @onbLevelLearningToRead.
  ///
  /// In en, this message translates to:
  /// **'Learning to read'**
  String get onbLevelLearningToRead;

  /// No description provided for @onbLevelReadSometimes.
  ///
  /// In en, this message translates to:
  /// **'I read sometimes'**
  String get onbLevelReadSometimes;

  /// No description provided for @onbLevelReadEveryDay.
  ///
  /// In en, this message translates to:
  /// **'I read every day'**
  String get onbLevelReadEveryDay;

  /// No description provided for @onbLevelMemorising.
  ///
  /// In en, this message translates to:
  /// **'I\'m memorising'**
  String get onbLevelMemorising;

  /// No description provided for @onbLevelRevisingHifz.
  ///
  /// In en, this message translates to:
  /// **'Revising my hifz'**
  String get onbLevelRevisingHifz;

  /// No description provided for @onbGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to grow in?'**
  String get onbGoalsTitle;

  /// No description provided for @onbGoalsChosen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No goals chosen} =1{1 goal chosen} other{{count} goals chosen}}'**
  String onbGoalsChosen(int count);

  /// No description provided for @onbGoalsContinue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Pick at least one} =1{Continue with 1 goal} other{Continue with {count} goals}}'**
  String onbGoalsContinue(int count);

  /// No description provided for @onbGoalReadQuran.
  ///
  /// In en, this message translates to:
  /// **'Read Quran every day'**
  String get onbGoalReadQuran;

  /// No description provided for @onbGoalReadQuranSub.
  ///
  /// In en, this message translates to:
  /// **'A page, or just a few ayat'**
  String get onbGoalReadQuranSub;

  /// No description provided for @onbGoalAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Morning and evening adhkar'**
  String get onbGoalAdhkar;

  /// No description provided for @onbGoalAdhkarSub.
  ///
  /// In en, this message translates to:
  /// **'From Hisn al-Muslim'**
  String get onbGoalAdhkarSub;

  /// No description provided for @onbGoalHadith.
  ///
  /// In en, this message translates to:
  /// **'A hadith a day'**
  String get onbGoalHadith;

  /// No description provided for @onbGoalHadithSub.
  ///
  /// In en, this message translates to:
  /// **'Sahih Bukhari, Sahih Muslim, etc'**
  String get onbGoalHadithSub;

  /// No description provided for @onbGoalMemorise.
  ///
  /// In en, this message translates to:
  /// **'Memorise Quran'**
  String get onbGoalMemorise;

  /// No description provided for @onbGoalMemoriseSub.
  ///
  /// In en, this message translates to:
  /// **'Small sections, with revision first'**
  String get onbGoalMemoriseSub;

  /// No description provided for @onbGoalSunnah.
  ///
  /// In en, this message translates to:
  /// **'Sunnah routines'**
  String get onbGoalSunnah;

  /// No description provided for @onbGoalSunnahSub.
  ///
  /// In en, this message translates to:
  /// **'Before sleep, leaving home, and more'**
  String get onbGoalSunnahSub;

  /// No description provided for @onbTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'How much Quran each day?'**
  String get onbTimeTitle;

  /// No description provided for @onbTimeUnit.
  ///
  /// In en, this message translates to:
  /// **'min a day'**
  String get onbTimeUnit;

  /// No description provided for @onbTimeContinue.
  ///
  /// In en, this message translates to:
  /// **'I\'ll do {duration}'**
  String onbTimeContinue(String duration);

  /// No description provided for @onbGoalKindPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get onbGoalKindPages;

  /// No description provided for @onbGoalKindKhatm.
  ///
  /// In en, this message translates to:
  /// **'Khatm'**
  String get onbGoalKindKhatm;

  /// No description provided for @onbGoalKindTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get onbGoalKindTime;

  /// No description provided for @onbPagesUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{page a day} other{pages a day}}'**
  String onbPagesUnit(int count);

  /// No description provided for @onbKhatmUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get onbKhatmUnit;

  /// No description provided for @onbKhatmPace.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page a day} other{{count} pages a day}}'**
  String onbKhatmPace(int count);

  /// No description provided for @onbGoalPagesLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page a day} other{{count} pages a day}}'**
  String onbGoalPagesLabel(int count);

  /// No description provided for @onbGoalKhatmLabel.
  ///
  /// In en, this message translates to:
  /// **'a khatm in {count} days'**
  String onbGoalKhatmLabel(int count);

  /// No description provided for @onbIntentKhatm.
  ///
  /// In en, this message translates to:
  /// **'A khatm in {count} days'**
  String onbIntentKhatm(int count);

  /// No description provided for @onbDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String onbDurationMinutes(int count);

  /// No description provided for @onbDurationHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String onbDurationHours(int count);

  /// No description provided for @onbDurationHoursAndHalf.
  ///
  /// In en, this message translates to:
  /// **'{whole}½ hours'**
  String onbDurationHoursAndHalf(int whole);

  /// No description provided for @onbTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Your first task'**
  String get onbTaskTitle;

  /// No description provided for @onbTaskPill.
  ///
  /// In en, this message translates to:
  /// **'Read {count} ayat'**
  String onbTaskPill(int count);

  /// No description provided for @onbTaskReciter.
  ///
  /// In en, this message translates to:
  /// **'Mahmoud Khalil al-Husary'**
  String get onbTaskReciter;

  /// No description provided for @onbTaskRead.
  ///
  /// In en, this message translates to:
  /// **'I\'ve read it'**
  String get onbTaskRead;

  /// No description provided for @onbTaskLater.
  ///
  /// In en, this message translates to:
  /// **'Do this later'**
  String get onbTaskLater;

  /// No description provided for @onbAudioLater.
  ///
  /// In en, this message translates to:
  /// **'Recitation audio comes in a later update.'**
  String get onbAudioLater;

  /// No description provided for @onbRemindTitle.
  ///
  /// In en, this message translates to:
  /// **'When should I remind you?'**
  String get onbRemindTitle;

  /// No description provided for @onbRemindFajr.
  ///
  /// In en, this message translates to:
  /// **'After Fajr'**
  String get onbRemindFajr;

  /// No description provided for @onbRemindModePrayers.
  ///
  /// In en, this message translates to:
  /// **'After each prayer'**
  String get onbRemindModePrayers;

  /// No description provided for @onbRemindModeCustom.
  ///
  /// In en, this message translates to:
  /// **'At times I choose'**
  String get onbRemindModeCustom;

  /// No description provided for @onbPrayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get onbPrayerFajr;

  /// No description provided for @onbPrayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get onbPrayerDhuhr;

  /// No description provided for @onbPrayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get onbPrayerAsr;

  /// No description provided for @onbPrayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get onbPrayerMaghrib;

  /// No description provided for @onbPrayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get onbPrayerIsha;

  /// No description provided for @onbRemindSelectPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select when you\'d like a reminder.'**
  String get onbRemindSelectPrompt;

  /// No description provided for @onbRemindPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one to get reminders.'**
  String get onbRemindPickOne;

  /// No description provided for @onbRemindAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get onbRemindAddTime;

  /// No description provided for @onbRemindRemoveTime.
  ///
  /// In en, this message translates to:
  /// **'Remove {time}'**
  String onbRemindRemoveTime(String time);

  /// No description provided for @onbRemindNudge.
  ///
  /// In en, this message translates to:
  /// **'Nudge me again 30 minutes later'**
  String get onbRemindNudge;

  /// No description provided for @onbRemindNudgeSub.
  ///
  /// In en, this message translates to:
  /// **'Only if today\'s goals aren\'t done yet'**
  String get onbRemindNudgeSub;

  /// No description provided for @onbRemindAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get onbRemindAllow;

  /// No description provided for @onbTogetherTitle.
  ///
  /// In en, this message translates to:
  /// **'Grow together?'**
  String get onbTogetherTitle;

  /// No description provided for @onbCircleStart.
  ///
  /// In en, this message translates to:
  /// **'Start a circle'**
  String get onbCircleStart;

  /// No description provided for @onbCircleStartSub.
  ///
  /// In en, this message translates to:
  /// **'Pick a shared goal, and invite people with a link.'**
  String get onbCircleStartSub;

  /// No description provided for @onbCircleJoin.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get onbCircleJoin;

  /// No description provided for @onbCircleJoinButton.
  ///
  /// In en, this message translates to:
  /// **'Join circle'**
  String get onbCircleJoinButton;

  /// No description provided for @onbCirclePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Only people in a circle can see and respond to what you share there.'**
  String get onbCirclePrivacy;

  /// No description provided for @onbIntentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before we begin, set your intention'**
  String get onbIntentTitle;

  /// No description provided for @onbIntentMinutes.
  ///
  /// In en, this message translates to:
  /// **'{duration} a day'**
  String onbIntentMinutes(String duration);

  /// No description provided for @onbIntentCommit.
  ///
  /// In en, this message translates to:
  /// **'I\'m committed, insha\'Allah'**
  String get onbIntentCommit;

  /// No description provided for @onbIntentHold.
  ///
  /// In en, this message translates to:
  /// **'Press and hold'**
  String get onbIntentHold;

  /// No description provided for @onbIntentHolding.
  ///
  /// In en, this message translates to:
  /// **'Keep holding…'**
  String get onbIntentHolding;

  /// No description provided for @onbIntentSet.
  ///
  /// In en, this message translates to:
  /// **'Your intention is set'**
  String get onbIntentSet;

  /// No description provided for @onbBadgeEarned.
  ///
  /// In en, this message translates to:
  /// **'Niyyah badge earned'**
  String get onbBadgeEarned;

  /// No description provided for @onbAllSetTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set, {name}'**
  String onbAllSetTitle(String name);

  /// No description provided for @onbAllSetIntro.
  ///
  /// In en, this message translates to:
  /// **'Here\'s your plan for today. Small and steady, insha\'Allah.'**
  String get onbAllSetIntro;

  /// No description provided for @onbPlanQuran.
  ///
  /// In en, this message translates to:
  /// **'Read Quran'**
  String get onbPlanQuran;

  /// No description provided for @onbPlanQuranDone.
  ///
  /// In en, this message translates to:
  /// **'{passage} · done'**
  String onbPlanQuranDone(String passage);

  /// No description provided for @onbPlanAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Morning adhkar'**
  String get onbPlanAdhkar;

  /// No description provided for @onbPlanHadith.
  ///
  /// In en, this message translates to:
  /// **'A hadith'**
  String get onbPlanHadith;

  /// No description provided for @onbPlanHadithSub.
  ///
  /// In en, this message translates to:
  /// **'One short hadith'**
  String get onbPlanHadithSub;

  /// No description provided for @onbPlanMemorise.
  ///
  /// In en, this message translates to:
  /// **'Memorise'**
  String get onbPlanMemorise;

  /// No description provided for @onbPlanMemoriseSub.
  ///
  /// In en, this message translates to:
  /// **'Choose a method when you start'**
  String get onbPlanMemoriseSub;

  /// No description provided for @onbPlanSunnah.
  ///
  /// In en, this message translates to:
  /// **'Sunnah routines'**
  String get onbPlanSunnah;

  /// No description provided for @onbPlanSunnahSub.
  ///
  /// In en, this message translates to:
  /// **'Before sleep'**
  String get onbPlanSunnahSub;

  /// No description provided for @onbStartDay.
  ///
  /// In en, this message translates to:
  /// **'Start my day'**
  String get onbStartDay;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaikum, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingNoName.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaikum'**
  String get homeGreetingNoName;

  /// No description provided for @homeDate.
  ///
  /// In en, this message translates to:
  /// **'{date} · {hijri}'**
  String homeDate(String date, String hijri);

  /// A Hijri (Umm al-Qura) date, e.g. 6 Jumada al-Akhirah. month is m1..m12.
  ///
  /// In en, this message translates to:
  /// **'{day} {month, select, m1{Muharram} m2{Safar} m3{Rabi al-Awwal} m4{Rabi al-Akhir} m5{Jumada al-Ula} m6{Jumada al-Akhirah} m7{Rajab} m8{Shaban} m9{Ramadan} m10{Shawwal} m11{Dhu al-Qadah} m12{Dhu al-Hijjah} other{}}'**
  String hijriDate(int day, String month);

  /// No description provided for @homeNextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get homeNextPrayer;

  /// No description provided for @homePrayerAt.
  ///
  /// In en, this message translates to:
  /// **'{prayer} at {time}'**
  String homePrayerAt(String prayer, String time);

  /// No description provided for @homeIn.
  ///
  /// In en, this message translates to:
  /// **'in {duration}'**
  String homeIn(String duration);

  /// No description provided for @homeHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String homeHoursMinutes(int h, int m);

  /// No description provided for @homeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{m}m'**
  String homeMinutes(int m);

  /// No description provided for @homePrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get homePrayerTimes;

  /// No description provided for @homePrayerMethod.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get homePrayerMethod;

  /// No description provided for @homeSetLocation.
  ///
  /// In en, this message translates to:
  /// **'Set location'**
  String get homeSetLocation;

  /// No description provided for @homeDuas.
  ///
  /// In en, this message translates to:
  /// **'Duas'**
  String get homeDuas;

  /// No description provided for @homeQibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get homeQibla;

  /// No description provided for @homeTasbih.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get homeTasbih;

  /// No description provided for @homeNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get homeNotes;

  /// No description provided for @homeMemorise.
  ///
  /// In en, this message translates to:
  /// **'Memorise'**
  String get homeMemorise;

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @homeDoneCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String homeDoneCount(int done, int total);

  /// No description provided for @homeStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Streak} other{{count}-day streak}}'**
  String homeStreak(int count);

  /// No description provided for @homeStreakTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day in total} other{{count} days in total}}'**
  String homeStreakTotal(int count);

  /// No description provided for @quranTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get quranTitle;

  /// No description provided for @quranContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get quranContinue;

  /// No description provided for @ribbonTitle.
  ///
  /// In en, this message translates to:
  /// **'Ribbon'**
  String get ribbonTitle;

  /// No description provided for @ribbonPlace.
  ///
  /// In en, this message translates to:
  /// **'Place ribbon'**
  String get ribbonPlace;

  /// No description provided for @ribbonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove ribbon'**
  String get ribbonRemove;

  /// No description provided for @ribbonPage.
  ///
  /// In en, this message translates to:
  /// **'{surah} · Page {page}'**
  String ribbonPage(String surah, int page);

  /// No description provided for @ribbonAyah.
  ///
  /// In en, this message translates to:
  /// **'{surah} · Ayah {ayah}'**
  String ribbonAyah(String surah, int ayah);

  /// No description provided for @quranAyahOf.
  ///
  /// In en, this message translates to:
  /// **'Ayah {ayah} of {count}'**
  String quranAyahOf(int ayah, int count);

  /// No description provided for @quranYourReciter.
  ///
  /// In en, this message translates to:
  /// **'Your reciter'**
  String get quranYourReciter;

  /// No description provided for @quranMurattal.
  ///
  /// In en, this message translates to:
  /// **'Murattal'**
  String get quranMurattal;

  /// No description provided for @quranSurah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get quranSurah;

  /// No description provided for @quranJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get quranJuz;

  /// No description provided for @quranPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get quranPages;

  /// No description provided for @quranAllSurahs.
  ///
  /// In en, this message translates to:
  /// **'All surahs ({count})'**
  String quranAllSurahs(int count);

  /// No description provided for @quranAyahCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ayah} other{{count} ayahs}}'**
  String quranAyahCount(int count);

  /// No description provided for @quranAllJuz.
  ///
  /// In en, this message translates to:
  /// **'All juz ({count})'**
  String quranAllJuz(int count);

  /// No description provided for @quranJuzN.
  ///
  /// In en, this message translates to:
  /// **'Juz {n}'**
  String quranJuzN(int n);

  /// No description provided for @quranPageN.
  ///
  /// In en, this message translates to:
  /// **'Page {n}'**
  String quranPageN(int n);

  /// No description provided for @quranStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts {surah} {ref} · page {page}'**
  String quranStarts(String surah, String ref, int page);

  /// No description provided for @quranPagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pages · Madinah mushaf'**
  String quranPagesCount(int count);

  /// No description provided for @quranGoToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get quranGoToPage;

  /// No description provided for @quranGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get quranGo;

  /// No description provided for @quranDownloadProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} MB'**
  String quranDownloadProgress(String done, String total);

  /// No description provided for @quranDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download'**
  String get quranDownloadFailed;

  /// No description provided for @quranTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get quranTryAgain;

  /// No description provided for @quranBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get quranBookmarks;

  /// No description provided for @readerSurahMeta.
  ///
  /// In en, this message translates to:
  /// **'{name} · {count, plural, =1{1 ayah} other{{count} ayahs}}'**
  String readerSurahMeta(String name, int count);

  /// No description provided for @readerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get readerPlay;

  /// No description provided for @readerSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get readerSave;

  /// No description provided for @readerSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get readerSaved;

  /// No description provided for @readerTafsir.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get readerTafsir;

  /// No description provided for @readerReflect.
  ///
  /// In en, this message translates to:
  /// **'Reflect'**
  String get readerReflect;

  /// No description provided for @readerCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get readerCopy;

  /// No description provided for @readerCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get readerCopied;

  /// No description provided for @readerTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get readerTranslation;

  /// No description provided for @readerFontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get readerFontSize;

  /// No description provided for @readerCopyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get readerCopyText;

  /// No description provided for @readerSettings.
  ///
  /// In en, this message translates to:
  /// **'Reading settings'**
  String get readerSettings;

  /// No description provided for @readerDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get readerDone;

  /// No description provided for @readerShowTranslation.
  ///
  /// In en, this message translates to:
  /// **'Show translation'**
  String get readerShowTranslation;

  /// No description provided for @readerTajweed.
  ///
  /// In en, this message translates to:
  /// **'Tajweed'**
  String get readerTajweed;

  /// No description provided for @readerTajweedColours.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colours'**
  String get readerTajweedColours;

  /// No description provided for @readerColourKey.
  ///
  /// In en, this message translates to:
  /// **'Colour key'**
  String get readerColourKey;

  /// No description provided for @readerTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get readerTextSize;

  /// No description provided for @readerArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get readerArabic;

  /// No description provided for @readerTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get readerTheme;

  /// No description provided for @readerLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get readerLight;

  /// No description provided for @readerSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get readerSepia;

  /// No description provided for @readerDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get readerDark;

  /// No description provided for @readerReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get readerReset;

  /// No description provided for @readerSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Reading settings'**
  String get readerSettingsButton;

  /// No description provided for @goToTitle.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get goToTitle;

  /// No description provided for @goToCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get goToCancel;

  /// No description provided for @goToSurahAyah.
  ///
  /// In en, this message translates to:
  /// **'Surah & ayah'**
  String get goToSurahAyah;

  /// No description provided for @goToAyah.
  ///
  /// In en, this message translates to:
  /// **'Ayah'**
  String get goToAyah;

  /// No description provided for @goToButton.
  ///
  /// In en, this message translates to:
  /// **'Go to {ref}'**
  String goToButton(String ref);

  /// No description provided for @goToInfo.
  ///
  /// In en, this message translates to:
  /// **'{ref} · page {page} · Juz {juz}'**
  String goToInfo(String ref, int page, int juz);

  /// No description provided for @bookmarksAll.
  ///
  /// In en, this message translates to:
  /// **'All · {n}'**
  String bookmarksAll(int n);

  /// No description provided for @bookmarksAyahs.
  ///
  /// In en, this message translates to:
  /// **'Ayahs · {n}'**
  String bookmarksAyahs(int n);

  /// No description provided for @bookmarksPages.
  ///
  /// In en, this message translates to:
  /// **'Pages · {n}'**
  String bookmarksPages(int n);

  /// No description provided for @bookmarksHadithDuas.
  ///
  /// In en, this message translates to:
  /// **'Hadith & duas · {n}'**
  String bookmarksHadithDuas(int n);

  /// No description provided for @bookmarksSavedToday.
  ///
  /// In en, this message translates to:
  /// **'Saved today'**
  String get bookmarksSavedToday;

  /// No description provided for @bookmarksSavedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Saved yesterday'**
  String get bookmarksSavedYesterday;

  /// No description provided for @bookmarksSavedOn.
  ///
  /// In en, this message translates to:
  /// **'Saved {date}'**
  String bookmarksSavedOn(String date);

  /// No description provided for @bookmarksRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get bookmarksRemove;

  /// No description provided for @tafsirMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get tafsirMeaning;

  /// No description provided for @tafsirTitle.
  ///
  /// In en, this message translates to:
  /// **'Tafsir Ibn Kathir'**
  String get tafsirTitle;

  /// No description provided for @tafsirHeading.
  ///
  /// In en, this message translates to:
  /// **'{name} · {range}'**
  String tafsirHeading(String name, String range);

  /// No description provided for @tafsirCredit.
  ///
  /// In en, this message translates to:
  /// **'Quran Foundation'**
  String get tafsirCredit;

  /// No description provided for @tafsirKeyPoints.
  ///
  /// In en, this message translates to:
  /// **'Key points'**
  String get tafsirKeyPoints;

  /// No description provided for @tafsirKeyPointSource.
  ///
  /// In en, this message translates to:
  /// **'{name} · {range}'**
  String tafsirKeyPointSource(String name, String range);

  /// No description provided for @tafsirMyReflection.
  ///
  /// In en, this message translates to:
  /// **'My reflection'**
  String get tafsirMyReflection;

  /// No description provided for @tafsirWriteReflection.
  ///
  /// In en, this message translates to:
  /// **'Write a reflection'**
  String get tafsirWriteReflection;

  /// No description provided for @tafsirAddKeyPoint.
  ///
  /// In en, this message translates to:
  /// **'Add to key points'**
  String get tafsirAddKeyPoint;

  /// No description provided for @tafsirRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get tafsirRemove;

  /// No description provided for @audioNowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get audioNowPlaying;

  /// No description provided for @audioSpeed.
  ///
  /// In en, this message translates to:
  /// **'{speed}×'**
  String audioSpeed(String speed);

  /// No description provided for @audioAyahOf.
  ///
  /// In en, this message translates to:
  /// **'Ayah {ayah} of {count}'**
  String audioAyahOf(int ayah, int count);

  /// No description provided for @audioPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get audioPause;

  /// No description provided for @audioPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous ayah'**
  String get audioPrevious;

  /// No description provided for @audioNext.
  ///
  /// In en, this message translates to:
  /// **'Next ayah'**
  String get audioNext;

  /// No description provided for @audioClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get audioClose;

  /// No description provided for @mushafPageJuz.
  ///
  /// In en, this message translates to:
  /// **'Page {page} · Juz {juz}'**
  String mushafPageJuz(int page, int juz);

  /// No description provided for @mushafPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String mushafPageOf(int page, int total);

  /// No description provided for @mushafSurahN.
  ///
  /// In en, this message translates to:
  /// **'Surah {n} · {name}'**
  String mushafSurahN(int n, String name);

  /// No description provided for @mushafViewPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get mushafViewPage;

  /// No description provided for @mushafViewAyah.
  ///
  /// In en, this message translates to:
  /// **'Ayah'**
  String get mushafViewAyah;

  /// No description provided for @mushafColourKey.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colours'**
  String get mushafColourKey;

  /// No description provided for @mushafFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get mushafFullScreen;

  /// No description provided for @mushafExitFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get mushafExitFullScreen;

  /// No description provided for @mushafPlayPage.
  ///
  /// In en, this message translates to:
  /// **'Play page {page}'**
  String mushafPlayPage(int page);

  /// No description provided for @mushafBookmarkPage.
  ///
  /// In en, this message translates to:
  /// **'Save page'**
  String get mushafBookmarkPage;

  /// No description provided for @mushafPrinting.
  ///
  /// In en, this message translates to:
  /// **'Madinah mushaf, 1441 printing by DigitalKhatt'**
  String get mushafPrinting;

  /// No description provided for @tajweedGhunnah.
  ///
  /// In en, this message translates to:
  /// **'Ghunnah, ikhfāʾ'**
  String get tajweedGhunnah;

  /// No description provided for @tajweedGhunnahSub.
  ///
  /// In en, this message translates to:
  /// **'Nasal sound; hidden or merged noon and meem'**
  String get tajweedGhunnahSub;

  /// No description provided for @tajweedQuranFoundation.
  ///
  /// In en, this message translates to:
  /// **'Rules: Quran Foundation (quran.com)'**
  String get tajweedQuranFoundation;

  /// No description provided for @tajweedTafkhim.
  ///
  /// In en, this message translates to:
  /// **'Tafkhīm'**
  String get tajweedTafkhim;

  /// No description provided for @tajweedTafkhimSub.
  ///
  /// In en, this message translates to:
  /// **'Heavy letters'**
  String get tajweedTafkhimSub;

  /// No description provided for @tajweedQalqalah.
  ///
  /// In en, this message translates to:
  /// **'Qalqalah'**
  String get tajweedQalqalah;

  /// No description provided for @tajweedQalqalahSub.
  ///
  /// In en, this message translates to:
  /// **'Echo on ق ط ب ج د with sukun'**
  String get tajweedQalqalahSub;

  /// No description provided for @tajweedSilent.
  ///
  /// In en, this message translates to:
  /// **'Not pronounced'**
  String get tajweedSilent;

  /// No description provided for @tajweedSilentSub.
  ///
  /// In en, this message translates to:
  /// **'Silent letters, and letters merged without ghunnah'**
  String get tajweedSilentSub;

  /// No description provided for @tajweedMadd2.
  ///
  /// In en, this message translates to:
  /// **'Madd, 2 counts'**
  String get tajweedMadd2;

  /// No description provided for @tajweedMadd2Sub.
  ///
  /// In en, this message translates to:
  /// **'Natural lengthening'**
  String get tajweedMadd2Sub;

  /// No description provided for @tajweedMadd246.
  ///
  /// In en, this message translates to:
  /// **'Madd, 2 · 4 · 6'**
  String get tajweedMadd246;

  /// No description provided for @tajweedMadd246Sub.
  ///
  /// In en, this message translates to:
  /// **'Permissible lengthening'**
  String get tajweedMadd246Sub;

  /// No description provided for @tajweedMadd45.
  ///
  /// In en, this message translates to:
  /// **'Madd, 4–5'**
  String get tajweedMadd45;

  /// No description provided for @tajweedMadd45Sub.
  ///
  /// In en, this message translates to:
  /// **'Obligatory connected lengthening'**
  String get tajweedMadd45Sub;

  /// No description provided for @tajweedMadd6.
  ///
  /// In en, this message translates to:
  /// **'Madd, 6 counts'**
  String get tajweedMadd6;

  /// No description provided for @tajweedMadd6Sub.
  ///
  /// In en, this message translates to:
  /// **'Necessary lengthening'**
  String get tajweedMadd6Sub;

  /// No description provided for @readerView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get readerView;

  /// No description provided for @readerViewAyah.
  ///
  /// In en, this message translates to:
  /// **'Ayah by ayah'**
  String get readerViewAyah;

  /// No description provided for @readerViewPage.
  ///
  /// In en, this message translates to:
  /// **'Mushaf page'**
  String get readerViewPage;

  /// No description provided for @mushafTajweed.
  ///
  /// In en, this message translates to:
  /// **'Tajweed'**
  String get mushafTajweed;

  /// No description provided for @readerShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get readerShare;

  /// No description provided for @tafsirShamela.
  ///
  /// In en, this message translates to:
  /// **'Read in Shamela'**
  String get tafsirShamela;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Did you know?'**
  String get discoverTitle;

  /// No description provided for @readerTutorial.
  ///
  /// In en, this message translates to:
  /// **'Tap an ayah for options'**
  String get readerTutorial;

  /// No description provided for @readerTutorialDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get readerTutorialDone;

  /// No description provided for @quranReciter.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get quranReciter;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search words in the Quran'**
  String get searchHint;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchTry.
  ///
  /// In en, this message translates to:
  /// **'Try'**
  String get searchTry;

  /// No description provided for @searchTryPatience.
  ///
  /// In en, this message translates to:
  /// **'verses about patience'**
  String get searchTryPatience;

  /// No description provided for @searchTryRef.
  ///
  /// In en, this message translates to:
  /// **'18:10'**
  String get searchTryRef;

  /// No description provided for @searchTryParents.
  ///
  /// In en, this message translates to:
  /// **'what the Quran says about parents'**
  String get searchTryParents;

  /// No description provided for @searchGoTo.
  ///
  /// In en, this message translates to:
  /// **'Go to {ref}'**
  String searchGoTo(String ref);

  /// No description provided for @searchOpenSurah.
  ///
  /// In en, this message translates to:
  /// **'Open {surah}'**
  String searchOpenSurah(String surah);

  /// No description provided for @searchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ayah} other{{count} ayat}}'**
  String searchCount(int count);

  /// No description provided for @searchNone.
  ///
  /// In en, this message translates to:
  /// **'No ayat found'**
  String get searchNone;

  /// No description provided for @searchTranslation.
  ///
  /// In en, this message translates to:
  /// **'Saheeh International'**
  String get searchTranslation;

  /// No description provided for @searchReadInContext.
  ///
  /// In en, this message translates to:
  /// **'Read in context'**
  String get searchReadInContext;

  /// No description provided for @searchRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {query}'**
  String searchRemove(String query);

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchClear;

  /// No description provided for @mushafTutorial.
  ///
  /// In en, this message translates to:
  /// **'Swipe to turn the page'**
  String get mushafTutorial;

  /// No description provided for @homeRoutineDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get homeRoutineDone;

  /// No description provided for @memoriseMethod.
  ///
  /// In en, this message translates to:
  /// **'Today\'s method'**
  String get memoriseMethod;

  /// No description provided for @memoriseAyahByAyah.
  ///
  /// In en, this message translates to:
  /// **'Ayah by ayah'**
  String get memoriseAyahByAyah;

  /// No description provided for @memoriseForBeginners.
  ///
  /// In en, this message translates to:
  /// **'For beginners'**
  String get memoriseForBeginners;

  /// No description provided for @memoriseForAnyone.
  ///
  /// In en, this message translates to:
  /// **'Any portion'**
  String get memoriseForAnyone;

  /// No description provided for @memorisePageInThree.
  ///
  /// In en, this message translates to:
  /// **'Page in 3 sections'**
  String get memorisePageInThree;

  /// No description provided for @memoriseForDailyPage.
  ///
  /// In en, this message translates to:
  /// **'A steady daily page'**
  String get memoriseForDailyPage;

  /// No description provided for @audioMurattal.
  ///
  /// In en, this message translates to:
  /// **'Murattal'**
  String get audioMurattal;

  /// No description provided for @audioMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get audioMore;

  /// No description provided for @audioStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get audioStop;

  /// No description provided for @readerFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get readerFont;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanTitle;

  /// No description provided for @scanRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get scanRecord;

  /// No description provided for @scanStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get scanStop;

  /// No description provided for @scanSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get scanSend;

  /// No description provided for @scanDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get scanDiscard;

  /// No description provided for @scanRecite.
  ///
  /// In en, this message translates to:
  /// **'Recite an ayah'**
  String get scanRecite;

  /// No description provided for @scanDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {done} of {total} MB'**
  String scanDownloading(int done, int total);

  /// No description provided for @scanFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding the ayah'**
  String get scanFinding;

  /// No description provided for @scanOffline.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet and try again'**
  String get scanOffline;

  /// No description provided for @scanTryLater.
  ///
  /// In en, this message translates to:
  /// **'Try again later'**
  String get scanTryLater;

  /// No description provided for @scanNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Scan isn\'t set up'**
  String get scanNotSetUp;

  /// No description provided for @scanNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No ayah found'**
  String get scanNoneFound;

  /// No description provided for @scanCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get scanCancel;

  /// No description provided for @scanMicOff.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is off'**
  String get scanMicOff;

  /// No description provided for @scanFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t finish: {reason}'**
  String scanFailed(String reason);

  /// No description provided for @homeQuranPages.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target, plural, =1{1 page} other{{target} pages}}'**
  String homeQuranPages(int done, int target);

  /// No description provided for @homeQuranMinutes.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} min'**
  String homeQuranMinutes(int done, int target);

  /// No description provided for @homeQuranKhatm.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} pages · {percent}% of the mushaf'**
  String homeQuranKhatm(int done, int target, int percent);

  /// No description provided for @homeHadithCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} hadith'**
  String homeHadithCount(int done, int target);

  /// No description provided for @homeThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{progress} this week'**
  String homeThisWeek(String progress);

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsTitle;

  /// No description provided for @goalQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get goalQuran;

  /// No description provided for @goalHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get goalHadith;

  /// No description provided for @goalNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get goalNone;

  /// No description provided for @goalStartAt.
  ///
  /// In en, this message translates to:
  /// **'Start at'**
  String get goalStartAt;

  /// No description provided for @goalSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get goalSave;

  /// No description provided for @goalRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get goalRemove;

  /// No description provided for @goalHadithDaily.
  ///
  /// In en, this message translates to:
  /// **'Read hadith daily'**
  String get goalHadithDaily;

  /// No description provided for @goalPagesWeekUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{page a week} other{pages a week}}'**
  String goalPagesWeekUnit(int count);

  /// No description provided for @goalPagesWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page a week} other{{count} pages a week}}'**
  String goalPagesWeekLabel(int count);

  /// No description provided for @goalStartPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} · {surah}'**
  String goalStartPage(int page, String surah);

  /// No description provided for @cardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Dua cards'**
  String get cardsTitle;

  /// No description provided for @cardItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String cardItems(int count);

  /// No description provided for @cardNew.
  ///
  /// In en, this message translates to:
  /// **'New dua card'**
  String get cardNew;

  /// No description provided for @cardEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get cardEdit;

  /// No description provided for @cardDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get cardDelete;

  /// No description provided for @cardDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String cardDeleteConfirm(String name);

  /// No description provided for @cardGoalWhen.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get cardGoalWhen;

  /// No description provided for @cardStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get cardStart;

  /// No description provided for @cardOwnWords.
  ///
  /// In en, this message translates to:
  /// **'Your own words'**
  String get cardOwnWords;

  /// No description provided for @cardQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get cardQuran;

  /// No description provided for @cardOwnWordsNote.
  ///
  /// In en, this message translates to:
  /// **'Not from a source'**
  String get cardOwnWordsNote;

  /// No description provided for @cardOwnTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get cardOwnTitle;

  /// No description provided for @cardOwnText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get cardOwnText;

  /// No description provided for @cardAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get cardAdd;

  /// No description provided for @cardUntitled.
  ///
  /// In en, this message translates to:
  /// **'My dua card'**
  String get cardUntitled;

  /// No description provided for @cardName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get cardName;

  /// No description provided for @cardItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get cardItemsTitle;

  /// No description provided for @cardRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cardRemoveItem;

  /// No description provided for @cardRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get cardRepeat;

  /// No description provided for @cardAddFrom.
  ///
  /// In en, this message translates to:
  /// **'Add from'**
  String get cardAddFrom;

  /// No description provided for @cardQuranSource.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get cardQuranSource;

  /// No description provided for @cardSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get cardSave;

  /// No description provided for @cardPickSurah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get cardPickSurah;

  /// No description provided for @cardFromAyah.
  ///
  /// In en, this message translates to:
  /// **'From ayah'**
  String get cardFromAyah;

  /// No description provided for @cardToAyah.
  ///
  /// In en, this message translates to:
  /// **'To ayah'**
  String get cardToAyah;

  /// No description provided for @cardItemOf.
  ///
  /// In en, this message translates to:
  /// **'Item {n} of {total}'**
  String cardItemOf(int n, int total);

  /// No description provided for @cardComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get cardComplete;

  /// No description provided for @cardPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get cardPrevious;

  /// No description provided for @cardNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get cardNext;

  /// No description provided for @cardAddTo.
  ///
  /// In en, this message translates to:
  /// **'Add to dua card'**
  String get cardAddTo;

  /// No description provided for @cardNewWithAyah.
  ///
  /// In en, this message translates to:
  /// **'New dua card with this'**
  String get cardNewWithAyah;

  /// No description provided for @cardAddToCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Add} =1{Add to 1 card} other{Add to {count} cards}}'**
  String cardAddToCount(int count);

  /// No description provided for @cardOpen.
  ///
  /// In en, this message translates to:
  /// **'Open card'**
  String get cardOpen;

  /// No description provided for @cardSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get cardSend;

  /// No description provided for @cardSendText.
  ///
  /// In en, this message translates to:
  /// **'{from} sent you a dua card: {name}\n{link}\nOr in Tadabr, add it with the code {code}'**
  String cardSendText(String from, String name, String link, String code);

  /// No description provided for @cardSendTextNoName.
  ///
  /// In en, this message translates to:
  /// **'A dua card for you: {name}\n{link}\nOr in Tadabr, add it with the code {code}'**
  String cardSendTextNoName(String name, String link, String code);

  /// No description provided for @cardSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send it. Check your connection.'**
  String get cardSendFailed;

  /// No description provided for @cardSendLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent many cards today. Try again tomorrow.'**
  String get cardSendLimit;

  /// No description provided for @cardSentBy.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a dua card'**
  String cardSentBy(String name);

  /// No description provided for @cardForYou.
  ///
  /// In en, this message translates to:
  /// **'A dua card for you'**
  String get cardForYou;

  /// No description provided for @cardFrom.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String cardFrom(String name);

  /// No description provided for @cardAddMine.
  ///
  /// In en, this message translates to:
  /// **'Add to my cards'**
  String get cardAddMine;

  /// No description provided for @cardAddWithCode.
  ///
  /// In en, this message translates to:
  /// **'Add with a code'**
  String get cardAddWithCode;

  /// No description provided for @cardCodeHint.
  ///
  /// In en, this message translates to:
  /// **'ABCD-EFGH'**
  String get cardCodeHint;

  /// No description provided for @cardOpenCode.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get cardOpenCode;

  /// No description provided for @cardCodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'No card has this code.'**
  String get cardCodeNotFound;

  /// No description provided for @cardOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the card. Check your connection.'**
  String get cardOpenFailed;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminderTitle;

  /// No description provided for @routineReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Routine reminder time'**
  String get routineReminderTitle;

  /// No description provided for @routineReminderHint.
  ///
  /// In en, this message translates to:
  /// **'When you\'ll be notified about your routine'**
  String get routineReminderHint;

  /// No description provided for @reminderGeneral.
  ///
  /// In en, this message translates to:
  /// **'Routine time'**
  String get reminderGeneral;

  /// No description provided for @reminderOwn.
  ///
  /// In en, this message translates to:
  /// **'Custom time'**
  String get reminderOwn;

  /// No description provided for @reminderAdd.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get reminderAdd;

  /// No description provided for @reminderRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get reminderRemove;

  /// No description provided for @reminderAroundPrayer.
  ///
  /// In en, this message translates to:
  /// **'Around a prayer'**
  String get reminderAroundPrayer;

  /// No description provided for @reminderAtTime.
  ///
  /// In en, this message translates to:
  /// **'At a time'**
  String get reminderAtTime;

  /// No description provided for @reminderBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get reminderBefore;

  /// No description provided for @reminderAfterLabel.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get reminderAfterLabel;

  /// No description provided for @reminderAfter.
  ///
  /// In en, this message translates to:
  /// **'After {prayer}'**
  String reminderAfter(String prayer);

  /// No description provided for @reminderMinAfter.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min after {prayer}'**
  String reminderMinAfter(int minutes, String prayer);

  /// No description provided for @reminderMinBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before {prayer}'**
  String reminderMinBefore(int minutes, String prayer);

  /// No description provided for @reminderSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get reminderSave;

  /// No description provided for @hadithTab.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get hadithTab;

  /// No description provided for @duasTab.
  ///
  /// In en, this message translates to:
  /// **'Duas'**
  String get duasTab;

  /// No description provided for @hadithBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get hadithBooks;

  /// No description provided for @hadithCount.
  ///
  /// In en, this message translates to:
  /// **'{count} hadith'**
  String hadithCount(int count);

  /// No description provided for @hadithOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Hadith of the day'**
  String get hadithOfTheDay;

  /// No description provided for @hadithRef.
  ///
  /// In en, this message translates to:
  /// **'{book} {n}'**
  String hadithRef(String book, String n);

  /// No description provided for @duaTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get duaTopics;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @duasFromHadith.
  ///
  /// In en, this message translates to:
  /// **'From hadith'**
  String get duasFromHadith;

  /// No description provided for @duasDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get duasDaily;

  /// No description provided for @dailyReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get dailyReference;

  /// No description provided for @dailyCredit.
  ///
  /// In en, this message translates to:
  /// **'Hisn al-Muslim, Sa\'id al-Qahtani. Arabic and English: sunnah.com'**
  String get dailyCredit;

  /// No description provided for @duaByBook.
  ///
  /// In en, this message translates to:
  /// **'By book'**
  String get duaByBook;

  /// No description provided for @duaCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dua} other{{count} duas}}'**
  String duaCount(int count);

  /// No description provided for @hadithChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get hadithChapters;

  /// No description provided for @hadithRange.
  ///
  /// In en, this message translates to:
  /// **'Hadith {first}–{last}'**
  String hadithRange(int first, int last);

  /// No description provided for @hadithOnSunnah.
  ///
  /// In en, this message translates to:
  /// **'sunnah.com'**
  String get hadithOnSunnah;

  /// No description provided for @duaNotReviewed.
  ///
  /// In en, this message translates to:
  /// **'Not reviewed yet'**
  String get duaNotReviewed;

  /// No description provided for @duaFoundIn.
  ///
  /// In en, this message translates to:
  /// **'Found in'**
  String get duaFoundIn;

  /// No description provided for @tafsirWholePassage.
  ///
  /// In en, this message translates to:
  /// **'Read the whole passage'**
  String get tafsirWholePassage;

  /// No description provided for @searchFromBooks.
  ///
  /// In en, this message translates to:
  /// **'From the books'**
  String get searchFromBooks;

  /// No description provided for @searchBooksLoading.
  ///
  /// In en, this message translates to:
  /// **'Searching the books'**
  String get searchBooksLoading;

  /// No description provided for @searchBooksBusy.
  ///
  /// In en, this message translates to:
  /// **'Book search is busy. Try again later.'**
  String get searchBooksBusy;

  /// No description provided for @searchBooksOffline.
  ///
  /// In en, this message translates to:
  /// **'Book search needs the internet'**
  String get searchBooksOffline;

  /// No description provided for @searchOnQaf.
  ///
  /// In en, this message translates to:
  /// **'Qaf'**
  String get searchOnQaf;

  /// No description provided for @searchPrintedPage.
  ///
  /// In en, this message translates to:
  /// **'Printed page'**
  String get searchPrintedPage;

  /// No description provided for @searchBooksCredit.
  ///
  /// In en, this message translates to:
  /// **'Passages quoted from Qaf (qaf.ai), from the books named above.'**
  String get searchBooksCredit;

  /// No description provided for @askHint.
  ///
  /// In en, this message translates to:
  /// **'Ask anything'**
  String get askHint;

  /// No description provided for @askFoundOn.
  ///
  /// In en, this message translates to:
  /// **'{kinds} on “{question}”'**
  String askFoundOn(String kinds, String question);

  /// No description provided for @askLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You\'ve asked {count} questions this week. Ask again in a few days.'**
  String askLimitReached(int count);

  /// No description provided for @askKindQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get askKindQuran;

  /// No description provided for @askKindHadith.
  ///
  /// In en, this message translates to:
  /// **'hadith'**
  String get askKindHadith;

  /// No description provided for @askKindBooks.
  ///
  /// In en, this message translates to:
  /// **'books'**
  String get askKindBooks;

  /// No description provided for @askAnd.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String askAnd(String first, String last);

  /// No description provided for @hadithSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search hadith'**
  String get hadithSearchHint;

  /// No description provided for @hadithNone.
  ///
  /// In en, this message translates to:
  /// **'No hadith found'**
  String get hadithNone;

  /// No description provided for @reminderRoutineReady.
  ///
  /// In en, this message translates to:
  /// **'Today\'s routine is ready'**
  String get reminderRoutineReady;

  /// No description provided for @reminderPrayerTime.
  ///
  /// In en, this message translates to:
  /// **'Time for {prayer}'**
  String reminderPrayerTime(String prayer);

  /// No description provided for @reminderBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get reminderBegin;

  /// No description provided for @reminderLater.
  ///
  /// In en, this message translates to:
  /// **'In 10 minutes'**
  String get reminderLater;

  /// No description provided for @reminderClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get reminderClose;

  /// No description provided for @reminderPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get reminderPrayers;

  /// No description provided for @reminderFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get reminderFullScreen;

  /// No description provided for @reminderFullScreenSub.
  ///
  /// In en, this message translates to:
  /// **'Over the lock screen'**
  String get reminderFullScreenSub;

  /// No description provided for @reminderAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get reminderAllow;

  /// No description provided for @reminderExact.
  ///
  /// In en, this message translates to:
  /// **'Alarms on the minute'**
  String get reminderExact;

  /// No description provided for @reminderAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Full-screen reminders'**
  String get reminderAskTitle;

  /// No description provided for @reminderAskTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get reminderAskTurnOn;

  /// No description provided for @reminderNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get reminderNotNow;

  /// No description provided for @widgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Home-screen widgets'**
  String get widgetsTitle;

  /// No description provided for @widgetsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get widgetsAdd;

  /// No description provided for @widgetsByHand.
  ///
  /// In en, this message translates to:
  /// **'Add it from your home screen\'s widgets'**
  String get widgetsByHand;

  /// No description provided for @duaOfDay.
  ///
  /// In en, this message translates to:
  /// **'Dua of the day'**
  String get duaOfDay;

  /// No description provided for @duaBismillah.
  ///
  /// In en, this message translates to:
  /// **'Bismillah'**
  String get duaBismillah;

  /// No description provided for @lookbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Look-backs'**
  String get lookbackTitle;

  /// No description provided for @lookbackOne.
  ///
  /// In en, this message translates to:
  /// **'Look-back'**
  String get lookbackOne;

  /// No description provided for @lookbackHijriYear.
  ///
  /// In en, this message translates to:
  /// **'{year} AH'**
  String lookbackHijriYear(String year);

  /// No description provided for @lookbackKindHijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri year'**
  String get lookbackKindHijri;

  /// No description provided for @lookbackKindYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get lookbackKindYear;

  /// No description provided for @lookbackCheck.
  ///
  /// In en, this message translates to:
  /// **'Check back on {date}'**
  String lookbackCheck(String date);

  /// No description provided for @lookbackMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{minute with the Quran} other{minutes with the Quran}}'**
  String lookbackMinutes(int count);

  /// No description provided for @lookbackPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{page read} other{pages read}}'**
  String lookbackPages(int count);

  /// No description provided for @lookbackGoalDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day your Quran goal was met} other{days your Quran goal was met}}'**
  String lookbackGoalDays(int count);

  /// No description provided for @lookbackGoalWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{week your Quran goal was met} other{weeks your Quran goal was met}}'**
  String lookbackGoalWeeks(int count);

  /// No description provided for @lookbackKhatm.
  ///
  /// In en, this message translates to:
  /// **'of your khatm'**
  String get lookbackKhatm;

  /// No description provided for @lookbackKhatmDone.
  ///
  /// In en, this message translates to:
  /// **'Khatm complete'**
  String get lookbackKhatmDone;

  /// No description provided for @lookbackSurahs.
  ///
  /// In en, this message translates to:
  /// **'Your surahs'**
  String get lookbackSurahs;

  /// No description provided for @lookbackActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{active day} other{active days}}'**
  String lookbackActive(int count);

  /// No description provided for @lookbackStreak.
  ///
  /// In en, this message translates to:
  /// **'days, your longest streak'**
  String get lookbackStreak;

  /// No description provided for @lookbackPrayer.
  ///
  /// In en, this message translates to:
  /// **'You read most after'**
  String get lookbackPrayer;

  /// No description provided for @lookbackSaved.
  ///
  /// In en, this message translates to:
  /// **'Surah you saved most from'**
  String get lookbackSaved;

  /// No description provided for @lookbackSavedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ayah saved} other{{count} ayat saved}}'**
  String lookbackSavedCount(int count);

  /// No description provided for @lookbackBooks.
  ///
  /// In en, this message translates to:
  /// **'Hadith books you read most'**
  String get lookbackBooks;

  /// No description provided for @lookbackHadith.
  ///
  /// In en, this message translates to:
  /// **'The hadith you read most'**
  String get lookbackHadith;

  /// No description provided for @lookbackHadithDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{on 1 day} other{on {count} days}}'**
  String lookbackHadithDays(int count);

  /// No description provided for @lookbackBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges earned'**
  String get lookbackBadges;

  /// No description provided for @lookbackMonths.
  ///
  /// In en, this message translates to:
  /// **'Pages each month'**
  String get lookbackMonths;

  /// No description provided for @lookbackSoFar.
  ///
  /// In en, this message translates to:
  /// **'So far in {year}'**
  String lookbackSoFar(String year);

  /// No description provided for @lookbackHadithRead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{hadith} other{hadith}}'**
  String lookbackHadithRead(int count);

  /// No description provided for @lookbackMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{minute} other{minutes}}'**
  String lookbackMinutesShort(int count);

  /// No description provided for @lookbackNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get lookbackNext;

  /// No description provided for @lookbackPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get lookbackPrevious;

  /// No description provided for @hadithOpenChapter.
  ///
  /// In en, this message translates to:
  /// **'Open chapter'**
  String get hadithOpenChapter;

  /// No description provided for @hadithOpen.
  ///
  /// In en, this message translates to:
  /// **'Open hadith'**
  String get hadithOpen;

  /// No description provided for @hadithPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get hadithPrevious;

  /// No description provided for @hadithNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get hadithNext;

  /// No description provided for @hadithChapterFailed.
  ///
  /// In en, this message translates to:
  /// **'This chapter couldn\'t be opened'**
  String get hadithChapterFailed;

  /// No description provided for @searchTheBooks.
  ///
  /// In en, this message translates to:
  /// **'Search the books'**
  String get searchTheBooks;

  /// No description provided for @searchBooksNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing found in the books'**
  String get searchBooksNone;

  /// No description provided for @goalSessionPages.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} pages'**
  String goalSessionPages(int done, int target);

  /// No description provided for @goalSessionMinutes.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} min'**
  String goalSessionMinutes(int done, int target);

  /// No description provided for @goalContinueLater.
  ///
  /// In en, this message translates to:
  /// **'Continue later'**
  String get goalContinueLater;

  /// No description provided for @goalSessionMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed: {done} of {target} pages'**
  String goalSessionMissed(int done, int target);

  /// No description provided for @goalMissedTitle.
  ///
  /// In en, this message translates to:
  /// **'Missed pages'**
  String get goalMissedTitle;

  /// No description provided for @goalMissedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page from earlier days} other{{count} pages from earlier days}}'**
  String goalMissedCount(int count);

  /// No description provided for @goalMissedReadNow.
  ///
  /// In en, this message translates to:
  /// **'Read now'**
  String get goalMissedReadNow;

  /// No description provided for @goalMissedLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get goalMissedLater;

  /// No description provided for @goalAlhamdulillah.
  ///
  /// In en, this message translates to:
  /// **'Alhamdulillah'**
  String get goalAlhamdulillah;

  /// No description provided for @goalBarakallah.
  ///
  /// In en, this message translates to:
  /// **'Barakallahu fihi'**
  String get goalBarakallah;

  /// No description provided for @notifCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get notifCardTitle;

  /// No description provided for @notifCardPrayers.
  ///
  /// In en, this message translates to:
  /// **'Reminders after {prayers}'**
  String notifCardPrayers(String prayers);

  /// No description provided for @notifCardTimes.
  ///
  /// In en, this message translates to:
  /// **'Reminders for your routine'**
  String get notifCardTimes;

  /// No description provided for @notifCardTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get notifCardTurnOn;

  /// No description provided for @ramadanTitle.
  ///
  /// In en, this message translates to:
  /// **'Ramadan {year}'**
  String ramadanTitle(int year);

  /// No description provided for @ramadanDaysUntil.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day until Ramadan} other{days until Ramadan}}'**
  String ramadanDaysUntil(int count);

  /// No description provided for @ramadanTonight.
  ///
  /// In en, this message translates to:
  /// **'Begins tonight'**
  String get ramadanTonight;

  /// No description provided for @ramadanExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected {date}'**
  String ramadanExpected(String date);

  /// No description provided for @ramadanDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {length}'**
  String ramadanDay(int day, int length);

  /// No description provided for @ramadanLastTen.
  ///
  /// In en, this message translates to:
  /// **'The last ten nights'**
  String get ramadanLastTen;

  /// No description provided for @ramadanSuhoorEnds.
  ///
  /// In en, this message translates to:
  /// **'Suhoor ends'**
  String get ramadanSuhoorEnds;

  /// No description provided for @ramadanIftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get ramadanIftar;

  /// No description provided for @goalHadithRef.
  ///
  /// In en, this message translates to:
  /// **'{book} · Book {chapter}, Hadith {n}'**
  String goalHadithRef(String book, int chapter, int n);

  /// No description provided for @homeBeginReading.
  ///
  /// In en, this message translates to:
  /// **'Begin your Quran reading'**
  String get homeBeginReading;

  /// No description provided for @goalSessionMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes a day'**
  String goalSessionMinutesLabel(int count);

  /// No description provided for @tabRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get tabRoutine;

  /// No description provided for @readerPullNext.
  ///
  /// In en, this message translates to:
  /// **'Pull for {surah}'**
  String readerPullNext(String surah);

  /// No description provided for @readerReleaseNext.
  ///
  /// In en, this message translates to:
  /// **'Release for {surah}'**
  String readerReleaseNext(String surah);

  /// No description provided for @readerPageEnd.
  ///
  /// In en, this message translates to:
  /// **'End of page {page}'**
  String readerPageEnd(int page);

  /// No description provided for @routineMode.
  ///
  /// In en, this message translates to:
  /// **'Routine mode'**
  String get routineMode;

  /// No description provided for @routineNormalQuran.
  ///
  /// In en, this message translates to:
  /// **'Normal Quran'**
  String get routineNormalQuran;

  /// No description provided for @routineContinueNormal.
  ///
  /// In en, this message translates to:
  /// **'Continue in normal mode'**
  String get routineContinueNormal;

  /// No description provided for @goalMissedPages.
  ///
  /// In en, this message translates to:
  /// **'Missed: {count, plural, =1{1 page} other{{count} pages}}'**
  String goalMissedPages(int count);

  /// No description provided for @readerTranslationPick.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get readerTranslationPick;

  /// No description provided for @readerTransliteration.
  ///
  /// In en, this message translates to:
  /// **'Transliteration'**
  String get readerTransliteration;

  /// No description provided for @readerReciter.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get readerReciter;

  /// No description provided for @readerTafsirPick.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get readerTafsirPick;

  /// No description provided for @playerUnderArabic.
  ///
  /// In en, this message translates to:
  /// **'Under the Arabic'**
  String get playerUnderArabic;

  /// No description provided for @playerLineNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get playerLineNone;

  /// No description provided for @playerSettings.
  ///
  /// In en, this message translates to:
  /// **'Player settings'**
  String get playerSettings;

  /// No description provided for @tafsirChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get tafsirChange;

  /// No description provided for @bookmarksLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get bookmarksLocalTitle;

  /// No description provided for @bookmarksLocalBody.
  ///
  /// In en, this message translates to:
  /// **'Your bookmarks are kept on this phone.'**
  String get bookmarksLocalBody;

  /// No description provided for @bookmarksLocalOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get bookmarksLocalOk;

  /// No description provided for @estimateDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Finish in 1 day} other{Finish in {count} days}}'**
  String estimateDays(int count);

  /// No description provided for @estimateOneMonth.
  ///
  /// In en, this message translates to:
  /// **'Finish in 1 month'**
  String get estimateOneMonth;

  /// No description provided for @estimateMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Finish in about 1 month} other{Finish in about {count} months}}'**
  String estimateMonths(int count);

  /// No description provided for @estimateYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Finish in about 1 year} other{Finish in about {count} years}}'**
  String estimateYears(int count);

  /// No description provided for @estimatePagesADay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{About 1 page a day} other{About {count} pages a day}}'**
  String estimatePagesADay(int count);

  /// No description provided for @cardDuaKind.
  ///
  /// In en, this message translates to:
  /// **'Dua'**
  String get cardDuaKind;

  /// No description provided for @cardDailyKind.
  ///
  /// In en, this message translates to:
  /// **'Hisn al-Muslim'**
  String get cardDailyKind;

  /// No description provided for @cardDuaSource.
  ///
  /// In en, this message translates to:
  /// **'Duas'**
  String get cardDuaSource;

  /// No description provided for @cardDailySource.
  ///
  /// In en, this message translates to:
  /// **'Daily duas'**
  String get cardDailySource;

  /// No description provided for @cardPickDua.
  ///
  /// In en, this message translates to:
  /// **'Add a dua'**
  String get cardPickDua;

  /// No description provided for @cardSearchDuas.
  ///
  /// In en, this message translates to:
  /// **'Search duas'**
  String get cardSearchDuas;

  /// No description provided for @cardNoDuas.
  ///
  /// In en, this message translates to:
  /// **'No duas found'**
  String get cardNoDuas;

  /// No description provided for @routineAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to routine'**
  String get routineAdd;

  /// No description provided for @routineTitle.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get routineTitle;

  /// No description provided for @yourRoutine.
  ///
  /// In en, this message translates to:
  /// **'Your Routine'**
  String get yourRoutine;

  /// No description provided for @routineDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get routineDaily;

  /// No description provided for @routineWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get routineWeekly;

  /// No description provided for @routineRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from routine'**
  String get routineRemove;

  /// No description provided for @routineSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get routineSave;

  /// No description provided for @routineNone.
  ///
  /// In en, this message translates to:
  /// **'Not in a routine'**
  String get routineNone;

  /// No description provided for @cardsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No cards yet} =1{card} other{cards}}'**
  String cardsCount(int n);

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeTahajjud.
  ///
  /// In en, this message translates to:
  /// **'Tahajjud'**
  String get themeTahajjud;

  /// No description provided for @themeFajrClay.
  ///
  /// In en, this message translates to:
  /// **'Fajr Clay'**
  String get themeFajrClay;

  /// No description provided for @communityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get communityPrivate;

  /// No description provided for @communityEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get communityEvents;

  /// No description provided for @communityPrivateLater.
  ///
  /// In en, this message translates to:
  /// **'Private circles are not here yet.'**
  String get communityPrivateLater;

  /// No description provided for @communityAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get communityAll;

  /// No description provided for @communityThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get communityThisWeek;

  /// No description provided for @communityLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get communityLater;

  /// No description provided for @communityNoneWeek.
  ///
  /// In en, this message translates to:
  /// **'Nothing this week yet.'**
  String get communityNoneWeek;

  /// No description provided for @communityShare.
  ///
  /// In en, this message translates to:
  /// **'Share an event'**
  String get communityShare;

  /// No description provided for @communityPost.
  ///
  /// In en, this message translates to:
  /// **'Post event'**
  String get communityPost;

  /// No description provided for @communityClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get communityClose;

  /// No description provided for @communityName.
  ///
  /// In en, this message translates to:
  /// **'Event name'**
  String get communityName;

  /// No description provided for @communityType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get communityType;

  /// No description provided for @communityDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get communityDate;

  /// No description provided for @communityTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get communityTime;

  /// No description provided for @communityAddDate.
  ///
  /// In en, this message translates to:
  /// **'Add a date'**
  String get communityAddDate;

  /// No description provided for @communityAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get communityAddTime;

  /// No description provided for @communitySetTime.
  ///
  /// In en, this message translates to:
  /// **'A set time'**
  String get communitySetTime;

  /// No description provided for @communityPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get communityPlace;

  /// No description provided for @communityPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'People will see this on a map.'**
  String get communityPlaceHint;

  /// No description provided for @communityAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get communityAbout;

  /// No description provided for @communityAboutHint.
  ///
  /// In en, this message translates to:
  /// **'What happens, who it\'s for, anything to bring…'**
  String get communityAboutHint;

  /// No description provided for @communityLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get communityLink;

  /// No description provided for @communityLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Add a link for sign-up or details'**
  String get communityLinkHint;

  /// No description provided for @communityLinkBad.
  ///
  /// In en, this message translates to:
  /// **'Use a link that starts with https://'**
  String get communityLinkBad;

  /// No description provided for @communityNote.
  ///
  /// In en, this message translates to:
  /// **'Everyone in {country} can see this. Keep it to Islamic events, and please be accurate.'**
  String communityNote(String country);

  /// No description provided for @communityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No events in {country} yet. Share one when you know of it.'**
  String communityEmpty(String country);

  /// No description provided for @communityLocal.
  ///
  /// In en, this message translates to:
  /// **'These stay on this phone until the community server is connected.'**
  String get communityLocal;

  /// No description provided for @communityGoing.
  ///
  /// In en, this message translates to:
  /// **'{count} going'**
  String communityGoing(int count);

  /// No description provided for @communityImGoing.
  ///
  /// In en, this message translates to:
  /// **'I\'m going'**
  String get communityImGoing;

  /// No description provided for @communityGoingNow.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get communityGoingNow;

  /// No description provided for @communityAddCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get communityAddCalendar;

  /// No description provided for @communityOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get communityOpenMaps;

  /// No description provided for @communityPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted by {name} · {when}'**
  String communityPosted(String name, String when);

  /// No description provided for @communityYou.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get communityYou;

  /// No description provided for @communitySomeone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get communitySomeone;

  /// No description provided for @communityToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get communityToday;

  /// No description provided for @communityYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get communityYesterday;

  /// No description provided for @communityDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String communityDaysAgo(int count);

  /// No description provided for @communityReport.
  ///
  /// In en, this message translates to:
  /// **'Report this event'**
  String get communityReport;

  /// No description provided for @communityReported.
  ///
  /// In en, this message translates to:
  /// **'Reported. Thank you.'**
  String get communityReported;

  /// No description provided for @communityRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove event'**
  String get communityRemove;

  /// No description provided for @communityRemoveAsk.
  ///
  /// In en, this message translates to:
  /// **'Take this event down? People will no longer see it.'**
  String get communityRemoveAsk;

  /// No description provided for @communityCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get communityCancel;

  /// No description provided for @communityRequired.
  ///
  /// In en, this message translates to:
  /// **'Add the name, the kind of event, a date, a time and a place.'**
  String get communityRequired;

  /// No description provided for @communityFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the community server.'**
  String get communityFailed;

  /// No description provided for @communityMissing.
  ///
  /// In en, this message translates to:
  /// **'This event is no longer listed.'**
  String get communityMissing;

  /// No description provided for @communityRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get communityRetry;

  /// No description provided for @communityOtherCountry.
  ///
  /// In en, this message translates to:
  /// **'Another country'**
  String get communityOtherCountry;

  /// No description provided for @communityDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'This event is already listed'**
  String get communityDuplicateTitle;

  /// No description provided for @communityDuplicateBody.
  ///
  /// In en, this message translates to:
  /// **'{title} is already on the list for this day and place.'**
  String communityDuplicateBody(String title);

  /// No description provided for @communityOpenExisting.
  ///
  /// In en, this message translates to:
  /// **'Open it'**
  String get communityOpenExisting;

  /// No description provided for @communityAlsoShared.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other person also shared this} other{{count} other people also shared this}}'**
  String communityAlsoShared(int count);

  /// No description provided for @repeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeatTitle;

  /// No description provided for @repeatFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get repeatFrom;

  /// No description provided for @repeatTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get repeatTo;

  /// No description provided for @repeatThisAyah.
  ///
  /// In en, this message translates to:
  /// **'This ayah'**
  String get repeatThisAyah;

  /// No description provided for @repeatWholeSurah.
  ///
  /// In en, this message translates to:
  /// **'Whole surah'**
  String get repeatWholeSurah;

  /// No description provided for @repeatEachAyah.
  ///
  /// In en, this message translates to:
  /// **'Each ayah'**
  String get repeatEachAyah;

  /// No description provided for @repeatRange.
  ///
  /// In en, this message translates to:
  /// **'Whole range'**
  String get repeatRange;

  /// No description provided for @repeatWaqf.
  ///
  /// In en, this message translates to:
  /// **'Stop at waqf'**
  String get repeatWaqf;

  /// No description provided for @repeatEachWaqf.
  ///
  /// In en, this message translates to:
  /// **'Each waqf'**
  String get repeatEachWaqf;

  /// No description provided for @repeatTimes.
  ///
  /// In en, this message translates to:
  /// **'{n}×'**
  String repeatTimes(int n);

  /// No description provided for @repeatAyahRange.
  ///
  /// In en, this message translates to:
  /// **'Ayah {from}–{to}'**
  String repeatAyahRange(int from, int to);

  /// No description provided for @repeatOneAyah.
  ///
  /// In en, this message translates to:
  /// **'Ayah {n}'**
  String repeatOneAyah(int n);

  /// No description provided for @audioPieceOf.
  ///
  /// In en, this message translates to:
  /// **'waqf {n} of {total}'**
  String audioPieceOf(int n, int total);

  /// No description provided for @audioRound.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String audioRound(int n, String total);

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @profileGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get profileGoals;

  /// No description provided for @profileProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get profileProgress;

  /// No description provided for @profileStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak yet} =1{1 day} other{{count} days}}'**
  String profileStreakDays(int count);

  /// No description provided for @profileBestStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Best: 1 day} other{Best: {count} days}}'**
  String profileBestStreak(int count);

  /// No description provided for @progressStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get progressStreak;

  /// No description provided for @progressCalendar.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get progressCalendar;

  /// No description provided for @progressWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get progressWeek;

  /// No description provided for @progressMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get progressMonth;

  /// No description provided for @progressPagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String progressPagesCount(int count);

  /// No description provided for @progressTotals.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get progressTotals;

  /// No description provided for @progressPagesRead.
  ///
  /// In en, this message translates to:
  /// **'Quran pages read'**
  String get progressPagesRead;

  /// No description provided for @progressTime.
  ///
  /// In en, this message translates to:
  /// **'Time reading Quran'**
  String get progressTime;

  /// No description provided for @progressHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith read'**
  String get progressHadith;

  /// No description provided for @progressMushaf.
  ///
  /// In en, this message translates to:
  /// **'Mushaf covered'**
  String get progressMushaf;

  /// No description provided for @progressMushafValue.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String progressMushafValue(int count, int total);

  /// No description provided for @progressHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String progressHours(int hours, int minutes);

  /// No description provided for @progressMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String progressMinutes(int count);

  /// No description provided for @progressLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get progressLess;

  /// No description provided for @progressMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get progressMore;

  /// No description provided for @quranFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran finished'**
  String get quranFinishedTitle;

  /// No description provided for @atharTitle.
  ///
  /// In en, this message translates to:
  /// **'Athar'**
  String get atharTitle;

  /// No description provided for @atharCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 habit} other{{count} habits}}'**
  String atharCount(int count);

  /// No description provided for @atharAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add “{name}” to Athar?'**
  String atharAddTitle(String name);

  /// No description provided for @atharAddBody.
  ///
  /// In en, this message translates to:
  /// **'It leaves your goals. Its record is kept.'**
  String get atharAddBody;

  /// No description provided for @atharAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to Athar'**
  String get atharAdd;

  /// No description provided for @atharAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to Athar'**
  String get atharAdded;

  /// No description provided for @atharTimes.
  ///
  /// In en, this message translates to:
  /// **'Times done'**
  String get atharTimes;

  /// No description provided for @atharBest.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get atharBest;

  /// No description provided for @atharVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit Athar'**
  String get atharVisit;

  /// No description provided for @atharBackGoals.
  ///
  /// In en, this message translates to:
  /// **'Back to goals'**
  String get atharBackGoals;

  /// No description provided for @atharNone.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get atharNone;

  /// No description provided for @quranFinishedAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get quranFinishedAgain;

  /// No description provided for @goalsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get goalsCompleted;

  /// No description provided for @goalMushafRead.
  ///
  /// In en, this message translates to:
  /// **'{pages} of {total} pages of the mushaf'**
  String goalMushafRead(int pages, int total);

  /// No description provided for @goalThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get goalThisWeek;

  /// No description provided for @goalToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get goalToday;

  /// No description provided for @goalHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get goalHistory;

  /// No description provided for @goalDaysMet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Met on 1 day} other{Met on {count} days}}'**
  String goalDaysMet(int count);

  /// No description provided for @goalWeeksMet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Met in 1 week} other{Met in {count} weeks}}'**
  String goalWeeksMet(int count);

  /// No description provided for @goalEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get goalEdit;

  /// No description provided for @goalRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get goalRead;

  /// No description provided for @hijriMonth.
  ///
  /// In en, this message translates to:
  /// **'{month, select, m1{Muharram} m2{Safar} m3{Rabi al-Awwal} m4{Rabi al-Akhir} m5{Jumada al-Ula} m6{Jumada al-Akhirah} m7{Rajab} m8{Shaban} m9{Ramadan} m10{Shawwal} m11{Dhu al-Qadah} m12{Dhu al-Hijjah} other{}}'**
  String hijriMonth(String month);

  /// No description provided for @shareDaysInARow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day in a row} other{days in a row}}'**
  String shareDaysInARow(int count);

  /// No description provided for @sharePagesRead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{page of the Quran read} other{pages of the Quran read}}'**
  String sharePagesRead(int count);

  /// No description provided for @shareOnDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{on 1 day} other{on {count} days}}'**
  String shareOnDays(int count);

  /// No description provided for @shareShowName.
  ///
  /// In en, this message translates to:
  /// **'Show my name'**
  String get shareShowName;

  /// No description provided for @sharePreviousVerse.
  ///
  /// In en, this message translates to:
  /// **'Previous verse'**
  String get sharePreviousVerse;

  /// No description provided for @shareNextVerse.
  ///
  /// In en, this message translates to:
  /// **'Next verse'**
  String get shareNextVerse;

  /// No description provided for @shareImage.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get shareImage;

  /// No description provided for @shareAsText.
  ///
  /// In en, this message translates to:
  /// **'Share as text'**
  String get shareAsText;

  /// No description provided for @shareLabelHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get shareLabelHadith;

  /// No description provided for @shareLabelDua.
  ///
  /// In en, this message translates to:
  /// **'Dua'**
  String get shareLabelDua;

  /// No description provided for @shareRoutine.
  ///
  /// In en, this message translates to:
  /// **'Daily routine'**
  String get shareRoutine;

  /// No description provided for @shareIn.
  ///
  /// In en, this message translates to:
  /// **'in {period}'**
  String shareIn(String period);

  /// No description provided for @shareThisWeek.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get shareThisWeek;

  /// No description provided for @shareSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String shareSince(String date);

  /// No description provided for @shareAllTimeSince.
  ///
  /// In en, this message translates to:
  /// **'All time since'**
  String get shareAllTimeSince;

  /// No description provided for @shareThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get shareThisMonth;

  /// No description provided for @goalsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage goals'**
  String get goalsManage;

  /// No description provided for @goalsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a goal'**
  String get goalsAdd;

  /// No description provided for @syncNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone only'**
  String get syncNudgeTitle;

  /// No description provided for @syncNudgeGoals.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your goals in sync.'**
  String get syncNudgeGoals;

  /// No description provided for @syncNudgeBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your bookmarks in sync.'**
  String get syncNudgeBookmarks;

  /// No description provided for @syncNudgeClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get syncNudgeClose;

  /// No description provided for @syncNudgeAll.
  ///
  /// In en, this message translates to:
  /// **'If the app is removed, your goals, badges and Athar go with it. Sign in to keep them.'**
  String get syncNudgeAll;

  /// No description provided for @accountSoon.
  ///
  /// In en, this message translates to:
  /// **'Sign-in comes in an update.'**
  String get accountSoon;

  /// No description provided for @accountGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get accountGuest;

  /// No description provided for @accountContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue with an account'**
  String get accountContinue;

  /// No description provided for @badgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badgesTitle;

  /// No description provided for @badgeDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String badgeDays(int count);

  /// No description provided for @badgeSurah.
  ///
  /// In en, this message translates to:
  /// **'Surah finished'**
  String get badgeSurah;

  /// No description provided for @badgeRamadanKhatm.
  ///
  /// In en, this message translates to:
  /// **'Ramadan Khatm'**
  String get badgeRamadanKhatm;

  /// No description provided for @badgeRamadanHadith.
  ///
  /// In en, this message translates to:
  /// **'Ramadan Hadith'**
  String get badgeRamadanHadith;

  /// No description provided for @badgeHowStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} days in a row'**
  String badgeHowStreak(int count);

  /// No description provided for @badgeHowNiyyah.
  ///
  /// In en, this message translates to:
  /// **'Set your intention'**
  String get badgeHowNiyyah;

  /// No description provided for @badgeHowWafa.
  ///
  /// In en, this message translates to:
  /// **'Complete a habit'**
  String get badgeHowWafa;

  /// No description provided for @badgeHowSurah.
  ///
  /// In en, this message translates to:
  /// **'Read a surah to the end'**
  String get badgeHowSurah;

  /// No description provided for @badgeHowTadabbur.
  ///
  /// In en, this message translates to:
  /// **'Write a reflection'**
  String get badgeHowTadabbur;

  /// No description provided for @badgeHowKhatm.
  ///
  /// In en, this message translates to:
  /// **'Finish the whole Quran for the first time'**
  String get badgeHowKhatm;

  /// No description provided for @badgeHowRamadanKhatm.
  ///
  /// In en, this message translates to:
  /// **'Whole Quran in Ramadan'**
  String get badgeHowRamadanKhatm;

  /// No description provided for @badgeHowRamadanHadith.
  ///
  /// In en, this message translates to:
  /// **'A hadith every day'**
  String get badgeHowRamadanHadith;

  /// No description provided for @badgeNew.
  ///
  /// In en, this message translates to:
  /// **'New badge unlocked'**
  String get badgeNew;

  /// No description provided for @badgeEarnedOn.
  ///
  /// In en, this message translates to:
  /// **'Earned · {date}'**
  String badgeEarnedOn(String date);

  /// No description provided for @badgeClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim badge'**
  String get badgeClaim;

  /// No description provided for @badgeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View badges'**
  String get badgeViewAll;

  /// No description provided for @badgeHabitDone.
  ///
  /// In en, this message translates to:
  /// **'Habit completed'**
  String get badgeHabitDone;

  /// No description provided for @badgeHabitDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Habit completed!'**
  String get badgeHabitDoneTitle;

  /// No description provided for @badgeDayStreak.
  ///
  /// In en, this message translates to:
  /// **'DAY STREAK'**
  String get badgeDayStreak;

  /// No description provided for @badgeMilestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get badgeMilestones;

  /// No description provided for @badgeQuranGroup.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get badgeQuranGroup;

  /// No description provided for @badgeHabits.
  ///
  /// In en, this message translates to:
  /// **'{count} habits'**
  String badgeHabits(int count);

  /// No description provided for @badgeHadithCount.
  ///
  /// In en, this message translates to:
  /// **'{count} hadith'**
  String badgeHadithCount(int count);

  /// No description provided for @badgeHowHabits.
  ///
  /// In en, this message translates to:
  /// **'Complete habits {count} times'**
  String badgeHowHabits(int count);

  /// No description provided for @badgeHowHadith.
  ///
  /// In en, this message translates to:
  /// **'Read {count} hadith'**
  String badgeHowHadith(int count);

  /// No description provided for @badgeJuz.
  ///
  /// In en, this message translates to:
  /// **'First Juzʾ'**
  String get badgeJuz;

  /// No description provided for @badgeHowJuz.
  ///
  /// In en, this message translates to:
  /// **'Read 20 pages of the mushaf'**
  String get badgeHowJuz;

  /// No description provided for @badgeKahf.
  ///
  /// In en, this message translates to:
  /// **'Al-Kahf on Friday'**
  String get badgeKahf;

  /// No description provided for @badgeHowKahf.
  ///
  /// In en, this message translates to:
  /// **'Read Surat al-Kahf on a Friday'**
  String get badgeHowKahf;

  /// No description provided for @badgeHowAhlQuran.
  ///
  /// In en, this message translates to:
  /// **'Finish the Quran 5 times'**
  String get badgeHowAhlQuran;

  /// No description provided for @badgeCard.
  ///
  /// In en, this message translates to:
  /// **'First dua card'**
  String get badgeCard;

  /// No description provided for @badgeHowCard.
  ///
  /// In en, this message translates to:
  /// **'Make a dua card'**
  String get badgeHowCard;

  /// No description provided for @badgeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get badgeBack;

  /// No description provided for @badgeHowBack.
  ///
  /// In en, this message translates to:
  /// **'Return to a habit after 7 days away'**
  String get badgeHowBack;

  /// No description provided for @badgeBackButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get badgeBackButton;

  /// No description provided for @badgeAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get badgeAchievements;

  /// No description provided for @badgeRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get badgeRamadan;

  /// No description provided for @badgeOpensInRamadan.
  ///
  /// In en, this message translates to:
  /// **'Opens in Ramadan'**
  String get badgeOpensInRamadan;

  /// No description provided for @badgeCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String badgeCount(int done, int total);

  /// No description provided for @goalDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}” permanently?'**
  String goalDeleteTitle(String name);

  /// No description provided for @goalDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Everything recorded for it is deleted too and can\'t be recovered. Badges you\'ve earned stay.'**
  String get goalDeleteBody;

  /// No description provided for @goalDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, delete permanently'**
  String get goalDeleteConfirm;

  /// No description provided for @goalDeleteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get goalDeleteCancel;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
