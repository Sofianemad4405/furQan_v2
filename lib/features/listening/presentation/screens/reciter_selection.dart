import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/listening/data/datasources/reciters_data_source.dart';
import 'package:furqan/features/listening/domain/entities/reciter.dart';
import 'package:furqan/features/listening/domain/reciter_qiraat_filter.dart';
import 'package:furqan/features/listening/presentation/screens/recitation_selection.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    final textColor = widget.isDark ? Colors.white : const Color(0xFF0F172A);
    final subTextColor = widget.isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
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
            fontFamily: "IBM Plex Sans Arabic",
            fontSize: isLandscape ? 14 : 20,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF10B981)),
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
                              ? const Color(0xFF10B981).withValues(alpha: 0.3)
                              : const Color(0xFF10B981).withValues(alpha: 0.5),
                        ),
                      ),
                      child: TextField(
                        style: TextStyle(
                          color: textColor,
                          fontFamily: "IBM Plex Sans Arabic",
                          fontSize: isLandscape ? 12 : 14,
                        ),
                        decoration: InputDecoration(
                          focusedBorder: InputBorder.none,
                          filled: false,
                          icon: Icon(
                            Icons.search,
                            color: const Color(0xFF10B981),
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
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final filter = QiraatFilter.values[index];
                        final selected = _selectedFilter == filter;
                        return ChoiceChip(
                          label: Text(filter.label(isArabic)),
                          selected: selected,
                          selectedColor: const Color(0xFF059669),
                          labelStyle: TextStyle(
                            fontSize: 12,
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
                  const SizedBox(height: 8),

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
                            fontFamily: "IBM Plex Sans Arabic",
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
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF10B981) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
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
                  padding: const EdgeInsets.all(16),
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
                      const SizedBox(width: 16),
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
                                fontFamily: "IBM Plex Sans Arabic",
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              "${reciter.recitationsCount} ${isArabic ? 'قراءات' : 'recitations'}",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 10,
                                fontFamily: "IBM Plex Sans Arabic",
                              ),
                            ),
                            const SizedBox(height: 2),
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

  Widget _buildGridView({
    required bool isArabic,
    required Color textColor,
    required Color subTextColor,
    bool isLandscape = false,
    int crossAxisCount = 2,
    double aspectRatio = 0.65,
  }) {
    final spacing = isLandscape ? 6.0 : 12.0;
    final horizontalPadding = isLandscape ? 8.0 : 16.0;

    return GridView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: isLandscape ? 4 : 8,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: aspectRatio,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
      ),
      itemCount: _filteredReciters.length,
      itemBuilder: (context, index) {
        final reciter = _filteredReciters[index];
        return _buildGridCard(
          reciter: reciter,
          isArabic: isArabic,
          textColor: textColor,
          subTextColor: subTextColor,
          isLandscape: isLandscape,
        );
      },
    );
  }

  Widget _buildGridCard({
    required Reciter reciter,
    required bool isArabic,
    required Color textColor,
    required Color subTextColor,
    bool isLandscape = false,
  }) {
    final primaryName = isArabic ? reciter.nameAr : reciter.name;
    final secondaryName = isArabic ? reciter.name : reciter.nameAr;
    final hasSurah = reciter.hasSurah(widget.currentSurahNumber);

    // Generate gradient colors based on reciter name hash
    final gradientColors = _getGradientColors(reciter.id);

    return GestureDetector(
      onTap: () => _navigateToRecitation(reciter),
      child: Container(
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
            // Decorative wave pattern at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                child: CustomPaint(
                  size: const Size(double.infinity, 60),
                  painter: _WavePainter(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
            ),
            // Content - use LayoutBuilder for safe constraints
            LayoutBuilder(
              builder: (context, constraints) {
                return Padding(
                  padding: EdgeInsets.all(isLandscape ? 10 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Primary Name (Arabic when ar, English when en)
                      Text(
                        primaryName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isLandscape ? 13 : 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: "IBM Plex Sans Arabic",
                        ),
                        maxLines: isLandscape ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      // Secondary Name (English when ar, Arabic when en)
                      Text(
                        secondaryName,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: isLandscape ? 10 : 12,
                          fontFamily: "IBM Plex Sans Arabic",
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Use Flexible spacer instead of const Spacer to prevent overflow
                      Flexible(
                        flex: 2,
                        child: Center(
                          child: Container(
                            width: isLandscape ? 44 : 64,
                            height: isLandscape ? 44 : 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                            child: Icon(
                              Icons.headphones_rounded,
                              size: isLandscape ? 24 : 36,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ),
                      // Tags row with check icon aligned
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: [
                                _buildTag(
                                  isArabic ? "تلاوة" : "Recitation",
                                  Colors.white,
                                ),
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
                          ),
                          // Check icon aligned with tags
                          if (hasSurah)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.25),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          fontFamily: "IBM Plex Sans Arabic",
        ),
      ),
    );
  }

  List<Color> _getGradientColors(int id) {
    final gradients = [
      [const Color(0xFF667EEA), const Color(0xFF764BA2)],
      [const Color(0xFF11998E), const Color(0xFF38EF7D)],
      [const Color(0xFFFC466B), const Color(0xFF3F5EFB)],
      [const Color(0xFF834D9B), const Color(0xFFD04ED6)],
      [const Color(0xFF1A2980), const Color(0xFF26D0CE)],
      [const Color(0xFF4776E6), const Color(0xFF8E54E9)],
      [const Color(0xFFEB3349), const Color(0xFFF45C43)],
      [const Color(0xFF2C3E50), const Color(0xFF4CA1AF)],
      [const Color(0xFF8E2DE2), const Color(0xFF4A00E0)],
      [const Color(0xFF00B4DB), const Color(0xFF0083B0)],
    ];
    return gradients[id % gradients.length];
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
