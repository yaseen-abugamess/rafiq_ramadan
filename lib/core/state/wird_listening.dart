import '../data/quran_repository.dart';
import 'khatma_controller.dart';

/// Counts khatma pages by ear.
///
/// A page counts only once every verse on it has been heard in order, so
/// skipping verses never completes a page.
class WirdListening {
  WirdListening(this._khatma) : _expected = _khatma.listenResume ?? _firstOf(_khatma.nextPage);

  final KhatmaController _khatma;
  AyahRef _expected;

  /// Where playback begins. A page that was only opened for reading may be half
  /// read, so it is played again from its top rather than skipped.
  AyahRef get start {
    final page = _khatma.lastReadPage;
    return page == null ? _expected : _firstOf(page);
  }

  /// The last verse of today's wird.
  AyahRef get end {
    final last = QuranRepository.segments(_khatma.todayToPage).last;
    return AyahRef(last.surah, last.end);
  }

  /// Whether playback should stop after [ayah]. With more than a whole mushaf
  /// left today, the last verse is passed once before the wird is over.
  bool isLast(AyahRef ayah) => ayah == end && pagesTotal - pagesDone <= QuranRepository.totalPages;

  bool get isDone => !_khatma.isActive || _khatma.notStartedYet || _khatma.isFinished || _khatma.todayRatio >= 1;

  int get pagesDone => _khatma.todayDone;
  int get pagesTotal => _khatma.todayTarget;

  /// Records a verse that was played to its end. Returns true once today's wird is complete.
  bool heard(AyahRef ayah) {
    if (isDone) return true;
    if (ayah == _expected) {
      final page = ayah.page;
      _expected = ayah.next;
      _khatma.saveListenPosition(_expected);
      if (_expected.page != page) _khatma.onPageListened(page);
    }
    return isDone;
  }

  static AyahRef _firstOf(int page) {
    final first = QuranRepository.segments(page).first;
    return AyahRef(first.surah, first.start);
  }
}
