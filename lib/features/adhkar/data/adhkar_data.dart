import 'package:flutter/material.dart';

import '../../../core/data/quran_repository.dart';

class Dhikr {
  const Dhikr({required this.text, required this.source, this.count = 1, this.note});

  final String text;
  final String source;
  final int count;
  final String? note;
}

class AdhkarCategory {
  const AdhkarCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.items,
  });

  final String id;
  final String title;
  final IconData icon;
  final List<Dhikr> items;
}

String _ayat(int surah, int from, [int? to]) {
  final end = to ?? from;
  return [
    for (var v = from; v <= end; v++)
      '${QuranRepository.verse(surah, v)} ${QuranRepository.verseEnd(v)}',
  ].join(' ');
}

String _surah(int surah) {
  return '${QuranRepository.basmala}\n${_ayat(surah, 1, QuranRepository.surahs[surah - 1].versesCount)}';
}

String _ref(int surah, int from, [int? to]) {
  final name = QuranRepository.surahNameArabic(surah);
  return to == null ? 'سورة $name: $from' : 'سورة $name: $from-$to';
}

List<Dhikr> _morningEvening({required bool morning}) => [
      Dhikr(
        text: _ayat(2, 255),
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
];

final List<Dhikr> quranicDuas = [
  Dhikr(text: _ayat(2, 201), source: _ref(2, 201)),
  Dhikr(text: _ayat(2, 286), source: _ref(2, 286)),
  Dhikr(text: _ayat(3, 8), source: _ref(3, 8)),
  Dhikr(text: _ayat(3, 193, 194), source: _ref(3, 193, 194)),
  Dhikr(text: _ayat(7, 23), source: _ref(7, 23)),
  Dhikr(text: _ayat(14, 40, 41), source: _ref(14, 40, 41)),
  Dhikr(text: _ayat(20, 114), source: _ref(20, 114)),
  Dhikr(text: _ayat(21, 87), source: _ref(21, 87)),
  Dhikr(text: _ayat(25, 74), source: _ref(25, 74)),
  Dhikr(text: _ayat(59, 10), source: _ref(59, 10)),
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
    text: 'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
    source: 'رواه أبو داود والنسائي',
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
  AdhkarCategory(
    id: 'fasting',
    title: 'أذكار الصيام والإفطار',
    icon: Icons.restaurant_outlined,
    items: fastingAdhkar,
  ),
  AdhkarCategory(
    id: 'quranic',
    title: 'أدعية من القرآن',
    icon: Icons.menu_book_outlined,
    items: quranicDuas,
  ),
  const AdhkarCategory(
    id: 'prophetic',
    title: 'أدعية نبوية جامعة',
    icon: Icons.favorite_outline,
    items: propheticDuas,
  ),
  const AdhkarCategory(
    id: 'deceased',
    title: 'الدعاء للميت',
    icon: Icons.spa_outlined,
    items: deceasedDuas,
  ),
];

List<Dhikr> get dailyDuaPool => [...propheticDuas, ...quranicDuas];

Dhikr duaOfDay(int seed) => dailyDuaPool[seed % dailyDuaPool.length];
