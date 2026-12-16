import 'package:furqan/features/listening/domain/entities/reciter.dart';

enum QiraatFilter { all, warsh, qalun, aldori, mujawwad, muallim }

extension QiraatFilterLabel on QiraatFilter {
  String label(bool isArabic) {
    switch (this) {
      case QiraatFilter.all:
        return isArabic ? 'الكل' : 'All';
      case QiraatFilter.warsh:
        return isArabic ? 'ورش' : 'Warsh';
      case QiraatFilter.qalun:
        return isArabic ? 'قالون' : 'Qalun';
      case QiraatFilter.aldori:
        return isArabic ? 'الدوري' : 'Al-Duri';
      case QiraatFilter.mujawwad:
        return isArabic ? 'مجود' : 'Mujawwad';
      case QiraatFilter.muallim:
        return isArabic ? 'معلم' : 'Mu\'allim';
    }
  }
}

/// Pure filtering logic for reciters by search query and qira'at / style.
class ReciterQiraatFilter {
  static List<Reciter> apply({
    required List<Reciter> reciters,
    required String query,
    required QiraatFilter filter,
  }) {
    final trimmed = query.trim();
    final lowerQuery = trimmed.toLowerCase();

    return reciters.where((r) {
      if (trimmed.isNotEmpty) {
        final matchesName =
            r.name.toLowerCase().contains(lowerQuery) ||
            r.nameAr.contains(trimmed);
        if (!matchesName) return false;
      }

      if (filter == QiraatFilter.all) return true;
      return r.moshafList.any(
        (m) => _matchesMoshaf(m.name, filter) || _matchesMoshaf(m.nameAr, filter),
      );
    }).toList();
  }

  static bool _matchesMoshaf(String moshafName, QiraatFilter filter) {
    final lower = moshafName.toLowerCase();
    switch (filter) {
      case QiraatFilter.all:
        return true;
      case QiraatFilter.warsh:
        return lower.contains('warsh') || moshafName.contains('ورش');
      case QiraatFilter.qalun:
        return lower.contains('qalon') ||
            lower.contains('qalun') ||
            moshafName.contains('قالون');
      case QiraatFilter.aldori:
        return lower.contains('aldori') ||
            lower.contains('duri') ||
            moshafName.contains('الدوري');
      case QiraatFilter.mujawwad:
        return lower.contains('mojawwad') ||
            lower.contains('mujawwad') ||
            moshafName.contains('المجود') ||
            moshafName.contains('مجود');
      case QiraatFilter.muallim:
        return lower.contains('moallem') ||
            lower.contains('muallim') ||
            moshafName.contains('المعلم') ||
            moshafName.contains('معلم');
    }
  }
}
