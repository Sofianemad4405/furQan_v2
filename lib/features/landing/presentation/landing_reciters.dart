part of 'landing.dart';

extension _LandingReciters on _LandingPageState {
  Widget _buildReciterStep() {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final isArabic = _selectedLang == 'ar';
    final textColor = _isDark ? Colors.white : Colors.black;
    final subTextColor = _isDark
        ? FurqanColors.mist
        : FurqanColors.inkSubtle;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(isLandscape ? 12.0 : 24.0),
          child: Column(
            children: [
              if (!isLandscape) ...[
                Text(
                  "landing_default_reciter".tr(),
                  style: TextStyle(
                    fontFamily: FurqanType.arabicFamily,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: FurqanSpace.lg),
              ],
              TextField(
                onChanged: _filterReciters,
                style: TextStyle(color: _isDark ? Colors.white : Colors.black),
                decoration: InputDecoration(
                  hintText: "landing_search_reciter".tr(),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: FurqanColors.emeraldBright,
                  ),
                  filled: true,
                  fillColor: _isDark ? Colors.white10 : Colors.grey.shade100,
                  contentPadding: isLandscape
                      ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(FurqanRadius.lg),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: isLandscape ? 8 : 12),
              // View toggle and count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isArabic
                        ? "${_filteredReciters.length} قارئ"
                        : "${_filteredReciters.length} Reciters",
                    style: TextStyle(
                      color: subTextColor,
                      fontSize: FurqanType.caption,
                      fontFamily: FurqanType.arabicFamily,
                    ),
                  ),
                  // View toggle buttons
                  Container(
                    padding: const EdgeInsets.all(FurqanSpace.xs),
                    decoration: BoxDecoration(
                      color: _isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(FurqanRadius.md),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildViewToggleButton(
                          icon: Icons.view_list_rounded,
                          isSelected: !_isGridView,
                          onTap: () => _updateState(() => _isGridView = false),
                          textColor: textColor,
                        ),
                        const SizedBox(width: FurqanSpace.xs),
                        _buildViewToggleButton(
                          icon: Icons.grid_view_rounded,
                          isSelected: _isGridView,
                          onTap: () => _updateState(() => _isGridView = true),
                          textColor: textColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _isGridView
              ? _buildReciterGridView(
                  isArabic: isArabic,
                  textColor: textColor,
                  subTextColor: subTextColor,
                )
              : _buildReciterListView(
                  isArabic: isArabic,
                  textColor: textColor,
                  subTextColor: subTextColor,
                ),
        ),
      ],
    ).animate().fadeIn();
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
          color: isSelected ? _emerald500 : Colors.transparent,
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

  Widget _buildReciterListView({
    required bool isArabic,
    required Color textColor,
    required Color subTextColor,
  }) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: _filteredReciters.length,
      itemBuilder: (context, index) {
        final r = _filteredReciters[index];
        final isSelected = _selectedReciterId == r.id;
        final gradientColors = _getGradientColors(r.id);

        return GestureDetector(
          onTap: () => _updateState(() => _selectedReciterId = r.id),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: 90,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              border: isSelected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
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
                // Wave pattern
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
                        size: const Size(100, 90),
                        painter: ReciterWave(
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
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                        child: Icon(
                          Icons.headphones_rounded,
                          size: 24,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(width: FurqanSpace.lg),
                      Expanded(
                        child: Text(
                          isArabic ? r.nameAr : r.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: FurqanType.arabicFamily,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSelected)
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

  Widget _buildReciterGridView({
    required bool isArabic,
    required Color textColor,
    required Color subTextColor,
  }) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _filteredReciters.length,
      itemBuilder: (context, index) {
        final r = _filteredReciters[index];
        final isSelected = _selectedReciterId == r.id;
        final gradientColors = _getGradientColors(r.id);

        return GestureDetector(
          onTap: () => _updateState(() => _selectedReciterId = r.id),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              border: isSelected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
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
                // Wave pattern at bottom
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
                      painter: ReciterWave(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(FurqanSpace.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Selection indicator
                      if (isSelected)
                        Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            padding: const EdgeInsets.all(FurqanSpace.xs),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      const Spacer(),
                      // Headphone icon
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                        child: Icon(
                          Icons.headphones_rounded,
                          size: 24,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: FurqanSpace.md),
                      // Name
                      Text(
                        isArabic ? r.nameAr : r.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: FurqanType.arabicFamily,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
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
}
