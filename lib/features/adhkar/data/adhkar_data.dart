import 'package:flutter/material.dart';

import '../../../core/data/quran_repository.dart';
import 'themed_duas.dart';

class Dhikr {
  const Dhikr({required this.text, required this.source, this.count = 1, this.note});

  /// A dua in good general words, which is not from the Quran or a hadith.
  const Dhikr.general(this.text, {this.note}) : source = generalSource, count = 1;

  static const generalSource = 'دعاء عام، ليس حديثًا';

  final String text;
  final String source;
  final int count;
  final String? note;

  bool get isGeneral => source == generalSource;
}

/// Where a category stands on the adhkar page.
enum AdhkarGroup { daily, need, collected }

class AdhkarCategory {
  const AdhkarCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.items,
    this.group = AdhkarGroup.daily,
  });

  final String id;
  final String title;
  final IconData icon;
  final List<Dhikr> items;
  final AdhkarGroup group;
}

String quranText(int surah, int from, [int? to]) {
  final end = to ?? from;
  return [
    for (var v = from; v <= end; v++)
      '${QuranRepository.verse(surah, v)} ${QuranRepository.verseEnd(v)}',
  ].join(' ');
}

/// The end of a verse, without the [skip] words before the dua itself.
String quranFrom(int surah, int verse, int skip) => quranText(surah, verse).split(' ').skip(skip).join(' ');

String _surah(int surah) {
  return '${QuranRepository.basmala}\n${quranText(surah, 1, QuranRepository.surahs[surah - 1].versesCount)}';
}

String quranRef(int surah, int from, [int? to]) {
  final name = QuranRepository.surahNameArabic(surah);
  return to == null ? 'سورة $name: $from' : 'سورة $name: $from-$to';
}

List<Dhikr> _morningEvening({required bool morning}) => [
      if (morning)
        const Dhikr(
          text: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
          source: 'رواه البخاري',
          note: 'عند الاستيقاظ من النوم',
        ),
      Dhikr(
        text: quranText(2, 255),
        source: 'آية الكرسي — رواه النسائي في الكبرى والحاكم',
      ),
      Dhikr(text: _surah(112), source: 'رواه أبو داود والترمذي', count: 3),
      Dhikr(text: _surah(113), source: 'رواه أبو داود والترمذي', count: 3),
      Dhikr(text: _surah(114), source: 'رواه أبو داود والترمذي', count: 3),
      Dhikr(
        text: morning
            ? 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَٰذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَٰذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ'
            : 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَٰذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَٰذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ',
        source: 'رواه مسلم',
      ),
      Dhikr(
        text: morning
            ? 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ'
            : 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ',
        source: 'رواه الترمذي',
      ),
      const Dhikr(
        text:
            'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
        source: 'سيد الاستغفار — رواه البخاري',
      ),
      const Dhikr(
        text:
            'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
        source: 'رواه أبو داود والترمذي',
        count: 3,
      ),
      const Dhikr(
        text:
            'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا',
        source: 'رواه أبو داود',
        count: 3,
      ),
      const Dhikr(
        text:
            'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَٰهَ إِلَّا أَنْتَ. اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَقْرِ، وَأَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ، لَا إِلَٰهَ إِلَّا أَنْتَ',
        source: 'رواه أبو داود',
        count: 3,
      ),
      const Dhikr(
        text:
            'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
        source: 'رواه النسائي في الكبرى والحاكم',
      ),
      const Dhikr(
        text:
            'اللَّهُمَّ فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ، عَالِمَ الْغَيْبِ وَالشَّهَادَةِ، رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي، وَشَرِّ الشَّيْطَانِ وَشِرْكِهِ',
        source: 'رواه أبو داود',
      ),
      const Dhikr(
        text:
            'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي، وَآمِنْ رَوْعَاتِي، وَاحْفَظْنِي مِنْ بَيْنِ يَدَيَّ، وَمِنْ خَلْفِي، وَعَنْ يَمِينِي، وَعَنْ شِمَالِي، وَمِنْ فَوْقِي، وَأَعُوذُ بِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي',
        source: 'رواه ابن ماجه',
      ),
      if (!morning)
        const Dhikr(
          text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
          source: 'رواه مسلم',
          count: 3,
        ),
      const Dhikr(
        text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
        source: 'رواه مسلم',
        count: 100,
      ),
    ];

final List<Dhikr> fastingAdhkar = [
  const Dhikr(
    text: 'ذَهَبَ الظَّمَأُ، وَابْتَلَّتِ الْعُرُوقُ، وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
    source: 'رواه أبو داود',
    note: 'عند الإفطار',
  ),
  const Dhikr(
    text: 'بِسْمِ اللَّهِ',
    source: 'رواه أبو داود والترمذي',
    note: 'قبل الطعام، فإن نسي قال: بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ',
  ),
  const Dhikr(
    text:
        'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَٰذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
    source: 'رواه أبو داود والترمذي',
    note: 'بعد الفراغ من الطعام',
  ),
  const Dhikr(
    text:
        'أَفْطَرَ عِنْدَكُمُ الصَّائِمُونَ، وَأَكَلَ طَعَامَكُمُ الْأَبْرَارُ، وَصَلَّتْ عَلَيْكُمُ الْمَلَائِكَةُ',
    source: 'رواه أبو داود',
    note: 'إذا أفطر عند قوم',
  ),
  const Dhikr(
    text: 'إِنِّي صَائِمٌ، إِنِّي صَائِمٌ',
    source: 'متفق عليه',
    note: 'إذا سابّه أحد أو قاتله وهو صائم',
  ),
  const Dhikr(
    text:
        'اللَّهُمَّ أَهِلَّهُ عَلَيْنَا بِالْيُمْنِ وَالْإِيمَانِ، وَالسَّلَامَةِ وَالْإِسْلَامِ، رَبِّي وَرَبُّكَ اللَّهُ',
    source: 'رواه الترمذي',
    note: 'عند رؤية الهلال',
  ),
  const Dhikr(
    text: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
    source: 'رواه الترمذي وابن ماجه',
    note: 'في ليلة القدر والعشر الأواخر',
  ),
  ...ramadanDuas,
];

final List<Dhikr> quranicDuas = [
  Dhikr(text: quranFrom(2, 127, 7), source: quranRef(2, 127)),
  Dhikr(text: quranText(2, 201), source: quranRef(2, 201)),
  Dhikr(text: quranText(2, 286), source: quranRef(2, 286)),
  Dhikr(text: quranText(3, 8), source: quranRef(3, 8)),
  Dhikr(text: quranText(3, 193, 194), source: quranRef(3, 193, 194)),
  Dhikr(text: quranText(7, 23), source: quranRef(7, 23)),
  Dhikr(text: quranFrom(7, 126, 11), source: quranRef(7, 126)),
  Dhikr(text: quranText(14, 40, 41), source: quranRef(14, 40, 41)),
  Dhikr(text: quranText(20, 114), source: quranRef(20, 114)),
  Dhikr(text: quranText(21, 87), source: quranRef(21, 87)),
  Dhikr(text: quranText(25, 74), source: quranRef(25, 74)),
  Dhikr(text: quranFrom(27, 19, 5), source: quranRef(27, 19)),
  Dhikr(text: quranText(59, 10), source: quranRef(59, 10)),
  Dhikr(text: quranFrom(66, 8, 36), source: quranRef(66, 8)),
];

const List<Dhikr> propheticDuas = [
  Dhikr(
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى',
    source: 'رواه مسلم',
  ),
  Dhikr(
    text: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
    source: 'رواه الترمذي',
  ),
  Dhikr(
    text: 'اللَّهُمَّ اغْفِرْ لِي، وَارْحَمْنِي، وَاهْدِنِي، وَعَافِنِي، وَارْزُقْنِي',
    source: 'رواه مسلم',
  ),
  Dhikr(
    text:
        'اللَّهُمَّ آتِ نَفْسِي تَقْوَاهَا، وَزَكِّهَا أَنْتَ خَيْرُ مَنْ زَكَّاهَا، أَنْتَ وَلِيُّهَا وَمَوْلَاهَا',
    source: 'رواه مسلم',
  ),
  Dhikr(
    text:
        'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
    source: 'رواه البخاري',
  ),
  Dhikr(
    text: 'اللَّهُمَّ مُصَرِّفَ الْقُلُوبِ صَرِّفْ قُلُوبَنَا عَلَى طَاعَتِكَ',
    source: 'رواه مسلم',
  ),
  Dhikr(
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْجَنَّةَ، وَأَعُوذُ بِكَ مِنَ النَّارِ',
    source: 'رواه أبو داود',
  ),
  Dhikr(
    text:
        'اللَّهُمَّ أَصْلِحْ لِي دِينِيَ الَّذِي هُوَ عِصْمَةُ أَمْرِي، وَأَصْلِحْ لِي دُنْيَايَ الَّتِي فِيهَا مَعَاشِي، وَأَصْلِحْ لِي آخِرَتِي الَّتِي فِيهَا مَعَادِي، وَاجْعَلِ الْحَيَاةَ زِيَادَةً لِي فِي كُلِّ خَيْرٍ، وَاجْعَلِ الْمَوْتَ رَاحَةً لِي مِنْ كُلِّ شَرٍّ',
    source: 'رواه مسلم',
  ),
  Dhikr(
    text:
        'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنَ الْخَيْرِ كُلِّهِ عَاجِلِهِ وَآجِلِهِ، مَا عَلِمْتُ مِنْهُ وَمَا لَمْ أَعْلَمْ، وَأَعُوذُ بِكَ مِنَ الشَّرِّ كُلِّهِ عَاجِلِهِ وَآجِلِهِ، مَا عَلِمْتُ مِنْهُ وَمَا لَمْ أَعْلَمْ، اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ خَيْرِ مَا سَأَلَكَ عَبْدُكَ وَنَبِيُّكَ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا عَاذَ بِهِ عَبْدُكَ وَنَبِيُّكَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْجَنَّةَ وَمَا قَرَّبَ إِلَيْهَا مِنْ قَوْلٍ أَوْ عَمَلٍ، وَأَعُوذُ بِكَ مِنَ النَّارِ وَمَا قَرَّبَ إِلَيْهَا مِنْ قَوْلٍ أَوْ عَمَلٍ، وَأَسْأَلُكَ أَنْ تَجْعَلَ كُلَّ قَضَاءٍ قَضَيْتَهُ لِي خَيْرًا',
    source: 'رواه ابن ماجه',
  ),
  Dhikr(
    text:
        'اللَّهُمَّ اقْسِمْ لَنَا مِنْ خَشْيَتِكَ مَا يَحُولُ بَيْنَنَا وَبَيْنَ مَعَاصِيكَ، وَمِنْ طَاعَتِكَ مَا تُبَلِّغُنَا بِهِ جَنَّتَكَ، وَمِنَ الْيَقِينِ مَا تُهَوِّنُ بِهِ عَلَيْنَا مُصِيبَاتِ الدُّنْيَا، وَمَتِّعْنَا بِأَسْمَاعِنَا وَأَبْصَارِنَا وَقُوَّتِنَا مَا أَحْيَيْتَنَا، وَاجْعَلْهُ الْوَارِثَ مِنَّا، وَاجْعَلْ ثَأْرَنَا عَلَى مَنْ ظَلَمَنَا، وَانْصُرْنَا عَلَى مَنْ عَادَانَا، وَلَا تَجْعَلْ مُصِيبَتَنَا فِي دِينِنَا، وَلَا تَجْعَلِ الدُّنْيَا أَكْبَرَ هَمِّنَا، وَلَا مَبْلَغَ عِلْمِنَا، وَلَا تُسَلِّطْ عَلَيْنَا مَنْ لَا يَرْحَمُنَا',
    source: 'رواه الترمذي',
  ),
  Dhikr(
    text:
        'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ',
    source: 'رواه البخاري',
    note: 'الصلاة على النبي ﷺ',
  ),
];

const List<Dhikr> deceasedDuas = [
  Dhikr(
    text:
        'اللَّهُمَّ اغْفِرْ لَهُ وَارْحَمْهُ، وَعَافِهِ وَاعْفُ عَنْهُ، وَأَكْرِمْ نُزُلَهُ، وَوَسِّعْ مُدْخَلَهُ، وَاغْسِلْهُ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ، وَنَقِّهِ مِنَ الْخَطَايَا كَمَا نَقَّيْتَ الثَّوْبَ الْأَبْيَضَ مِنَ الدَّنَسِ',
    source: 'رواه مسلم',
  ),
];

final List<AdhkarCategory> adhkarCategories = [
  AdhkarCategory(
    id: 'morning',
    title: 'أذكار الصباح',
    icon: Icons.wb_sunny_outlined,
    items: _morningEvening(morning: true),
  ),
  AdhkarCategory(
    id: 'evening',
    title: 'أذكار المساء',
    icon: Icons.nights_stay_outlined,
    items: _morningEvening(morning: false),
  ),
  const AdhkarCategory(
    id: 'prayer',
    title: 'أذكار بعد الصلاة',
    icon: Icons.mosque_outlined,
    items: afterPrayerAdhkar,
  ),
  AdhkarCategory(
    id: 'fasting',
    title: 'أذكار الصيام والإفطار',
    icon: Icons.restaurant_outlined,
    items: fastingAdhkar,
  ),
  const AdhkarCategory(
    id: 'forgiveness',
    title: 'المغفرة والتوبة',
    icon: Icons.water_drop_outlined,
    items: forgivenessDuas,
    group: AdhkarGroup.need,
  ),
  AdhkarCategory(
    id: 'provision',
    title: 'الرزق والبركة',
    icon: Icons.eco_outlined,
    items: provisionDuas,
    group: AdhkarGroup.need,
  ),
  AdhkarCategory(
    id: 'ease',
    title: 'التيسير والنجاح',
    icon: Icons.key_outlined,
    items: easeDuas,
    group: AdhkarGroup.need,
  ),
  AdhkarCategory(
    id: 'relief',
    title: 'الهم وراحة القلب',
    icon: Icons.sentiment_satisfied_outlined,
    items: reliefDuas,
    group: AdhkarGroup.need,
  ),
  AdhkarCategory(
    id: 'family',
    title: 'الوالدان والأسرة',
    icon: Icons.family_restroom,
    items: familyDuas,
    group: AdhkarGroup.need,
  ),
  const AdhkarCategory(
    id: 'health',
    title: 'الشفاء والعافية',
    icon: Icons.healing_outlined,
    items: healthDuas,
    group: AdhkarGroup.need,
  ),
  const AdhkarCategory(
    id: 'guidance',
    title: 'الهداية والثبات',
    icon: Icons.explore_outlined,
    items: guidanceDuas,
    group: AdhkarGroup.need,
  ),
  const AdhkarCategory(
    id: 'protection',
    title: 'الحفظ من الشر',
    icon: Icons.shield_outlined,
    items: protectionDuas,
    group: AdhkarGroup.need,
  ),
  const AdhkarCategory(
    id: 'hereafter',
    title: 'الآخرة والجنة',
    icon: Icons.local_florist_outlined,
    items: hereafterDuas,
    group: AdhkarGroup.need,
  ),
  AdhkarCategory(
    id: 'quranic',
    title: 'أدعية من القرآن',
    icon: Icons.menu_book_outlined,
    items: quranicDuas,
    group: AdhkarGroup.collected,
  ),
  const AdhkarCategory(
    id: 'prophetic',
    title: 'أدعية نبوية جامعة',
    icon: Icons.favorite_outline,
    items: propheticDuas,
    group: AdhkarGroup.collected,
  ),
  const AdhkarCategory(
    id: 'long',
    title: 'أدعية طويلة شاملة',
    icon: Icons.auto_stories_outlined,
    items: longDuas,
    group: AdhkarGroup.collected,
  ),
  const AdhkarCategory(
    id: 'deceased',
    title: 'الدعاء للميت',
    icon: Icons.spa_outlined,
    items: deceasedDuas,
    group: AdhkarGroup.collected,
  ),
];

/// The dua of the day comes only from the Quran and the Sunnah.
final List<Dhikr> dailyDuaPool = [
  ...propheticDuas,
  ...quranicDuas,
  for (final c in adhkarCategories)
    if (c.group == AdhkarGroup.need) ...c.items.where((d) => !d.isGeneral),
];

Dhikr duaOfDay(int seed) => dailyDuaPool[seed % dailyDuaPool.length];
