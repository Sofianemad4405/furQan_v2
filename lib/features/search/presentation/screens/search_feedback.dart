part of 'search_screen.dart';

extension _SearchFeedback on _SearchScreenState {
  Widget _buildEmptyState(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: responsive.sp(48)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (FurqanColors.emeraldBright).withValues(alpha: 0.1),
              ),
              child: const Icon(
                Icons.search_rounded,
                size: 60,
                color: FurqanColors.emeraldBright,
              ),
            ),
            const SizedBox(height: FurqanSpace.xl),
            Text(
              'search_empty_title'.tr(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? FurqanType.arabicFamily : null,
                color: isDark ? Colors.white : FurqanColors.night,
              ),
            ),
            const SizedBox(height: FurqanSpace.md),
            Text(
              'search_empty_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                fontFamily: isArabic ? FurqanType.arabicFamily : null,
                color: isDark ? Colors.white60 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState(
    bool isDark,
    bool isArabic,
    String keyword,
    Responsive responsive,
    bool isLandscape,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 72, color: Colors.orange),
          const SizedBox(height: FurqanSpace.xl),
          Text(
            'search_no_results_title'.tr(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? FurqanType.arabicFamily : null,
              color: isDark ? Colors.white : FurqanColors.night,
            ),
          ),
          const SizedBox(height: FurqanSpace.md),
          Text(
            'search_no_results_subtitle'.tr(namedArgs: {'keyword': keyword}),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontFamily: isArabic ? FurqanType.arabicFamily : null,
              color: isDark ? Colors.white60 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotSupportedState(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.translate_rounded,
            size: 72,
            color: isDark ? Colors.orange.shade300 : Colors.orange,
          ),
          const SizedBox(height: FurqanSpace.xl),
          Text(
            'search_arabic_only_title'.tr(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? FurqanType.arabicFamily : null,
              color: isDark ? Colors.white : FurqanColors.night,
            ),
          ),
          const SizedBox(height: FurqanSpace.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'search_arabic_only_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                fontFamily: isArabic ? FurqanType.arabicFamily : null,
                color: isDark ? Colors.white60 : Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    bool isDark,
    bool isArabic,
    String message,
    bool isNetworkError,
    Responsive responsive,
    bool isLandscape,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isNetworkError
                ? Icons.wifi_off_rounded
                : Icons.error_outline_rounded,
            size: 72,
            color: Colors.red,
          ),
          const SizedBox(height: FurqanSpace.xl),
          Text(
            message.tr(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? FurqanType.arabicFamily : null,
              color: isDark ? Colors.white : FurqanColors.night,
            ),
          ),
          const SizedBox(height: FurqanSpace.xl),
          ElevatedButton(
            onPressed: () {
              final query = _searchController.text.trim();
              if (query.isNotEmpty) {
                context.read<SearchCubit>().search(
                  query,
                  exactSearch: _exactSearch,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: FurqanColors.emeraldBright,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(FurqanRadius.xl),
              ),
            ),
            child: Text('common_retry'.tr()),
          ),
        ],
      ),
    );
  }
}
