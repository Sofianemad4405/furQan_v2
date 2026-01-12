import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/listening/data/datasources/reciters_data_source.dart';
import 'package:furqan/core/dumb/listening/domain/entities/reciter.dart';
import 'package:furqan/core/dumb/listening/presentation/screens/recitation_selection.dart';

class ReciterSelectionPage extends StatefulWidget {
  final int currentSurahNumber;
  final String surahName;
  final String surahNameArabic;
  final String revelationPlace;
  final int totalAyahs;
  final bool isDark;

  const ReciterSelectionPage({
    super.key,
    required this.currentSurahNumber,
    required this.surahName,
    required this.surahNameArabic,
    required this.revelationPlace,
    required this.totalAyahs,
    required this.isDark,
  });

  @override
  State<ReciterSelectionPage> createState() => _ReciterSelectionPageState();
}

class _ReciterSelectionPageState extends State<ReciterSelectionPage> {
  final RecitersDataSource _dataSource = RecitersDataSource();
  List<Reciter> _allReciters = [];
  List<Reciter> _filteredReciters = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReciters();
  }

  Future<void> _loadReciters() async {
    final reciters = await _dataSource.loadReciters();
    if (mounted) {
      setState(() {
        _allReciters = reciters;
        _filteredReciters = reciters;
        _isLoading = false;
      });
    }
  }

  void _filterReciters(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredReciters = _allReciters;
      } else {
        final lowerQuery = query.toLowerCase();
        _filteredReciters = _allReciters.where((r) {
          return r.name.toLowerCase().contains(lowerQuery) ||
              r.nameAr.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    final bgColor = widget.isDark
        ? const Color(0xFF020617)
        : const Color(0xFFF8FAFC);
    final cardColor = widget.isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white;
    final textColor = widget.isDark ? Colors.white : const Color(0xFF0F172A);
    final subTextColor = widget.isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    final borderColor = widget.isDark ? Colors.white10 : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isArabic ? "اختر القارئ" : "Select Reciter",
          style: TextStyle(
            color: textColor,
            fontFamily: "IBM Plex Sans Arabic",
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF10B981)),
            )
          : Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: widget.isDark
                            ? const Color(0xFF10B981).withValues(alpha: 0.3)
                            : const Color(0xFF10B981).withValues(alpha: 0.5),
                      ),
                    ),
                    child: TextField(
                      style: TextStyle(
                        color: textColor,
                        fontFamily: "IBM Plex Sans Arabic",
                      ),
                      decoration: InputDecoration(
                        focusedBorder: InputBorder.none,
                        filled: false,
                        icon: const Icon(
                          Icons.search,
                          color: Color(0xFF10B981),
                        ),
                        border: InputBorder.none,
                        hintText: isArabic
                            ? "ابحث عن الشيخ..."
                            : "Search Sheikh...",
                        hintStyle: TextStyle(color: subTextColor),
                      ),
                      onChanged: _filterReciters,
                    ),
                  ),
                ),

                // Results count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Text(
                        isArabic
                            ? "${_filteredReciters.length} قارئ"
                            : "${_filteredReciters.length} Reciters",
                        style: TextStyle(
                          color: subTextColor,
                          fontSize: 12,
                          fontFamily: "IBM Plex Sans Arabic",
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Reciters Grid
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                    itemCount: _filteredReciters.length,
                    itemBuilder: (context, index) {
                      final reciter = _filteredReciters[index];
                      final displayName = reciter.getLocalizedName(
                        context.locale.languageCode,
                      );

                      // Check if this reciter has the current surah
                      final hasSurah = reciter.hasSurah(
                        widget.currentSurahNumber,
                      );

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RecitationSelectionPage(
                                reciter: reciter,
                                currentSurahNumber: widget.currentSurahNumber,
                                surahName: widget.surahName,
                                surahNameArabic: widget.surahNameArabic,
                                revelationPlace: widget.revelationPlace,
                                totalAyahs: widget.totalAyahs,
                                isDark: widget.isDark,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: hasSurah
                                  ? const Color(
                                      0xFF10B981,
                                    ).withValues(alpha: 0.3)
                                  : borderColor,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: hasSurah
                                      ? const Color(0xFF10B981)
                                      : subTextColor.withValues(alpha: 0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  reciter.getLocalizedLetter(
                                    context.locale.languageCode,
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "IBM Plex Sans Arabic",
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Text(
                                  displayName,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "IBM Plex Sans Arabic",
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${reciter.recitationsCount} ${isArabic ? 'قراءات' : 'recitations'}",
                                style: TextStyle(
                                  fontSize: 10,
                                  color: subTextColor,
                                  letterSpacing: 1.0,
                                  fontFamily: "IBM Plex Sans Arabic",
                                ),
                              ),
                              if (!hasSurah) ...[
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isArabic ? "غير متاح" : "N/A",
                                    style: const TextStyle(
                                      fontSize: 8,
                                      color: Colors.red,
                                      fontFamily: "IBM Plex Sans Arabic",
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
