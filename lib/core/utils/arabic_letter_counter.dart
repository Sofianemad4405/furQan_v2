/// Utility functions for Arabic text processing and Hassanat calculation.
library;

/// Arabic letter Unicode ranges
/// Basic Arabic letters: U+0621-U+064A
/// Extended Arabic letters: U+0671-U+06D3
const int _arabicStartBasic = 0x0621;
const int _arabicEndBasic = 0x064A;
const int _arabicStartExtended = 0x0671;
const int _arabicEndExtended = 0x06D3;

/// Check if a character is an Arabic letter
bool _isArabicLetter(int codeUnit) {
  return (codeUnit >= _arabicStartBasic && codeUnit <= _arabicEndBasic) ||
      (codeUnit >= _arabicStartExtended && codeUnit <= _arabicEndExtended);
}

/// Count only Arabic letters in a string
/// Excludes diacritics (tashkeel), spaces, punctuation, and non-Arabic characters
int countArabicLetters(String text) {
  int count = 0;
  for (int i = 0; i < text.length; i++) {
    if (_isArabicLetter(text.codeUnitAt(i))) {
      count++;
    }
  }
  return count;
}

/// Calculate hassanat for a given ayah text
/// Each Arabic letter = 10 hassanat (based on hadith of Prophet Muhammad ﷺ)
int calculateHassanat(String ayahText) {
  return countArabicLetters(ayahText) * 10;
}
