import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/ai_mode/data/consts/app_colors.dart';
import 'package:furqan/features/ai_mode/data/models/mode_config.dart';
import 'package:furqan/features/ai_mode/presentation/screens/ayah_range.dart';
import 'package:furqan/features/reading/domain/entities/surah_base_entity.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';

class SurahSelectionPage extends StatefulWidget {
  final ModeConfig mode;
  const SurahSelectionPage({super.key, required this.mode});

  @override
  State<SurahSelectionPage> createState() => _SurahSelectionPageState();
}

class _SurahSelectionPageState extends State<SurahSelectionPage> {
  late Future<List<SurahBaseEntity>> _surahsFuture;

  @override
  void initState() {
    super.initState();
    _surahsFuture = context.read<ReadingCubit>().getAllSurahs();
  }

  // Helper method to convert SurahBaseEntity to Map format for compatibility
  Map<String, dynamic> _surahEntityToMap(SurahBaseEntity entity, int index) {
    return {
      'number': index + 1, // Surah number (1-based index)
      'nameEn': entity.surahName,
      'nameAr': entity.surahNameArabic,
      'ayahs': entity.totalAyah,
      'meaning': entity.surahNameTranslation,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AIModeColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Row(
                      children: [
                        Icon(Icons.arrow_back, color: Colors.grey),
                        SizedBox(width: 8),
                        Text("Back", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Select Surah",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "for ${widget.mode.label} Session",
                    style: TextStyle(color: widget.mode.accentColor),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      hintText: "Search Surah...",
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // List with FutureBuilder
            Expanded(
              child: FutureBuilder<List<SurahBaseEntity>>(
                future: _surahsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading surahs: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text(
                        'No surahs available',
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  final surahs = snapshot.data!;

                  return ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: surahs.length,
                    itemBuilder: (context, index) {
                      final surahEntity = surahs[index];
                      final surah = _surahEntityToMap(surahEntity, index);

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        leading: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Text(
                            "${surah['number']}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          surah['nameEn'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "${surah['meaning']} • ${surah['ayahs']} Ayahs",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        trailing: Text(
                          surah['nameAr'],
                          style: const TextStyle(
                            fontFamily: 'serif',
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                        onTap: () {
                          // Navigate to Range Selector for ALL modes now
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AyahRangePage(
                                mode: widget.mode,
                                surah: surah,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
