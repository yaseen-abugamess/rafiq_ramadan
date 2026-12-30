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
  String get locationServiceOff => 'خدمة الموقع مغلقة في هاتفك';

  @override
  String get locationDenied => 'لم يُسمح بالوصول إلى الموقع';

  @override
  String get locationFailed =>
      'تعذّر تحديد موقعك. جرّب قرب نافذة أو في مكان مفتوح';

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
  String gigabytes(String n) {
    return '$n غ.ب';
  }

  @override
  String downloadAllBodySize(String reciter, String size) {
    return 'سيتم تحميل تلاوة $reciter للسور الباقية، والحجم نحو $size. يُفضّل الاتصال بشبكة Wi-Fi، والتأكد من وجود مساحة كافية.';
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
      other: '$n ذكر',
      many: '$n ذكرًا',
      few: '$n أذكار',
      two: 'ذكران',
      one: 'ذكر واحد',
    );
    return '$_temp0';
  }

  @override
  String get tasbeeh => 'السبحة';

  @override
  String get tasbeehHint => 'عدّاد للتسبيح';

  @override
  String get adhkarFooter =>
      'الأذكار والأدعية المأثورة من القرآن الكريم والسنة مع ذكر مصدرها، والأدعية العامة مكتوب تحتها أنها ليست أحاديث.';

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

  @override
  String get listenWird => 'أكمل وِردك سماعًا';

  @override
  String listenWirdHint(String page) {
    return 'يبدأ من صفحة $page ويتوقف عند تمام الوِرد';
  }

  @override
  String wirdReadAndHeard(String heard, String read) {
    return 'اليوم: $read قراءةً، و$heard سماعًا (صفحات)';
  }

  @override
  String get completionCard => 'بطاقة الختمة';

  @override
  String get completionCardHint => 'صورة تشاركها مع أهلك وأحبابك';

  @override
  String get cardTitle => 'تمّ بحمد الله ختم القرآن الكريم';

  @override
  String get cardDedicatedTo => 'مُهداة إلى';

  @override
  String get cardDua => 'اللهم تقبّلها واجعلها نورًا ورحمة';

  @override
  String get cardFamily => 'ختمة العائلة';

  @override
  String get shareImage => 'مشاركة الصورة';

  @override
  String get shareFailed => 'تعذّرت المشاركة، حاول مرة أخرى';

  @override
  String get familyKhatma => 'ختمة العائلة';

  @override
  String get familyIntro =>
      'وزّعوا الأجزاء الثلاثين بينكم. بلا حسابات: يصل نصيب كل فرد برابط أو رمز QR.';

  @override
  String get familyNew => 'ختمة عائلية جديدة';

  @override
  String get familyCreate => 'إنشاء';

  @override
  String get familyPaste => 'افتح رابطًا وصلك';

  @override
  String get familyPasteHint => 'الصق الرسالة أو الرابط هنا';

  @override
  String get familyOpen => 'فتح';

  @override
  String get familyUnnamed => 'ختمة العائلة';

  @override
  String familyFor(String name) {
    return 'ختمة مهداة إلى $name';
  }

  @override
  String familyProgress(String done, String total) {
    return 'الأجزاء المكتملة: $done من $total';
  }

  @override
  String get familyPick => 'اضغط على الأجزاء التي تريد إسنادها';

  @override
  String get familyAssign => 'إسناد إلى…';

  @override
  String get familyReaderName => 'اسم القارئ';

  @override
  String get familyMe => 'أنا';

  @override
  String get familyReaders => 'القرّاء';

  @override
  String get familySendShare => 'أرسل نصيبه';

  @override
  String get familyScan => 'يُمسح بكاميرا الهاتف، أو أرسل الرابط';

  @override
  String get familySendLink => 'إرسال الرابط';

  @override
  String familyInviteMessage(String juz) {
    return 'نصيبك من ختمة العائلة: الجزء $juz\nافتحه من هنا:';
  }

  @override
  String familyInviteMessageFor(String juz, String name) {
    return 'نصيبك من الختمة المهداة إلى $name: الجزء $juz\nافتحه من هنا:';
  }

  @override
  String familyDoneMessage(String juz) {
    return 'الحمد لله، أتممت الجزء $juz من ختمة العائلة.\nافتح الرابط لتسجيله:';
  }

  @override
  String get familyTellOrganizer => 'أخبر منظّم الختمة';

  @override
  String get familyRead => 'اقرأ';

  @override
  String get familyMarkDone => 'تمّت قراءته';

  @override
  String get familyMarkNotDone => 'لم يكتمل بعد';

  @override
  String get familyUnassign => 'إلغاء الإسناد';

  @override
  String get familyJoined => 'أُضيف نصيبك من الختمة';

  @override
  String get familyMarked => 'تم التسجيل، تقبّل الله';

  @override
  String get familyUnknown => 'هذا الرابط لختمة على هاتف آخر';

  @override
  String get familyOwnInvite => 'أنت منظّم هذه الختمة، أرسل الرابط إلى القارئ';

  @override
  String get familyBadLink => 'الرابط غير صحيح';

  @override
  String get familyDelete => 'حذف الختمة';

  @override
  String get familyDeleteBody => 'ستُحذف من هذا الهاتف فقط.';

  @override
  String get familyAssignAction => 'إسناد';

  @override
  String nightOf(String n) {
    return 'ليلة $n رمضان';
  }

  @override
  String get lastTenLog => 'سجل ليالي العشر';

  @override
  String get lastTenHadithSource => 'رواه البخاري';

  @override
  String get lastTenOddHint =>
      'الإطار البارز لليالي الوتر، والليلة تسبق نهارها. وليلة الثلاثين إن تمّ الشهر.';

  @override
  String get deedQiyam => 'القيام';

  @override
  String get deedQuran => 'تلاوة القرآن';

  @override
  String get deedDua => 'الدعاء';

  @override
  String get deedIstighfar => 'الاستغفار';

  @override
  String get deedSadaqah => 'الصدقة';

  @override
  String get lastTenPrivate => 'هذا السجل لك وحدك، ويبقى على جهازك.';

  @override
  String get lastTenReminder => 'ليالي العشر الأواخر';

  @override
  String get lastTenReminderHint => 'بعد العشاء بساعة، في ليالي العشر';

  @override
  String get lastTenNotifyBody =>
      'لا تنسَ نصيبك الليلة من القيام والتلاوة والدعاء';

  @override
  String get taraweehTitle => 'رفيق التراويح';

  @override
  String get taraweehCard => 'تراويح الليلة';

  @override
  String get taraweehChoose => 'ماذا سيقرأ الإمام الليلة؟';

  @override
  String get taraweehCustom => 'صفحات محددة';

  @override
  String get fromPage => 'من صفحة';

  @override
  String get toPage => 'إلى صفحة';

  @override
  String get nextPage => 'صفحة بعدها';

  @override
  String get previousPage => 'صفحة قبلها';

  @override
  String get taraweehOpen => 'افتح المصحف عند البداية';

  @override
  String get taraweehDone => 'صلّيت التراويح الليلة';

  @override
  String get taraweehDoneHint => 'يبدأ اقتراح الغد من حيث انتهيتم';

  @override
  String get meaningsWords => 'معاني الكلمات';

  @override
  String get meaningsVerses => 'معاني الآيات';

  @override
  String get meaningsBefore => 'اقرأها قبل الصلاة، ودع الهاتف أثناءها';

  @override
  String get meaningsOffline =>
      'تعذّر تحميل المعاني. اتصل بالإنترنت مرة واحدة، ثم تبقى على جهازك.';

  @override
  String get retry => 'أعد المحاولة';

  @override
  String get khatmaCountOther => 'عدد آخر';

  @override
  String khatmaCountHint(String max) {
    return 'اكتب عددًا حتى $max';
  }

  @override
  String wirdLong(String count, String from) {
    return '$count صفحة، بدءًا من صفحة $from';
  }

  @override
  String countdownTitle(String year) {
    return 'على رمضان $year';
  }

  @override
  String countdownUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'يوم',
      many: 'يومًا',
      few: 'أيام',
      two: 'يومان',
    );
    return '$_temp0';
  }

  @override
  String get countdownTomorrow => 'غدًا رمضان';

  @override
  String get countdownTonight => 'الليلة أول ليالي رمضان';

  @override
  String countdownDate(String date) {
    return 'المتوقع $date، والعبرة برؤية الهلال';
  }

  @override
  String get countdownDua => 'اللهم بلّغنا رمضان';

  @override
  String get placeDefault => 'مكة المكرمة (افتراضي)';

  @override
  String placeNear(String city) {
    return 'قرب $city';
  }

  @override
  String get placeUnknown => 'موقعك المحفوظ';

  @override
  String placeUpdate(String place) {
    return 'المواقيت حسب $place. اضغط للتحديث';
  }

  @override
  String khatmaCountMax(String max) {
    return 'الحد الأقصى $max ختمات';
  }

  @override
  String get beforeAdhan => 'تنبيه قبل الأذان';

  @override
  String get beforeIqama => 'تنبيه قبل الإقامة';

  @override
  String minutesBefore(int n, String s) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$s دقيقة',
      few: '$s دقائق',
      two: 'دقيقتين',
      one: 'دقيقة',
    );
    return 'قبل الموعد بـ$_temp0';
  }

  @override
  String beforeAdhanTitle(int n, String s, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$s دقيقة',
      few: '$s دقائق',
      two: 'دقيقتين',
      one: 'دقيقة',
    );
    return 'أذان $name بعد $_temp0';
  }

  @override
  String beforeAdhanBody(String time) {
    return 'موعد الأذان $time';
  }

  @override
  String beforeIqamaTitle(int n, String s, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$s دقيقة',
      few: '$s دقائق',
      two: 'دقيقتين',
      one: 'دقيقة',
    );
    return 'إقامة صلاة $name بعد $_temp0';
  }

  @override
  String beforeIqamaBody(String time) {
    return 'موعد الإقامة $time حسب ما حدّدته';
  }

  @override
  String get iqamaTimes => 'المدة بين الأذان والإقامة';

  @override
  String get iqamaTimesHint =>
      'اضبطها حسب مسجدك، فالعدّ التنازلي في صفحة اليوم يعتمد عليها. ولا وقت إقامة لظهر الجمعة.';

  @override
  String iqamaToday(String time, String alert) {
    return 'الإقامة $time، والتنبيه $alert';
  }

  @override
  String get iqamaTooClose => 'لا تنبيه: الإقامة أقرب من مدة التنبيه';

  @override
  String get prayersToAlert => 'نبّهني لصلوات';

  @override
  String get alertsIosNote =>
      'يحدّ الآيفون عدد التنبيهات المجدولة لكل تطبيق. افتح التطبيق مرة كل يومين على الأقل لتستمر تنبيهات ما قبل الأذان والإقامة.';

  @override
  String get lessMinutes => 'دقيقة أقل';

  @override
  String get moreMinutes => 'دقيقة أكثر';

  @override
  String untilIqama(String name) {
    return 'متبقي على إقامة $name';
  }

  @override
  String prayerTimeNow(String name) {
    return 'وقت صلاة $name';
  }

  @override
  String get fridayPrayerTime => 'وقت صلاة الجمعة';

  @override
  String iqamaAt(String time) {
    return 'الإقامة $time';
  }

  @override
  String adhanAt(String time) {
    return 'الأذان $time';
  }

  @override
  String get locating => 'جارٍ تحديد موقعك…';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get adhkarDaily => 'الأذكار اليومية';

  @override
  String get duasByNeed => 'أدعية لكل حاجة';

  @override
  String get duasCollected => 'أدعية جامعة';

  @override
  String get generalDuas => 'أدعية عامة';

  @override
  String get generalDuasHint => 'صيغ طيبة تدعو بها، وليست من الأحاديث';

  @override
  String duaCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n دعاء',
      many: '$n دعاءً',
      few: '$n أدعية',
      two: 'دعاءان',
      one: 'دعاء واحد',
    );
    return '$_temp0';
  }

  @override
  String get catPrayer => 'أذكار بعد الصلاة';

  @override
  String get catForgiveness => 'المغفرة والتوبة';

  @override
  String get catProvision => 'الرزق والبركة';

  @override
  String get catEase => 'التيسير والنجاح';

  @override
  String get catRelief => 'الهم وراحة القلب';

  @override
  String get catFamily => 'الوالدان والأسرة';

  @override
  String get catHealth => 'الشفاء والعافية';

  @override
  String get catGuidance => 'الهداية والثبات';

  @override
  String get catProtection => 'الحفظ من الشر';

  @override
  String get catHereafter => 'الآخرة والجنة';

  @override
  String get catLong => 'أدعية طويلة شاملة';

  @override
  String get prayerJumuah => 'الجمعة';

  @override
  String get fridayTime => 'وقت الجمعة في مسجدي';

  @override
  String fridayTimeUnset(String time) {
    return 'الأذان مع دخول وقت الظهر $time. اضغط لتحديد وقت مسجدك';
  }

  @override
  String fridayTimeSet(String time) {
    return 'أذان الجمعة $time';
  }

  @override
  String fridayTimeOutside(String time, String dhuhr, String asr) {
    return '$time خارج وقت الظهر هذه الجمعة (من $dhuhr إلى $asr)، فيُرفع الأذان مع دخول الظهر';
  }

  @override
  String get fridayTimeClear => 'العودة إلى وقت الظهر';

  @override
  String get myMosque => 'مسجدي';

  @override
  String get myMosqueHint => 'شارك أوقاته برمز QR، أو اعرضها على شاشة';

  @override
  String get mosqueName => 'اسم المسجد';

  @override
  String get mosqueNameHint => 'مثل: مسجد النور';

  @override
  String get mosqueNameAdd => 'أضف اسم المسجد';

  @override
  String get mosqueSave => 'حفظ';

  @override
  String get mosqueEditTimes => 'تعديل أوقات الإقامة والجمعة';

  @override
  String get mosqueFridayDhuhr => 'مع دخول وقت الظهر';

  @override
  String get mosqueShare => 'مشاركة أوقات المسجد';

  @override
  String get mosqueShareHint =>
      'يمسح المصلّون الرمز، فتُضبط عندهم أوقات الإقامة والجمعة نفسها';

  @override
  String mosqueShareMessage(String name) {
    return 'أوقات الإقامة والجمعة في $name\nافتحها من هنا:';
  }

  @override
  String get mosqueUnnamed => 'مسجدنا';

  @override
  String get mosqueBadLink => 'رابط المسجد غير صحيح';

  @override
  String mosqueApplyTitle(String name) {
    return 'اعتماد أوقات $name؟';
  }

  @override
  String get mosqueApplyBody =>
      'ستحل محل أوقات الإقامة والجمعة المضبوطة عندك. أما الأذان فيبقى حسب موقعك.';

  @override
  String get mosqueApply => 'اعتماد';

  @override
  String get mosqueApplied => 'ضُبطت أوقات المسجد';

  @override
  String mosqueAfterAdhan(String n) {
    return 'بعد الأذان بـ $n د';
  }

  @override
  String get mosqueScreen => 'شاشة المسجد';

  @override
  String get mosqueScreenHint =>
      'المواقيت وعدّاد الإقامة بخط كبير، لجهاز لوحي أو شاشة موصولة';

  @override
  String get mosqueScreenOpen => 'عرض الشاشة';

  @override
  String get mosqueScreenNoLocation =>
      'حدّد موقعك أولًا، فالمواقيت الآن لمكة المكرمة';

  @override
  String get mosqueScreenTips =>
      'تبقى الشاشة مضاءة ما دامت مفتوحة، فأبقِ الجهاز موصولًا بالكهرباء. المس الشاشة لإظهار زر الإغلاق.';

  @override
  String get mosqueScreenClose => 'إغلاق الشاشة';

  @override
  String get mosqueAdhan => 'الأذان';

  @override
  String get mosqueIqama => 'الإقامة';

  @override
  String get mosqueSilence => 'نرجو إغلاق الهواتف';

  @override
  String mosqueFridayAt(String time) {
    return 'الجمعة $time';
  }

  @override
  String get planBehindTitle => 'لا بأس، نكمل من هنا';

  @override
  String planBehindBody(String missed, String now, String usual) {
    return 'فاتك $missed صفحة، فوزّعناها على الأيام الباقية. وِردك الآن $now صفحة يوميًا بدل $usual.';
  }

  @override
  String planOverdueBody(String left) {
    return 'انتهت مدة الخطة وبقي $left صفحة. تابع بوِردك المعتاد، أو أضف أيامًا ليستمر التذكير.';
  }

  @override
  String get planKeepEnd => 'أُكمل في الموعد نفسه';

  @override
  String planAddDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إضافة $n يوم',
      many: 'إضافة $n يومًا',
      few: 'إضافة $n أيام',
      two: 'إضافة يومين',
      one: 'إضافة يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String planFewer(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أكتفي بـ $n ختمة',
      many: 'أكتفي بـ $n ختمة',
      few: 'أكتفي بـ $n ختمات',
      two: 'أكتفي بختمتين',
      one: 'أكتفي بختمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get duaNotebook => 'دفتر أدعيتي';

  @override
  String get duaNotebookHint => 'أدعيتك وأسماء من تدعو لهم';

  @override
  String get duaNotebookEmpty =>
      'اكتب ما تريد أن تدعو به، ومن تحب أن تذكرهم. ويظهر دفترك في صفحة اليوم في الثلث الأخير من الليل، وعند الإفطار في رمضان.';

  @override
  String get duaNotebookPrivate =>
      'يبقى دفترك على هذا الجهاز وحده، ولا يظهر في الإشعارات.';

  @override
  String get duaAdd => 'أضف دعاء';

  @override
  String get duaEdit => 'تعديل الدعاء';

  @override
  String get duaText => 'الدعاء';

  @override
  String get duaPerson => 'لمن؟ (اختياري)';

  @override
  String duaFor(String name) {
    return 'لأجل $name';
  }

  @override
  String get duaDelete => 'حذف الدعاء';

  @override
  String get duaDeleted => 'حُذف الدعاء';

  @override
  String get duaMomentIftar => 'وقت الإفطار، لا تنسَ دعاءك';

  @override
  String get duaMomentNight => 'الثلث الأخير من الليل، هذا وقت دعائك';

  @override
  String get shareDua => 'مشاركة الدعاء';

  @override
  String get pictureStatus => 'حالة';

  @override
  String get pictureSquare => 'مربعة';

  @override
  String get shareAsText => 'مشاركة كنص';

  @override
  String get pictureGreen => 'أخضر';

  @override
  String get pictureNight => 'ليلي';

  @override
  String get pictureLight => 'فاتح';

  @override
  String get catAll => 'كل الأدعية';
}
