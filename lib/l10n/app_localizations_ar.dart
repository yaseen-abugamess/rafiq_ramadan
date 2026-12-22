// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'رفيق رمضان';

  @override
  String get tabToday => 'اليوم';

  @override
  String get tabMushaf => 'المصحف';

  @override
  String get tabAdhkar => 'الأذكار';

  @override
  String get tabKhatma => 'ختمتي';

  @override
  String get copied => 'تم النسخ';

  @override
  String get dialogCancel => 'تراجع';

  @override
  String get continueReading => 'تابع القراءة';

  @override
  String get reciter => 'القارئ';

  @override
  String get downloadedRecitations => 'التلاوات المحمّلة';

  @override
  String get listenOffline => 'استمع بدون إنترنت';

  @override
  String get reminders => 'التذكيرات';

  @override
  String get todaysWird => 'وِرد اليوم';

  @override
  String pageRange(String from, String to) {
    return 'من صفحة $from إلى صفحة $to';
  }

  @override
  String percent(String n) {
    return '$n٪';
  }

  @override
  String get timeAm => 'ص';

  @override
  String get timePm => 'م';

  @override
  String get hijriSuffix => 'هـ';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get locationServiceOff => 'خدمة الموقع غير مفعّلة';

  @override
  String get locationDenied => 'لم يتم السماح بالوصول للموقع';

  @override
  String get locationFailed => 'تعذّر تحديد الموقع';

  @override
  String get enableReminders => 'فعّل التذكيرات';

  @override
  String get enableRemindersHint =>
      'تنبيه الأذان والسحور والإفطار والورد اليومي';

  @override
  String get greetingRamadan => 'رمضان كريم';

  @override
  String get greeting => 'السلام عليكم';

  @override
  String get settings => 'الإعدادات';

  @override
  String get untilImsak => 'متبقي على الإمساك';

  @override
  String get untilIftar => 'متبقي على الإفطار';

  @override
  String nextPrayer(String name) {
    return 'الصلاة القادمة: $name';
  }

  @override
  String get locationMeccaTitle => 'المواقيت محسوبة لمكة المكرمة';

  @override
  String get locationMeccaHint => 'حدّد موقعك لمواقيت دقيقة';

  @override
  String get lastTenTitle => 'العشر الأواخر — تحرَّ ليلة القدر';

  @override
  String get planKhatma => 'خطّط ختمتك';

  @override
  String get planKhatmaHint => 'حدّد عدد الختمات ونقسّم لك الورد يومياً';

  @override
  String get planFinished => 'أتممت خطتك، تقبّل الله منك';

  @override
  String planStartsIn(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تبدأ خطتك بعد $n يوم',
    );
    return '$_temp0';
  }

  @override
  String get adhkarForNow => 'ذكر الوقت';

  @override
  String get duaOfTheDay => 'دعاء اليوم';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeSystem => 'تلقائي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'ليلي';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get hijriAdjust => 'تعديل التاريخ الهجري';

  @override
  String get hijriAdjustHint => 'إن اختلف التاريخ عن إعلان بلدك لبداية الشهر';

  @override
  String get locationUpdated => 'تم تحديث الموقع';

  @override
  String get updateLocation => 'تحديث الموقع';

  @override
  String get setLocation => 'تحديد الموقع';

  @override
  String get remindersSubtitle => 'الأذان، السحور، الإفطار، الورد، والأذكار';

  @override
  String get aboutSadaqah =>
      'رفيق رمضان — صدقة جارية\nمجاني بالكامل، بلا إعلانات، ولا يجمع أي بيانات.\nلا تنسونا من صالح دعائكم.';

  @override
  String get khatmaSetupTitle => 'خطّط ختمتك في رمضان';

  @override
  String get khatmaSetupHint =>
      'نقسّم لك المصحف على أيام الشهر، وإن فاتك يوم نعيد توزيع الباقي تلقائياً.';

  @override
  String get khatmaCount => 'عدد الختمات';

  @override
  String get planDuration => 'مدة الخطة';

  @override
  String daysN(String n) {
    return '$n يوماً';
  }

  @override
  String get startsOn => 'تبدأ';

  @override
  String get firstOfRamadan => 'أول رمضان';

  @override
  String get fromToday => 'من اليوم';

  @override
  String startDate(String date) {
    return 'تاريخ البدء: $date';
  }

  @override
  String get dedicateLabel => 'أهدِ ثواب الختمة (اختياري)';

  @override
  String get dedicateHint => 'مثال: والدي رحمه الله';

  @override
  String dailyWirdEstimate(String pages, String juz) {
    return 'وِردك اليومي: $pages صفحة تقريباً ($juz جزء)';
  }

  @override
  String get startPlan => 'ابدأ الخطة';

  @override
  String get cancelPlanQuestion => 'إلغاء الخطة؟';

  @override
  String get cancelPlanBody => 'سيتم حذف تقدّمك في هذه الختمة.';

  @override
  String get cancelPlan => 'إلغاء الخطة';

  @override
  String dedicatedTo(String name) {
    return 'ختمة مهداة إلى: $name\nاللهم اجعل ثوابها في ميزان حسناته';
  }

  @override
  String pagesProgress(String done, String total) {
    return '$done من $total صفحة';
  }

  @override
  String get daysLeft => 'الأيام المتبقية';

  @override
  String get khatmasDone => 'الختمات المكتملة';

  @override
  String pagesShort(String n) {
    return '$n ص';
  }

  @override
  String get khatmaFinishedMessage =>
      'تقبّل الله منك! أتممت خطتك.\nدعاء ختم القرآن من أعظم مواطن الإجابة فأكثر من الدعاء.';

  @override
  String planStartsInRead(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تبدأ الخطة بعد $n يوم. يمكنك القراءة متى شئت.',
    );
    return '$_temp0';
  }

  @override
  String get readElsewhere => 'قرأت ورد اليوم من مصحف آخر';

  @override
  String surahName(String name) {
    return 'سورة $name';
  }

  @override
  String verseTitle(String surah, String n) {
    return 'سورة $surah — آية $n';
  }

  @override
  String get listenFromVerse => 'استمع من هذه الآية';

  @override
  String get copyVerse => 'نسخ الآية';

  @override
  String get removeBookmark => 'إزالة علامة الصفحة';

  @override
  String get addBookmark => 'حفظ علامة على الصفحة';

  @override
  String get fontSize => 'حجم الخط';

  @override
  String get nightMode => 'الوضع الليلي';

  @override
  String get nightModeHint => 'مريح للقراءة في التراويح والليل';

  @override
  String get makki => 'مكية';

  @override
  String get madani => 'مدنية';

  @override
  String versesCount(String n) {
    return '$n آية';
  }

  @override
  String get listenToPage => 'استمع للصفحة';

  @override
  String get bookmark => 'علامة';

  @override
  String get readingSettings => 'إعدادات القراءة';

  @override
  String juzN(String n) {
    return 'الجزء $n';
  }

  @override
  String pageN(String n) {
    return 'صفحة $n';
  }

  @override
  String wirdProgress(String done, String target) {
    return 'ورد اليوم $done/$target';
  }

  @override
  String verseN(String n) {
    return 'آية $n';
  }

  @override
  String get stop => 'إيقاف';

  @override
  String get previousVerse => 'الآية السابقة';

  @override
  String get nextVerse => 'الآية التالية';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get play => 'تشغيل';

  @override
  String get repeatVerse => 'تكرار الآية للحفظ';

  @override
  String get chooseReciter => 'اختر القارئ';

  @override
  String get searchSurah => 'ابحث عن سورة';

  @override
  String get tabSurahs => 'السور';

  @override
  String get tabJuz => 'الأجزاء';

  @override
  String get tabBookmarks => 'العلامات';

  @override
  String get continueWhereLeft => 'تابع من حيث توقفت';

  @override
  String pageShort(String n) {
    return 'ص $n';
  }

  @override
  String get noBookmarks =>
      'لا توجد علامات بعد\nاضغط على أيقونة العلامة أثناء القراءة لحفظ الصفحة';

  @override
  String get change => 'تغيير';

  @override
  String surahsDownloaded(String done, String total) {
    return '$done من $total سورة';
  }

  @override
  String megabytes(String n) {
    return '$n م.ب';
  }

  @override
  String stopDownloads(String n) {
    return 'إيقاف التحميل ($n في الانتظار)';
  }

  @override
  String get downloadAllQuestion => 'تحميل المصحف كاملاً؟';

  @override
  String downloadAllBody(String reciter) {
    return 'سيتم تحميل تلاوة $reciter لجميع السور، وقد يصل الحجم إلى عدة مئات من الميغابايت. يُفضّل الاتصال بشبكة Wi-Fi.';
  }

  @override
  String get download => 'تحميل';

  @override
  String get downloadAll => 'تحميل المصحف كاملاً';

  @override
  String get deleteDownloadsQuestion => 'حذف التحميلات؟';

  @override
  String deleteDownloadsBody(String reciter) {
    return 'سيتم حذف جميع السور المحمّلة لـ$reciter من الجهاز.';
  }

  @override
  String get delete => 'حذف';

  @override
  String get deleteReciterDownloads => 'حذف تحميلات هذا القارئ';

  @override
  String get downloaded => 'محمّلة';

  @override
  String get deleteFromDevice => 'حذف من الجهاز';

  @override
  String get cancel => 'إلغاء';

  @override
  String get downloadFailed => 'فشل التحميل، أعد المحاولة';

  @override
  String get adhkarTitle => 'الأذكار والأدعية';

  @override
  String adhkarCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n أذكار',
    );
    return '$_temp0';
  }

  @override
  String get tasbeeh => 'السبحة';

  @override
  String get tasbeehHint => 'عدّاد للتسبيح';

  @override
  String get adhkarFooter =>
      'جميع الأذكار والأدعية من القرآن الكريم أو السنة الصحيحة مع ذكر مصدرها.';

  @override
  String get once => 'مرة';

  @override
  String get catMorning => 'أذكار الصباح';

  @override
  String get catEvening => 'أذكار المساء';

  @override
  String get catFasting => 'أذكار الصيام والإفطار';

  @override
  String get catQuranic => 'أدعية من القرآن';

  @override
  String get catProphetic => 'أدعية نبوية جامعة';

  @override
  String get catDeceased => 'الدعاء للميت';

  @override
  String get vibrationOff => 'إيقاف الاهتزاز';

  @override
  String get vibrationOn => 'تشغيل الاهتزاز';

  @override
  String get soundOff => 'إيقاف الصوت';

  @override
  String get soundOn => 'تشغيل الصوت';

  @override
  String get reset => 'تصفير';

  @override
  String get afterPrayer => 'ختام الصلاة';

  @override
  String get openTarget => 'مفتوح';

  @override
  String stepOf(String step, String total) {
    return 'الخطوة $step من $total';
  }

  @override
  String reachedN(String n) {
    return 'بلغت $n';
  }

  @override
  String movedTo(String text) {
    return 'انتقل إلى: $text';
  }

  @override
  String roundDone(String n) {
    return 'اكتملت الدورة $n';
  }

  @override
  String get mayAllahAccept => 'تقبّل الله منك';

  @override
  String ofN(String n) {
    return 'من $n';
  }

  @override
  String get openCount => 'عدد مفتوح';

  @override
  String get tapAnywhere => 'اضغط في أي مكان للتسبيح';

  @override
  String get completions => 'مرات الختام';

  @override
  String get rounds => 'الدورات';

  @override
  String get total => 'المجموع';

  @override
  String get today => 'اليوم';

  @override
  String get undo => 'تراجع';

  @override
  String get enableRemindersSwitch => 'تفعيل التذكيرات';

  @override
  String get remindersOnDevice => 'تُحسب المواعيد على جهازك حسب موقعك';

  @override
  String get allowNotifications => 'فعّل الإشعارات للتطبيق من إعدادات الجهاز';

  @override
  String get exactLateTitle => 'قد تتأخر التذكيرات بضع دقائق';

  @override
  String get exactLateHint =>
      'اسمح بالتوقيت الدقيق ليصلك تذكير الإفطار في وقته';

  @override
  String get sectionAdhan => 'الأذان';

  @override
  String get adhanAlert => 'تنبيه الأذان';

  @override
  String get adhanAlertHint => 'عند دخول وقت كل صلاة حسب موقعك';

  @override
  String get adhanSound => 'صوت الأذان';

  @override
  String get adhanSoundOn => 'يُرفع الأذان مع الإشعار';

  @override
  String get adhanSoundOff => 'نغمة الإشعار العادية';

  @override
  String get sectionRamadan => 'رمضان';

  @override
  String get suhoorReminder => 'تذكير السحور';

  @override
  String suhoorReminderHint(String n) {
    return 'قبل الإمساك بـ $n دقيقة';
  }

  @override
  String minutesShort(String n) {
    return '$n د';
  }

  @override
  String get iftarReminder => 'تذكير الإفطار';

  @override
  String get iftarReminderHint => 'عند أذان المغرب مع دعاء الإفطار';

  @override
  String get sectionQuranAdhkar => 'القرآن والأذكار';

  @override
  String get wirdReminder => 'تذكير ورد اليوم';

  @override
  String wirdReminderHint(String time) {
    return 'يومياً الساعة $time إن لم تُتمّه';
  }

  @override
  String morningAdhkarHint(String n) {
    return 'بعد الفجر بـ $n دقيقة';
  }

  @override
  String eveningAdhkarHint(String n) {
    return 'بعد العصر بـ $n دقيقة';
  }

  @override
  String get remindersFooter =>
      'تذكيرات السحور والإفطار تعمل في أيام رمضان فقط، وفي رمضان يُرفع أذان المغرب مع تذكير الإفطار. تُجدول التذكيرات للأيام القادمة ويُعاد ضبطها في كل مرة تفتح فيها التطبيق.';

  @override
  String get channelReminders => 'التذكيرات';

  @override
  String get channelRemindersDesc => 'تذكير السحور والإفطار والورد والأذكار';

  @override
  String get channelAdhan => 'الأذان';

  @override
  String get channelAdhanDesc => 'تنبيه دخول وقت الصلاة بصوت الأذان';

  @override
  String get channelRecitation => 'التلاوة';

  @override
  String get suhoorTitle => 'السحور';

  @override
  String suhoorBody(String n) {
    return 'بقي $n دقيقة على الإمساك. «تسحّروا فإن في السحور بركة»';
  }

  @override
  String get iftarTitle => 'حان وقت الإفطار';

  @override
  String get iftarBody =>
      'ذَهَبَ الظَّمَأُ، وَابْتَلَّتِ الْعُرُوقُ، وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ';

  @override
  String get morningTitle => 'أذكار الصباح';

  @override
  String get morningBody => 'ابدأ يومك بذكر الله';

  @override
  String get eveningTitle => 'أذكار المساء';

  @override
  String get eveningBody => 'حصّن مساءك بذكر الله';

  @override
  String get wirdTitle => 'وِرد اليوم';

  @override
  String wirdBodyPages(String from, String to) {
    return 'وِردك اليوم من صفحة $from إلى صفحة $to';
  }

  @override
  String get wirdBodyGeneric => 'لا تنسَ وِردك من القرآن اليوم';

  @override
  String adhanTitle(String name) {
    return 'أذان $name';
  }

  @override
  String adhanBody(String name) {
    return 'حان الآن موعد صلاة $name';
  }

  @override
  String get widgetKhatmaDone => 'أتممت ختمتك، تقبّل الله منك';

  @override
  String widgetStartsIn(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تبدأ الختمة بعد $n يوم',
    );
    return '$_temp0';
  }

  @override
  String widgetWird(String from, String to) {
    return 'وِرد اليوم: ص $from - $to';
  }

  @override
  String mediaBasmala(String surah) {
    return 'سورة $surah — البسملة';
  }

  @override
  String get playbackError => 'تعذّر تشغيل التلاوة، تأكد من اتصالك بالإنترنت';
}
