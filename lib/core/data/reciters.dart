class Reciter {
  const Reciter(this.id, this.name);

  final String id;
  final String name;

  String url(int surah, int verse) {
    final s = surah.toString().padLeft(3, '0');
    final v = verse.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$id/$s$v.mp3';
  }
}

const reciters = [
  Reciter('Alafasy_128kbps', 'مشاري راشد العفاسي'),
  Reciter('Husary_128kbps', 'محمود خليل الحصري'),
  Reciter('Minshawy_Murattal_128kbps', 'محمد صديق المنشاوي'),
  Reciter('Abdul_Basit_Murattal_192kbps', 'عبد الباسط عبد الصمد'),
  Reciter('Abdurrahmaan_As-Sudais_192kbps', 'عبد الرحمن السديس'),
  Reciter('Saood_ash-Shuraym_128kbps', 'سعود الشريم'),
  Reciter('MaherAlMuaiqly128kbps', 'ماهر المعيقلي'),
  Reciter('Yasser_Ad-Dussary_128kbps', 'ياسر الدوسري'),
  Reciter('Ghamadi_40kbps', 'سعد الغامدي'),
  Reciter('Nasser_Alqatami_128kbps', 'ناصر القطامي'),
  Reciter('Fares_Abbad_64kbps', 'فارس عباد'),
  Reciter('Muhammad_Ayyoub_128kbps', 'محمد أيوب'),
];

Reciter reciterById(String? id) {
  return reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);
}
