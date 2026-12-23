import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:gap/gap.dart';
import '../cubit/tafsir_cubit.dart';
import '../cubit/tafsir_state.dart';
import 'tafsir_surah_selection_page.dart';

class TafsirMainPage extends StatefulWidget {
  const TafsirMainPage({super.key});

  @override
  State<TafsirMainPage> createState() => _TafsirMainPageState();
}

class _TafsirMainPageState extends State<TafsirMainPage> {
  @override
  void initState() {
    super.initState();
    context.read<TafsirCubit>().loadCollections();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: const AppBackButton(color: Colors.white),
        title: Text(
          'tafsir_title'.tr(),
          style: TextStyle(
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    FurqanColors.night,
                    FurqanColors.nightRaised,
                    FurqanColors.night,
                  ]
                : [
                    const Color(0xFFF8FAFC),
                    FurqanColors.hairline,
                    const Color(0xFFF1F5F9),
                  ],
          ),
        ),
        child: Stack(
          children: [
            const AnimatedBackground(),
            SafeArea(
              child: BlocConsumer<TafsirCubit, TafsirState>(
                listener: (context, state) {
                  if (state is TafsirSurahsLoaded) {
                    // Navigate to surah selection page
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TafsirSurahSelectionPage(
                          collection: state.selectedCollection,
                          groupedSurahs: state.groupedSurahs,
                        ),
                      ),
                    ).then((_) {
                      // When returning, go back to collections view
                      if (context.mounted) {
                        context.read<TafsirCubit>().backToCollections();
                      }
                    });
                  }
                },
                builder: (context, state) {
                  if (state is TafsirLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: FurqanColors.emerald,
                      ),
                    );
                  } else if (state is TafsirError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 64,
                            color: isDark ? Colors.white24 : Colors.black12,
                          ),
                          const Gap(FurqanSpace.lg),
                          Text(
                            state.message,
                            style: TextStyle(
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return isLandscape
                      ? _buildLandscapeLayout(context, isDark, isArabic, state)
                      : _buildPortraitLayout(context, isDark, isArabic, state);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortraitLayout(
    BuildContext context,
    bool isDark,
    bool isArabic,
    TafsirState state,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(FurqanSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Gap(40),
          _buildHeroSection(context, isDark, isArabic),
          const Gap(40),
          _buildSourceCard(context, isDark, isArabic),
          const Gap(FurqanSpace.xxl),
          _buildCTAButton(context, isDark, isArabic, state),
          const Gap(40),
          _buildFeaturesList(context, isDark, isArabic),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(
    BuildContext context,
    bool isDark,
    bool isArabic,
    TafsirState state,
  ) {
    return Row(
      children: [
        // Left side - Hero content
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(FurqanSpace.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroSection(context, isDark, isArabic, landscape: true),
                const Gap(FurqanSpace.xl),
                _buildCTAButton(context, isDark, isArabic, state),
              ],
            ),
          ),
        ),
        // Right side - Source & Features
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(FurqanSpace.xxl),
            child: Column(
              children: [
                _buildSourceCard(context, isDark, isArabic),
                const Gap(FurqanSpace.xl),
                _buildFeaturesList(context, isDark, isArabic),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroSection(
    BuildContext context,
    bool isDark,
    bool isArabic, {
    bool landscape = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Decorative icon
        Container(
          padding: const EdgeInsets.all(FurqanSpace.lg),
          decoration: BoxDecoration(
            color: FurqanColors.emerald.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.auto_stories_rounded,
            size: 40,
            color: FurqanColors.emerald,
          ),
        ),
        const Gap(FurqanSpace.xl),
        // Title
        Text(
          'tafsir_landing_title'.tr(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: landscape ? 28 : 30,
            fontWeight: FontWeight.bold,
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
            color: isDark ? Colors.white : FurqanColors.night,
            height: 1.2,
          ),
        ),
        const Gap(FurqanSpace.lg),
        // Subtitle
        Text(
          'tafsir_landing_subtitle'.tr(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: landscape ? 14 : 16,
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
            color: isDark ? Colors.white60 : Colors.black54,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildSourceCard(BuildContext context, bool isDark, bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            FurqanColors.emerald.withValues(alpha: 0.1),
            FurqanColors.emeraldBright.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: FurqanColors.emerald.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(FurqanSpace.md),
            decoration: BoxDecoration(
              color: FurqanColors.emerald.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(FurqanRadius.md),
            ),
            child: const Icon(
              Icons.library_books_rounded,
              size: 28,
              color: FurqanColors.emerald,
            ),
          ),
          const Gap(FurqanSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'tafsir_source'.tr(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? FurqanType.arabicFamily : null,
                    color: isDark ? Colors.white : FurqanColors.night,
                  ),
                ),
                const Gap(FurqanSpace.xs),
                Text(
                  'tafsir_source_desc'.tr(),
                  style: TextStyle(
                    fontSize: FurqanType.label,
                    fontFamily: isArabic ? FurqanType.arabicFamily : null,
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCTAButton(
    BuildContext context,
    bool isDark,
    bool isArabic,
    TafsirState state,
  ) {
    final bool isReady =
        state is TafsirCollectionsLoaded || state is TafsirSurahsLoaded;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isReady
            ? () {
                // Navigate to surah selection page
                if (state is TafsirCollectionsLoaded &&
                    state.collections.isNotEmpty) {
                  context.read<TafsirCubit>().selectCollection(
                    state.collections.first,
                  );
                }
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: FurqanColors.emerald,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FurqanRadius.lg),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.play_circle_outline_rounded, size: 24),
            const Gap(FurqanSpace.md),
            Text(
              'tafsir_start_listening'.tr(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? FurqanType.arabicFamily : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesList(BuildContext context, bool isDark, bool isArabic) {
    final features = [
      {
        'icon': Icons.headphones_outlined,
        'title': 'Audio Commentary',
        'title_ar': 'شرح صوتي',
      },
      {
        'icon': Icons.collections_bookmark_rounded,
        'title': '114 Surahs Available',
        'title_ar': '١١٤ سورة متاحة',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: features.map((feature) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(FurqanRadius.md),
                ),
                child: Icon(
                  feature['icon'] as IconData,
                  size: 20,
                  color: FurqanColors.emeraldBright,
                ),
              ),
              const Gap(FurqanSpace.lg),
              Expanded(
                child: Text(
                  isArabic
                      ? feature['title_ar'] as String
                      : feature['title'] as String,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: isArabic ? FurqanType.arabicFamily : null,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ),
              Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: FurqanColors.emeraldBright.withValues(alpha: 0.7),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
