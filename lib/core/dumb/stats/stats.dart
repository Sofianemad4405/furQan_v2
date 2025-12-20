import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/widgets/custom_nav_bar.dart';

// void main() {
//   runApp(const NoorApp());
// }

// class NoorApp extends StatelessWidget {
//   const NoorApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Noor AI',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData.dark().copyWith(
//         scaffoldBackgroundColor: const Color(0xFF0F172A), // Slate 900
//         primaryColor: const Color(0xFF2563EB), // Blue 600
//         textTheme: Typography.englishLike2018.apply(fontSizeFactor: 1.0),
//       ),
//       home: const MainScreen(),
//     );
//   }
// }

/// --------------------------------------------------------------------------
/// MAIN SCREEN (Shell for Nav & Pages)
/// --------------------------------------------------------------------------

// class MainScreen extends StatefulWidget {
//   const MainScreen({super.key});

//   @override
//   State<MainScreen> createState() => _MainScreenState();
// }

// class _MainScreenState extends State<MainScreen> {
//   String _activeTab =
//       'stats'; // Default to stats to show the main requested page

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       extendBody: true, // Important for glass nav bar over content
//       body: Stack(
//         children: [
//           // 1. Global Animated Background
//           const Positioned.fill(child: ShootingStarsBackground()),

//           // 2. Content Area
//           SafeArea(
//             bottom: false, // Let content go behind nav bar
//             child: _buildBody(),
//           ),

//           // 3. Floating Navigation Bar
//           Positioned(
//             bottom: 0,
//             left: 0,
//             right: 0,
//             child: CustomBottomNavBar(
//               activeTab: _activeTab,
//               onTabChange: (tab) => setState(() => _activeTab = tab),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

// Widget _buildBody() {
//   switch (_activeTab) {
//     case 'stats':
//       return const StatsPage();
//     case 'home':
//       return _buildPlaceholder('Home Page');
//     case 'reading':
//       return _buildPlaceholder('Reading Page');
//     case 'search':
//       return _buildPlaceholder('Search Page');
//     case 'ai':
//       return _buildPlaceholder('AI Center Mode');
//     case 'chat':
//       return _buildPlaceholder('Chat Page');
//     case 'settings':
//       return _buildPlaceholder('Settings Page');
//     default:
//       return const StatsPage();
//   }
// }

// Widget _buildPlaceholder(String title) {
//   return Center(
//     child: Text(
//       title,
//       style: const TextStyle(color: Colors.white54, fontSize: 20),
//     ),
//   );
// }
// }

/// --------------------------------------------------------------------------
/// STATS PAGE (The Core Request)
/// --------------------------------------------------------------------------

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  String _chartPeriod = 'Week';

  // Mock Data
  final List<Map<String, dynamic>> _chartDataWeek = [
    {'label': 'Mon', 'val': 0.4, 'fullDate': 'Monday'},
    {'label': 'Tue', 'val': 0.6, 'fullDate': 'Tuesday'},
    {'label': 'Wed', 'val': 0.3, 'fullDate': 'Wednesday'},
    {'label': 'Thu', 'val': 0.8, 'active': true, 'fullDate': 'Thursday'},
    {'label': 'Fri', 'val': 0.5, 'fullDate': 'Friday'},
    {'label': 'Sat', 'val': 0.9, 'fullDate': 'Saturday'},
    {'label': 'Sun', 'val': 0.7, 'fullDate': 'Sunday'},
  ];

  final List<Map<String, dynamic>> _chartDataMonth = [
    {'label': 'W1', 'val': 0.6, 'fullDate': 'Week 1'},
    {'label': 'W2', 'val': 0.8, 'fullDate': 'Week 2'},
    {'label': 'W3', 'val': 0.45, 'fullDate': 'Week 3'},
    {'label': 'W4', 'val': 0.9, 'active': true, 'fullDate': 'Week 4'},
  ];

  final List<Map<String, dynamic>> _chartDataYear = [
    {'label': 'J', 'val': 0.3},
    {'label': 'F', 'val': 0.4},
    {'label': 'M', 'val': 0.6},
    {'label': 'A', 'val': 0.5},
    {'label': 'M', 'val': 0.7},
    {'label': 'J', 'val': 0.8},
    {'label': 'J', 'val': 0.9, 'active': true},
    {'label': 'A', 'val': 0.6},
    {'label': 'S', 'val': 0.5},
    {'label': 'O', 'val': 0.0},
    {'label': 'N', 'val': 0.0},
    {'label': 'D', 'val': 0.0},
  ];

  List<Map<String, dynamic>> get _currentChartData {
    if (_chartPeriod == 'Week') return _chartDataWeek;
    if (_chartPeriod == 'Month') return _chartDataMonth;
    return _chartDataYear;
  }

  void _showInfoDialog(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => InfoDialog(
        title: title,
        subtitle: subtitle,
        icon: icon,
        iconColor: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDarkMood();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        24,
        24,
        24,
        120,
      ), // Bottom padding for nav bar
      // physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Your Progress',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          Text(
            'Track your spiritual journey',
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 32),

          // 1. Overview Grid
          LayoutBuilder(
            builder: (context, constraints) {
              // Responsive column count based on screen width
              final crossAxisCount = constraints.maxWidth > 400 ? 3 : 2;

              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _buildStatCard(
                    title: '1,240',
                    subtitle: 'Total Hassanat',
                    icon: Icons.star_rounded,
                    gradientColors: [
                      const Color(0xFF059669),
                      const Color(0xFF115E59),
                    ], // Emerald
                    badge: '+12%',
                    onTap: () => _showInfoDialog(
                      context,
                      'Total Hassanat',
                      'Total estimated rewards collected from Zikr and Quran.',
                      Icons.star_rounded,
                      Colors.blue,
                    ),
                  ),
                  _buildStatCard(
                    title: '4.2h',
                    subtitle: 'Time Reading',
                    icon: Icons.access_time_rounded,
                    gradientColors: [
                      const Color(0xFF2563EB),
                      const Color(0xFF3730A3),
                    ], // Blue
                    onTap: () => _showInfoDialog(
                      context,
                      'Time Reading',
                      'Total time spent actively reading Quran or performing Zikr.',
                      Icons.access_time_rounded,
                      Colors.blueAccent,
                    ),
                  ),
                  _buildStatCard(
                    title: '12',
                    subtitle: 'Surahs Read',
                    icon: Icons.menu_book_rounded,
                    gradientColors: [
                      const Color(0xFF9333EA),
                      const Color(0xFF86198F),
                    ], // Purple
                    onTap: () => _showInfoDialog(
                      context,
                      'Surahs Read',
                      'Number of unique Surahs completed.',
                      Icons.menu_book_rounded,
                      Colors.purpleAccent,
                    ),
                  ),
                  _buildStatCard(
                    title: '7',
                    subtitle: 'Day Streak',
                    icon: Icons.local_fire_department_rounded,
                    gradientColors: [
                      const Color(0xFFF97316),
                      const Color(0xFFB91C1C),
                    ], // Orange
                    onTap: () => _showInfoDialog(
                      context,
                      'Day Streak',
                      'Consecutive days performing activity.',
                      Icons.local_fire_department_rounded,
                      Colors.orangeAccent,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 32),

          // 2. Completion Section
          _buildSectionHeader(
            'Completion',
            Icons.check_circle_outline,
            Colors.blue,
          ),
          const SizedBox(height: 16),
          Column(
            children: [
              _buildCompletionItem(
                context,
                isDark,
                'Quran Completion',
                '15%',
                0.15,
                Colors.blue,
                '15%',
              ),
              _buildCompletionItem(
                context,
                isDark,
                'Surahs Completed',
                '12/114',
                0.12,
                Colors.blue,
                '12/114',
              ),
              _buildCompletionItem(
                context,
                isDark,
                'Daily Challenges',
                '3/5',
                0.60,
                Colors.orange,
                '3/5',
              ),
            ],
          ),
          const SizedBox(height: 32),

          // 3. Activity Chart
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionHeader(
                'Activity',
                Icons.trending_up_rounded,
                Colors.blue,
              ),
              // Chart Toggles
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: ['Week', 'Month', 'Year'].map((e) {
                    final bool active = _chartPeriod == e;
                    return GestureDetector(
                      onTap: () => setState(() => _chartPeriod = e),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF475569)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          e,
                          style: TextStyle(
                            color: active ? Colors.white : Colors.grey,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 200,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: isDark
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1E293B).withOpacity(0.6),
                        const Color(0xFF0F172A).withOpacity(0.4),
                      ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.8),
                        Colors.grey.shade100.withOpacity(0.6),
                      ],
                    ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey.shade300,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _currentChartData.map((data) {
                return Expanded(
                  child: GestureDetector(
                    onTap: () => _showInfoDialog(
                      context,
                      'Activity Data',
                      'Value for ${data['label']}: ${(data['val'] * 100).toInt()}%',
                      Icons.bar_chart_rounded,
                      Colors.blueAccent,
                    ),
                    child: _buildChartBar(
                      data['val'],
                      data['label'],
                      data['active'] ?? false,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 32),

          // 4. Achievements Grid
          _buildSectionHeader(
            'Achievements',
            Icons.emoji_events_outlined,
            Colors.amber,
          ),
          const SizedBox(height: 16),
          _buildAchievementsGrid(context, isDark),
          const SizedBox(height: 32),

          // 5. Summary Cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  context,
                  isDark,
                  '45',
                  'Duas Recited',
                  Icons.volunteer_activism_rounded,
                  Colors.indigo,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  context,
                  isDark,
                  '1.2k',
                  'Azkar Done',
                  Icons.wb_sunny_rounded,
                  Colors.teal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Widget Builders ---

  Widget _buildSectionHeader(String title, IconData icon, MaterialColor color) {
    return Row(
      children: [
        Icon(icon, color: color[400], size: 20),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 14,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    String? badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              top: -10,
              child: Icon(icon, size: 60, color: Colors.white.withOpacity(0.1)),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(icon, color: Colors.white, size: 14),
                      ),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionItem(
    BuildContext context,
    bool isDark,
    String label,
    String value,
    double percent,
    MaterialColor color,
    String displayValue,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isDark
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1E293B).withOpacity(0.6),
                  const Color(0xFF0F172A).withOpacity(0.5),
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.9),
                  color.shade50.withOpacity(0.5),
                ],
              ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : color.shade200,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
              Text(
                displayValue,
                style: TextStyle(
                  color: color[300],
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: isDark
                  ? const Color(0xFF0F172A)
                  : color.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(
                isDark ? color[500]! : color[700]!,
              ),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartBar(double heightFactor, String label, bool isActive) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: 8,
            height: 140 * heightFactor, // Scale height
            decoration: BoxDecoration(
              gradient: isActive
                  ? const LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xFF34D399), Color(0xFF059669)], // Emerald
                    )
                  : const LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xFF475569), Color(0xFF334155)], // Slate
                    ),
              borderRadius: BorderRadius.circular(4),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: const Color(0xFF34D399).withOpacity(0.4),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ]
                  : [],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFF34D399) : Colors.blueGrey[500],
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementsGrid(BuildContext context, bool isDark) {
    final achievements = [
      {
        'title': 'First Steps',
        'desc': 'Read first surah',
        'icon': Icons.star,
        'color': Colors.orange,
        'unlocked': true,
      },
      {
        'title': 'Consistent',
        'desc': '7 day streak',
        'icon': Icons.local_fire_department,
        'color': Colors.red,
        'unlocked': true,
      },
      {
        'title': 'Surah Master',
        'desc': '20 Surahs',
        'icon': Icons.menu_book,
        'color': Colors.indigo,
        'unlocked': false,
      },
      {
        'title': 'Night Reader',
        'desc': 'Read after Isha',
        'icon': Icons.dark_mode,
        'color': Colors.deepPurple,
        'unlocked': false,
      },
      {
        'title': 'Champion',
        'desc': '50 Challenges',
        'icon': Icons.emoji_events,
        'color': Colors.amber,
        'unlocked': false,
      },
      {
        'title': 'Duas Master',
        'desc': '100 Duas',
        'icon': Icons.volunteer_activism,
        'color': Colors.teal,
        'unlocked': true,
      },
      {
        'title': 'Dhikr Champ',
        'desc': '1000 Dhikr',
        'icon': Icons.bolt,
        'color': Colors.cyan,
        'unlocked': false,
      },
      {
        'title': 'Devoted',
        'desc': '30 day streak',
        'icon': Icons.diamond,
        'color': Colors.pink,
        'unlocked': false,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final item = achievements[index];
        final bool unlocked = item['unlocked'] as bool;
        final Color color = item['color'] as Color;

        return GestureDetector(
          onTap: () {
            String dialogDescription;
            if (unlocked) {
              // Meaningful descriptions for unlocked achievements
              switch (item['title']) {
                case 'First Steps':
                  dialogDescription =
                      'Congratulations! You\'ve completed your first surah. This is the beginning of a beautiful journey with the Quran. May Allah bless your efforts.';
                  break;
                case 'Consistent':
                  dialogDescription =
                      'Amazing! You\'ve maintained a 7-day reading streak. Your dedication is truly inspiring. Keep up the excellent work!';
                  break;
                case 'Duas Master':
                  dialogDescription =
                      'Masha\'Allah! You\'ve completed 100 Duas. Your commitment to supplication is remarkable. May all your duas be accepted.';
                  break;
                default:
                  dialogDescription =
                      'Achievement unlocked! ${item['desc']}. Keep up the great work on your spiritual journey.';
              }
            } else {
              // Meaningful descriptions for locked achievements
              switch (item['title']) {
                case 'Surah Master':
                  dialogDescription =
                      'Complete 20 different Surahs to unlock this achievement. Continue your journey through the Quran to achieve this milestone.';
                  break;
                case 'Night Reader':
                  dialogDescription =
                      'Read the Quran after Isha prayer to unlock this special achievement. The night hours are blessed for reflection and recitation.';
                  break;
                case 'Champion':
                  dialogDescription =
                      'Complete 50 daily challenges to earn this prestigious achievement. Keep challenging yourself daily to reach this goal.';
                  break;
                case 'Dhikr Champ':
                  dialogDescription =
                      'Perform 1000 Dhikr to unlock this achievement. Remember Allah often to reach this spiritual milestone.';
                  break;
                case 'Devoted':
                  dialogDescription =
                      'Maintain a 30-day reading streak to unlock this achievement. Consistency is the key to spiritual growth. You\'re on the right path!';
                  break;
                default:
                  dialogDescription =
                      'This achievement is locked. ${item['desc']}. Keep working towards unlocking it!';
              }
            }

            _showInfoDialog(
              context,
              item['title'] as String,
              dialogDescription,
              unlocked ? item['icon'] as IconData : Icons.lock,
              unlocked ? color : Colors.grey,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              gradient: unlocked
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              color.withOpacity(0.3),
                              color.withOpacity(0.15),
                              const Color(0xFF1E293B).withOpacity(0.8),
                            ]
                          : [
                              color.withOpacity(0.2),
                              color.withOpacity(0.1),
                              Colors.white.withOpacity(0.9),
                            ],
                    )
                  : null,
              color: unlocked
                  ? null
                  : isDark
                  ? const Color(0xFF1E293B).withOpacity(0.3)
                  : Colors.grey.shade100.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: unlocked
                    ? isDark
                          ? color.withOpacity(0.3)
                          : color.withOpacity(0.5)
                    : isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey.shade300,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: unlocked
                        ? isDark
                              ? color.withOpacity(0.2)
                              : color.withOpacity(0.15)
                        : isDark
                        ? Colors.white.withOpacity(0.05)
                        : Colors.grey.shade200,
                    boxShadow: unlocked
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.4),
                              blurRadius: 12,
                            ),
                          ]
                        : [],
                  ),
                  child: Icon(
                    unlocked ? item['icon'] as IconData : Icons.lock_outline,
                    color: unlocked
                        ? color
                        : isDark
                        ? Colors.blueGrey[600]
                        : Colors.grey[500],
                    size: 20,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item['title'] as String,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item['desc'] as String,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    bool isDark,
    String title,
    String subtitle,
    IconData icon,
    MaterialColor color,
  ) {
    return GestureDetector(
      onTap: () => _showInfoDialog(
        context,
        subtitle,
        'You have completed $title items in this category.',
        icon,
        color,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isDark
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color[900]!.withOpacity(0.4),
                    color[800]!.withOpacity(0.2),
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color.shade50, Colors.white],
                ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? color[500]!.withOpacity(0.3) : color.shade200,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark ? color[500]!.withOpacity(0.2) : color.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isDark ? color[300] : color[700],
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: isDark ? color[200] : color[600],
                      fontSize: 10,
                    ),
                    overflow: TextOverflow.ellipsis,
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

/// --------------------------------------------------------------------------
/// ANIMATED SHOOTING STARS BACKGROUND
/// --------------------------------------------------------------------------

class ShootingStarsBackground extends StatefulWidget {
  const ShootingStarsBackground({super.key});

  @override
  State<ShootingStarsBackground> createState() =>
      _ShootingStarsBackgroundState();
}

class _ShootingStarsBackgroundState extends State<ShootingStarsBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<ShootingStar> _stars = [];
  final math.Random _rng = math.Random();
  final int _starCount = 15;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..addListener(_updateStars)
          ..repeat();

    for (int i = 0; i < _starCount; i++) {
      _stars.add(_generateStar(randomY: true));
    }
  }

  ShootingStar _generateStar({bool randomY = false}) {
    // Start mostly from top-right area to shoot down-left
    return ShootingStar(
      x: _rng.nextDouble(),
      y: randomY ? _rng.nextDouble() : -0.1,
      speed: 0.005 + _rng.nextDouble() * 0.005,
      length: 0.05 + _rng.nextDouble() * 0.08,
      size: 1.0 + _rng.nextDouble() * 1.5,
      opacity: 0.3 + _rng.nextDouble() * 0.7,
    );
  }

  void _updateStars() {
    setState(() {
      for (int i = 0; i < _stars.length; i++) {
        _stars[i].x -= _stars[i].speed;
        _stars[i].y += _stars[i].speed; // Move diagonal down-left

        // Reset if out of bounds
        if (_stars[i].x < -0.1 || _stars[i].y > 1.1) {
          _stars[i] = _generateStar();
          // Randomly start some from the right edge
          if (_rng.nextBool()) {
            _stars[i].x = 1.1;
            _stars[i].y = _rng.nextDouble() * 0.5; // Upper half
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StarPainter(_stars),
      child: Container(color: Colors.transparent),
    );
  }
}

class ShootingStar {
  double x;
  double y;
  double speed;
  double length;
  double size;
  double opacity;

  ShootingStar({
    required this.x,
    required this.y,
    required this.speed,
    required this.length,
    required this.size,
    required this.opacity,
  });
}

class _StarPainter extends CustomPainter {
  final List<ShootingStar> stars;
  _StarPainter(this.stars);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..strokeCap = StrokeCap.round;

    for (var star in stars) {
      final dx = star.x * size.width;
      final dy = star.y * size.height;
      final tailDx = dx + (star.length * size.width);
      final tailDy = dy - (star.length * size.height);

      // Draw Tail
      final tailPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withOpacity(0),
            Colors.white.withOpacity(star.opacity),
          ],
        ).createShader(Rect.fromPoints(Offset(tailDx, tailDy), Offset(dx, dy)))
        ..strokeWidth = star.size;

      canvas.drawLine(Offset(tailDx, tailDy), Offset(dx, dy), tailPaint);

      // Draw Head
      paint.color = Colors.white.withOpacity(star.opacity);
      canvas.drawCircle(Offset(dx, dy), star.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// --------------------------------------------------------------------------
/// CUSTOM NAV BAR (7 ITEMS + FLOATING CENTER)
/// --------------------------------------------------------------------------

class CustomBottomNavBar extends StatelessWidget {
  final TabType activeTab;
  final Function(TabType) onTabChange;

  const CustomBottomNavBar({
    super.key,
    required this.activeTab,
    required this.onTabChange,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withOpacity(0.85),
              borderRadius: BorderRadius.circular(30),
              border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.05)),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Nav Items
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left Group
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildNavItem(
                            TabType.home,
                            Icons.home_rounded,
                            'Home',
                          ),
                          _buildNavItem(
                            TabType.reading,
                            Icons.menu_book_rounded,
                            'Read',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 60), // Space for floating button
                    // Right Group
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildNavItem(
                            TabType.stats,
                            Icons.bar_chart_rounded,
                            'Stats',
                          ),
                          _buildNavItem(
                            TabType.settings,
                            Icons.settings_rounded,
                            'Settings',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Floating Center Button
                Positioned(
                  top: 10, // Adjust to float vertically
                  child: GestureDetector(
                    onTap: () => onTabChange(TabType.noorAi),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB), // Blue 600
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF0F172A),
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2563EB).withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(TabType tabId, IconData icon, String label) {
    final bool isActive = activeTab == tabId;
    return GestureDetector(
      onTap: () => onTabChange(tabId),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isActive ? const Color(0xFF60A5FA) : Colors.blueGrey[500],
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? const Color(0xFF60A5FA) : Colors.blueGrey[500],
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

/// --------------------------------------------------------------------------
/// DIALOG COMPONENTS
/// --------------------------------------------------------------------------

class InfoDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  const InfoDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDarkMood();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: isDark
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1E293B).withOpacity(0.95),
                        const Color(0xFF0F172A).withOpacity(0.98),
                      ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.95),
                        Colors.grey.shade50.withOpacity(0.98),
                      ],
                    ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.shade300,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1E293B)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Icon(icon, color: iconColor, size: 32),
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark
                          ? const Color(0xFF1E293B)
                          : Colors.grey.shade200,
                      foregroundColor: isDark
                          ? Colors.white
                          : Colors.grey.shade800,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isDark
                              ? Colors.white.withOpacity(0.05)
                              : Colors.grey.shade300,
                        ),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
