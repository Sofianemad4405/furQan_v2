import 'package:furqan/core/dumb/reading/domain/view_models/surah_view.dart';

class SurahState {
  final SurahView? surah;
  final bool isLoading;

  const SurahState({this.surah, this.isLoading = false});
}
