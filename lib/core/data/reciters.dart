import '../utils/arabic.dart';
import 'verse_ranges.dart';

class Reciter {
  const Reciter(this.id, this.arabicName, this.englishName, {this.surahFolder});

  final String id;
  final String arabicName;
  final String englishName;

  /// Folder on mp3quran.net, which has one file per surah. Null for everyayah.com, with one per verse.
  final String? surahFolder;

  String get name => AppLang.isEnglish ? englishName : arabicName;

  VerseAudio audio(int surah, int verse) {
    final folder = surahFolder;
    if (folder == null) {
      return VerseAudio(Uri.parse('https://everyayah.com/data/$id/${_pad(surah)}${_pad(verse)}.mp3'));
    }
    return _part(folder, surah, VerseRanges.of(folder).verse(surah, verse));
  }

  /// The basmala recited before a surah.
  VerseAudio get basmala {
    final folder = surahFolder;
    if (folder == null) return audio(1, 1);
    return _part(folder, VerseRanges.basmalaSurah, VerseRanges.of(folder).basmala);
  }

  static VerseAudio _part(String folder, int surah, (int, int) range) {
    final uri = Uri.parse('https://cdn.mp3quran.net/audio/$folder/r1/${_pad(surah)}.mp3');
    return VerseAudio.part(uri, range.$1, range.$2, VerseRanges.of(folder).fileSize(surah));
  }

  static String _pad(int n) => n.toString().padLeft(3, '0');

  /// Download size of a surah in bytes, when it is known in advance.
  int? surahSize(int surah) {
    final folder = surahFolder;
    return folder == null ? null : VerseRanges.of(folder).surahSize(surah);
  }
}

const reciters = [
  Reciter('Alafasy_128kbps', 'مشاري راشد العفاسي', 'Mishary Rashid Alafasy'),
  Reciter('Husary_128kbps', 'محمود خليل الحصري', 'Mahmoud Khalil Al-Husary'),
  Reciter('Minshawy_Murattal_128kbps', 'محمد صديق المنشاوي', 'Mohamed Siddiq Al-Minshawi'),
  Reciter('Abdul_Basit_Murattal_192kbps', 'عبد الباسط عبد الصمد', 'Abdul Basit Abdul Samad'),
  Reciter('Abdurrahmaan_As-Sudais_192kbps', 'عبد الرحمن السديس', 'Abdul Rahman Al-Sudais'),
  Reciter('Saood_ash-Shuraym_128kbps', 'سعود الشريم', 'Saud Al-Shuraim'),
  Reciter('MaherAlMuaiqly128kbps', 'ماهر المعيقلي', 'Maher Al-Muaiqly'),
  Reciter('Yasser_Ad-Dussary_128kbps', 'ياسر الدوسري', 'Yasser Al-Dosari'),
  Reciter('Ghamadi_40kbps', 'سعد الغامدي', 'Saad Al-Ghamdi'),
  Reciter('Nasser_Alqatami_128kbps', 'ناصر القطامي', 'Nasser Al-Qatami'),
  Reciter('Fares_Abbad_64kbps', 'فارس عباد', 'Fares Abbad'),
  Reciter('Muhammad_Ayyoub_128kbps', 'محمد أيوب', 'Muhammad Ayyub'),
  Reciter('zain-ahmad', 'الزين محمد أحمد', 'Al-Zain Mohamed Ahmed', surahFolder: 'zain-ahmad'),
  Reciter('khalid-jalil', 'خالد الجليل', 'Khalid Al-Jalil', surahFolder: 'khalid-jalil'),
];

Reciter reciterById(String? id) {
  return reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);
}
