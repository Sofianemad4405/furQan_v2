import '../domain/entities/mushaf_text_ayah.dart';

/// Splits ayahs into pages based on screen size, font size, and landscape mode.
/// Uses an estimated character count that accounts for text rendering dimensions.
/// AGGRESSIVE: Pack as much text as possible - SingleChildScrollView handles overflow.
List<List<MushafTextAyah>> paginateText(
  List<MushafTextAyah> ayahs,
  bool isLandscape,
  double fontSize,
  double screenHeight,
  double screenWidth,
) {
  final List<List<MushafTextAyah>> pages = [];
  List<MushafTextAyah> currentPage = [];
  int currentLength = 0;

  // Calculate available height - use almost full screen
  // Subtract only: status bar (~24) + minimal app bar (~48) + page indicator (~24)
  final baseAvailableHeight = screenHeight - 70;

  // First page overhead: SurahHeader (~80) + Basmala (~50) + small spacing
  // But we have Expanded + SingleChildScrollView, so be aggressive
  const firstPageOverhead = 100.0;

  // Calculate available width - minimal padding only
  final availableWidth = isLandscape
      ? (screenWidth / 2) -
            24 // Half width minus minimal padding
      : screenWidth - 24; // Full width minus minimal padding

  // Line height: Arabic uses ~1.4x for tight packing with Amiri font
  final lineHeight = fontSize * 1.35;

  // Arabic characters in Amiri are ~0.35x font size (narrower than Latin)
  // Connected script means many narrow characters
  final charsPerLine = (availableWidth / (fontSize * 0.32)).floor();

  // Calculate max chars per page - add 20% buffer since we scroll anyway
  int getMaxCharsForPage(bool isFirst) {
    final availableHeight = isFirst
        ? baseAvailableHeight - firstPageOverhead
        : baseAvailableHeight;
    final linesPerPage = (availableHeight / lineHeight).floor();
    // Add 25% extra capacity - we have SingleChildScrollView for overflow
    return ((charsPerLine * linesPerPage) * 1.25).floor();
  }

  var maxCharsPerPage = getMaxCharsForPage(true);

  for (final ayah in ayahs) {
    // Ayah number separator is minimal (~2 chars with ۝ marker)
    final ayahLength = ayah.arabicText.length + 2;

    if (currentLength + ayahLength > maxCharsPerPage &&
        currentPage.isNotEmpty) {
      pages.add(currentPage);
      currentPage = [];
      currentLength = 0;
      maxCharsPerPage = getMaxCharsForPage(false);
    }
    currentPage.add(ayah);
    currentLength += ayahLength;
  }
  if (currentPage.isNotEmpty) pages.add(currentPage);
  return pages.isEmpty ? [[]] : pages;
}
