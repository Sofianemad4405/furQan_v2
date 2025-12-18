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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _surahsFuture = context.read<ReadingCubit>().getAllSurahs();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SurahBaseEntity> _filterSurahs(List<SurahBaseEntity> surahs) {
    if (_searchQuery.isEmpty) return surahs;

    return surahs
        .asMap()
        .entries
        .where((entry) {
          final index = entry.key;
          final surah = entry.value;
          final surahNumber = (index + 1).toString();

          return surah.surahName.toLowerCase().contains(_searchQuery) ||
              surah.surahNameArabic.contains(_searchQuery) ||
              surah.surahNameTranslation.toLowerCase().contains(_searchQuery) ||
              surahNumber.contains(_searchQuery);
        })
        .map((entry) => entry.value)
        .toList();
  }

  // Helper method to convert SurahBaseEntity to Map format for compatibility
  Map<String, dynamic> _surahEntityToMap(SurahBaseEntity entity, int index) {
    return {
      'number': index + 1,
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
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      hintText: "Search Surah...",
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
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
                  final filteredSurahs = _filterSurahs(surahs);

                  if (filteredSurahs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No surahs found',
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: filteredSurahs.length,
                    itemBuilder: (context, index) {
                      final surahEntity = filteredSurahs[index];
                      // Find the original index for correct surah numbering
                      final originalIndex = surahs.indexOf(surahEntity);
                      final surah = _surahEntityToMap(
                        surahEntity,
                        originalIndex,
                      );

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
