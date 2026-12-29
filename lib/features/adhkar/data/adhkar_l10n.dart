import '../../../core/data/quran_repository.dart';
import '../../../core/utils/arabic.dart';
import '../../../l10n/app_localizations.dart';
import 'adhkar_data.dart';

// The dhikr texts themselves stay in Arabic in every language; only the
// labels around them (titles, sources, notes) are translated.

const _sourcesEn = {
  Dhikr.generalSource: 'General dua, not a hadith',
  'رواه أحمد': 'Reported by Ahmad',
  'رواه ابن ماجه': 'Reported by Ibn Majah',
  'رواه ابن حبان': 'Reported by Ibn Hibban',
  'رواه النسائي': "Reported by al-Nasa'i",
  'رواه البخاري في الأدب المفرد': 'Reported by al-Bukhari in al-Adab al-Mufrad',
  'آية الكرسي — رواه النسائي في الكبرى والحاكم': "Ayat al-Kursi. Reported by al-Nasa'i (al-Kubra) and al-Hakim",
  'رواه أبو داود والترمذي': 'Reported by Abu Dawud and al-Tirmidhi',
  'رواه أبو داود والنسائي': "Reported by Abu Dawud and al-Nasa'i",
  'رواه أبو داود': 'Reported by Abu Dawud',
  'رواه البخاري': 'Reported by al-Bukhari',
  'رواه الترمذي وابن ماجه': 'Reported by al-Tirmidhi and Ibn Majah',
  'رواه الترمذي': 'Reported by al-Tirmidhi',
  'رواه النسائي في الكبرى والحاكم': "Reported by al-Nasa'i (al-Kubra) and al-Hakim",
  'رواه مسلم': 'Reported by Muslim',
  'سيد الاستغفار — رواه البخاري': 'Sayyid al-Istighfar. Reported by al-Bukhari',
  'متفق عليه': 'Agreed upon (al-Bukhari and Muslim)',
};

const _notesEn = {
  'عند الاستيقاظ من النوم': 'On waking up',
  'تمام المائة': 'To complete the hundred',
  'في الصلاة': 'In prayer',
  'في السجود': 'In prostration',
  'بين التشهد والتسليم': 'Between the tashahhud and the salam',
  'بعد صلاة الفجر': 'After the Fajr prayer',
  'لقضاء الدين': 'For paying off debt',
  'دعاء الاستخارة: بعد ركعتين، وتسمّي حاجتك': 'Istikhara: after two rakahs, naming your need',
  'عند الهم والحزن': 'In worry and sorrow',
  'للوالدين': 'For parents',
  'لطلب الذرية': 'Asking for children',
  'عند المريض، تمسحه بيدك اليمنى': 'For a sick person, wiping them with your right hand',
  'من دعاء استفتاح الصلاة': 'From the opening dua of the prayer',
  'بعد التشهد': 'After the tashahhud',
  'الصلاة على النبي ﷺ': 'Blessings on the Prophet ﷺ',
  'لخير الدنيا والآخرة': 'For good in this life and the next',
  'للفرج وتبديل الأحوال': 'For relief and a change of state',
  'لبركة العمر': 'For a blessed life',
  'للأبناء': 'For your children',
  'في جوف الليل': 'In the depth of the night',
  'للمسلمين': 'For all Muslims',
  'لختم الدعاء': 'To close your dua',
  'عند الإفطار': 'When breaking the fast',
  'قبل الطعام، فإن نسي قال: بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ':
      'Before eating. If you forget, say: بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ',
  'بعد الفراغ من الطعام': 'After finishing a meal',
  'إذا أفطر عند قوم': 'When breaking the fast with others',
  'إذا سابّه أحد أو قاتله وهو صائم': 'If someone insults or fights you while fasting',
  'عند رؤية الهلال': 'On sighting the new moon',
  'في ليلة القدر والعشر الأواخر': 'On Laylat al-Qadr and the last ten nights',
};

const _sourcesUr = {
  Dhikr.generalSource: 'عمومی دعا، حدیث نہیں',
  'رواه أحمد': 'روایت احمد',
  'رواه ابن ماجه': 'روایت ابن ماجہ',
  'رواه ابن حبان': 'روایت ابن حبان',
  'رواه النسائي': 'روایت نسائی',
  'رواه البخاري في الأدب المفرد': 'روایت بخاری (الادب المفرد)',
  'آية الكرسي — رواه النسائي في الكبرى والحاكم': 'آیت الکرسی — روایت نسائی (السنن الکبریٰ) و حاکم',
  'رواه أبو داود والترمذي': 'روایت ابو داؤد و ترمذی',
  'رواه أبو داود والنسائي': 'روایت ابو داؤد و نسائی',
  'رواه أبو داود': 'روایت ابو داؤد',
  'رواه البخاري': 'روایت بخاری',
  'رواه الترمذي وابن ماجه': 'روایت ترمذی و ابن ماجہ',
  'رواه الترمذي': 'روایت ترمذی',
  'رواه النسائي في الكبرى والحاكم': 'روایت نسائی (السنن الکبریٰ) و حاکم',
  'رواه مسلم': 'روایت مسلم',
  'سيد الاستغفار — رواه البخاري': 'سید الاستغفار — روایت بخاری',
  'متفق عليه': 'متفق علیہ (بخاری و مسلم)',
};

const _notesUr = {
  'عند الاستيقاظ من النوم': 'نیند سے جاگنے پر',
  'تمام المائة': 'سو کی گنتی پوری کرنے کے لیے',
  'في الصلاة': 'نماز میں',
  'في السجود': 'سجدے میں',
  'بين التشهد والتسليم': 'تشہد اور سلام کے درمیان',
  'بعد صلاة الفجر': 'نمازِ فجر کے بعد',
  'لقضاء الدين': 'قرض کی ادائیگی کے لیے',
  'دعاء الاستخارة: بعد ركعتين، وتسمّي حاجتك': 'دعائے استخارہ: دو رکعت کے بعد، اپنی حاجت کا نام لے کر',
  'عند الهم والحزن': 'غم اور پریشانی میں',
  'للوالدين': 'والدین کے لیے',
  'لطلب الذرية': 'اولاد کی طلب کے لیے',
  'عند المريض، تمسحه بيدك اليمنى': 'مریض کے لیے، دایاں ہاتھ پھیرتے ہوئے',
  'من دعاء استفتاح الصلاة': 'نماز کی دعائے استفتاح سے',
  'بعد التشهد': 'تشہد کے بعد',
  'الصلاة على النبي ﷺ': 'نبی ﷺ پر درود',
  'لخير الدنيا والآخرة': 'دنیا و آخرت کی بھلائی کے لیے',
  'للفرج وتبديل الأحوال': 'کشادگی اور حالات کی بہتری کے لیے',
  'لبركة العمر': 'عمر کی برکت کے لیے',
  'للأبناء': 'اولاد کے لیے',
  'في جوف الليل': 'رات کی تنہائی میں',
  'للمسلمين': 'تمام مسلمانوں کے لیے',
  'لختم الدعاء': 'دعا کے اختتام پر',
  'عند الإفطار': 'افطار کے وقت',
  'قبل الطعام، فإن نسي قال: بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ':
      'کھانے سے پہلے، اور اگر بھول جائیں تو کہیں: بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ',
  'بعد الفراغ من الطعام': 'کھانے سے فارغ ہونے کے بعد',
  'إذا أفطر عند قوم': 'جب کسی کے ہاں افطار کریں',
  'إذا سابّه أحد أو قاتله وهو صائم': 'روزے کی حالت میں اگر کوئی گالی دے یا جھگڑا کرے',
  'عند رؤية الهلال': 'نیا چاند دیکھنے پر',
  'في ليلة القدر والعشر الأواخر': 'لیلۃ القدر اور آخری عشرے میں',
};

final _quranRef = RegExp(r'^سورة (.+): (\d+(?:-\d+)?)$');

extension DhikrL10n on Dhikr {
  String get localizedSource {
    if (AppLang.isArabic) return source;
    final ref = _quranRef.firstMatch(source);
    if (!AppLang.isEnglish) {
      return ref != null ? 'سورۃ ${ref.group(1)}: ${ref.group(2)}' : (_sourcesUr[source] ?? source);
    }
    if (ref != null) {
      final number =
          QuranRepository.surahs.indexWhere((s) => QuranRepository.surahNameArabic(s.number) == ref.group(1)) + 1;
      final name = number > 0 ? QuranRepository.surahName(number) : ref.group(1)!;
      return 'Surah $name ${ref.group(2)}';
    }
    return _sourcesEn[source] ?? source;
  }

  String? get localizedNote {
    if (note == null || AppLang.isArabic) return note;
    return (AppLang.isEnglish ? _notesEn : _notesUr)[note] ?? note;
  }
}

extension AdhkarCategoryL10n on AdhkarCategory {
  String localizedTitle(AppLocalizations t) => switch (id) {
    'morning' => t.catMorning,
    'evening' => t.catEvening,
    'fasting' => t.catFasting,
    'quranic' => t.catQuranic,
    'prophetic' => t.catProphetic,
    'deceased' => t.catDeceased,
    'prayer' => t.catPrayer,
    'forgiveness' => t.catForgiveness,
    'provision' => t.catProvision,
    'ease' => t.catEase,
    'relief' => t.catRelief,
    'family' => t.catFamily,
    'health' => t.catHealth,
    'guidance' => t.catGuidance,
    'protection' => t.catProtection,
    'hereafter' => t.catHereafter,
    'long' => t.catLong,
    'all' => t.catAll,
    _ => title,
  };
}
