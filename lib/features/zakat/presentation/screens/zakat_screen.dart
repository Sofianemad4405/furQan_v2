import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:furqan/core/widgets/spiritual_verse_card.dart';

class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final _cashController = TextEditingController();
  final _goldController = TextEditingController();
  final _businessController = TextEditingController();
  final _liabilitiesController = TextEditingController();
  final _goldPriceController = TextEditingController(); // Gold price per gram

  double _totalWealth = 0;
  double _nisabThreshold = 0;
  double _zakatPayable = 0;
  bool _isEligible = false;
  bool _calculated = false;

  @override
  void initState() {
    super.initState();
    _loadSavedValues();
  }

  @override
  void dispose() {
    _cashController.dispose();
    _goldController.dispose();
    _businessController.dispose();
    _liabilitiesController.dispose();
    _goldPriceController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedValues() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _cashController.text = prefs.getString('zakat_cash') ?? '';
      _goldController.text = prefs.getString('zakat_gold') ?? '';
      _businessController.text = prefs.getString('zakat_business') ?? '';
      _liabilitiesController.text = prefs.getString('zakat_liabilities') ?? '';
      _goldPriceController.text = prefs.getString('zakat_gold_price') ?? '';
    });
    // Auto calculate if values exist? Maybe not, let user trigger.
  }

  Future<void> _saveValues() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('zakat_cash', _cashController.text);
    await prefs.setString('zakat_gold', _goldController.text);
    await prefs.setString('zakat_business', _businessController.text);
    await prefs.setString('zakat_liabilities', _liabilitiesController.text);
    await prefs.setString('zakat_gold_price', _goldPriceController.text);
  }

  void _calculateZakat() {
    final cash = double.tryParse(_cashController.text) ?? 0;
    final gold = double.tryParse(_goldController.text) ?? 0;
    final business = double.tryParse(_businessController.text) ?? 0;
    final liabilities = double.tryParse(_liabilitiesController.text) ?? 0;
    final goldPrice = double.tryParse(_goldPriceController.text) ?? 0;

    // Nisab is value of 85 grams of 24k gold
    final nisab = goldPrice * 85.0;

    final totalAssets = cash + gold + business;
    final totalWealth = totalAssets - liabilities;

    setState(() {
      _nisabThreshold = nisab;
      _totalWealth = totalWealth;

      if (totalWealth >= nisab && nisab > 0) {
        _zakatPayable = totalWealth * 0.025;
        _isEligible = true;
      } else {
        _zakatPayable = 0;
        _isEligible = false;
      }
      _calculated = true;
    });

    _saveValues();
  }

  void _reset() {
    setState(() {
      _cashController.clear();
      _goldController.clear();
      _businessController.clear();
      _liabilitiesController.clear();
      // Keep gold price maybe? Or clear it too. User usually wants to update it.
      // _goldPriceController.clear();
      _totalWealth = 0;
      _nisabThreshold = 0;
      _zakatPayable = 0;
      _isEligible = false;
      _calculated = false;
    });
    _saveValues();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? FurqanColors.emeraldBright
        : FurqanColors.emerald;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Stack(
      children: [
        const AnimatedBackground(), // Reusing from PrayerTimesScreen if exported, otherwise assume it's available or implement similar
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(responsive.sp(24)),
              child: Column(
                children: [
                  _buildHeader(isDark, responsive),
                  SizedBox(height: responsive.sp(isLandscape ? 12 : 24)),
                  Expanded(
                    child: isLandscape
                        ? _buildLandscapeLayout(
                            responsive,
                            isDark,
                            primaryColor,
                          )
                        : _buildPortraitLayout(
                            responsive,
                            isDark,
                            primaryColor,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPortraitLayout(
    Responsive responsive,
    bool isDark,
    Color primaryColor,
  ) {
    return SingleChildScrollView(
      child: Column(
        children: [
          ..._buildInputFields(responsive, isDark),
          SizedBox(height: responsive.sp(24)),
          _buildActionButtons(responsive, isDark, primaryColor),
          if (_calculated) ...[
            SizedBox(height: responsive.sp(24)),
            _buildResultCard(isDark, responsive),
          ],
          SizedBox(height: responsive.sp(24)),
          _buildAyahCard(isDark, responsive),
          SizedBox(height: responsive.sp(40)),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(
    Responsive responsive,
    bool isDark,
    Color primaryColor,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            primary: false,
            child: Column(
              children: [
                ..._buildInputFields(responsive, isDark),
                SizedBox(height: responsive.sp(24)),
              ],
            ),
          ),
        ),
        SizedBox(width: responsive.sp(24)),
        Expanded(
          flex: 3,
          child: SingleChildScrollView(
            primary: false,
            child: Column(
              children: [
                _buildActionButtons(responsive, isDark, primaryColor),
                if (_calculated) ...[
                  SizedBox(height: responsive.sp(24)),
                  _buildResultCard(isDark, responsive),
                ],
                SizedBox(height: responsive.sp(24)),
                _buildAyahCard(isDark, responsive),
                SizedBox(height: responsive.sp(40)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildInputFields(Responsive responsive, bool isDark) {
    return [
      _buildInputCard(
        title: 'zakat_cash'.tr(),
        icon: Icons.attach_money,
        controller: _cashController,
        isDark: isDark,
        responsive: responsive,
      ),
      SizedBox(height: responsive.sp(12)),
      _buildInputCard(
        title: 'zakat_gold'.tr(),
        icon: FlutterIslamicIcons.mosque, // Use appropriate icon
        controller: _goldController,
        isDark: isDark,
        responsive: responsive,
      ),
      SizedBox(height: responsive.sp(12)),
      _buildInputCard(
        title: 'zakat_business'.tr(),
        icon: FlutterIslamicIcons.quran2, // Use appropriate icon
        controller: _businessController,
        isDark: isDark,
        responsive: responsive,
      ),
      SizedBox(height: responsive.sp(12)),
      _buildInputCard(
        title: 'zakat_liabilities'.tr(),
        icon: Icons.remove_circle_outline,
        controller: _liabilitiesController,
        isDark: isDark,
        responsive: responsive,
        isDeduction: true,
      ),
      SizedBox(height: responsive.sp(12)),
      _buildInputCard(
        title: 'zakat_gold_price'.tr(),
        icon: Icons.monetization_on_outlined,
        controller: _goldPriceController,
        isDark: isDark,
        responsive: responsive,
        suffix: 'zakat_gram'.tr(),
      ),
    ];
  }

  Widget _buildActionButtons(
    Responsive responsive,
    bool isDark,
    Color primaryColor,
  ) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _calculateZakat,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              padding: EdgeInsets.symmetric(vertical: responsive.sp(16)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(FurqanRadius.lg),
              ),
            ),
            child: Text(
              'zakat_calculate'.tr(),
              style: TextStyle(
                fontFamily: FurqanType.arabicFamily,
                fontSize: responsive.fontSize(16),
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        SizedBox(width: responsive.sp(12)),
        TextButton(
          onPressed: _reset,
          style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
          child: Text('zakat_reset'.tr()),
        ),
      ],
    );
  }

  Widget _buildHeader(bool isDark, Responsive responsive) {
    final localizedTitle = 'zakat_title'.tr();
    final hasTitle =
        localizedTitle.isNotEmpty && localizedTitle != 'zakat_title';

    return Row(
      children: [
        AppBackButton(
          onPressed: () => Navigator.of(context).pop(),
          size: responsive.iconSize(22),
          color: isDark ? const Color(0xFF6EE7B7) : FurqanColors.emeraldInk,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hasTitle ? localizedTitle : 'Zakat Calculator',
                style: TextStyle(
                  fontSize: responsive.fontSize(24),
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? const Color(0xFF6EE7B7)
                      : const Color(0xFF065F46),
                ),
              ),
              Text(
                'zakat_subtitle'.tr(),
                style: TextStyle(
                  fontSize: responsive.fontSize(14),
                  color: isDark
                      ? const Color(0xFF34D399)
                      : FurqanColors.emerald,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInputCard({
    required String title,
    required IconData icon,
    required TextEditingController controller,
    required bool isDark,
    required Responsive responsive,
    bool isDeduction = false,
    String? suffix,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(16),
        vertical: responsive.sp(8),
      ),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(FurqanRadius.lg),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(responsive.sp(8)),
            decoration: BoxDecoration(
              color: isDeduction
                  ? Colors.red.withValues(alpha: 0.1)
                  : (isDark
                        ? FurqanColors.emeraldBright.withValues(alpha: 0.1)
                        : FurqanColors.emerald.withValues(alpha: 0.1)),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isDeduction
                  ? Colors.redAccent
                  : (isDark
                        ? FurqanColors.emeraldBright
                        : FurqanColors.emerald),
              size: responsive.iconSize(20),
            ),
          ),
          SizedBox(width: responsive.sp(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: responsive.fontSize(12),
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
                Semantics(
                  label: title,
                  child: TextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: TextStyle(
                      fontSize: responsive.fontSize(16),
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    decoration: InputDecoration(
                      filled: false,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      border: InputBorder.none,
                      hintText: '0.00',
                      hintStyle: TextStyle(
                        color: isDark ? Colors.white24 : Colors.black12,
                      ),
                      suffixText: suffix,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(bool isDark, Responsive responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(responsive.sp(20)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [FurqanColors.emeraldDeep, const Color(0xFF065F46)]
              : [const Color(0xFFD1FAE5), const Color(0xFFA7F3D0)],
        ),
        borderRadius: BorderRadius.circular(FurqanRadius.xl),
        border: Border.all(
          color: isDark ? FurqanColors.emeraldBright : FurqanColors.emerald,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: FurqanColors.emeraldBright.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            _isEligible ? 'zakat_eligible'.tr() : 'zakat_not_eligible'.tr(),
            style: TextStyle(
              fontSize: responsive.fontSize(18),
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : FurqanColors.emeraldDeep,
            ),
          ),
          SizedBox(height: responsive.sp(16)),
          Text(
            _zakatPayable.toStringAsFixed(2),
            style: TextStyle(
              fontSize: responsive.fontSize(36),
              fontWeight: FontWeight.w900,
              color: isDark ? const Color(0xFF34D399) : FurqanColors.emeraldInk,
            ),
          ),
          Text(
            'zakat_result'.tr(),
            style: TextStyle(
              fontSize: responsive.fontSize(12),
              color: isDark ? Colors.white70 : const Color(0xFF065F46),
            ),
          ),
          SizedBox(height: responsive.sp(24)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildResultItem(
                label: 'zakat_wealth'.tr(),
                value: _totalWealth.toStringAsFixed(2),
                isDark: isDark,
                responsive: responsive,
              ),
              _buildResultItem(
                label: 'zakat_nisab'.tr(),
                value: _nisabThreshold.toStringAsFixed(2),
                isDark: isDark,
                responsive: responsive,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem({
    required String label,
    required String value,
    required bool isDark,
    required Responsive responsive,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: responsive.fontSize(11),
            color: isDark
                ? Colors.white60
                : const Color(0xFF065F46).withValues(alpha: 0.7),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: responsive.fontSize(16),
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : FurqanColors.emeraldDeep,
          ),
        ),
      ],
    );
  }

  Widget _buildAyahCard(bool isDark, Responsive responsive) {
    // English translation for fallback/context
    const translation =
        "Indeed, the men who practice charity and the women who practice charity and [they who] have loaned Allah a goodly loan - it will be multiplied for them, and they will have a noble reward.";

    return SpiritualVerseCard(
      isDark: isDark,
      isArabic: context.locale.languageCode == 'ar',
      verseText:
          "إِنَّ الْمُصَّدِّقِينَ وَالْمُصَّدِّقَاتِ وَأَقْرَضُوا اللَّهَ قَرْضًا حَسَنًا يُضَاعَفُ لَهُمْ وَلَهُمْ أَجْرٌ كَرِيمٌ",
      verseTranslation: translation,
      verseReferenceAr: "سورة الحديد - ١٨",
      verseReferenceEn: "Al-Hadid - 57:18",
    );
  }
}
