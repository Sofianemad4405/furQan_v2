import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/tafsir_book.dart';
import 'tafsir_detail_screen.dart';
import '../../../reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import '../../../reading/domain/entities/surah_meta.dart';

class TafsirSurahListScreen extends StatefulWidget {
  final TafsirBook book;

  const TafsirSurahListScreen({super.key, required this.book});

  @override
  State<TafsirSurahListScreen> createState() => _TafsirSurahListScreenState();
}

class _TafsirSurahListScreenState extends State<TafsirSurahListScreen> {
  late Future<List<SurahMeta>> _surahsFuture;

  @override
  void initState() {
    super.initState();
    _surahsFuture = context.read<GetAllSurahMetaUseCase>()();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? FurqanColors.night
          : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.book.titleKey != null
              ? widget.book.titleKey!.tr()
              : widget.book.title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: FurqanType.arabicFamily,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<List<SurahMeta>>(
        future: _surahsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.teal),
            );
          } else if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Text("tafsir_surah_list_error".tr()));
          }

          final surahs = snapshot.data!;

          return ListView.builder(
            itemCount: surahs.length,
            itemBuilder: (context, index) {
              final surah = surahs[index];
              final surahNumber = int.parse(surah.index);

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isDark
                      ? Colors.teal.shade800
                      : Colors.teal.shade100,
                  child: Text(
                    '$surahNumber',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.teal.shade900,
                    ),
                  ),
                ),
                title: Text(
                  context.locale.languageCode == 'ar'
                      ? surah.titleAr
                      : surah.title,
                  style: TextStyle(
                    fontSize: FurqanType.stat,
                    fontWeight: FontWeight.bold,
                    fontFamily: FurqanType.arabicFamily,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  '${'tafsir_surah_verses_count'.tr()} ${surah.count} • ${(surah.type == 'Meccan' || surah.type == 'Makkiyah') ? 'tafsir_surah_meccan'.tr() : 'tafsir_surah_medinan'.tr()}',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TafsirDetailScreen(
                        book: widget.book,
                        surahNumber: surahNumber,
                        surahMeta: surah,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
