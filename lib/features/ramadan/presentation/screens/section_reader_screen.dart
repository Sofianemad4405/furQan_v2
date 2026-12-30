import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/ramadan/domain/ramadan_section.dart';

/// A reusable reader screen for displaying sectioned Arabic/English content.
/// Uses the app's AnimatedBackground, AppBackButton, and glassmorphism theme.
class SectionReaderScreen extends StatelessWidget {
  final String categoryTitle;
  final List<RamadanSection> sections;

  const SectionReaderScreen({
    super.key,
    required this.categoryTitle,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final textColor = isDark ? Colors.white : FurqanColors.night;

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
              categoryTitle,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: FurqanType.arabicFamily,
                fontSize: responsive.fontSize(18),
                color: textColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            centerTitle: true,
          ),
          body: ListView.builder(
            // physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              responsive.sp(16),
              responsive.sp(12),
              responsive.sp(16),
              responsive.sp(100),
            ),
            itemCount: sections.length,
            itemBuilder: (context, index) {
              final section = sections[index];
              final content = section.getContent(isArabic);

              String title = section.getTitle(isArabic);
              if (title.isEmpty) {
                if (content.length > 50) {
                  title = '${content.substring(0, 50)}...';
                } else {
                  title = content;
                }
              }

              return _SectionCard(
                index: index,
                title: title,
                content: content,
                isDark: isDark,
                isArabic: isArabic,
                textColor: textColor,
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A single section card with expandable content.
class _SectionCard extends StatefulWidget {
  final int index;
  final String title;
  final String content;
  final bool isDark;
  final bool isArabic;
  final Color textColor;

  const _SectionCard({
    required this.index,
    required this.title,
    required this.content,
    required this.isDark,
    required this.isArabic,
    required this.textColor,
  });

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late final AnimationController _controller;
  late final Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    // Start expanded for the first card
    _isExpanded = widget.index == 0;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: _isExpanded ? 1.0 : 0.0,
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = widget.isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.white.withValues(alpha: 0.8);
    final borderColor = widget.isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.white.withValues(alpha: 0.3);
    final accentColor = widget.isDark
        ? EmeraldColors.emerald400
        : EmeraldColors.emerald600;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          border: Border.all(color: borderColor, width: 0.5),
          boxShadow: widget.isDark
              ? []
              : [
                  BoxShadow(
                    color: EmeraldColors.emerald700.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ─── Header (tappable) ───
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(16),
                  bottom: Radius.circular(_isExpanded ? 0 : 16),
                ),
                onTap: _toggle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      // Number badge
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(FurqanRadius.sm),
                        ),
                        child: Center(
                          child: Text(
                            '${widget.index + 1}',
                            style: TextStyle(
                              fontSize: FurqanType.label,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                              fontFamily: FurqanType.arabicFamily,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: FurqanSpace.md),
                      // Title
                      Expanded(
                        child: Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: FurqanType.body,
                            fontWeight: FontWeight.w600,
                            color: widget.textColor,
                            fontFamily: FurqanType.arabicFamily,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: FurqanSpace.sm),
                      // Expand/collapse icon
                      AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 300),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 22,
                          color: widget.isDark
                              ? Colors.white38
                              : Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ─── Expandable Content ───
            SizeTransition(
              sizeFactor: _expandAnimation,
              child: Column(
                children: [
                  // Divider
                  Container(
                    height: 0.5,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    color: widget.isDark
                        ? EmeraldColors.emerald500.withValues(alpha: 0.15)
                        : EmeraldColors.emerald600.withValues(alpha: 0.1),
                  ),
                  // Content body
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      widget.content,
                      style: TextStyle(
                        fontSize: 17,
                        color: widget.textColor.withValues(alpha: 0.85),
                        fontFamily: 'Amiri',
                        height: 2.0,
                        letterSpacing: widget.isArabic ? 0 : 0.2,
                        wordSpacing: widget.isArabic ? 2 : 0,
                      ),
                      textAlign: TextAlign.justify,
                      textDirection: widget.isArabic
                          ? ui.TextDirection.rtl
                          : ui.TextDirection.ltr,
                    ),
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
