import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:ui' as ui;

import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/ramadan_admonition/presentation/cubit/admonition_cubit.dart';
import 'package:furqan/features/ramadan_admonition/presentation/cubit/admonition_state.dart';
import 'package:furqan/features/ramadan_admonition/presentation/widgets/admonition_card.dart';

/// Main screen showing the Ramadan Daily Admonition with PageView navigation.
/// Day 1 always appears first (leftmost in LTR, rightmost in RTL).
class AdmonitionPage extends StatefulWidget {
  const AdmonitionPage({super.key});

  @override
  State<AdmonitionPage> createState() => _AdmonitionPageState();
}

class _AdmonitionPageState extends State<AdmonitionPage> {
  late PageController _pageController;
  final ScrollController _dayScrollController = ScrollController();

  // Each day pill: width 40 + horizontal margin 3*2 = 46 total
  static const double _pillStep = 46.0;

  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // Default to page 0 (day 1) — locale-aware jump happens in didChangeDependencies
    _pageController = PageController(initialPage: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      // Scroll day-1 pill to visible on first frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollDayToVisible(1);
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _dayScrollController.dispose();
    super.dispose();
  }

  /// Day 1 → page index 0 regardless of locale.
  /// We never use PageView.reverse; instead we flip the logical day ourselves.
  int _dayToPageIndex(int day) => day - 1;

  int _pageIndexToDay(int index) => index + 1;

  void _scrollDayToVisible(int day) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_dayScrollController.hasClients) return;
      final maxExt = _dayScrollController.position.maxScrollExtent;
      // In a Directionality(rtl) ListView, scroll offset 0 is still the
      // logical "start" (visual right, where day 1 lives).  The same
      // formula therefore works for both LTR and RTL — no inversion needed.
      final target = ((day - 1) * _pillStep).clamp(0.0, maxExt);
      _dayScrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    });
  }

  void _animatePage(int day) {
    _pageController.animateToPage(
      _dayToPageIndex(day),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOut,
    );
  }

  String _toArabicNumerals(int n) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((c) => digits[int.parse(c)]).join();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return Stack(
      children: [
        const AnimatedBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: const AppBackButton(),
            title: Text(
              isArabic ? 'مواعظ رمضانية' : 'Ramadan Admonitions',
              style: TextStyle(
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'Ubuntu',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            centerTitle: true,
          ),
          body: BlocConsumer<AdmonitionCubit, AdmonitionState>(
            listener: (context, state) {
              if (state is AdmonitionLoaded) {
                _scrollDayToVisible(state.currentDay);
              }
            },
            builder: (context, state) {
              if (state is AdmonitionLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is AdmonitionError) {
                return Center(
                  child: Text(
                    state.message,
                    style: TextStyle(color: textColor),
                  ),
                );
              }
              if (state is AdmonitionLoaded) {
                return Column(
                  children: [
                    _buildDaySelector(state, isDark, isArabic),
                    _buildFlipNavRow(state, isDark, isArabic),
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        // No reverse — day 1 is always page index 0
                        itemCount: state.admonitions.length,
                        onPageChanged: (index) {
                          final day = _pageIndexToDay(index);
                          context.read<AdmonitionCubit>().goToDay(day);
                        },
                        itemBuilder: (context, index) {
                          final day = _pageIndexToDay(index);
                          final admonition = state.admonitions.firstWhere(
                            (a) => a.day == day,
                            orElse: () => state.admonitions[index],
                          );
                          return SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 30),
                            child: AdmonitionCard(
                              admonition: admonition,
                              isDark: isDark,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  // ─── Day strip ────────────────────────────────────────────
  Widget _buildDaySelector(AdmonitionLoaded state, bool isDark, bool isArabic) {
    const gold = Color(0xFFD4AF37);
    const emerald = Color(0xFF047857);

    return Container(
      height: 52,
      margin: const EdgeInsets.only(top: 4, bottom: 2),
      child: Directionality(
        // RTL: day-1 naturally appears on the right of the strip
        // LTR: day-1 on the left
        textDirection: isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
        child: ListView.builder(
          controller: _dayScrollController,
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          itemCount: 30,
          itemBuilder: (context, index) {
            // index 0 → day 1 in both LTR & RTL (Directionality handles visual order)
            final day = index + 1;
            final isSelected = state.currentDay == day;

            return GestureDetector(
              onTap: () {
                context.read<AdmonitionCubit>().goToDay(day);
                _animatePage(day);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 40,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                          colors: isDark
                              ? [
                                  gold.withValues(alpha: 0.45),
                                  emerald.withValues(alpha: 0.35),
                                ]
                              : [emerald, emerald.withValues(alpha: 0.78)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: isSelected
                      ? null
                      : isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.white.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? (isDark ? gold.withValues(alpha: 0.55) : emerald)
                        : isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.grey.withValues(alpha: 0.2),
                    width: isSelected ? 1.5 : 0.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: isDark
                                ? gold.withValues(alpha: 0.15)
                                : emerald.withValues(alpha: 0.22),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: Text(
                    isArabic ? _toArabicNumerals(day) : '$day',
                    style: TextStyle(
                      fontFamily: 'IBM Plex Sans Arabic',
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: isSelected
                          ? Colors.white
                          : isDark
                          ? Colors.white.withValues(alpha: 0.5)
                          : const Color(0xFF374151),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── Flip nav row ─────────────────────────────────────────
  Widget _buildFlipNavRow(AdmonitionLoaded state, bool isDark, bool isArabic) {
    const gold = Color(0xFFD4AF37);
    const emerald = Color(0xFF047857);
    final accent = isDark ? gold : emerald;
    final disabled = isDark
        ? Colors.white.withValues(alpha: 0.2)
        : Colors.black.withValues(alpha: 0.18);

    final canPrev = state.currentDay > 1;
    final canNext = state.currentDay < 30;

    // In RTL reading order, the "previous day" button is on the right
    // and "next day" is on the left — so we swap which icon does what.
    void goPrev() => _animatePage(state.currentDay - 1);
    void goNext() => _animatePage(state.currentDay + 1);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left button
          IconButton(
            onPressed: isArabic
                ? (canNext
                      ? goNext
                      : null) // RTL: left = next (forward in Arabic reading)
                : (canPrev ? goPrev : null), // LTR: left = previous
            icon: Icon(
              Icons.chevron_left_rounded,
              size: 28,
              color: (isArabic ? canNext : canPrev) ? accent : disabled,
            ),
            tooltip: isArabic ? 'اليوم التالي' : 'Previous day',
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
          Text(
            isArabic
                ? 'اليوم ${_toArabicNumerals(state.currentDay)} من ${_toArabicNumerals(30)}'
                : 'Day ${state.currentDay} of 30',
            style: TextStyle(
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'Ubuntu',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? gold.withValues(alpha: 0.9)
                  : emerald.withValues(alpha: 0.9),
            ),
          ),
          // Right button
          IconButton(
            onPressed: isArabic
                ? (canPrev ? goPrev : null) // RTL: right = previous
                : (canNext ? goNext : null), // LTR: right = next
            icon: Icon(
              Icons.chevron_right_rounded,
              size: 28,
              color: (isArabic ? canPrev : canNext) ? accent : disabled,
            ),
            tooltip: isArabic ? 'اليوم السابق' : 'Next day',
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
