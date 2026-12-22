import '../utils/arabic.dart';

class Reciter {
  const Reciter(this.id, this.arabicName, this.englishName);

  final String id;
  final String arabicName;
  final String englishName;

  String get name => AppLang.isEnglish ? englishName : arabicName;

  String url(int surah, int verse) {
    final s = surah.toString().padLeft(3, '0');
    final v = verse.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$id/$s$v.mp3';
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
];

Reciter reciterById(String? id) {
  return reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);
}
