import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/reading/data/data_source/local/quran_db_data_source.dart';
import 'package:furqan/features/reading/domain/repo/matching_repo.dart';
import 'package:furqan/features/reading/presentation/cubit/matching_ayah_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/matching_ayah_state.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';

class SimilarityMatchSheet extends StatelessWidget {
  final MushafTextAyah ayah;
  final bool isDark;

  const SimilarityMatchSheet({
    super.key,
    required this.ayah,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MatchingAyahCubit(
        matchingRepo: sl<MatchingRepository>(),
        quranDb: sl<QuranDbDataSource>(),
      )..loadSimilarAyahs(ayah.surahNumber, ayah.ayahNumber),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'mushaf_similar_ayahs'.tr(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),

            Expanded(
              child: BlocBuilder<MatchingAyahCubit, MatchingAyahState>(
                builder: (context, state) {
                  if (state is MatchingAyahLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF10B981),
                      ),
                    );
                  } else if (state is MatchingAyahError) {
                    return Center(
                      child: Text(
                        'errors_general'.tr(),
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    );
                  } else if (state is MatchingAyahEmpty) {
                    return Center(child: Text('mushaf_no_similar_found'.tr()));
                  } else if (state is MatchingAyahLoaded) {
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.matches.length,
                      itemBuilder: (context, index) {
                        final match = state.matches[index];
                        return _buildMatchItem(context, match);
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchItem(BuildContext context, SimilarAyahDisplayModel match) {
    final isArabic = context.locale.languageCode == 'ar';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Surah Name & Ayah Number
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${match.surahName} : ${match.ayahNumber}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF10B981),
                  fontSize: 12,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                ),
              ),
              Text(
                '${match.matchModel.score}%',
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.white60 : Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Arabic Text
          Text(
            match.ayahText,
            textAlign: TextAlign.right,
            textDirection: ui.TextDirection.rtl,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 18,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
