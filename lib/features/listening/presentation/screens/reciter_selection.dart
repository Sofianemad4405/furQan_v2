import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/listening/domain/reciter_catalog.dart';
import 'package:furqan/features/listening/domain/entities/reciter.dart';
import 'package:furqan/features/listening/domain/reciter_qiraat_filter.dart';
import 'package:furqan/features/listening/presentation/screens/recitation_selection.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'reciter_grid.dart';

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
  late final _dataSource = context.read<ReciterCatalog>();
  List<Reciter> _allReciters = [];
  List<Reciter> _filteredReciters = [];
  bool _isLoading = true;
  bool _isGridView = false; // Toggle between list and grid view
  String _searchQuery = '';
  QiraatFilter _selectedFilter = QiraatFilter.all;

  static const String _gridViewPrefKey = 'reciter_selection_grid_view';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _loadReciters();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _isGridView = prefs.getBool(_gridViewPrefKey) ?? false;
      });
    }
  }

  Future<void> _saveGridViewPreference(bool isGridView) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_gridViewPrefKey, isGridView);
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
    _searchQuery = query;
    _applyFilters();
  }

  void _selectQiraatFilter(QiraatFilter filter) {
    _selectedFilter = filter;
    _applyFilters();
  }

  void _applyFilters() {
    setState(() {
      _filteredReciters = ReciterQiraatFilter.apply(
        reciters: _allReciters,
        query: _searchQuery,
        filter: _selectedFilter,
      );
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
    final textColor = widget.isDark ? Colors.white : FurqanColors.night;
    final subTextColor = widget.isDark
        ? FurqanColors.mist
        : FurqanColors.inkSubtle;
    final borderColor = widget.isDark ? Colors.white10 : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Animated background
          const Positioned.fill(child: AnimatedBackground()),
          // Main content
          _buildMainContent(
            isArabic: isArabic,
            bgColor: bgColor,
            cardColor: cardColor,
            textColor: textColor,
            subTextColor: subTextColor,
            borderColor: borderColor,
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent({
    required bool isArabic,
    required Color bgColor,
    required Color cardColor,
    required Color textColor,
    required Color subTextColor,
    required Color borderColor,
  }) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final searchPadding = isLandscape ? 8.0 : 16.0;
    final gridCrossAxisCount = isLandscape ? 3 : 2;
    final gridAspectRatio = isLandscape ? 1.0 : 0.65;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: isLandscape ? 40 : kToolbarHeight,
        leading: AppBackButton(
          onPressed: () => Navigator.pop(context),
          color: textColor,
          size: isLandscape ? 18 : 20,
        ),
        title: Text(
          isArabic ? "اختر القارئ" : "Select Reciter",
          style: TextStyle(
            color: textColor,
            fontFamily: FurqanType.arabicFamily,
            fontSize: isLandscape ? 14 : 20,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: FurqanColors.emeraldBright),
            )
          : SafeArea(
              child: Column(
                children: [
                  // Search Bar
                  Padding(
                    padding: EdgeInsets.all(searchPadding),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isLandscape ? 8 : 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(
                          isLandscape ? 10 : 16,
                        ),
                        border: Border.all(
                          color: widget.isDark
                              ? FurqanColors.emeraldBright.withValues(alpha: 0.3)
                              : FurqanColors.emeraldBright.withValues(alpha: 0.5),
                        ),
                      ),
                      child: TextField(
                        style: TextStyle(
                          color: textColor,
                          fontFamily: FurqanType.arabicFamily,
                          fontSize: isLandscape ? 12 : 14,
                        ),
                        decoration: InputDecoration(
                          focusedBorder: InputBorder.none,
                          filled: false,
                          icon: Icon(
                            Icons.search,
                            color: FurqanColors.emeraldBright,
                            size: isLandscape ? 18 : 24,
                          ),
                          border: InputBorder.none,
                          hintText: isArabic
                              ? "ابحث عن الشيخ..."
                              : "Search Sheikh...",
                          hintStyle: TextStyle(
                            color: subTextColor,
                            fontSize: isLandscape ? 11 : 14,
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            vertical: isLandscape ? 8 : 12,
                          ),
                        ),
                        onChanged: _filterReciters,
                      ),
                    ),
                  ),

                  // Qira'at / recitation style filter chips
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: searchPadding),
                      scrollDirection: Axis.horizontal,
                      itemCount: QiraatFilter.values.length,
                      separatorBuilder: (_, __) => const SizedBox(width: FurqanSpace.sm),
                      itemBuilder: (context, index) {
                        final filter = QiraatFilter.values[index];
                        final selected = _selectedFilter == filter;
                        return ChoiceChip(
                          label: Text(filter.label(isArabic)),
                          selected: selected,
                          selectedColor: FurqanColors.emerald,
                          labelStyle: TextStyle(
                            fontSize: FurqanType.caption,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected ? Colors.white : subTextColor,
                          ),
                          onSelected: (_) => _selectQiraatFilter(filter),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.sm),

                  // Results count and view toggle
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: searchPadding),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isArabic
                              ? "${_filteredReciters.length} قارئ"
                              : "${_filteredReciters.length} Reciters",
                          style: TextStyle(
                            color: subTextColor,
                            fontSize: isLandscape ? 10 : 12,
                            fontFamily: FurqanType.arabicFamily,
                          ),
                        ),
                        // View toggle buttons
                        Container(
                          padding: EdgeInsets.all(isLandscape ? 2 : 4),
                          decoration: BoxDecoration(
                            color: widget.isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(
                              isLandscape ? 8 : 12,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildViewToggleButton(
                                icon: Icons.view_list_rounded,
                                isSelected: !_isGridView,
                                onTap: () {
                                  setState(() => _isGridView = false);
                                  _saveGridViewPreference(false);
                                },
                                textColor: textColor,
                              ),
                              SizedBox(width: isLandscape ? 2 : 4),
                              _buildViewToggleButton(
                                icon: Icons.grid_view_rounded,
                                isSelected: _isGridView,
                                onTap: () {
                                  setState(() => _isGridView = true);
                                  _saveGridViewPreference(true);
                                },
                                textColor: textColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: isLandscape ? 4 : 8),

                  // Reciters Grid or List
                  Expanded(
                    child: _isGridView
                        ? _buildGridView(
                            isArabic: isArabic,
                            textColor: textColor,
                            subTextColor: subTextColor,
                            isLandscape: isLandscape,
                            crossAxisCount: gridCrossAxisCount,
                            aspectRatio: gridAspectRatio,
                          )
                        : _buildListView(
                            isArabic: isArabic,
                            cardColor: cardColor,
                            textColor: textColor,
                            subTextColor: subTextColor,
                            borderColor: borderColor,
                            isLandscape: isLandscape,
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildViewToggleButton({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color textColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(FurqanSpace.sm),
        decoration: BoxDecoration(
          color: isSelected ? FurqanColors.emeraldBright : Colors.transparent,
          borderRadius: BorderRadius.circular(FurqanRadius.sm),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isSelected ? Colors.white : textColor.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  Widget _buildListView({
    required bool isArabic,
    required Color cardColor,
    required Color textColor,
    required Color subTextColor,
    required Color borderColor,
    bool isLandscape = false,
  }) {
    final horizontalPadding = isLandscape ? 8.0 : 16.0;
    final verticalPadding = isLandscape ? 4.0 : 8.0;

    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      itemCount: _filteredReciters.length,
      itemBuilder: (context, index) {
        final reciter = _filteredReciters[index];
        final displayName = reciter.getLocalizedName(
          context.locale.languageCode,
        );
        final hasSurah = reciter.hasSurah(widget.currentSurahNumber);
        final gradientColors = _getGradientColors(reciter.id);

        return GestureDetector(
          onTap: () => _navigateToRecitation(reciter),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              boxShadow: [
                BoxShadow(
                  color: gradientColors[0].withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Wave pattern at right side
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    child: SizedBox(
                      width: 100,
                      child: CustomPaint(
                        size: const Size(100, 100),
                        painter: _WavePainter(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                  ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(FurqanSpace.lg),
                  child: Row(
                    children: [
                      // Headphone icon avatar
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                        child: Icon(
                          Icons.headphones_rounded,
                          size: 28,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(width: FurqanSpace.lg),
                      // Name and recitation count
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              displayName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: FurqanType.arabicFamily,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              "${reciter.recitationsCount} ${isArabic ? 'قراءات' : 'recitations'}",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 10,
                                fontFamily: FurqanType.arabicFamily,
                              ),
                            ),
                            const SizedBox(height: FurqanSpace.xxs),
                            // Tags row
                            Row(
                              children: [
                                _buildTag(
                                  isArabic ? "تلاوة" : "Recitation",
                                  Colors.white,
                                ),
                                const SizedBox(width: 6),
                                if (hasSurah)
                                  _buildTag(
                                    isArabic ? "متاح" : "Available",
                                    Colors.white,
                                  )
                                else
                                  _buildTag(
                                    isArabic ? "غير متاح" : "N/A",
                                    Colors.red,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Check icon for available surahs
                      if (hasSurah)
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToRecitation(Reciter reciter) {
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
  }
}

// Custom painter for wave decoration
class _WavePainter extends CustomPainter {
  final Color color;

  _WavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height * 0.6);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.4,
      size.width * 0.5,
      size.height * 0.6,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.8,
      size.width,
      size.height * 0.5,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);

    // Second wave
    final path2 = Path();
    path2.moveTo(0, size.height * 0.8);
    path2.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.6,
      size.width * 0.6,
      size.height * 0.8,
    );
    path2.quadraticBezierTo(
      size.width * 0.85,
      size.height,
      size.width,
      size.height * 0.7,
    );
    path2.lineTo(size.width, size.height);
    path2.lineTo(0, size.height);
    path2.close();

    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
