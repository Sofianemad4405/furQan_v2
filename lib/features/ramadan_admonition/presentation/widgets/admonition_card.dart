import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/features/ramadan_admonition/data/models/ramadan_admonition_model.dart';

/// ─────────────────────────────────────────────────
/// Ramadan Spiritual Admonition Card
/// Colors: Gold (#D4AF37), Emerald Green (#047857), Night Blue (#1E3A5F)
/// ─────────────────────────────────────────────────
class AdmonitionCard extends StatefulWidget {
  final RamadanAdmonition admonition;
  final bool isDark;

  const AdmonitionCard({
    super.key,
    required this.admonition,
    required this.isDark,
  });

  @override
  State<AdmonitionCard> createState() => _AdmonitionCardState();
}

class _AdmonitionCardState extends State<AdmonitionCard> {
  bool _showVerseTranslation = false;
  bool _showDuaTranslation = false;

  RamadanAdmonition get admonition => widget.admonition;
  bool get isDark => widget.isDark;

  // ─── Islamic Color Palette ───
  static const Color _gold = Color(0xFFD4AF37);
  static const Color _lightGold = Color(0xFFF5E6B8);
  static const Color _emerald = Color(0xFF047857);
  static const Color _emeraldLight = Color(0xFF10B981);
  static const Color _nightBlue = Color(0xFF1E3A5F);
  static const Color _nightBlueDark = Color(0xFF0F2136);
  static const Color _deepPurple = Color(0xFF1A1040);
  // Light blue used ONLY in dark mode for nightBlue sections (so they're visible)
  static const Color _lightBlue = Color(0xFF93C5FD);

  /// Returns the accent color adapted for dark/light mode
  Color _sectionAccent(Color lightAccent) {
    if (!isDark) return lightAccent;
    // Remap night-blue to light-blue in dark mode; others stay as-is
    if (lightAccent == _nightBlue) return _lightBlue;
    return lightAccent;
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final textDir = isArabic ? TextDirection.rtl : TextDirection.ltr;

    return Directionality(
      textDirection: textDir,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    _nightBlueDark,
                    _deepPurple.withValues(alpha: 0.95),
                    _nightBlueDark,
                  ]
                : [
                    const Color(0xFFFFFBF0),
                    const Color(0xFFF0F9F4),
                    const Color(0xFFFFFBF0),
                  ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark
                ? _gold.withValues(alpha: 0.3)
                : _gold.withValues(alpha: 0.4),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.4)
                  : _gold.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              _buildIslamicPatternOverlay(),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(isArabic),
                    const SizedBox(height: 20),
                    _buildTitleSection(isArabic),
                    const SizedBox(height: 18),
                    _buildVerseSection(isArabic),
                    const SizedBox(height: 18),
                    _buildHadithSection(isArabic),
                    // Brief explanation REMOVED per user request
                    // const SizedBox(height: 18),
                    // _buildActionSection(isArabic),
                    const SizedBox(height: 18),
                    _buildDuaSection(isArabic),
                    const SizedBox(height: 18),
                    _buildReferencesSection(isArabic),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Decorative Islamic pattern overlay ───
  Widget _buildIslamicPatternOverlay() {
    return Positioned.fill(
      child: CustomPaint(
        painter: _IslamicPatternPainter(
          color: isDark
              ? _gold.withValues(alpha: 0.03)
              : _emerald.withValues(alpha: 0.03),
        ),
      ),
    );
  }

  // ─── Header: Day number + subtitle ───
  Widget _buildHeader(bool isArabic) {
    final dayLabel = isArabic
        ? 'اليوم ${admonition.day} من رمضان'
        : 'Day ${admonition.day} of Ramadan';
    final subtitle = isArabic
        ? 'إيمان • تزكية • عمل'
        : 'Faith • Purification • Action';

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _ornamentalDivider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Icon(
                FlutterIslamicIcons.solidCrescentMoon,
                color: isDark ? _gold : _emerald,
                size: 18,
              ),
            ),
            Expanded(child: _ornamentalDivider()),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _gold.withValues(alpha: isDark ? 0.2 : 0.15),
                _emerald.withValues(alpha: isDark ? 0.15 : 0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: _gold.withValues(alpha: 0.3), width: 0.5),
          ),
          child: Text(
            dayLabel,
            style: TextStyle(
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'Ubuntu',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark ? _lightGold : _nightBlue,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'Ubuntu',
            fontSize: 12,
            color: isDark
                ? _gold.withValues(alpha: 0.7)
                : _emerald.withValues(alpha: 0.8),
            letterSpacing: isArabic ? 0 : 2,
          ),
        ),
      ],
    );
  }

  // ─── Title of the admonition ───
  Widget _buildTitleSection(bool isArabic) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  _emerald.withValues(alpha: 0.15),
                  _nightBlueDark.withValues(alpha: 0.5),
                ]
              : [
                  _emerald.withValues(alpha: 0.08),
                  _gold.withValues(alpha: 0.05),
                ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? _emerald.withValues(alpha: 0.25)
              : _emerald.withValues(alpha: 0.15),
          width: 0.5,
        ),
      ),
      child: Text(
        admonition.getTitle(isArabic),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'Ubuntu',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          // Dark mode: use warm gold-white; light mode: night blue
          color: isDark ? _lightGold : _nightBlue,
          height: 1.5,
        ),
      ),
    );
  }

  // ─── Quranic Verse Section ───
  Widget _buildVerseSection(bool isArabic) {
    final accent = _sectionAccent(_emerald);
    return _buildSection(
      icon: FlutterIslamicIcons.solidQuran,
      sectionLabel: isArabic ? 'الآية القرآنية' : 'Quranic Verse',
      isArabic: isArabic,
      accentColor: accent,
      child: Column(
        children: [
          // Always show Arabic verse text in RTL with ﴿ ﴾ brackets
          Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? _emerald.withValues(alpha: 0.08)
                    : _emerald.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _emerald.withValues(alpha: 0.15),
                  width: 0.5,
                ),
              ),
              child: Text(
                // U+FD3F = ﴿ (ornate left parenthesis), U+FD3E = ﴾ (ornate right)
                // Must always be in RTL context to render correctly
                '\u{FD3F} ${admonition.verseAr} \u{FD3E}',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  color: isDark ? const Color(0xFFE8F5E9) : _emerald,
                  height: 2.0,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildSourceTag(admonition.getVerseSource(isArabic), isArabic),
          // In English mode: show expandable English translation
          if (!isArabic && admonition.verseEn.isNotEmpty)
            ..._translationToggle(
              isArabic: isArabic,
              color: accent,
              isExpanded: _showVerseTranslation,
              onToggle: () => setState(
                () => _showVerseTranslation = !_showVerseTranslation,
              ),
              translation: admonition.verseEn,
            ),
        ],
      ),
    );
  }

  // ─── Hadith Section ───
  Widget _buildHadithSection(bool isArabic) {
    final accent = _sectionAccent(_gold);
    return _buildSection(
      icon: FlutterIslamicIcons.solidMohammad,
      sectionLabel: isArabic ? 'الحديث النبوي' : 'Prophetic Hadith',
      isArabic: isArabic,
      accentColor: accent,
      child: Column(
        children: [
          if (isArabic) ...[
            // Arabic mode: Arabic hadith with «» in RTL context
            Directionality(
              textDirection: TextDirection.rtl,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? _gold.withValues(alpha: 0.06)
                      : _gold.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _gold.withValues(alpha: 0.2),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  '« ${admonition.hadithAr} »',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: isDark ? _lightGold : const Color(0xFF6B4F1A),
                    height: 1.9,
                  ),
                ),
              ),
            ),
          ] else ...[
            // English mode: show Arabic original in RTL, then English below with " "
            Directionality(
              textDirection: TextDirection.rtl,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? _gold.withValues(alpha: 0.06)
                      : _gold.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _gold.withValues(alpha: 0.2),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  '« ${admonition.hadithAr} »',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: isDark ? _lightGold : const Color(0xFF6B4F1A),
                    height: 1.9,
                  ),
                ),
              ),
            ),
            if (admonition.hadithEn.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? _gold.withValues(alpha: 0.04)
                      : _gold.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _gold.withValues(alpha: 0.15),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  '\u201C${admonition.hadithEn}\u201D', // " … " English curly quotes
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontFamily: 'Ubuntu',
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.75)
                        : const Color(0xFF5C4011),
                    height: 1.7,
                  ),
                ),
              ),
            ],
          ],
          const SizedBox(height: 8),
          _buildSourceTag(admonition.getHadithSource(isArabic), isArabic),
        ],
      ),
    );
  }

  // ─── Action (Today's Practice) Section ───
  Widget _buildActionSection(bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  _emeraldLight.withValues(alpha: 0.1),
                  _emerald.withValues(alpha: 0.15),
                ]
              : [
                  _emerald.withValues(alpha: 0.06),
                  _emeraldLight.withValues(alpha: 0.08),
                ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _emerald.withValues(alpha: 0.2), width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _emerald.withValues(alpha: isDark ? 0.2 : 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              FlutterIslamicIcons.solidPrayingPerson,
              color: isDark ? _emeraldLight : _emerald,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'عمل تطبيقي لليوم' : "Today's Practice",
                  style: TextStyle(
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'Ubuntu',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark ? _emeraldLight : _emerald,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  admonition.getAction(isArabic),
                  style: TextStyle(
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'Ubuntu',
                    fontSize: 14,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.85)
                        : const Color(0xFF374151),
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Du'a Section ───
  Widget _buildDuaSection(bool isArabic) {
    final accent = _sectionAccent(_nightBlue);
    return _buildSection(
      icon: FlutterIslamicIcons.solidTasbihHand,
      sectionLabel: isArabic ? "دعاء اليوم" : "Du'a of the Day",
      isArabic: isArabic,
      accentColor: accent,
      child: Column(
        children: [
          // Always show Arabic du'a in RTL
          Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                          _nightBlueDark.withValues(alpha: 0.8),
                          _deepPurple.withValues(alpha: 0.5),
                        ]
                      : [const Color(0xFFF0F4FF), const Color(0xFFFFFBF0)],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? _lightBlue.withValues(alpha: 0.2)
                      : _nightBlue.withValues(alpha: 0.1),
                  width: 0.5,
                ),
              ),
              child: Text(
                admonition.duaAr,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  color: isDark ? Colors.white : _nightBlue,
                  height: 2.0,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildSourceTag(admonition.getDuaSource(isArabic), isArabic),
          // English mode: show expandable English du'a
          if (!isArabic && admonition.duaEn.isNotEmpty)
            ..._translationToggle(
              isArabic: isArabic,
              color: accent,
              isExpanded: _showDuaTranslation,
              onToggle: () =>
                  setState(() => _showDuaTranslation = !_showDuaTranslation),
              translation: admonition.duaEn,
            ),
        ],
      ),
    );
  }

  // ─── References Section ───
  Widget _buildReferencesSection(bool isArabic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _ornamentalDivider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                isArabic ? 'المصادر' : 'References',
                style: TextStyle(
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'Ubuntu',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? _gold.withValues(alpha: 0.6)
                      : _emerald.withValues(alpha: 0.6),
                ),
              ),
            ),
            Expanded(child: _ornamentalDivider()),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: admonition.getReferences(isArabic).map((ref) {
            final isRefArabic = isArabic;
            return Directionality(
              // Keep RTL only for Arabic refs (they contain Arabic surah/book names)
              textDirection: isRefArabic
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : _emerald.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : _emerald.withValues(alpha: 0.15),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  ref,
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans Arabic',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.6)
                        : _emerald.withValues(alpha: 0.7),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════
  //  HELPER WIDGETS
  // ═══════════════════════════════════════════

  /// "Show / Hide translation" toggle + animated expansion
  List<Widget> _translationToggle({
    required bool isArabic,
    required Color color,
    required bool isExpanded,
    required VoidCallback onToggle,
    required String translation,
  }) {
    return [
      const SizedBox(height: 8),
      GestureDetector(
        onTap: onToggle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.1 : 0.07),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withValues(alpha: isDark ? 0.25 : 0.2),
              width: 0.7,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isExpanded
                    ? (isArabic ? 'إخفاء الترجمة' : 'Hide translation')
                    : (isArabic ? 'عرض الترجمة' : 'Show translation'),
                style: TextStyle(
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'Ubuntu',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isDark ? color.withValues(alpha: 0.85) : color,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: isDark ? color.withValues(alpha: 0.85) : color,
              ),
            ],
          ),
        ),
      ),
      AnimatedCrossFade(
        firstChild: const SizedBox.shrink(),
        secondChild: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            translation,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontFamily: 'Ubuntu',
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.75)
                  : const Color(0xFF374151),
              height: 1.7,
            ),
          ),
        ),
        crossFadeState: isExpanded
            ? CrossFadeState.showSecond
            : CrossFadeState.showFirst,
        duration: const Duration(milliseconds: 280),
      ),
    ];
  }

  /// Labeled section with icon, title and accent divider line
  Widget _buildSection({
    required IconData icon,
    required String sectionLabel,
    required bool isArabic,
    required Color accentColor,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: accentColor),
            const SizedBox(width: 8),
            Text(
              sectionLabel,
              style: TextStyle(
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'Ubuntu',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 0.5,
                color: accentColor.withValues(alpha: isDark ? 0.25 : 0.2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }

  /// Source tag chip
  Widget _buildSourceTag(String source, bool isArabic) {
    final color = isDark ? _gold : _emerald;
    // In Arabic mode or when source still has Arabic text → force RTL
    final textDir = isArabic ? TextDirection.rtl : TextDirection.ltr;
    return Align(
      alignment: Alignment.center,
      child: Directionality(
        textDirection: textDir,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.12 : 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.2), width: 0.5),
          ),
          child: Text(
            source,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'Ubuntu',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? color.withValues(alpha: 0.9) : color,
            ),
          ),
        ),
      ),
    );
  }

  /// Ornamental gradient divider
  Widget _ornamentalDivider() {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            _gold.withValues(alpha: isDark ? 0.3 : 0.25),
            _gold.withValues(alpha: isDark ? 0.3 : 0.25),
            Colors.transparent,
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
      ),
    );
  }
}

/// Subtle Islamic geometric pattern painter
class _IslamicPatternPainter extends CustomPainter {
  final Color color;
  _IslamicPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    const spacing = 60.0;
    for (double x = 0; x < size.width + spacing; x += spacing) {
      for (double y = 0; y < size.height + spacing; y += spacing) {
        _drawStar(canvas, Offset(x, y), 12, paint);
      }
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - (math.pi / 8);
      final outerX = center.dx + radius * math.cos(angle);
      final outerY = center.dy + radius * math.sin(angle);
      final innerAngle = angle + (math.pi / 8);
      final innerX = center.dx + (radius * 0.4) * math.cos(innerAngle);
      final innerY = center.dy + (radius * 0.4) * math.sin(innerAngle);
      if (i == 0) {
        path.moveTo(outerX, outerY);
      } else {
        path.lineTo(outerX, outerY);
      }
      path.lineTo(innerX, innerY);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
