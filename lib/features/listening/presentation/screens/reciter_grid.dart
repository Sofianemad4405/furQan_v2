part of 'reciter_selection.dart';

extension _ReciterGrid on _ReciterSelectionPageState {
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
                          fontFamily: FurqanType.arabicFamily,
                        ),
                        maxLines: isLandscape ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: FurqanSpace.xxs),
                      // Secondary Name (English when ar, Arabic when en)
                      Text(
                        secondaryName,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: isLandscape ? 10 : 12,
                          fontFamily: FurqanType.arabicFamily,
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
                              padding: const EdgeInsets.all(FurqanSpace.xs),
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
        borderRadius: BorderRadius.circular(FurqanRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          fontFamily: FurqanType.arabicFamily,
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
}
