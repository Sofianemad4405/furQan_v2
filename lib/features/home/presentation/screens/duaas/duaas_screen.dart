import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/features/home/presentation/models/dua_model.dart';
import 'package:furqan/features/home/presentation/screens/duaas/widgets/category_chip.dart';
import 'package:furqan/features/home/presentation/screens/duaas/widgets/dua_card.dart';
import 'package:furqan/features/home/presentation/screens/duaas/widgets/duas_header.dart';
import 'package:furqan/features/home/presentation/screens/duaas/widgets/empty_duas_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key});

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  String _searchQuery = '';
  DuaCategory? _selectedCategory;
  Set<String> _recitedDuas = {};
  int _totalDuasRecited = 0;
  final TextEditingController _searchController = TextEditingController();

  final List<Dua> _allDuas = [
    Dua(
      id: 'morning-1',
      title: 'duaas_category_morning'.tr(),
      arabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      transliteration:
          "A'udhu bikalimat illahi at-tammati min sharri ma khalaq",
      translation:
          'I seek refuge in the perfect words of Allah from the evil of what He has created.',
      category: DuaCategory.morning,
      reward: 10,
    ),

    Dua(
      id: 'morning-2',
      title: 'duaas_category_morning'.tr(),
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
      transliteration: 'Subhan Allahi wa bihamdihi, subhan Allahi al-azeem',
      translation:
          'Glory be to Allah and praise be to Him, glory be to Allah the Magnificent.',
      category: DuaCategory.morning,
      reward: 15,
    ),

    Dua(
      id: 'evening-1',
      title: 'duaas_category_evening'.tr(),
      arabic:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ',
      transliteration:
          "Allahumma anta rabbi la ilaha illa anta khalaqtani wa ana 'abduka",
      translation:
          'O Allah, You are my Lord, there is no deity except You. You created me and I am Your servant.',
      category: DuaCategory.evening,
      reward: 10,
    ),

    Dua(
      id: 'prayer-1',
      title: 'duaas_category_prayer'.tr(),
      arabic: 'اللَّهُمَّ بَاعِدْ بَيْنِي وَبَيْنَ خَطَايَايَ',
      transliteration: "Allahumma ba'id baini wa baina khatayaya",
      translation:
          'O Allah, distance me from my sins as You have distanced the east from the west.',
      category: DuaCategory.prayer,
      reward: 20,
    ),

    Dua(
      id: 'travel-1',
      title: 'duaas_category_travel'.tr(),
      arabic:
          'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ',
      transliteration:
          'Subhan alladhi sakhkhara lana hadha wa ma kunna lahu muqrineen',
      translation:
          'Glory be to Him who has subjected this to us, and we could never have done it by our efforts.',
      category: DuaCategory.travel,
      reward: 15,
    ),

    Dua(
      id: 'protection-1',
      title: 'duaas_category_protection'.tr(),
      arabic:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ',
      transliteration:
          "Bismillah alladhi la yadurru ma' ismihi shay'un fil-ardi wa la fis-sama'",
      translation:
          'In the name of Allah with whose name nothing is harmed on earth nor in the heavens.',
      category: DuaCategory.protection,
      reward: 25,
    ),

    Dua(
      id: 'eating-1',
      title: 'duaas_category_eating'.tr(),
      arabic: 'بِسْمِ اللَّهِ',
      transliteration: 'Bismillah',
      translation: 'In the name of Allah.',
      category: DuaCategory.eating,
      reward: 5,
    ),

    Dua(
      id: 'eating-2',
      title: 'duaas_category_eating'.tr(),
      arabic:
          'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
      transliteration:
          "Alhamdu lillahi alladhi at'amani hadha wa razaqaneehi min ghayri hawlin minni wa la quwwah",
      translation:
          'All praise is due to Allah who gave me this food and provided it without any might or power from me.',
      category: DuaCategory.eating,
      reward: 10,
    ),

    Dua(
      id: 'sleeping-1',
      title: 'duaas_category_sleeping'.tr(),
      arabic: 'اللَّهُمَّ بِاسْمِكَ أَمُوتُ وَأَحْيَا',
      transliteration: 'Allahumma bismika amutu wa ahya',
      translation: 'O Allah, in Your name I live and die.',
      category: DuaCategory.sleeping,
      reward: 10,
    ),

    Dua(
      id: 'daily-1',
      title: 'duaas_category_daily'.tr(),
      arabic:
          'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ وَأَتُوبُ إِلَيْهِ',
      transliteration:
          'Astaghfiru Allah al-azeem alladhi la ilaha illa huwa al-hayyu al-qayyumu wa atubu ilayh',
      translation:
          'I seek forgiveness from Allah the Magnificent, whom there is no deity except Him, the Living, the Sustainer, and I repent to Him.',
      category: DuaCategory.daily,
      reward: 20,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadRecitedDuas();
    _loadTotalDuasRecited();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRecitedDuas() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toString().split(' ')[0];
    final recitedJson = prefs.getString('recited-duas-$today');

    if (recitedJson != null) {
      setState(() {
        _recitedDuas = Set<String>.from(json.decode(recitedJson));
      });
    }
  }

  Future<void> _loadTotalDuasRecited() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _totalDuasRecited = prefs.getInt('total_duas_recited') ?? 0;
    });
  }

  Future<void> _markDuaAsRecited(Dua dua) async {
    if (_recitedDuas.contains(dua.id)) return;

    setState(() {
      _recitedDuas.add(dua.id);
      _totalDuasRecited++;
    });

    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toString().split(' ')[0];
    await prefs.setString(
      'recited-duas-$today',
      json.encode(_recitedDuas.toList()),
    );
    await prefs.setInt('total_duas_recited', _totalDuasRecited);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'duaas.markedRecited'.tr(
            namedArgs: {'title': dua.title, 'reward': dua.reward.toString()},
          ),
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  List<Dua> get _filteredDuas {
    return _allDuas.where((dua) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          dua.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          dua.translation.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          dua.transliteration.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );

      final matchesCategory =
          _selectedCategory == null || dua.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  IconData _getCategoryIcon(DuaCategory category) {
    switch (category) {
      case DuaCategory.morning:
        return Icons.wb_sunny;
      case DuaCategory.evening:
        return Icons.nights_stay;
      case DuaCategory.prayer:
        return Icons.shield;
      case DuaCategory.travel:
        return Icons.flight_takeoff;
      case DuaCategory.protection:
        return Icons.security;
      case DuaCategory.daily:
        return Icons.today;
      case DuaCategory.eating:
        return Icons.restaurant;
      case DuaCategory.sleeping:
        return Icons.bedtime;
    }
  }

  Color _getCategoryColor(DuaCategory category) {
    switch (category) {
      case DuaCategory.morning:
        return Colors.yellow.shade700;
      case DuaCategory.evening:
        return Colors.purple.shade700;
      case DuaCategory.prayer:
        return EmeraldColors.emerald;
      case DuaCategory.travel:
        return Colors.blue.shade700;
      case DuaCategory.protection:
        return Colors.red.shade700;
      case DuaCategory.daily:
        return Colors.grey.shade700;
      case DuaCategory.eating:
        return Colors.green.shade700;
      case DuaCategory.sleeping:
        return Colors.indigo.shade700;
    }
  }

  String _getCategoryName(DuaCategory category) {
    return 'duaas_category_${category.name}'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        children: [
          DuasHeader(
            totalDuasRecited: _totalDuasRecited,
            searchController: _searchController,
            onSearchChanged: (value) => setState(() => _searchQuery = value),
            isDark: isDark,
          ),
          // Categories
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                CategoryChip(
                  label: '${'duaas_all'.tr()} (${_allDuas.length})',
                  isSelected: _selectedCategory == null,
                  onTap: () => setState(() => _selectedCategory = null),
                  isDark: isDark,
                ),
                ...DuaCategory.values.map((category) {
                  final count = _allDuas
                      .where((d) => d.category == category)
                      .length;
                  return CategoryChip(
                    label: '${_getCategoryName(category)} ($count)',
                    isSelected: _selectedCategory == category,
                    onTap: () => setState(() => _selectedCategory = category),
                    isDark: isDark,
                  );
                }),
              ],
            ),
          ),

          // Duas List
          Expanded(
            child: _filteredDuas.isEmpty
                ? EmptyDuasState(isDark: isDark)
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredDuas.length,
                    itemBuilder: (context, index) {
                      final dua = _filteredDuas[index];
                      final isRecited = _recitedDuas.contains(dua.id);

                      return DuaCard(
                        dua: dua,
                        isRecited: isRecited,
                        onRecite: () => _markDuaAsRecited(dua),
                        getCategoryIcon: _getCategoryIcon,
                        getCategoryColor: _getCategoryColor,
                        getCategoryName: _getCategoryName,
                        isDark: isDark,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
