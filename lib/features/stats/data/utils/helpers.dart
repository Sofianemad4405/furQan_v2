String formatTime(int minutes) {
  final hours = minutes ~/ 60;
  final remainingMinutes = minutes % 60;

  if (hours > 0) {
    return '${hours}h ${remainingMinutes}m';
  } else if (minutes > 0) {
    return '${minutes}m';
  } else {
    return '< 1m';
  }
}

String formattedDate() {
  final now = DateTime.now();
  return "${now.day}-${now.month}-${now.year}";
}

String getTodayKey() {
  final now = DateTime.now();
  return "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
}
