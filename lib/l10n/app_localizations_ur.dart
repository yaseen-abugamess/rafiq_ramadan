// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'رفیقِ رمضان';

  @override
  String get tabToday => 'آج';

  @override
  String get tabMushaf => 'قرآن';

  @override
  String get tabAdhkar => 'اذکار';

  @override
  String get tabKhatma => 'میرا ختم';

  @override
  String get copied => 'کاپی ہو گیا';

  @override
  String get dialogCancel => 'واپس';

  @override
  String get continueReading => 'پڑھنا جاری رکھیں';

  @override
  String get reciter => 'قاری';

  @override
  String get downloadedRecitations => 'ڈاؤن لوڈ شدہ تلاوتیں';

  @override
  String get listenOffline => 'انٹرنیٹ کے بغیر سنیں';

  @override
  String get reminders => 'یاد دہانیاں';

  @override
  String get todaysWird => 'آج کا ورد';

  @override
  String pageRange(String from, String to) {
    return 'صفحہ $from سے صفحہ $to تک';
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
  String get hijriSuffix => 'ھ';

  @override
  String get prayerFajr => 'فجر';

  @override
  String get prayerSunrise => 'طلوع';

  @override
  String get prayerDhuhr => 'ظہر';

  @override
  String get prayerAsr => 'عصر';

  @override
  String get prayerMaghrib => 'مغرب';

  @override
  String get prayerIsha => 'عشاء';

  @override
  String get locationServiceOff => 'آپ کے فون میں لوکیشن بند ہے';

  @override
  String get locationDenied => 'لوکیشن تک رسائی کی اجازت نہیں دی گئی';

  @override
  String get locationFailed =>
      'آپ کی لوکیشن معلوم نہیں ہو سکی۔ کھڑکی کے قریب یا کھلی جگہ پر کوشش کریں';

  @override
  String get enableReminders => 'یاد دہانیاں آن کریں';

  @override
  String get enableRemindersHint =>
      'اذان، سحری، افطار اور روزانہ ورد کی اطلاعات';

  @override
  String get greetingRamadan => 'رمضان کریم';

  @override
  String get greeting => 'السلام علیکم';

  @override
  String get settings => 'ترتیبات';

  @override
  String get untilImsak => 'سحری ختم ہونے میں باقی وقت';

  @override
  String get untilIftar => 'افطار میں باقی وقت';

  @override
  String nextPrayer(String name) {
    return 'اگلی نماز: $name';
  }

  @override
  String get locationMeccaTitle => 'اوقات مکہ مکرمہ کے مطابق ہیں';

  @override
  String get locationMeccaHint => 'درست اوقات کے لیے اپنی لوکیشن سیٹ کریں';

  @override
  String get lastTenTitle => 'آخری عشرہ: لیلۃ القدر کو تلاش کریں';

  @override
  String get planKhatma => 'اپنے ختم کا منصوبہ بنائیں';

  @override
  String get planKhatmaHint =>
      'ختم کی تعداد منتخب کریں، ہم روزانہ کا ورد تقسیم کر دیں گے';

  @override
  String get planFinished => 'آپ نے اپنا منصوبہ مکمل کر لیا، اللہ قبول فرمائے';

  @override
  String planStartsIn(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آپ کا منصوبہ $n دن بعد شروع ہوگا',
    );
    return '$_temp0';
  }

  @override
  String get adhkarForNow => 'اس وقت کے اذکار';

  @override
  String get duaOfTheDay => 'آج کی دعا';

  @override
  String get appearance => 'ظاہری انداز';

  @override
  String get themeSystem => 'خودکار';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تاریک';

  @override
  String get language => 'زبان';

  @override
  String get languageSystem => 'ڈیوائس';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get hijriAdjust => 'ہجری تاریخ کی درستی';

  @override
  String get hijriAdjustHint =>
      'اگر تاریخ آپ کے ملک میں چاند کے اعلان سے مختلف ہو';

  @override
  String get locationUpdated => 'لوکیشن اپ ڈیٹ ہو گئی';

  @override
  String get updateLocation => 'لوکیشن اپ ڈیٹ کریں';

  @override
  String get setLocation => 'لوکیشن سیٹ کریں';

  @override
  String get remindersSubtitle => 'اذان، سحری، افطار، ورد اور اذکار';

  @override
  String get aboutSadaqah =>
      'رفیقِ رمضان — صدقۂ جاریہ\nمکمل طور پر مفت، کوئی اشتہار نہیں، اور کوئی ڈیٹا جمع نہیں کیا جاتا۔\nہمیں اپنی دعاؤں میں یاد رکھیں۔';

  @override
  String get khatmaSetupTitle => 'رمضان میں اپنے ختم کا منصوبہ بنائیں';

  @override
  String get khatmaSetupHint =>
      'ہم قرآن کو مہینے کے دنوں پر تقسیم کر دیتے ہیں۔ اگر کوئی دن رہ جائے تو باقی حصہ خود بخود دوبارہ تقسیم ہو جاتا ہے۔';

  @override
  String get khatmaCount => 'ختم کی تعداد';

  @override
  String get planDuration => 'منصوبے کی مدت';

  @override
  String daysN(String n) {
    return '$n دن';
  }

  @override
  String get startsOn => 'آغاز';

  @override
  String get firstOfRamadan => 'یکم رمضان';

  @override
  String get fromToday => 'آج سے';

  @override
  String startDate(String date) {
    return 'تاریخِ آغاز: $date';
  }

  @override
  String get dedicateLabel => 'ختم کا ثواب ہدیہ کریں (اختیاری)';

  @override
  String get dedicateHint => 'مثلاً: میرے مرحوم والد';

  @override
  String dailyWirdEstimate(String pages, String juz) {
    return 'آپ کا روزانہ ورد: تقریباً $pages صفحات ($juz پارے)';
  }

  @override
  String get startPlan => 'منصوبہ شروع کریں';

  @override
  String get cancelPlanQuestion => 'منصوبہ منسوخ کریں؟';

  @override
  String get cancelPlanBody => 'اس ختم میں آپ کی پیش رفت حذف ہو جائے گی۔';

  @override
  String get cancelPlan => 'منصوبہ منسوخ کریں';

  @override
  String dedicatedTo(String name) {
    return 'یہ ختم ہدیہ ہے: $name\nاے اللہ! اس کا ثواب ان کے نامۂ اعمال میں شامل فرما';
  }

  @override
  String pagesProgress(String done, String total) {
    return '$total میں سے $done صفحات';
  }

  @override
  String get daysLeft => 'باقی دن';

  @override
  String get khatmasDone => 'مکمل ختم';

  @override
  String pagesShort(String n) {
    return '$n ص';
  }

  @override
  String get khatmaFinishedMessage =>
      'اللہ قبول فرمائے! آپ نے اپنا منصوبہ مکمل کر لیا۔\nختمِ قرآن کی دعا قبولیت کے عظیم مواقع میں سے ہے، خوب دعا کریں۔';

  @override
  String planStartsInRead(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منصوبہ $n دن بعد شروع ہوگا۔ آپ جب چاہیں پڑھ سکتے ہیں۔',
    );
    return '$_temp0';
  }

  @override
  String get readElsewhere => 'میں نے آج کا ورد کسی اور مصحف سے پڑھ لیا';

  @override
  String surahName(String name) {
    return 'سورۃ $name';
  }

  @override
  String verseTitle(String surah, String n) {
    return 'سورۃ $surah، آیت $n';
  }

  @override
  String get listenFromVerse => 'اس آیت سے سنیں';

  @override
  String get copyVerse => 'آیت کاپی کریں';

  @override
  String get removeBookmark => 'صفحے کا نشان ہٹائیں';

  @override
  String get addBookmark => 'اس صفحے پر نشان لگائیں';

  @override
  String get fontSize => 'فونٹ سائز';

  @override
  String get nightMode => 'نائٹ موڈ';

  @override
  String get nightModeHint => 'تراویح اور رات میں پڑھنے کے لیے آنکھوں کو آرام';

  @override
  String get makki => 'مکی';

  @override
  String get madani => 'مدنی';

  @override
  String versesCount(String n) {
    return '$n آیات';
  }

  @override
  String get listenToPage => 'یہ صفحہ سنیں';

  @override
  String get bookmark => 'نشان';

  @override
  String get readingSettings => 'پڑھنے کی ترتیبات';

  @override
  String juzN(String n) {
    return 'پارہ $n';
  }

  @override
  String pageN(String n) {
    return 'صفحہ $n';
  }

  @override
  String wirdProgress(String done, String target) {
    return 'آج کا ورد $done/$target';
  }

  @override
  String verseN(String n) {
    return 'آیت $n';
  }

  @override
  String get stop => 'روکیں';

  @override
  String get previousVerse => 'پچھلی آیت';

  @override
  String get nextVerse => 'اگلی آیت';

  @override
  String get pause => 'وقفہ';

  @override
  String get play => 'چلائیں';

  @override
  String get repeatVerse => 'حفظ کے لیے آیت دہرائیں';

  @override
  String get chooseReciter => 'قاری منتخب کریں';

  @override
  String get searchSurah => 'سورت تلاش کریں';

  @override
  String get tabSurahs => 'سورتیں';

  @override
  String get tabJuz => 'پارے';

  @override
  String get tabBookmarks => 'نشانات';

  @override
  String get continueWhereLeft => 'جہاں چھوڑا تھا وہیں سے جاری رکھیں';

  @override
  String pageShort(String n) {
    return 'ص $n';
  }

  @override
  String get noBookmarks =>
      'ابھی کوئی نشان نہیں\nپڑھتے وقت صفحہ محفوظ کرنے کے لیے نشان کے آئیکن پر ٹیپ کریں';

  @override
  String get change => 'تبدیل کریں';

  @override
  String surahsDownloaded(String done, String total) {
    return '$total میں سے $done سورتیں';
  }

  @override
  String megabytes(String n) {
    return '$n MB';
  }

  @override
  String stopDownloads(String n) {
    return 'ڈاؤن لوڈ روکیں ($n قطار میں)';
  }

  @override
  String gigabytes(String n) {
    return '$n GB';
  }

  @override
  String downloadAllBodySize(String reciter, String size) {
    return '$reciter کی باقی سورتیں ڈاؤن لوڈ ہوں گی، حجم تقریباً $size ہے۔ Wi-Fi بہتر ہے، اور یقینی بنائیں کہ کافی جگہ خالی ہو۔';
  }

  @override
  String get downloadAllQuestion => 'پورا قرآن ڈاؤن لوڈ کریں؟';

  @override
  String downloadAllBody(String reciter) {
    return 'تمام سورتوں کے لیے $reciter کی تلاوت ڈاؤن لوڈ ہوگی۔ اس کا حجم کئی سو میگا بائٹ تک ہو سکتا ہے، اس لیے Wi-Fi بہتر ہے۔';
  }

  @override
  String get download => 'ڈاؤن لوڈ';

  @override
  String get downloadAll => 'پورا قرآن ڈاؤن لوڈ کریں';

  @override
  String get deleteDownloadsQuestion => 'ڈاؤن لوڈز حذف کریں؟';

  @override
  String deleteDownloadsBody(String reciter) {
    return '$reciter کی تمام ڈاؤن لوڈ شدہ سورتیں اس ڈیوائس سے حذف ہو جائیں گی۔';
  }

  @override
  String get delete => 'حذف کریں';

  @override
  String get deleteReciterDownloads => 'اس قاری کے ڈاؤن لوڈز حذف کریں';

  @override
  String get downloaded => 'ڈاؤن لوڈ شدہ';

  @override
  String get deleteFromDevice => 'ڈیوائس سے حذف کریں';

  @override
  String get cancel => 'منسوخ';

  @override
  String get downloadFailed => 'ڈاؤن لوڈ ناکام ہوا، دوبارہ کوشش کریں';

  @override
  String get adhkarTitle => 'اذکار و دعائیں';

  @override
  String adhkarCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n اذکار',
      one: '$n ذکر',
    );
    return '$_temp0';
  }

  @override
  String get tasbeeh => 'تسبیح';

  @override
  String get tasbeehHint => 'تسبیح کاؤنٹر';

  @override
  String get adhkarFooter =>
      'قرآن و سنت کی دعاؤں کے ساتھ حوالہ درج ہے، اور عمومی دعاؤں پر لکھا ہے کہ وہ حدیث نہیں ہیں۔';

  @override
  String get once => 'ایک بار';

  @override
  String get catMorning => 'صبح کے اذکار';

  @override
  String get catEvening => 'شام کے اذکار';

  @override
  String get catFasting => 'روزہ اور افطار';

  @override
  String get catQuranic => 'قرآنی دعائیں';

  @override
  String get catProphetic => 'جامع مسنون دعائیں';

  @override
  String get catDeceased => 'میت کے لیے دعا';

  @override
  String get vibrationOff => 'وائبریشن بند کریں';

  @override
  String get vibrationOn => 'وائبریشن آن کریں';

  @override
  String get soundOff => 'آواز بند کریں';

  @override
  String get soundOn => 'آواز آن کریں';

  @override
  String get reset => 'صفر کریں';

  @override
  String get afterPrayer => 'نماز کے بعد';

  @override
  String get openTarget => 'کھلا';

  @override
  String stepOf(String step, String total) {
    return '$total میں سے مرحلہ $step';
  }

  @override
  String reachedN(String n) {
    return '$n مکمل';
  }

  @override
  String movedTo(String text) {
    return 'اگلا: $text';
  }

  @override
  String roundDone(String n) {
    return 'دور $n مکمل';
  }

  @override
  String get mayAllahAccept => 'اللہ قبول فرمائے';

  @override
  String ofN(String n) {
    return '$n میں سے';
  }

  @override
  String get openCount => 'کھلی گنتی';

  @override
  String get tapAnywhere => 'گننے کے لیے کہیں بھی ٹیپ کریں';

  @override
  String get completions => 'تکمیل';

  @override
  String get rounds => 'دور';

  @override
  String get total => 'کل';

  @override
  String get today => 'آج';

  @override
  String get undo => 'واپس';

  @override
  String get enableRemindersSwitch => 'یاد دہانیاں فعال کریں';

  @override
  String get remindersOnDevice =>
      'اوقات آپ کی لوکیشن کے مطابق آپ کی ڈیوائس پر ہی شمار ہوتے ہیں';

  @override
  String get allowNotifications =>
      'ڈیوائس کی ترتیبات سے ایپ کے لیے اطلاعات کی اجازت دیں';

  @override
  String get exactLateTitle => 'یاد دہانیاں چند منٹ تاخیر سے آ سکتی ہیں';

  @override
  String get exactLateHint =>
      'درست وقت کی اجازت دیں تاکہ افطار کی یاد دہانی بروقت پہنچے';

  @override
  String get sectionAdhan => 'اذان';

  @override
  String get adhanAlert => 'اذان کی اطلاع';

  @override
  String get adhanAlertHint =>
      'آپ کی لوکیشن کے مطابق ہر نماز کا وقت شروع ہونے پر';

  @override
  String get adhanSound => 'اذان کی آواز';

  @override
  String get adhanSoundOn => 'اطلاع کے ساتھ اذان چلے گی';

  @override
  String get adhanSoundOff => 'عام اطلاع کی آواز';

  @override
  String get sectionRamadan => 'رمضان';

  @override
  String get suhoorReminder => 'سحری کی یاد دہانی';

  @override
  String suhoorReminderHint(String n) {
    return 'سحری ختم ہونے سے $n منٹ پہلے';
  }

  @override
  String minutesShort(String n) {
    return '$n منٹ';
  }

  @override
  String get iftarReminder => 'افطار کی یاد دہانی';

  @override
  String get iftarReminderHint => 'مغرب کی اذان پر، افطار کی دعا کے ساتھ';

  @override
  String get sectionQuranAdhkar => 'قرآن اور اذکار';

  @override
  String get wirdReminder => 'آج کے ورد کی یاد دہانی';

  @override
  String wirdReminderHint(String time) {
    return 'روزانہ $time بجے، اگر آپ نے مکمل نہ کیا ہو';
  }

  @override
  String morningAdhkarHint(String n) {
    return 'فجر کے $n منٹ بعد';
  }

  @override
  String eveningAdhkarHint(String n) {
    return 'عصر کے $n منٹ بعد';
  }

  @override
  String get remindersFooter =>
      'سحری اور افطار کی یاد دہانیاں صرف رمضان کے دنوں میں کام کرتی ہیں، اور رمضان میں مغرب کی اذان افطار کی یاد دہانی کے ساتھ آتی ہے۔ یاد دہانیاں آنے والے دنوں کے لیے شیڈول ہوتی ہیں اور ہر بار ایپ کھولنے پر دوبارہ ترتیب دی جاتی ہیں۔';

  @override
  String get channelReminders => 'یاد دہانیاں';

  @override
  String get channelRemindersDesc =>
      'سحری، افطار، ورد اور اذکار کی یاد دہانیاں';

  @override
  String get channelAdhan => 'اذان';

  @override
  String get channelAdhanDesc => 'اذان کی آواز کے ساتھ نماز کے وقت کی اطلاع';

  @override
  String get channelRecitation => 'تلاوت';

  @override
  String get suhoorTitle => 'سحری';

  @override
  String suhoorBody(String n) {
    return 'سحری ختم ہونے میں $n منٹ باقی ہیں۔ «سحری کھاؤ، کیونکہ سحری میں برکت ہے»';
  }

  @override
  String get iftarTitle => 'افطار کا وقت ہو گیا';

  @override
  String get iftarBody =>
      'ذَهَبَ الظَّمَأُ، وَابْتَلَّتِ الْعُرُوقُ، وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ';

  @override
  String get morningTitle => 'صبح کے اذکار';

  @override
  String get morningBody => 'اپنے دن کا آغاز اللہ کے ذکر سے کریں';

  @override
  String get eveningTitle => 'شام کے اذکار';

  @override
  String get eveningBody => 'اپنی شام کو اللہ کے ذکر سے محفوظ کریں';

  @override
  String get wirdTitle => 'آج کا ورد';

  @override
  String wirdBodyPages(String from, String to) {
    return 'آج کا ورد: صفحہ $from سے $to تک';
  }

  @override
  String get wirdBodyGeneric => 'آج قرآن کا ورد پڑھنا نہ بھولیں';

  @override
  String adhanTitle(String name) {
    return 'اذانِ $name';
  }

  @override
  String adhanBody(String name) {
    return 'نمازِ $name کا وقت ہو گیا ہے';
  }

  @override
  String get widgetKhatmaDone => 'آپ نے اپنا ختم مکمل کر لیا، اللہ قبول فرمائے';

  @override
  String widgetStartsIn(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آپ کا ختم $n دن بعد شروع ہوگا',
    );
    return '$_temp0';
  }

  @override
  String widgetWird(String from, String to) {
    return 'آج کا ورد: ص $from - $to';
  }

  @override
  String mediaBasmala(String surah) {
    return 'سورۃ $surah: بسم اللہ';
  }

  @override
  String get playbackError => 'تلاوت نہیں چل سکی، اپنا انٹرنیٹ کنکشن چیک کریں';

  @override
  String get listenWird => 'سن کر ورد مکمل کریں';

  @override
  String listenWirdHint(String page) {
    return 'صفحہ $page سے شروع ہو گا اور ورد مکمل ہونے پر رک جائے گا';
  }

  @override
  String wirdReadAndHeard(String heard, String read) {
    return 'آج: $read صفحات پڑھے، $heard سنے';
  }

  @override
  String get completionCard => 'ختم کا کارڈ';

  @override
  String get completionCardHint => 'گھر والوں کے ساتھ شیئر کرنے کے لیے تصویر';

  @override
  String get cardTitle => 'الحمد للہ، قرآنِ کریم کا ختم مکمل ہوا';

  @override
  String get cardDedicatedTo => 'ہدیہ برائے';

  @override
  String get cardDua => 'اے اللہ اسے قبول فرما اور نور و رحمت بنا';

  @override
  String get cardFamily => 'خاندانی ختم';

  @override
  String get shareImage => 'تصویر شیئر کریں';

  @override
  String get shareFailed => 'شیئر نہیں ہو سکا، دوبارہ کوشش کریں';

  @override
  String get familyKhatma => 'خاندانی ختم';

  @override
  String get familyIntro =>
      'تیس پارے آپس میں تقسیم کریں۔ اکاؤنٹ کے بغیر: ہر فرد کو اس کا حصہ لنک یا QR کوڈ سے ملتا ہے۔';

  @override
  String get familyNew => 'نیا خاندانی ختم';

  @override
  String get familyCreate => 'بنائیں';

  @override
  String get familyPaste => 'موصول شدہ لنک کھولیں';

  @override
  String get familyPasteHint => 'پیغام یا لنک یہاں پیسٹ کریں';

  @override
  String get familyOpen => 'کھولیں';

  @override
  String get familyUnnamed => 'خاندانی ختم';

  @override
  String familyFor(String name) {
    return '$name کے لیے ختم';
  }

  @override
  String familyProgress(String done, String total) {
    return '$total میں سے $done پارے مکمل';
  }

  @override
  String get familyPick => 'جو پارے دینے ہیں ان پر ٹیپ کریں';

  @override
  String get familyAssign => 'کسی کو دیں…';

  @override
  String get familyReaderName => 'پڑھنے والے کا نام';

  @override
  String get familyMe => 'میں';

  @override
  String get familyReaders => 'پڑھنے والے';

  @override
  String get familySendShare => 'ان کا حصہ بھیجیں';

  @override
  String get familyScan => 'فون کے کیمرے سے اسکین کریں، یا لنک بھیجیں';

  @override
  String get familySendLink => 'لنک بھیجیں';

  @override
  String familyInviteMessage(String juz) {
    return 'خاندانی ختم میں آپ کا حصہ: پارہ $juz\nیہاں سے کھولیں:';
  }

  @override
  String familyInviteMessageFor(String juz, String name) {
    return '$name کے لیے ختم میں آپ کا حصہ: پارہ $juz\nیہاں سے کھولیں:';
  }

  @override
  String familyDoneMessage(String juz) {
    return 'الحمد للہ، میں نے خاندانی ختم کا پارہ $juz مکمل کر لیا۔\nدرج کرنے کے لیے یہ کھولیں:';
  }

  @override
  String get familyTellOrganizer => 'منتظم کو بتائیں';

  @override
  String get familyRead => 'پڑھیں';

  @override
  String get familyMarkDone => 'مکمل نشان زد کریں';

  @override
  String get familyMarkNotDone => 'نامکمل نشان زد کریں';

  @override
  String get familyUnassign => 'یہ پارہ واپس لیں';

  @override
  String get familyJoined => 'آپ کا حصہ شامل ہو گیا';

  @override
  String get familyMarked => 'درج ہو گیا، اللہ قبول فرمائے';

  @override
  String get familyUnknown => 'یہ لنک کسی دوسرے فون کے ختم کا ہے';

  @override
  String get familyOwnInvite =>
      'آپ اس ختم کے منتظم ہیں، لنک پڑھنے والے کو بھیجیں';

  @override
  String get familyBadLink => 'یہ درست لنک نہیں ہے';

  @override
  String get familyDelete => 'ختم حذف کریں';

  @override
  String get familyDeleteBody => 'یہ صرف اس فون سے حذف ہو گا۔';

  @override
  String get familyAssignAction => 'دیں';

  @override
  String nightOf(String n) {
    return 'رمضان کی $nویں رات';
  }

  @override
  String get lastTenLog => 'آخری عشرے کا ریکارڈ';

  @override
  String get lastTenHadithSource =>
      'روایت بخاری: «لیلۃ القدر کو رمضان کے آخری عشرے کی طاق راتوں میں تلاش کرو»';

  @override
  String get lastTenOddHint =>
      'نمایاں کنارہ طاق راتوں کا ہے، اور رات اپنے دن سے پہلے آتی ہے۔ تیسویں رات صرف تیس دن کے مہینے میں ہوگی۔';

  @override
  String get deedQiyam => 'قیام اللیل';

  @override
  String get deedQuran => 'تلاوتِ قرآن';

  @override
  String get deedDua => 'دعا';

  @override
  String get deedIstighfar => 'استغفار';

  @override
  String get deedSadaqah => 'صدقہ';

  @override
  String get lastTenPrivate =>
      'یہ ریکارڈ صرف آپ کے لیے ہے اور آپ کے فون ہی پر رہتا ہے۔';

  @override
  String get lastTenReminder => 'آخری عشرے کی راتیں';

  @override
  String get lastTenReminderHint =>
      'عشاء کے ایک گھنٹے بعد، آخری عشرے کی راتوں میں';

  @override
  String get lastTenNotifyBody =>
      'آج رات قیام، تلاوت اور دعا میں سے اپنا حصہ نہ بھولیں';

  @override
  String get taraweehTitle => 'تراویح کا ساتھی';

  @override
  String get taraweehCard => 'آج کی تراویح';

  @override
  String get taraweehChoose => 'امام صاحب آج رات کیا پڑھیں گے؟';

  @override
  String get taraweehCustom => 'منتخب صفحات';

  @override
  String get fromPage => 'صفحہ سے';

  @override
  String get toPage => 'صفحہ تک';

  @override
  String get nextPage => 'ایک صفحہ آگے';

  @override
  String get previousPage => 'ایک صفحہ پیچھے';

  @override
  String get taraweehOpen => 'مصحف یہاں سے کھولیں';

  @override
  String get taraweehDone => 'میں نے آج تراویح پڑھی';

  @override
  String get taraweehDoneHint =>
      'کل کی تجویز وہیں سے شروع ہوگی جہاں آج ختم ہوا';

  @override
  String get meaningsWords => 'الفاظ کے معانی';

  @override
  String get meaningsVerses => 'آیات کا ترجمہ';

  @override
  String get meaningsBefore =>
      'انہیں نماز سے پہلے پڑھیں اور نماز میں فون ایک طرف رکھیں';

  @override
  String get meaningsOffline =>
      'معانی لوڈ نہیں ہو سکے۔ ایک بار انٹرنیٹ سے جڑیں، پھر یہ آپ کے فون پر محفوظ رہیں گے۔';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get khatmaCountOther => 'کوئی اور';

  @override
  String khatmaCountHint(String max) {
    return '$max تک کوئی عدد لکھیں';
  }

  @override
  String wirdLong(String count, String from) {
    return '$count صفحات، صفحہ $from سے شروع';
  }

  @override
  String countdownTitle(String year) {
    return 'رمضان $year میں باقی';
  }

  @override
  String countdownUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'دن');
    return '$_temp0';
  }

  @override
  String get countdownTomorrow => 'کل رمضان ہے';

  @override
  String get countdownTonight => 'آج رمضان کی پہلی رات ہے';

  @override
  String countdownDate(String date) {
    return 'متوقع تاریخ $date، چاند نظر آنے پر منحصر';
  }

  @override
  String get countdownDua => 'اے اللہ ہمیں رمضان نصیب فرما';

  @override
  String get placeDefault => 'مکہ مکرمہ (ڈیفالٹ)';

  @override
  String placeNear(String city) {
    return '$city کے قریب';
  }

  @override
  String get placeUnknown => 'آپ کا محفوظ مقام';

  @override
  String placeUpdate(String place) {
    return 'اوقات $place کے مطابق۔ اپ ڈیٹ کے لیے دبائیں';
  }

  @override
  String khatmaCountMax(String max) {
    return 'زیادہ سے زیادہ $max ختم';
  }

  @override
  String get beforeAdhan => 'اذان سے پہلے اطلاع';

  @override
  String get beforeIqama => 'اقامت سے پہلے اطلاع';

  @override
  String minutesBefore(int n, String s) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$s منٹ',
    );
    return '$_temp0 پہلے';
  }

  @override
  String beforeAdhanTitle(int n, String s, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$s منٹ',
    );
    return '$name کی اذان میں $_temp0';
  }

  @override
  String beforeAdhanBody(String time) {
    return 'اذان کا وقت $time';
  }

  @override
  String beforeIqamaTitle(int n, String s, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$s منٹ',
    );
    return '$name کی اقامت میں $_temp0';
  }

  @override
  String beforeIqamaBody(String time) {
    return 'آپ کے مقرر کردہ وقت کے مطابق اقامت $time';
  }

  @override
  String get iqamaTimes => 'اذان اور اقامت کے درمیان وقت';

  @override
  String get iqamaTimesHint =>
      'اپنی مسجد کے مطابق مقرر کریں۔ آج کے صفحے کی الٹی گنتی انہی پر چلتی ہے۔ جمعہ کی ظہر کے لیے اقامت کا وقت نہیں۔';

  @override
  String iqamaToday(String time, String alert) {
    return 'اقامت $time، اطلاع $alert';
  }

  @override
  String get iqamaTooClose => 'اطلاع نہیں ہوگی: اقامت اذان کے بہت قریب ہے';

  @override
  String get prayersToAlert => 'ان نمازوں کی اطلاع دیں';

  @override
  String get alertsIosNote =>
      'آئی فون ہر ایپ کی شیڈول اطلاعات محدود رکھتا ہے۔ اذان اور اقامت سے پہلے کی اطلاعات جاری رکھنے کے لیے کم از کم ہر دو دن میں ایپ کھولیں۔';

  @override
  String get lessMinutes => 'ایک منٹ کم';

  @override
  String get moreMinutes => 'ایک منٹ زیادہ';

  @override
  String untilIqama(String name) {
    return '$name کی اقامت میں باقی وقت';
  }

  @override
  String prayerTimeNow(String name) {
    return 'نمازِ $name کا وقت';
  }

  @override
  String get fridayPrayerTime => 'نمازِ جمعہ کا وقت';

  @override
  String iqamaAt(String time) {
    return 'اقامت $time';
  }

  @override
  String adhanAt(String time) {
    return 'اذان $time';
  }

  @override
  String get locating => 'آپ کی لوکیشن معلوم کی جا رہی ہے…';

  @override
  String get openSettings => 'سیٹنگز کھولیں';

  @override
  String get adhkarDaily => 'روزانہ کے اذکار';

  @override
  String get duasByNeed => 'ہر ضرورت کی دعائیں';

  @override
  String get duasCollected => 'جامع دعائیں';

  @override
  String get generalDuas => 'عمومی دعائیں';

  @override
  String get generalDuasHint => 'دعا کے اچھے الفاظ، حدیث سے نہیں';

  @override
  String duaCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n دعائیں',
      one: '$n دعا',
    );
    return '$_temp0';
  }

  @override
  String get catPrayer => 'نماز کے بعد کے اذکار';

  @override
  String get catForgiveness => 'مغفرت اور توبہ';

  @override
  String get catProvision => 'رزق اور برکت';

  @override
  String get catEase => 'آسانی اور کامیابی';

  @override
  String get catRelief => 'غم اور دل کا سکون';

  @override
  String get catFamily => 'والدین اور گھر والے';

  @override
  String get catHealth => 'شفا اور عافیت';

  @override
  String get catGuidance => 'ہدایت اور ثابت قدمی';

  @override
  String get catProtection => 'شر سے حفاظت';

  @override
  String get catHereafter => 'آخرت اور جنت';

  @override
  String get catLong => 'طویل جامع دعائیں';

  @override
  String get prayerJumuah => 'جمعہ';

  @override
  String get fridayTime => 'میری مسجد میں جمعہ کا وقت';

  @override
  String fridayTimeUnset(String time) {
    return 'اذان ظہر کا وقت شروع ہونے پر، $time۔ اپنی مسجد کا وقت مقرر کرنے کے لیے دبائیں';
  }

  @override
  String fridayTimeSet(String time) {
    return 'جمعہ کی اذان $time';
  }

  @override
  String fridayTimeOutside(String time, String dhuhr, String asr) {
    return '$time اس جمعہ ظہر کے وقت ($dhuhr تا $asr) سے باہر ہے، اس لیے اذان ظہر شروع ہونے پر ہوگی';
  }

  @override
  String get fridayTimeClear => 'ظہر کے وقت پر واپس';

  @override
  String get myMosque => 'میری مسجد';

  @override
  String get myMosqueHint =>
      'اس کے اوقات QR کوڈ سے بھیجیں یا اسکرین پر دکھائیں';

  @override
  String get mosqueName => 'مسجد کا نام';

  @override
  String get mosqueNameHint => 'مثلاً: مسجد نور';

  @override
  String get mosqueNameAdd => 'مسجد کا نام شامل کریں';

  @override
  String get mosqueSave => 'محفوظ کریں';

  @override
  String get mosqueEditTimes => 'اقامت اور جمعہ کے اوقات بدلیں';

  @override
  String get mosqueFridayDhuhr => 'ظہر کا وقت شروع ہونے پر';

  @override
  String get mosqueShare => 'مسجد کے اوقات بھیجیں';

  @override
  String get mosqueShareHint =>
      'نمازی کوڈ اسکین کریں تو ان کے ہاں بھی اقامت اور جمعہ کے یہی اوقات آ جائیں گے';

  @override
  String mosqueShareMessage(String name) {
    return '$name میں اقامت اور جمعہ کے اوقات\nیہاں سے کھولیں:';
  }

  @override
  String get mosqueUnnamed => 'ہماری مسجد';

  @override
  String get mosqueBadLink => 'یہ مسجد کا درست لنک نہیں ہے';

  @override
  String mosqueApplyTitle(String name) {
    return '$name کے اوقات اختیار کریں؟';
  }

  @override
  String get mosqueApplyBody =>
      'یہ آپ کے موجودہ اقامت اور جمعہ کے اوقات کی جگہ لیں گے۔ اذان آپ کے مقام کے مطابق ہی رہے گی۔';

  @override
  String get mosqueApply => 'اختیار کریں';

  @override
  String get mosqueApplied => 'مسجد کے اوقات مقرر ہو گئے';

  @override
  String mosqueAfterAdhan(String n) {
    return 'اذان کے $n منٹ بعد';
  }

  @override
  String get mosqueScreen => 'مسجد کی اسکرین';

  @override
  String get mosqueScreenHint =>
      'نماز کے اوقات اور اقامت کی الٹی گنتی بڑے حروف میں، ٹیبلٹ یا منسلک اسکرین کے لیے';

  @override
  String get mosqueScreenOpen => 'اسکرین دکھائیں';

  @override
  String get mosqueScreenNoLocation =>
      'پہلے اپنا مقام مقرر کریں، ابھی اوقات مکہ مکرمہ کے ہیں';

  @override
  String get mosqueScreenTips =>
      'جب تک یہ کھلی ہے اسکرین روشن رہے گی، اس لیے آلہ بجلی سے لگا رکھیں۔ بند کرنے کا بٹن دیکھنے کے لیے اسکرین کو چھوئیں۔';

  @override
  String get mosqueScreenClose => 'اسکرین بند کریں';

  @override
  String get mosqueAdhan => 'اذان';

  @override
  String get mosqueIqama => 'اقامت';

  @override
  String get mosqueSilence => 'براہِ کرم فون خاموش کر دیں';

  @override
  String mosqueFridayAt(String time) {
    return 'جمعہ $time';
  }

  @override
  String get planBehindTitle => 'کوئی بات نہیں، یہیں سے آگے بڑھیں';

  @override
  String planBehindBody(String missed, String now, String usual) {
    return 'آپ کے $missed صفحات رہ گئے، ہم نے انہیں باقی دنوں پر تقسیم کر دیا۔ اب آپ کا ورد روزانہ $usual کے بجائے $now صفحات ہے۔';
  }

  @override
  String planOverdueBody(String left) {
    return 'منصوبے کی مدت ختم ہو گئی اور $left صفحات باقی ہیں۔ اپنا معمول کا ورد جاری رکھیں، یا یاد دہانی جاری رکھنے کے لیے دن بڑھائیں۔';
  }

  @override
  String get planKeepEnd => 'اسی تاریخ پر مکمل کروں گا';

  @override
  String planAddDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n دن بڑھائیں',
      one: '$n دن بڑھائیں',
    );
    return '$_temp0';
  }

  @override
  String planFewer(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ختم پر اکتفا',
      one: '$n ختم پر اکتفا',
    );
    return '$_temp0';
  }

  @override
  String get duaNotebook => 'میری دعاؤں کی ڈائری';

  @override
  String get duaNotebookHint =>
      'آپ کی دعائیں اور وہ لوگ جن کے لیے آپ دعا کرتے ہیں';

  @override
  String get duaNotebookEmpty =>
      'لکھیں کہ کیا مانگنا ہے اور کن لوگوں کو یاد رکھنا ہے۔ آپ کی ڈائری رات کے آخری تہائی حصے میں، اور رمضان میں افطار کے وقت، آج کے صفحے پر سامنے آ جائے گی۔';

  @override
  String get duaNotebookPrivate =>
      'آپ کی ڈائری صرف اسی آلے پر رہتی ہے اور اطلاعات میں کبھی ظاہر نہیں ہوتی۔';

  @override
  String get duaAdd => 'دعا شامل کریں';

  @override
  String get duaEdit => 'دعا میں ترمیم';

  @override
  String get duaText => 'دعا';

  @override
  String get duaPerson => 'کس کے لیے؟ (اختیاری)';

  @override
  String duaFor(String name) {
    return '$name کے لیے';
  }

  @override
  String get duaDelete => 'دعا حذف کریں';

  @override
  String get duaDeleted => 'دعا حذف ہو گئی';

  @override
  String get duaMomentIftar => 'افطار کا وقت ہے، اپنی دعائیں نہ بھولیں';

  @override
  String get duaMomentNight => 'رات کا آخری تہائی حصہ، دعا کا وقت ہے';

  @override
  String get shareDua => 'دعا شیئر کریں';

  @override
  String get pictureStatus => 'اسٹیٹس';

  @override
  String get pictureSquare => 'مربع';

  @override
  String get shareAsText => 'متن کے طور پر شیئر کریں';

  @override
  String get pictureGreen => 'سبز';

  @override
  String get pictureNight => 'رات';

  @override
  String get pictureLight => 'ہلکا';

  @override
  String get catAll => 'تمام دعائیں';
}
