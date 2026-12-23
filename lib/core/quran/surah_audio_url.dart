String surahAudioUrl(String server, int surahNumber) {
  final formatted = surahNumber.toString().padLeft(3, '0');
  final base = server.endsWith('/') ? server : '$server/';
  return '$base$formatted.mp3';
}
