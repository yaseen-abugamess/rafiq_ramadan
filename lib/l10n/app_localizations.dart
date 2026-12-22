import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Rafiq Ramadan'**
  String get appName;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabMushaf.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get tabMushaf;

  /// No description provided for @tabAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Adhkar'**
  String get tabAdhkar;

  /// No description provided for @tabKhatma.
  ///
  /// In en, this message translates to:
  /// **'My Khatma'**
  String get tabKhatma;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @dialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dialogCancel;

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get continueReading;

  /// No description provided for @reciter.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get reciter;

  /// No description provided for @downloadedRecitations.
  ///
  /// In en, this message translates to:
  /// **'Downloaded recitations'**
  String get downloadedRecitations;

  /// No description provided for @listenOffline.
  ///
  /// In en, this message translates to:
  /// **'Listen offline'**
  String get listenOffline;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @todaysWird.
  ///
  /// In en, this message translates to:
  /// **'Today\'s wird'**
  String get todaysWird;

  /// No description provided for @pageRange.
  ///
  /// In en, this message translates to:
  /// **'Pages {from} to {to}'**
  String pageRange(String from, String to);

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{n}%'**
  String percent(String n);

  /// No description provided for @timeAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get timeAm;

  /// No description provided for @timePm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get timePm;

  /// No description provided for @hijriSuffix.
  ///
  /// In en, this message translates to:
  /// **'AH'**
  String get hijriSuffix;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @locationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off'**
  String get locationServiceOff;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access was not allowed'**
  String get locationDenied;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not determine your location'**
  String get locationFailed;

  /// No description provided for @enableReminders.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders'**
  String get enableReminders;

  /// No description provided for @enableRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Adhan, suhoor, iftar and daily wird alerts'**
  String get enableRemindersHint;

  /// No description provided for @greetingRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan Kareem'**
  String get greetingRamadan;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaikum'**
  String get greeting;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @untilImsak.
  ///
  /// In en, this message translates to:
  /// **'Time left until imsak'**
  String get untilImsak;

  /// No description provided for @untilIftar.
  ///
  /// In en, this message translates to:
  /// **'Time left until iftar'**
  String get untilIftar;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next prayer: {name}'**
  String nextPrayer(String name);

  /// No description provided for @locationMeccaTitle.
  ///
  /// In en, this message translates to:
  /// **'Times are set for Makkah'**
  String get locationMeccaTitle;

  /// No description provided for @locationMeccaHint.
  ///
  /// In en, this message translates to:
  /// **'Set your location for accurate times'**
  String get locationMeccaHint;

  /// No description provided for @lastTenTitle.
  ///
  /// In en, this message translates to:
  /// **'The last ten nights: seek Laylat al-Qadr'**
  String get lastTenTitle;

  /// No description provided for @planKhatma.
  ///
  /// In en, this message translates to:
  /// **'Plan your khatma'**
  String get planKhatma;

  /// No description provided for @planKhatmaHint.
  ///
  /// In en, this message translates to:
  /// **'Choose how many khatmas and we\'ll split the daily wird for you'**
  String get planKhatmaHint;

  /// No description provided for @planFinished.
  ///
  /// In en, this message translates to:
  /// **'You completed your plan. May Allah accept it from you.'**
  String get planFinished;

  /// No description provided for @planStartsIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your plan starts in {n} day} other{Your plan starts in {n} days}}'**
  String planStartsIn(int count, String n);

  /// No description provided for @adhkarForNow.
  ///
  /// In en, this message translates to:
  /// **'Adhkar for now'**
  String get adhkarForNow;

  /// No description provided for @duaOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Dua of the day'**
  String get duaOfTheDay;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get languageSystem;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageUrdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get languageUrdu;

  /// No description provided for @hijriAdjust.
  ///
  /// In en, this message translates to:
  /// **'Hijri date adjustment'**
  String get hijriAdjust;

  /// No description provided for @hijriAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'If the date differs from your country\'s announcement of the new month'**
  String get hijriAdjustHint;

  /// No description provided for @locationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Location updated'**
  String get locationUpdated;

  /// No description provided for @updateLocation.
  ///
  /// In en, this message translates to:
  /// **'Update location'**
  String get updateLocation;

  /// No description provided for @setLocation.
  ///
  /// In en, this message translates to:
  /// **'Set location'**
  String get setLocation;

  /// No description provided for @remindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adhan, suhoor, iftar, wird and adhkar'**
  String get remindersSubtitle;

  /// No description provided for @aboutSadaqah.
  ///
  /// In en, this message translates to:
  /// **'Rafiq Ramadan, a sadaqah jariyah\nCompletely free, no ads, and no data collected.\nPlease remember us in your duas.'**
  String get aboutSadaqah;

  /// No description provided for @khatmaSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your Ramadan khatma'**
  String get khatmaSetupTitle;

  /// No description provided for @khatmaSetupHint.
  ///
  /// In en, this message translates to:
  /// **'We split the Quran across the days of the month. Miss a day and the rest is redistributed automatically.'**
  String get khatmaSetupHint;

  /// No description provided for @khatmaCount.
  ///
  /// In en, this message translates to:
  /// **'Number of khatmas'**
  String get khatmaCount;

  /// No description provided for @planDuration.
  ///
  /// In en, this message translates to:
  /// **'Plan length'**
  String get planDuration;

  /// No description provided for @daysN.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String daysN(String n);

  /// No description provided for @startsOn.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startsOn;

  /// No description provided for @firstOfRamadan.
  ///
  /// In en, this message translates to:
  /// **'1st of Ramadan'**
  String get firstOfRamadan;

  /// No description provided for @fromToday.
  ///
  /// In en, this message translates to:
  /// **'From today'**
  String get fromToday;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date: {date}'**
  String startDate(String date);

  /// No description provided for @dedicateLabel.
  ///
  /// In en, this message translates to:
  /// **'Dedicate the reward (optional)'**
  String get dedicateLabel;

  /// No description provided for @dedicateHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. my late father'**
  String get dedicateHint;

  /// No description provided for @dailyWirdEstimate.
  ///
  /// In en, this message translates to:
  /// **'Your daily wird: about {pages} pages ({juz} juz)'**
  String dailyWirdEstimate(String pages, String juz);

  /// No description provided for @startPlan.
  ///
  /// In en, this message translates to:
  /// **'Start plan'**
  String get startPlan;

  /// No description provided for @cancelPlanQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel the plan?'**
  String get cancelPlanQuestion;

  /// No description provided for @cancelPlanBody.
  ///
  /// In en, this message translates to:
  /// **'Your progress in this khatma will be deleted.'**
  String get cancelPlanBody;

  /// No description provided for @cancelPlan.
  ///
  /// In en, this message translates to:
  /// **'Cancel plan'**
  String get cancelPlan;

  /// No description provided for @dedicatedTo.
  ///
  /// In en, this message translates to:
  /// **'Khatma dedicated to: {name}\nO Allah, place its reward in their scale of good deeds'**
  String dedicatedTo(String name);

  /// No description provided for @pagesProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} pages'**
  String pagesProgress(String done, String total);

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'Days left'**
  String get daysLeft;

  /// No description provided for @khatmasDone.
  ///
  /// In en, this message translates to:
  /// **'Khatmas completed'**
  String get khatmasDone;

  /// No description provided for @pagesShort.
  ///
  /// In en, this message translates to:
  /// **'{n} p.'**
  String pagesShort(String n);

  /// No description provided for @khatmaFinishedMessage.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept it from you! You completed your plan.\nThe dua upon completing the Quran is a time when prayers are answered, so make plenty of dua.'**
  String get khatmaFinishedMessage;

  /// No description provided for @planStartsInRead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The plan starts in {n} day. You can read whenever you like.} other{The plan starts in {n} days. You can read whenever you like.}}'**
  String planStartsInRead(int count, String n);

  /// No description provided for @readElsewhere.
  ///
  /// In en, this message translates to:
  /// **'I read today\'s wird from another mushaf'**
  String get readElsewhere;

  /// No description provided for @surahName.
  ///
  /// In en, this message translates to:
  /// **'Surah {name}'**
  String surahName(String name);

  /// No description provided for @verseTitle.
  ///
  /// In en, this message translates to:
  /// **'Surah {surah}, verse {n}'**
  String verseTitle(String surah, String n);

  /// No description provided for @listenFromVerse.
  ///
  /// In en, this message translates to:
  /// **'Listen from this verse'**
  String get listenFromVerse;

  /// No description provided for @copyVerse.
  ///
  /// In en, this message translates to:
  /// **'Copy verse'**
  String get copyVerse;

  /// No description provided for @removeBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove page bookmark'**
  String get removeBookmark;

  /// No description provided for @addBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark this page'**
  String get addBookmark;

  /// No description provided for @fontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get fontSize;

  /// No description provided for @nightMode.
  ///
  /// In en, this message translates to:
  /// **'Night mode'**
  String get nightMode;

  /// No description provided for @nightModeHint.
  ///
  /// In en, this message translates to:
  /// **'Easy on the eyes for taraweeh and night reading'**
  String get nightModeHint;

  /// No description provided for @makki.
  ///
  /// In en, this message translates to:
  /// **'Meccan'**
  String get makki;

  /// No description provided for @madani.
  ///
  /// In en, this message translates to:
  /// **'Medinan'**
  String get madani;

  /// No description provided for @versesCount.
  ///
  /// In en, this message translates to:
  /// **'{n} verses'**
  String versesCount(String n);

  /// No description provided for @listenToPage.
  ///
  /// In en, this message translates to:
  /// **'Listen to this page'**
  String get listenToPage;

  /// No description provided for @bookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmark;

  /// No description provided for @readingSettings.
  ///
  /// In en, this message translates to:
  /// **'Reading settings'**
  String get readingSettings;

  /// No description provided for @juzN.
  ///
  /// In en, this message translates to:
  /// **'Juz {n}'**
  String juzN(String n);

  /// No description provided for @pageN.
  ///
  /// In en, this message translates to:
  /// **'Page {n}'**
  String pageN(String n);

  /// No description provided for @wirdProgress.
  ///
  /// In en, this message translates to:
  /// **'Today\'s wird {done}/{target}'**
  String wirdProgress(String done, String target);

  /// No description provided for @verseN.
  ///
  /// In en, this message translates to:
  /// **'Verse {n}'**
  String verseN(String n);

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @previousVerse.
  ///
  /// In en, this message translates to:
  /// **'Previous verse'**
  String get previousVerse;

  /// No description provided for @nextVerse.
  ///
  /// In en, this message translates to:
  /// **'Next verse'**
  String get nextVerse;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @repeatVerse.
  ///
  /// In en, this message translates to:
  /// **'Repeat verse for memorization'**
  String get repeatVerse;

  /// No description provided for @chooseReciter.
  ///
  /// In en, this message translates to:
  /// **'Choose a reciter'**
  String get chooseReciter;

  /// No description provided for @searchSurah.
  ///
  /// In en, this message translates to:
  /// **'Search for a surah'**
  String get searchSurah;

  /// No description provided for @tabSurahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get tabSurahs;

  /// No description provided for @tabJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get tabJuz;

  /// No description provided for @tabBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get tabBookmarks;

  /// No description provided for @continueWhereLeft.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off'**
  String get continueWhereLeft;

  /// No description provided for @pageShort.
  ///
  /// In en, this message translates to:
  /// **'p. {n}'**
  String pageShort(String n);

  /// No description provided for @noBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet\nTap the bookmark icon while reading to save a page'**
  String get noBookmarks;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @surahsDownloaded.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} surahs'**
  String surahsDownloaded(String done, String total);

  /// No description provided for @megabytes.
  ///
  /// In en, this message translates to:
  /// **'{n} MB'**
  String megabytes(String n);

  /// No description provided for @stopDownloads.
  ///
  /// In en, this message translates to:
  /// **'Stop downloading ({n} queued)'**
  String stopDownloads(String n);

  /// No description provided for @downloadAllQuestion.
  ///
  /// In en, this message translates to:
  /// **'Download the whole Quran?'**
  String get downloadAllQuestion;

  /// No description provided for @downloadAllBody.
  ///
  /// In en, this message translates to:
  /// **'{reciter} will be downloaded for every surah. This can take several hundred megabytes, so Wi-Fi is recommended.'**
  String downloadAllBody(String reciter);

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @downloadAll.
  ///
  /// In en, this message translates to:
  /// **'Download the whole Quran'**
  String get downloadAll;

  /// No description provided for @deleteDownloadsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete downloads?'**
  String get deleteDownloadsQuestion;

  /// No description provided for @deleteDownloadsBody.
  ///
  /// In en, this message translates to:
  /// **'All of {reciter}\'s downloaded surahs will be deleted from this device.'**
  String deleteDownloadsBody(String reciter);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteReciterDownloads.
  ///
  /// In en, this message translates to:
  /// **'Delete this reciter\'s downloads'**
  String get deleteReciterDownloads;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// No description provided for @deleteFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Delete from device'**
  String get deleteFromDevice;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed, try again'**
  String get downloadFailed;

  /// No description provided for @adhkarTitle.
  ///
  /// In en, this message translates to:
  /// **'Adhkar & Duas'**
  String get adhkarTitle;

  /// No description provided for @adhkarCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} dhikr} other{{n} adhkar}}'**
  String adhkarCount(int count, String n);

  /// No description provided for @tasbeeh.
  ///
  /// In en, this message translates to:
  /// **'Tasbeeh'**
  String get tasbeeh;

  /// No description provided for @tasbeehHint.
  ///
  /// In en, this message translates to:
  /// **'Dhikr counter'**
  String get tasbeehHint;

  /// No description provided for @adhkarFooter.
  ///
  /// In en, this message translates to:
  /// **'All adhkar and duas are from the Quran or authentic Sunnah, with their sources.'**
  String get adhkarFooter;

  /// No description provided for @once.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get once;

  /// No description provided for @catMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning adhkar'**
  String get catMorning;

  /// No description provided for @catEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening adhkar'**
  String get catEvening;

  /// No description provided for @catFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting & iftar'**
  String get catFasting;

  /// No description provided for @catQuranic.
  ///
  /// In en, this message translates to:
  /// **'Duas from the Quran'**
  String get catQuranic;

  /// No description provided for @catProphetic.
  ///
  /// In en, this message translates to:
  /// **'Comprehensive prophetic duas'**
  String get catProphetic;

  /// No description provided for @catDeceased.
  ///
  /// In en, this message translates to:
  /// **'Dua for the deceased'**
  String get catDeceased;

  /// No description provided for @vibrationOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off vibration'**
  String get vibrationOff;

  /// No description provided for @vibrationOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on vibration'**
  String get vibrationOn;

  /// No description provided for @soundOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off sound'**
  String get soundOff;

  /// No description provided for @soundOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on sound'**
  String get soundOn;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @afterPrayer.
  ///
  /// In en, this message translates to:
  /// **'After prayer'**
  String get afterPrayer;

  /// No description provided for @openTarget.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openTarget;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(String step, String total);

  /// No description provided for @reachedN.
  ///
  /// In en, this message translates to:
  /// **'Reached {n}'**
  String reachedN(String n);

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'Next: {text}'**
  String movedTo(String text);

  /// No description provided for @roundDone.
  ///
  /// In en, this message translates to:
  /// **'Round {n} complete'**
  String roundDone(String n);

  /// No description provided for @mayAllahAccept.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept it from you'**
  String get mayAllahAccept;

  /// No description provided for @ofN.
  ///
  /// In en, this message translates to:
  /// **'of {n}'**
  String ofN(String n);

  /// No description provided for @openCount.
  ///
  /// In en, this message translates to:
  /// **'Open count'**
  String get openCount;

  /// No description provided for @tapAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to count'**
  String get tapAnywhere;

  /// No description provided for @completions.
  ///
  /// In en, this message translates to:
  /// **'Completions'**
  String get completions;

  /// No description provided for @rounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get rounds;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @enableRemindersSwitch.
  ///
  /// In en, this message translates to:
  /// **'Enable reminders'**
  String get enableRemindersSwitch;

  /// No description provided for @remindersOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Times are calculated on your device from your location'**
  String get remindersOnDevice;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for the app in your device settings'**
  String get allowNotifications;

  /// No description provided for @exactLateTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders may arrive a few minutes late'**
  String get exactLateTitle;

  /// No description provided for @exactLateHint.
  ///
  /// In en, this message translates to:
  /// **'Allow exact timing so the iftar reminder arrives on time'**
  String get exactLateHint;

  /// No description provided for @sectionAdhan.
  ///
  /// In en, this message translates to:
  /// **'Adhan'**
  String get sectionAdhan;

  /// No description provided for @adhanAlert.
  ///
  /// In en, this message translates to:
  /// **'Adhan alert'**
  String get adhanAlert;

  /// No description provided for @adhanAlertHint.
  ///
  /// In en, this message translates to:
  /// **'When each prayer time begins, based on your location'**
  String get adhanAlertHint;

  /// No description provided for @adhanSound.
  ///
  /// In en, this message translates to:
  /// **'Adhan sound'**
  String get adhanSound;

  /// No description provided for @adhanSoundOn.
  ///
  /// In en, this message translates to:
  /// **'The adhan plays with the notification'**
  String get adhanSoundOn;

  /// No description provided for @adhanSoundOff.
  ///
  /// In en, this message translates to:
  /// **'Regular notification sound'**
  String get adhanSoundOff;

  /// No description provided for @sectionRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get sectionRamadan;

  /// No description provided for @suhoorReminder.
  ///
  /// In en, this message translates to:
  /// **'Suhoor reminder'**
  String get suhoorReminder;

  /// No description provided for @suhoorReminderHint.
  ///
  /// In en, this message translates to:
  /// **'{n} minutes before imsak'**
  String suhoorReminderHint(String n);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesShort(String n);

  /// No description provided for @iftarReminder.
  ///
  /// In en, this message translates to:
  /// **'Iftar reminder'**
  String get iftarReminder;

  /// No description provided for @iftarReminderHint.
  ///
  /// In en, this message translates to:
  /// **'At the maghrib adhan, with the iftar dua'**
  String get iftarReminderHint;

  /// No description provided for @sectionQuranAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Quran & adhkar'**
  String get sectionQuranAdhkar;

  /// No description provided for @wirdReminder.
  ///
  /// In en, this message translates to:
  /// **'Today\'s wird reminder'**
  String get wirdReminder;

  /// No description provided for @wirdReminderHint.
  ///
  /// In en, this message translates to:
  /// **'Daily at {time} if you haven\'t finished it'**
  String wirdReminderHint(String time);

  /// No description provided for @morningAdhkarHint.
  ///
  /// In en, this message translates to:
  /// **'{n} minutes after fajr'**
  String morningAdhkarHint(String n);

  /// No description provided for @eveningAdhkarHint.
  ///
  /// In en, this message translates to:
  /// **'{n} minutes after asr'**
  String eveningAdhkarHint(String n);

  /// No description provided for @remindersFooter.
  ///
  /// In en, this message translates to:
  /// **'Suhoor and iftar reminders only run on Ramadan days, and in Ramadan the maghrib adhan comes with the iftar reminder. Reminders are scheduled for the coming days and refreshed every time you open the app.'**
  String get remindersFooter;

  /// No description provided for @channelReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get channelReminders;

  /// No description provided for @channelRemindersDesc.
  ///
  /// In en, this message translates to:
  /// **'Suhoor, iftar, wird and adhkar reminders'**
  String get channelRemindersDesc;

  /// No description provided for @channelAdhan.
  ///
  /// In en, this message translates to:
  /// **'Adhan'**
  String get channelAdhan;

  /// No description provided for @channelAdhanDesc.
  ///
  /// In en, this message translates to:
  /// **'Prayer time alerts with the adhan'**
  String get channelAdhanDesc;

  /// No description provided for @channelRecitation.
  ///
  /// In en, this message translates to:
  /// **'Recitation'**
  String get channelRecitation;

  /// No description provided for @suhoorTitle.
  ///
  /// In en, this message translates to:
  /// **'Suhoor'**
  String get suhoorTitle;

  /// No description provided for @suhoorBody.
  ///
  /// In en, this message translates to:
  /// **'{n} minutes left until imsak. \"Take suhoor, for in suhoor there is blessing.\"'**
  String suhoorBody(String n);

  /// No description provided for @iftarTitle.
  ///
  /// In en, this message translates to:
  /// **'It\'s time for iftar'**
  String get iftarTitle;

  /// No description provided for @iftarBody.
  ///
  /// In en, this message translates to:
  /// **'The thirst is gone, the veins are moistened, and the reward is assured, if Allah wills.'**
  String get iftarBody;

  /// No description provided for @morningTitle.
  ///
  /// In en, this message translates to:
  /// **'Morning adhkar'**
  String get morningTitle;

  /// No description provided for @morningBody.
  ///
  /// In en, this message translates to:
  /// **'Start your day with the remembrance of Allah'**
  String get morningBody;

  /// No description provided for @eveningTitle.
  ///
  /// In en, this message translates to:
  /// **'Evening adhkar'**
  String get eveningTitle;

  /// No description provided for @eveningBody.
  ///
  /// In en, this message translates to:
  /// **'Protect your evening with the remembrance of Allah'**
  String get eveningBody;

  /// No description provided for @wirdTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s wird'**
  String get wirdTitle;

  /// No description provided for @wirdBodyPages.
  ///
  /// In en, this message translates to:
  /// **'Today\'s wird: pages {from} to {to}'**
  String wirdBodyPages(String from, String to);

  /// No description provided for @wirdBodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget your Quran wird today'**
  String get wirdBodyGeneric;

  /// No description provided for @adhanTitle.
  ///
  /// In en, this message translates to:
  /// **'Adhan: {name}'**
  String adhanTitle(String name);

  /// No description provided for @adhanBody.
  ///
  /// In en, this message translates to:
  /// **'It is now time for {name} prayer'**
  String adhanBody(String name);

  /// No description provided for @widgetKhatmaDone.
  ///
  /// In en, this message translates to:
  /// **'You completed your khatma. May Allah accept it.'**
  String get widgetKhatmaDone;

  /// No description provided for @widgetStartsIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your khatma starts in {n} day} other{Your khatma starts in {n} days}}'**
  String widgetStartsIn(int count, String n);

  /// No description provided for @widgetWird.
  ///
  /// In en, this message translates to:
  /// **'Today\'s wird: p. {from}-{to}'**
  String widgetWird(String from, String to);

  /// No description provided for @mediaBasmala.
  ///
  /// In en, this message translates to:
  /// **'Surah {surah}: Basmala'**
  String mediaBasmala(String surah);

  /// No description provided for @playbackError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play the recitation. Check your internet connection.'**
  String get playbackError;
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
      <String>['ar', 'en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
