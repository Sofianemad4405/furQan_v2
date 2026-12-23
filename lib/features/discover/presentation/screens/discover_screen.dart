import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/discover/domain/entities/topic_entity.dart';
import 'package:furqan/features/discover/presentation/cubit/discover_cubit.dart';
import 'package:furqan/features/discover/presentation/cubit/discover_state.dart';
import 'package:furqan/features/discover/presentation/screens/topic_details_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final fontFamily = isArabic ? FurqanType.arabicFamily : null;

    return BlocProvider(
      create: (context) => context.read<DiscoverCubit Function()>()()..loadTopics(),
      child: Stack(
        children: [
          const AnimatedBackground(),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: const AppBackButton(),
              title: Text(
                'discover_topics_title'.tr(),
                style: TextStyle(
                  color: isDark ? Colors.white : FurqanColors.night,
                  fontSize: responsive.isLandscape
                      ? 18
                      : responsive.fontSize(20),
                  fontWeight: FontWeight.bold,
                  fontFamily: fontFamily,
                ),
              ),
              centerTitle: true,
            ),
            body: responsive.isLandscape
                ? Row(
                    children: [
                      // Left Side: Search & Filter
                      Expanded(
                        flex: 1,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(FurqanSpace.lg),
                          child: Column(
                            children: [
                              _buildSearchBar(isDark, responsive, fontFamily),
                              SizedBox(height: responsive.sp(16)),
                              _buildCategoryFilter(
                                isDark,
                                responsive,
                                fontFamily,
                                _selectedCategory,
                                isVirtual:
                                    true, // Use vertical list for categories in landscape left pane
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Right Side: Topics Grid
                      Expanded(
                        flex: 2,
                        child: _buildTopicsGrid(isDark, responsive, fontFamily),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      // Search Bar
                      _buildSearchBar(isDark, responsive, fontFamily),

                      // Category Filter
                      _buildCategoryFilter(
                        isDark,
                        responsive,
                        fontFamily,
                        _selectedCategory,
                      ),

                      SizedBox(height: responsive.sp(8)),

                      // Topics Grid
                      Expanded(
                        child: _buildTopicsGrid(isDark, responsive, fontFamily),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicsGrid(
    bool isDark,
    Responsive responsive,
    String? fontFamily,
  ) {
    return BlocBuilder<DiscoverCubit, DiscoverState>(
      builder: (context, state) {
        if (state is DiscoverLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is DiscoverTopicsLoaded) {
          final filteredTopics = _filterTopics(state.topics);

          if (filteredTopics.isEmpty) {
            return Center(
              child: Text(
                'search_no_results_title'.tr(),
                style: TextStyle(
                  color: isDark ? Colors.white60 : Colors.grey,
                  fontSize: responsive.fontSize(16),
                  fontFamily: fontFamily,
                ),
              ),
            );
          }

          return GridView.builder(
            padding: EdgeInsets.all(responsive.sp(16)),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: responsive.isLandscape ? 3 : 2,
              childAspectRatio: 0.85,
              crossAxisSpacing: responsive.sp(12),
              mainAxisSpacing: responsive.sp(12),
            ),
            itemCount: filteredTopics.length,
            itemBuilder: (context, index) {
              return _TopicGridCard(
                topic: filteredTopics[index],
                isDark: isDark,
                responsive: responsive,
                isArabic: context.locale.languageCode == 'ar',
              );
            },
          );
        } else if (state is DiscoverError) {
          return Center(child: Text(state.message));
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildSearchBar(
    bool isDark,
    Responsive responsive,
    String? fontFamily,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(16),
        vertical: responsive.sp(8),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? FurqanColors.nightRaised.withValues(alpha: 0.8)
              : Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(responsive.radius(12)),
          border: Border.all(
            color: isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black12 : Colors.grey.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (value) =>
              setState(() => _searchQuery = value.toLowerCase()),
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontFamily: fontFamily,
          ),
          decoration: InputDecoration(
            hintText: 'discover_topics_search'.tr(),
            hintStyle: TextStyle(
              color: isDark ? Colors.white38 : Colors.grey,
              fontFamily: fontFamily,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: FurqanColors.emeraldBright,
            ),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.sp(16),
              vertical: responsive.sp(14),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilter(
    bool isDark,
    Responsive responsive,
    String? fontFamily,
    String selectedCategory, {
    bool isVirtual = false,
  }) {
    final categories = ['All', 'Thematic', 'Ontology', 'General'];

    // For landscape left pane, use a wrapped layout for better fit
    if (isVirtual) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: categories.map((category) {
          final isSelected = selectedCategory == category;
          return _buildChip(
            category,
            isSelected,
            isDark,
            responsive,
            fontFamily,
          );
        }).toList(),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: responsive.sp(16)),
      child: Row(
        children: categories.map((category) {
          final isSelected = selectedCategory == category;
          return Padding(
            padding: EdgeInsets.only(right: responsive.sp(8)),
            child: _buildChip(
              category,
              isSelected,
              isDark,
              responsive,
              fontFamily,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChip(
    String category,
    bool isSelected,
    bool isDark,
    Responsive responsive,
    String? fontFamily,
  ) {
    final localizedLabel = 'category_${category.toLowerCase()}'.tr();

    return ChoiceChip(
      label: Text(localizedLabel),
      selected: isSelected,
      onSelected: (selected) => setState(() => _selectedCategory = category),
      selectedColor: FurqanColors.emeraldBright,
      backgroundColor: isDark
          ? FurqanColors.nightRaised.withValues(alpha: 0.8)
          : Colors.white.withValues(alpha: 0.9),
      labelStyle: TextStyle(
        color: isSelected
            ? Colors.white
            : (isDark ? Colors.white70 : Colors.black54),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        fontFamily: fontFamily,
      ),
      side: BorderSide(
        color: isSelected
            ? Colors.transparent
            : (isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.2)),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  List<TopicEntity> _filterTopics(List<TopicEntity> topics) {
    final filtered = topics.where((topic) {
      if (_selectedCategory != 'All') {
        if (_selectedCategory == 'General' &&
            (topic.isThematic || topic.isOntology)) {
          return false;
        }
        if (_selectedCategory == 'Thematic' && !topic.isThematic) return false;
        if (_selectedCategory == 'Ontology' && !topic.isOntology) return false;
      }
      if (_searchQuery.isNotEmpty) {
        final name = topic.name.toLowerCase();
        final arabicName = topic.arabicName?.toLowerCase() ?? '';
        return name.contains(_searchQuery) || arabicName.contains(_searchQuery);
      }
      return true;
    }).toList();

    final arabicRegex = RegExp(r'[\u0600-\u06FF]');

    // Sort: Topics with Arabic titles AND non-zero verses first
    filtered.sort((a, b) {
      final hasArabicA =
          a.arabicName != null &&
          a.arabicName!.trim().isNotEmpty &&
          arabicRegex.hasMatch(a.arabicName!);
      final priorityA = hasArabicA && a.ayahCount > 0;

      final hasArabicB =
          b.arabicName != null &&
          b.arabicName!.trim().isNotEmpty &&
          arabicRegex.hasMatch(b.arabicName!);
      final priorityB = hasArabicB && b.ayahCount > 0;

      if (priorityA && !priorityB) return -1;
      if (!priorityA && priorityB) return 1;
      return 0;
    });

    return filtered;
  }
}

class _TopicGridCard extends StatelessWidget {
  final TopicEntity topic;
  final bool isDark;
  final Responsive responsive;
  final bool isArabic;

  const _TopicGridCard({
    required this.topic,
    required this.isDark,
    required this.responsive,
    required this.isArabic,
  });

  List<Color> _getGradientColors(int id) {
    // Generate a consistent pseudo-random index based on ID
    final index = id % 5;

    // Premium palettes
    if (isDark) {
      switch (index) {
        case 0: // Emerald
          return [FurqanColors.emerald, FurqanColors.emeraldInk];
        case 1: // Blue
          return [const Color(0xFF2563EB), const Color(0xFF1D4ED8)];
        case 2: // Purple
          return [const Color(0xFF7C3AED), const Color(0xFF6D28D9)];
        case 3: // Rose
          return [const Color(0xFFE11D48), const Color(0xFFBE123C)];
        case 4: // Amber
          return [const Color(0xFFD97706), const Color(0xFFB45309)];
        default:
          return [FurqanColors.nightRaised, FurqanColors.night];
      }
    } else {
      switch (index) {
        case 0: // Emerald
          return [FurqanColors.emeraldBright, FurqanColors.emerald];
        case 1: // Blue
          return [const Color(0xFF3B82F6), const Color(0xFF2563EB)];
        case 2: // Purple
          return [const Color(0xFF8B5CF6), const Color(0xFF7C3AED)];
        case 3: // Rose
          return [const Color(0xFFF43F5E), const Color(0xFFE11D48)];
        case 4: // Amber
          return [const Color(0xFFF59E0B), const Color(0xFFD97706)];
        default:
          return [Colors.white, const Color(0xFFF8FAFC)];
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fontFamily = isArabic ? FurqanType.arabicFamily : null;
    final topicName =
        (isArabic && topic.arabicName != null && topic.arabicName!.isNotEmpty)
        ? topic.arabicName!
        : topic.name;

    final gradientColors = _getGradientColors(topic.id);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TopicDetailsScreen(topic: topic),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(responsive.radius(20)),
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
            // Big Opacity Icon
            Positioned(
              right: isArabic ? null : -20,
              left: isArabic ? -20 : null,
              bottom: -20,
              child: Transform.rotate(
                angle: isArabic ? 0.2 : -0.2,
                child: Icon(
                  Icons.topic_rounded,
                  size: responsive.sp(100),
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
            ),

            // Content
            Padding(
              padding: EdgeInsets.all(responsive.sp(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Header: Count Badge
                  Align(
                    alignment: isArabic
                        ? Alignment.topLeft
                        : Alignment.topRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(FurqanRadius.md),
                      ),
                      child: Text(
                        '${topic.ayahCount} ${isArabic ? 'آية' : 'Ayahs'}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: fontFamily,
                        ),
                      ),
                    ),
                  ),

                  // Middle section: Topic Name + Category
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Topic Name
                        Text(
                          topicName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                            color: Colors.white,
                            fontFamily: fontFamily,
                            shadows: [
                              Shadow(
                                offset: const Offset(0, 2),
                                blurRadius: 4,
                                color: Colors.black.withValues(alpha: 0.2),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: FurqanSpace.xs),

                        // Category Name
                        Text(
                          'category_${topic.category.toLowerCase()}'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: FurqanType.minimum,
                            color: Colors.white.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                            fontFamily: fontFamily,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom: "Show in Quran" Action
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          'mushaf_show_in_quran'.tr(),
                          style: TextStyle(
                            fontSize: FurqanType.minimum,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontFamily: fontFamily,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: FurqanSpace.xs),
                      Icon(
                        isArabic
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
