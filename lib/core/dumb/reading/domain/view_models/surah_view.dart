import 'package:furqan/core/dumb/reading/domain/view_models/verse_view.dart';

class SurahView {
  final String index;
  final String name;
  final List<VerseView> verses;

  SurahView({required this.index, required this.name, required this.verses});
}
