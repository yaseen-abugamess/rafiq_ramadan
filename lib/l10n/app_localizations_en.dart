// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Rafiq Ramadan';

  @override
  String get tabToday => 'Today';

  @override
  String get tabMushaf => 'Quran';

  @override
  String get tabAdhkar => 'Adhkar';

  @override
  String get tabKhatma => 'My Khatma';

  @override
  String get copied => 'Copied';

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get reciter => 'Reciter';

  @override
  String get downloadedRecitations => 'Downloaded recitations';

  @override
  String get listenOffline => 'Listen offline';

  @override
  String get reminders => 'Reminders';

  @override
  String get todaysWird => 'Today\'s wird';

  @override
  String pageRange(String from, String to) {
    return 'Pages $from to $to';
  }

  @override
  String percent(String n) {
    return '$n%';
  }

  @override
  String get timeAm => 'AM';

  @override
  String get timePm => 'PM';

  @override
  String get hijriSuffix => 'AH';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get locationServiceOff => 'Location is turned off on your phone';

  @override
  String get locationDenied => 'Location access was not allowed';

  @override
  String get locationFailed =>
      'Could not find your location. Try near a window or outdoors';

  @override
  String get enableReminders => 'Turn on reminders';

  @override
  String get enableRemindersHint =>
      'Adhan, suhoor, iftar and daily wird alerts';

  @override
  String get greetingRamadan => 'Ramadan Kareem';

  @override
  String get greeting => 'Assalamu alaikum';

  @override
  String get settings => 'Settings';

  @override
  String get untilImsak => 'Time left until imsak';

  @override
  String get untilIftar => 'Time left until iftar';

  @override
  String nextPrayer(String name) {
    return 'Next prayer: $name';
  }

  @override
  String get locationMeccaTitle => 'Times are set for Makkah';

  @override
  String get locationMeccaHint => 'Set your location for accurate times';

  @override
  String get lastTenTitle => 'The last ten nights: seek Laylat al-Qadr';

  @override
  String get planKhatma => 'Plan your khatma';

  @override
  String get planKhatmaHint =>
      'Choose how many khatmas and we\'ll split the daily wird for you';

  @override
  String get planFinished =>
      'You completed your plan. May Allah accept it from you.';

  @override
  String planStartsIn(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your plan starts in $n days',
      one: 'Your plan starts in $n day',
    );
    return '$_temp0';
  }

  @override
  String get adhkarForNow => 'Adhkar for now';

  @override
  String get duaOfTheDay => 'Dua of the day';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Device';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get hijriAdjust => 'Hijri date adjustment';

  @override
  String get hijriAdjustHint =>
      'If the date differs from your country\'s announcement of the new month';

  @override
  String get locationUpdated => 'Location updated';

  @override
  String get updateLocation => 'Update location';

  @override
  String get setLocation => 'Set location';

  @override
  String get remindersSubtitle => 'Adhan, suhoor, iftar, wird and adhkar';

  @override
  String get aboutSadaqah =>
      'Rafiq Ramadan, a sadaqah jariyah\nCompletely free, no ads, and no data collected.\nPlease remember us in your duas.';

  @override
  String get khatmaSetupTitle => 'Plan your Ramadan khatma';

  @override
  String get khatmaSetupHint =>
      'We split the Quran across the days of the month. Miss a day and the rest is redistributed automatically.';

  @override
  String get khatmaCount => 'Number of khatmas';

  @override
  String get planDuration => 'Plan length';

  @override
  String daysN(String n) {
    return '$n days';
  }

  @override
  String get startsOn => 'Start';

  @override
  String get firstOfRamadan => '1st of Ramadan';

  @override
  String get fromToday => 'From today';

  @override
  String startDate(String date) {
    return 'Start date: $date';
  }

  @override
  String get dedicateLabel => 'Dedicate the reward (optional)';

  @override
  String get dedicateHint => 'e.g. my late father';

  @override
  String dailyWirdEstimate(String pages, String juz) {
    return 'Your daily wird: about $pages pages ($juz juz)';
  }

  @override
  String get startPlan => 'Start plan';

  @override
  String get cancelPlanQuestion => 'Cancel the plan?';

  @override
  String get cancelPlanBody => 'Your progress in this khatma will be deleted.';

  @override
  String get cancelPlan => 'Cancel plan';

  @override
  String dedicatedTo(String name) {
    return 'Khatma dedicated to: $name\nO Allah, place its reward in their scale of good deeds';
  }

  @override
  String pagesProgress(String done, String total) {
    return '$done of $total pages';
  }

  @override
  String get daysLeft => 'Days left';

  @override
  String get khatmasDone => 'Khatmas completed';

  @override
  String pagesShort(String n) {
    return '$n p.';
  }

  @override
  String get khatmaFinishedMessage =>
      'May Allah accept it from you! You completed your plan.\nThe dua upon completing the Quran is a time when prayers are answered, so make plenty of dua.';

  @override
  String planStartsInRead(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The plan starts in $n days. You can read whenever you like.',
      one: 'The plan starts in $n day. You can read whenever you like.',
    );
    return '$_temp0';
  }

  @override
  String get readElsewhere => 'I read today\'s wird from another mushaf';

  @override
  String surahName(String name) {
    return 'Surah $name';
  }

  @override
  String verseTitle(String surah, String n) {
    return 'Surah $surah, verse $n';
  }

  @override
  String get listenFromVerse => 'Listen from this verse';

  @override
  String get copyVerse => 'Copy verse';

  @override
  String get removeBookmark => 'Remove page bookmark';

  @override
  String get addBookmark => 'Bookmark this page';

  @override
  String get fontSize => 'Font size';

  @override
  String get nightMode => 'Night mode';

  @override
  String get nightModeHint => 'Easy on the eyes for taraweeh and night reading';

  @override
  String get makki => 'Meccan';

  @override
  String get madani => 'Medinan';

  @override
  String versesCount(String n) {
    return '$n verses';
  }

  @override
  String get listenToPage => 'Listen to this page';

  @override
  String get bookmark => 'Bookmark';

  @override
  String get readingSettings => 'Reading settings';

  @override
  String juzN(String n) {
    return 'Juz $n';
  }

  @override
  String pageN(String n) {
    return 'Page $n';
  }

  @override
  String wirdProgress(String done, String target) {
    return 'Today\'s wird $done/$target';
  }

  @override
  String verseN(String n) {
    return 'Verse $n';
  }

  @override
  String get stop => 'Stop';

  @override
  String get previousVerse => 'Previous verse';

  @override
  String get nextVerse => 'Next verse';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Play';

  @override
  String get repeatVerse => 'Repeat verse for memorization';

  @override
  String get chooseReciter => 'Choose a reciter';

  @override
  String get searchSurah => 'Search for a surah';

  @override
  String get tabSurahs => 'Surahs';

  @override
  String get tabJuz => 'Juz';

  @override
  String get tabBookmarks => 'Bookmarks';

  @override
  String get continueWhereLeft => 'Continue where you left off';

  @override
  String pageShort(String n) {
    return 'p. $n';
  }

  @override
  String get noBookmarks =>
      'No bookmarks yet\nTap the bookmark icon while reading to save a page';

  @override
  String get change => 'Change';

  @override
  String surahsDownloaded(String done, String total) {
    return '$done of $total surahs';
  }

  @override
  String megabytes(String n) {
    return '$n MB';
  }

  @override
  String stopDownloads(String n) {
    return 'Stop downloading ($n queued)';
  }

  @override
  String gigabytes(String n) {
    return '$n GB';
  }

  @override
  String downloadAllBodySize(String reciter, String size) {
    return 'The remaining surahs by $reciter will be downloaded, about $size. Wi-Fi is best, and make sure there is enough free space.';
  }

  @override
  String get downloadAllQuestion => 'Download the whole Quran?';

  @override
  String downloadAllBody(String reciter) {
    return '$reciter will be downloaded for every surah. This can take several hundred megabytes, so Wi-Fi is recommended.';
  }

  @override
  String get download => 'Download';

  @override
  String get downloadAll => 'Download the whole Quran';

  @override
  String get deleteDownloadsQuestion => 'Delete downloads?';

  @override
  String deleteDownloadsBody(String reciter) {
    return 'All of $reciter\'s downloaded surahs will be deleted from this device.';
  }

  @override
  String get delete => 'Delete';

  @override
  String get deleteReciterDownloads => 'Delete this reciter\'s downloads';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get deleteFromDevice => 'Delete from device';

  @override
  String get cancel => 'Cancel';

  @override
  String get downloadFailed => 'Download failed, try again';

  @override
  String get adhkarTitle => 'Adhkar & Duas';

  @override
  String adhkarCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n adhkar',
      one: '$n dhikr',
    );
    return '$_temp0';
  }

  @override
  String get tasbeeh => 'Tasbeeh';

  @override
  String get tasbeehHint => 'Dhikr counter';

  @override
  String get adhkarFooter =>
      'Duas from the Quran and Sunnah show their source. General duas are marked as not being hadith.';

  @override
  String get once => 'Once';

  @override
  String get catMorning => 'Morning adhkar';

  @override
  String get catEvening => 'Evening adhkar';

  @override
  String get catFasting => 'Fasting & iftar';

  @override
  String get catQuranic => 'Duas from the Quran';

  @override
  String get catProphetic => 'Comprehensive prophetic duas';

  @override
  String get catDeceased => 'Dua for the deceased';

  @override
  String get vibrationOff => 'Turn off vibration';

  @override
  String get vibrationOn => 'Turn on vibration';

  @override
  String get soundOff => 'Turn off sound';

  @override
  String get soundOn => 'Turn on sound';

  @override
  String get reset => 'Reset';

  @override
  String get afterPrayer => 'After prayer';

  @override
  String get openTarget => 'Open';

  @override
  String stepOf(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String reachedN(String n) {
    return 'Reached $n';
  }

  @override
  String movedTo(String text) {
    return 'Next: $text';
  }

  @override
  String roundDone(String n) {
    return 'Round $n complete';
  }

  @override
  String get mayAllahAccept => 'May Allah accept it from you';

  @override
  String ofN(String n) {
    return 'of $n';
  }

  @override
  String get openCount => 'Open count';

  @override
  String get tapAnywhere => 'Tap anywhere to count';

  @override
  String get completions => 'Completions';

  @override
  String get rounds => 'Rounds';

  @override
  String get total => 'Total';

  @override
  String get today => 'Today';

  @override
  String get undo => 'Undo';

  @override
  String get enableRemindersSwitch => 'Enable reminders';

  @override
  String get remindersOnDevice =>
      'Times are calculated on your device from your location';

  @override
  String get allowNotifications =>
      'Allow notifications for the app in your device settings';

  @override
  String get exactLateTitle => 'Reminders may arrive a few minutes late';

  @override
  String get exactLateHint =>
      'Allow exact timing so the iftar reminder arrives on time';

  @override
  String get sectionAdhan => 'Adhan';

  @override
  String get adhanAlert => 'Adhan alert';

  @override
  String get adhanAlertHint =>
      'When each prayer time begins, based on your location';

  @override
  String get adhanSound => 'Adhan sound';

  @override
  String get adhanSoundOn => 'The adhan plays with the notification';

  @override
  String get adhanSoundOff => 'Regular notification sound';

  @override
  String get sectionRamadan => 'Ramadan';

  @override
  String get suhoorReminder => 'Suhoor reminder';

  @override
  String suhoorReminderHint(String n) {
    return '$n minutes before imsak';
  }

  @override
  String minutesShort(String n) {
    return '$n min';
  }

  @override
  String get iftarReminder => 'Iftar reminder';

  @override
  String get iftarReminderHint => 'At the maghrib adhan, with the iftar dua';

  @override
  String get sectionQuranAdhkar => 'Quran & adhkar';

  @override
  String get wirdReminder => 'Today\'s wird reminder';

  @override
  String wirdReminderHint(String time) {
    return 'Daily at $time if you haven\'t finished it';
  }

  @override
  String morningAdhkarHint(String n) {
    return '$n minutes after fajr';
  }

  @override
  String eveningAdhkarHint(String n) {
    return '$n minutes after asr';
  }

  @override
  String get remindersFooter =>
      'Suhoor and iftar reminders only run on Ramadan days, and in Ramadan the maghrib adhan comes with the iftar reminder. Reminders are scheduled for the coming days and refreshed every time you open the app.';

  @override
  String get channelReminders => 'Reminders';

  @override
  String get channelRemindersDesc => 'Suhoor, iftar, wird and adhkar reminders';

  @override
  String get channelAdhan => 'Adhan';

  @override
  String get channelAdhanDesc => 'Prayer time alerts with the adhan';

  @override
  String get channelRecitation => 'Recitation';

  @override
  String get suhoorTitle => 'Suhoor';

  @override
  String suhoorBody(String n) {
    return '$n minutes left until imsak. \"Take suhoor, for in suhoor there is blessing.\"';
  }

  @override
  String get iftarTitle => 'It\'s time for iftar';

  @override
  String get iftarBody =>
      'The thirst is gone, the veins are moistened, and the reward is assured, if Allah wills.';

  @override
  String get morningTitle => 'Morning adhkar';

  @override
  String get morningBody => 'Start your day with the remembrance of Allah';

  @override
  String get eveningTitle => 'Evening adhkar';

  @override
  String get eveningBody =>
      'Protect your evening with the remembrance of Allah';

  @override
  String get wirdTitle => 'Today\'s wird';

  @override
  String wirdBodyPages(String from, String to) {
    return 'Today\'s wird: pages $from to $to';
  }

  @override
  String get wirdBodyGeneric => 'Don\'t forget your Quran wird today';

  @override
  String adhanTitle(String name) {
    return 'Adhan: $name';
  }

  @override
  String adhanBody(String name) {
    return 'It is now time for $name prayer';
  }

  @override
  String get widgetKhatmaDone =>
      'You completed your khatma. May Allah accept it.';

  @override
  String widgetStartsIn(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your khatma starts in $n days',
      one: 'Your khatma starts in $n day',
    );
    return '$_temp0';
  }

  @override
  String widgetWird(String from, String to) {
    return 'Today\'s wird: p. $from-$to';
  }

  @override
  String mediaBasmala(String surah) {
    return 'Surah $surah: Basmala';
  }

  @override
  String get playbackError =>
      'Couldn\'t play the recitation. Check your internet connection.';

  @override
  String get listenWird => 'Continue by listening';

  @override
  String listenWirdHint(String page) {
    return 'Starts at page $page and stops when today\'s wird is done';
  }

  @override
  String wirdReadAndHeard(String heard, String read) {
    return 'Today: $read pages read, $heard heard';
  }

  @override
  String get completionCard => 'Completion card';

  @override
  String get completionCardHint => 'A picture to share with your family';

  @override
  String get cardTitle => 'The Quran has been completed';

  @override
  String get cardDedicatedTo => 'Dedicated to';

  @override
  String get cardDua => 'O Allah, accept it and make it light and mercy';

  @override
  String get cardFamily => 'A family khatma';

  @override
  String get shareImage => 'Share picture';

  @override
  String get shareFailed => 'Couldn\'t share. Please try again.';

  @override
  String get familyKhatma => 'Family khatma';

  @override
  String get familyIntro =>
      'Share the 30 juz with your family. No accounts: everyone gets their share by link or QR code.';

  @override
  String get familyNew => 'New family khatma';

  @override
  String get familyCreate => 'Create';

  @override
  String get familyPaste => 'Open a link you received';

  @override
  String get familyPasteHint => 'Paste the message or link here';

  @override
  String get familyOpen => 'Open';

  @override
  String get familyUnnamed => 'Family khatma';

  @override
  String familyFor(String name) {
    return 'Khatma for $name';
  }

  @override
  String familyProgress(String done, String total) {
    return '$done of $total juz completed';
  }

  @override
  String get familyPick => 'Tap the juz to give to someone';

  @override
  String get familyAssign => 'Give to…';

  @override
  String get familyReaderName => 'Reader\'s name';

  @override
  String get familyMe => 'Me';

  @override
  String get familyReaders => 'Readers';

  @override
  String get familySendShare => 'Send their share';

  @override
  String get familyScan =>
      'They scan this with the phone camera, or you send the link';

  @override
  String get familySendLink => 'Send link';

  @override
  String familyInviteMessage(String juz) {
    return 'Your share of the family khatma: juz $juz\nOpen it here:';
  }

  @override
  String familyInviteMessageFor(String juz, String name) {
    return 'Your share of the khatma for $name: juz $juz\nOpen it here:';
  }

  @override
  String familyDoneMessage(String juz) {
    return 'Alhamdulillah, I finished juz $juz of the family khatma.\nOpen this to record it:';
  }

  @override
  String get familyTellOrganizer => 'Tell the organizer';

  @override
  String get familyRead => 'Read';

  @override
  String get familyMarkDone => 'Mark as completed';

  @override
  String get familyMarkNotDone => 'Mark as not completed';

  @override
  String get familyUnassign => 'Take back this juz';

  @override
  String get familyJoined => 'Your share was added';

  @override
  String get familyMarked => 'Recorded, may Allah accept it';

  @override
  String get familyUnknown => 'This link is for a khatma on another phone';

  @override
  String get familyOwnInvite =>
      'You organize this khatma. Send the link to the reader.';

  @override
  String get familyBadLink => 'This isn\'t a valid khatma link';

  @override
  String get familyDelete => 'Delete khatma';

  @override
  String get familyDeleteBody => 'It will be removed from this phone only.';

  @override
  String get familyAssignAction => 'Give';

  @override
  String nightOf(String n) {
    return 'Night $n of Ramadan';
  }

  @override
  String get lastTenLog => 'Last ten nights log';

  @override
  String get lastTenHadithSource =>
      'Reported by al-Bukhari: \"Seek Laylat al-Qadr in the odd nights of the last ten of Ramadan.\"';

  @override
  String get lastTenOddHint =>
      'The bold border marks the odd nights. The night comes before its day. Night 30 applies only if Ramadan is thirty days.';

  @override
  String get deedQiyam => 'Night prayer';

  @override
  String get deedQuran => 'Reciting the Quran';

  @override
  String get deedDua => 'Dua';

  @override
  String get deedIstighfar => 'Seeking forgiveness';

  @override
  String get deedSadaqah => 'Charity';

  @override
  String get lastTenPrivate =>
      'This log is for you alone. It stays on your device.';

  @override
  String get lastTenReminder => 'Last ten nights';

  @override
  String get lastTenReminderHint =>
      'An hour after Isha, on the last ten nights';

  @override
  String get lastTenNotifyBody => 'Your share of prayer, Quran and dua tonight';

  @override
  String get taraweehTitle => 'Taraweeh companion';

  @override
  String get taraweehCard => 'Tonight\'s taraweeh';

  @override
  String get taraweehChoose => 'What will the imam recite tonight?';

  @override
  String get taraweehCustom => 'Custom pages';

  @override
  String get fromPage => 'From page';

  @override
  String get toPage => 'To page';

  @override
  String get nextPage => 'one page forward';

  @override
  String get previousPage => 'one page back';

  @override
  String get taraweehOpen => 'Open the mushaf here';

  @override
  String get taraweehDone => 'I prayed taraweeh tonight';

  @override
  String get taraweehDoneHint =>
      'Tomorrow\'s suggestion starts where tonight ends';

  @override
  String get meaningsWords => 'Word meanings';

  @override
  String get meaningsVerses => 'Meaning of the verses';

  @override
  String get meaningsBefore =>
      'Read them before the prayer, and put the phone away during it';

  @override
  String get meaningsOffline =>
      'The meanings could not be loaded. Connect to the internet once; they then stay on your device.';

  @override
  String get retry => 'Try again';

  @override
  String get khatmaCountOther => 'Other';

  @override
  String khatmaCountHint(String max) {
    return 'Type a number up to $max';
  }

  @override
  String wirdLong(String count, String from) {
    return '$count pages, starting at page $from';
  }

  @override
  String countdownTitle(String year) {
    return 'Until Ramadan $year';
  }

  @override
  String countdownUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get countdownTomorrow => 'Ramadan is tomorrow';

  @override
  String get countdownTonight => 'Tonight is the first night of Ramadan';

  @override
  String countdownDate(String date) {
    return 'Expected $date, subject to the moon sighting';
  }

  @override
  String get countdownDua => 'O Allah, let us reach Ramadan';

  @override
  String get placeDefault => 'Makkah (default)';

  @override
  String placeNear(String city) {
    return 'Near $city';
  }

  @override
  String get placeUnknown => 'Your saved location';

  @override
  String placeUpdate(String place) {
    return 'Prayer times for $place. Tap to update';
  }

  @override
  String khatmaCountMax(String max) {
    return 'The most is $max khatmas';
  }

  @override
  String get beforeAdhan => 'Alert before adhan';

  @override
  String get beforeIqama => 'Alert before iqama';

  @override
  String minutesBefore(int n, String s) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$s minutes',
      one: '1 minute',
    );
    return '$_temp0 before';
  }

  @override
  String beforeAdhanTitle(int n, String s, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$s minutes',
      one: '1 minute',
    );
    return '$name adhan in $_temp0';
  }

  @override
  String beforeAdhanBody(String time) {
    return 'The adhan is at $time';
  }

  @override
  String beforeIqamaTitle(int n, String s, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$s minutes',
      one: '1 minute',
    );
    return '$name iqama in $_temp0';
  }

  @override
  String beforeIqamaBody(String time) {
    return 'The iqama is at $time, as you set it';
  }

  @override
  String get iqamaTimes => 'Time from adhan to iqama';

  @override
  String get iqamaTimesHint =>
      'Set them as in your mosque. The Today page counts down to them. Friday Dhuhr has no iqama time.';

  @override
  String iqamaToday(String time, String alert) {
    return 'Iqama $time, alert $alert';
  }

  @override
  String get iqamaTooClose =>
      'No alert: the iqama comes too soon after the adhan';

  @override
  String get prayersToAlert => 'Alert me for';

  @override
  String get alertsIosNote =>
      'iPhone limits how many alerts an app can queue. Open the app at least every two days so the alerts before adhan and iqama keep coming.';

  @override
  String get lessMinutes => 'One minute less';

  @override
  String get moreMinutes => 'One minute more';

  @override
  String untilIqama(String name) {
    return 'Time left until $name iqama';
  }

  @override
  String prayerTimeNow(String name) {
    return 'Time for $name prayer';
  }

  @override
  String get fridayPrayerTime => 'Time for Friday prayer';

  @override
  String iqamaAt(String time) {
    return 'Iqama $time';
  }

  @override
  String adhanAt(String time) {
    return 'Adhan $time';
  }

  @override
  String get locating => 'Finding your location…';

  @override
  String get openSettings => 'Open settings';

  @override
  String get adhkarDaily => 'Daily adhkar';

  @override
  String get duasByNeed => 'Duas for every need';

  @override
  String get duasCollected => 'Comprehensive duas';

  @override
  String get generalDuas => 'General duas';

  @override
  String get generalDuasHint => 'Good words to pray with, not from hadith';

  @override
  String duaCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n duas',
      one: '$n dua',
    );
    return '$_temp0';
  }

  @override
  String get catPrayer => 'After-prayer adhkar';

  @override
  String get catForgiveness => 'Forgiveness';

  @override
  String get catProvision => 'Provision & blessing';

  @override
  String get catEase => 'Ease & success';

  @override
  String get catRelief => 'Worry & peace of heart';

  @override
  String get catFamily => 'Parents & family';

  @override
  String get catHealth => 'Healing & wellbeing';

  @override
  String get catGuidance => 'Guidance';

  @override
  String get catProtection => 'Protection';

  @override
  String get catHereafter => 'The Hereafter';

  @override
  String get catLong => 'Longer duas';

  @override
  String get prayerJumuah => 'Jumu\'ah';

  @override
  String get fridayTime => 'Friday prayer at my mosque';

  @override
  String fridayTimeUnset(String time) {
    return 'Adhan at the start of Dhuhr, $time. Tap to set your mosque\'s time';
  }

  @override
  String fridayTimeSet(String time) {
    return 'Friday adhan at $time';
  }

  @override
  String fridayTimeOutside(String time, String dhuhr, String asr) {
    return '$time is outside Dhuhr this Friday ($dhuhr to $asr), so the adhan comes when Dhuhr begins';
  }

  @override
  String get fridayTimeClear => 'Back to Dhuhr time';

  @override
  String get myMosque => 'My mosque';

  @override
  String get myMosqueHint =>
      'Share its times by QR code, or show them on a screen';

  @override
  String get mosqueName => 'Mosque name';

  @override
  String get mosqueNameHint => 'For example: Al-Noor Mosque';

  @override
  String get mosqueNameAdd => 'Add the mosque name';

  @override
  String get mosqueSave => 'Save';

  @override
  String get mosqueEditTimes => 'Edit iqama and Friday times';

  @override
  String get mosqueFridayDhuhr => 'At the start of Dhuhr';

  @override
  String get mosqueShare => 'Share the mosque times';

  @override
  String get mosqueShareHint =>
      'Worshippers scan the code and get the same iqama and Friday times';

  @override
  String mosqueShareMessage(String name) {
    return 'Iqama and Friday times at $name\nOpen them here:';
  }

  @override
  String get mosqueUnnamed => 'our mosque';

  @override
  String get mosqueBadLink => 'This isn\'t a valid mosque link';

  @override
  String mosqueApplyTitle(String name) {
    return 'Use the times of $name?';
  }

  @override
  String get mosqueApplyBody =>
      'They replace your current iqama and Friday times. The adhan still follows your location.';

  @override
  String get mosqueApply => 'Use them';

  @override
  String get mosqueApplied => 'Mosque times set';

  @override
  String mosqueAfterAdhan(String n) {
    return '$n min after adhan';
  }

  @override
  String get mosqueScreen => 'Mosque screen';

  @override
  String get mosqueScreenHint =>
      'Prayer times and iqama countdown in large type, for a tablet or a connected display';

  @override
  String get mosqueScreenOpen => 'Show the screen';

  @override
  String get mosqueScreenNoLocation =>
      'Set your location first: the times are for Makkah now';

  @override
  String get mosqueScreenTips =>
      'The display stays on while this is open, so keep the device plugged in. Touch the screen to show the close button.';

  @override
  String get mosqueScreenClose => 'Close the screen';

  @override
  String get mosqueAdhan => 'Adhan';

  @override
  String get mosqueIqama => 'Iqama';

  @override
  String get mosqueSilence => 'Please silence your phones';

  @override
  String mosqueFridayAt(String time) {
    return 'Jumu\'ah $time';
  }

  @override
  String get planBehindTitle => 'No worries, carry on from here';

  @override
  String planBehindBody(String missed, String now, String usual) {
    return 'You missed $missed pages, so we spread them over the days left. Your wird is now $now pages a day instead of $usual.';
  }

  @override
  String planOverdueBody(String left) {
    return 'The plan\'s days are over and $left pages are left. Carry on with your usual wird, or add days to keep the reminders.';
  }

  @override
  String get planKeepEnd => 'Keep the same end date';

  @override
  String planAddDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $n days',
      one: 'Add $n day',
    );
    return '$_temp0';
  }

  @override
  String planFewer(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aim for $n khatmas',
      one: 'Aim for $n khatma',
    );
    return '$_temp0';
  }

  @override
  String get duaNotebook => 'My dua notebook';

  @override
  String get duaNotebookHint => 'Your duas and the people you pray for';

  @override
  String get duaNotebookEmpty =>
      'Write what you want to ask Allah for, and the people you want to remember. Your notebook appears on the Today page in the last third of the night, and at iftar in Ramadan.';

  @override
  String get duaNotebookPrivate =>
      'Your notebook stays on this device only and never appears in notifications.';

  @override
  String get duaAdd => 'Add a dua';

  @override
  String get duaEdit => 'Edit dua';

  @override
  String get duaText => 'Dua';

  @override
  String get duaPerson => 'For whom? (optional)';

  @override
  String duaFor(String name) {
    return 'For $name';
  }

  @override
  String get duaDelete => 'Delete dua';

  @override
  String get duaDeleted => 'Dua deleted';

  @override
  String get duaMomentIftar => 'Iftar time: remember your duas';

  @override
  String get duaMomentNight =>
      'The last third of the night: a time for your duas';

  @override
  String get shareDua => 'Share dua';

  @override
  String get pictureStatus => 'Status';

  @override
  String get pictureSquare => 'Square';

  @override
  String get shareAsText => 'Share as text';

  @override
  String get pictureGreen => 'Green';

  @override
  String get pictureNight => 'Night';

  @override
  String get pictureLight => 'Light';

  @override
  String get catAll => 'All duas';
}
