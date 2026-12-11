import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/discover/domain/entities/topic_entity.dart';
import 'package:furqan/features/discover/presentation/cubit/discover_cubit.dart';
import 'package:furqan/features/discover/presentation/cubit/discover_state.dart';
import 'package:furqan/features/discover/presentation/screens/topic_details_screen.dart';

class TopicsBrowsingScreen extends StatefulWidget {
  const TopicsBrowsingScreen({super.key});

  @override
  State<TopicsBrowsingScreen> createState() => _TopicsBrowsingScreenState();
}

class _TopicsBrowsingScreenState extends State<TopicsBrowsingScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider(
      create: (context) => sl<DiscoverCubit>()..loadTopics(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'discover_topics_title'.tr(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          leading: const AppBackButton(),
        ),
        body: Column(
          children: [
            // Search Bar
            Padding(
              padding: EdgeInsets.all(responsive.sp(16)),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  context.read<DiscoverCubit>().searchTopics(value);
                },
                decoration: InputDecoration(
                  hintText: 'discover_topics_search'.tr(),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF10B981),
                  ),
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(responsive.radius(16)),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            // Category Filter
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: responsive.sp(16)),
              child: Row(
                children: ['All', 'Thematic', 'Ontology', 'General'].map((
                  category,
                ) {
                  final isSelected = _selectedCategory == category;
                  return Padding(
                    padding: EdgeInsets.only(right: responsive.sp(8)),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                      selectedColor: const Color(
                        0xFF10B981,
                      ).withValues(alpha: 0.2),
                      checkmarkColor: const Color(0xFF10B981),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? const Color(0xFF10B981)
                            : (isDark ? Colors.white70 : Colors.black54),
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: responsive.sp(8)),
            // Topics List
            Expanded(
              child: BlocBuilder<DiscoverCubit, DiscoverState>(
                builder: (context, state) {
                  if (state is DiscoverLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF10B981),
                      ),
                    );
                  } else if (state is DiscoverTopicsLoaded) {
                    final filteredTopics = state.topics.where((topic) {
                      if (_selectedCategory == 'All') return true;
                      if (_selectedCategory == 'General') {
                        return !topic.isThematic && !topic.isOntology;
                      }
                      if (_selectedCategory == 'Thematic') {
                        return topic.isThematic;
                      }
                      if (_selectedCategory == 'Ontology') {
                        return topic.isOntology;
                      }
                      return true;
                    }).toList();

                    if (filteredTopics.isEmpty) {
                      return Center(
                        child: Text('search_no_results_title'.tr()),
                      );
                    }

                    return ListView.builder(
                      padding: EdgeInsets.all(responsive.sp(16)),
                      itemCount: filteredTopics.length,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        final topic = filteredTopics[index];
                        return _TopicCard(
                          topic: topic,
                          isDark: isDark,
                          responsive: responsive,
                        );
                      },
                    );
                  } else if (state is DiscoverError) {
                    return Center(child: Text(state.message));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final TopicEntity topic;
  final bool isDark;
  final Responsive responsive;

  const _TopicCard({
    required this.topic,
    required this.isDark,
    required this.responsive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: responsive.sp(12)),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(responsive.radius(16)),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(responsive.sp(16)),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TopicDetailsScreen(topic: topic),
            ),
          );
        },
        title: Text(
          topic.name,
          style: TextStyle(
            fontSize: responsive.fontSize(18),
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: responsive.sp(4)),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.sp(8),
                    vertical: responsive.sp(2),
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(responsive.radius(4)),
                  ),
                  child: Text(
                    topic.category,
                    style: TextStyle(
                      fontSize: responsive.fontSize(10),
                      color: const Color(0xFF10B981),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: responsive.sp(8)),
                Text(
                  'discover_ayahs_count'.tr(
                    namedArgs: {'count': topic.ayahCount.toString()},
                  ),
                  style: TextStyle(
                    fontSize: responsive.fontSize(12),
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: responsive.sp(16),
          color: const Color(0xFF10B981),
        ),
      ),
    );
  }
}
