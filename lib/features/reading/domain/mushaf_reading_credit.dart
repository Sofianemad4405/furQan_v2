/// Rules for when the Mushaf screen credits reading progress, kept pure so
/// they can be unit tested.
class MushafReadingCredit {
  const MushafReadingCredit._();

  /// Shortest and longest time a page must stay on screen before its ayahs
  /// are counted as read.
  static const Duration minPageDwell = Duration(seconds: 8);
  static const Duration maxPageDwell = Duration(seconds: 40);

  /// Letters per second of a fast but attentive reader.
  static const int lettersPerSecond = 20;

  /// Letters assumed for an ayah whose text is not available.
  static const int fallbackLettersPerAyah = 50;

  /// How long a page with [letters] Arabic letters must stay visible before
  /// it is credited, so flipping past a page does not count as reading it.
  static Duration pageDwell(int letters) {
    final seconds = (letters / lettersPerSecond).ceil();
    final clamped = seconds.clamp(
      minPageDwell.inSeconds,
      maxPageDwell.inSeconds,
    );
    return Duration(seconds: clamped);
  }

  /// A surah counts as finished only once every page it spans has been
  /// credited, not merely because its last page was opened.
  static bool isSurahFinished({
    required Set<int> creditedPages,
    required int firstPage,
    required int lastPage,
  }) {
    for (var page = firstPage; page <= lastPage; page++) {
      if (!creditedPages.contains(page)) return false;
    }
    return true;
  }
}
