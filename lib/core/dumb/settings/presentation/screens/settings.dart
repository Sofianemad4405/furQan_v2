import 'package:flutter/material.dart';
import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final String fontSize;
  final Function(String) onFontSizeChanged;

  const SettingsScreen({
    super.key,
    required this.toggleTheme,
    required this.fontSize,
    required this.onFontSizeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Navigation State
  String _activeTab = 'general'; // 'general' or 'liked'
  bool _isEditingProfile = false;

  // Settings State
  bool _autoPlay = true;
  bool _showTrans = true;
  bool _notifPrayer = true;
  bool _notifReading = false;
  bool _notifDaily = true;

  // Mock Liked Data
  final List<Map<String, dynamic>> _likedAyahs = [
    {
      'id': 1,
      'surah': "Al-Fatiha",
      'ayah': 1,
      'text': "بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ",
      'trans':
          "In the name of Allah, the Entirely Merciful, the Especially Merciful.",
      'expanded': false,
    },
    {
      'id': 2,
      'surah': "Al-Ikhlas",
      'ayah': 1,
      'text': "قُلْ هُوَ ٱللَّهُ أَحَدٌ",
      'trans': "Say, He is Allah, [who is] One.",
      'expanded': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Determine colors based on theme passed from parent
    final isDark = context.watch<ThemeCubit>().isDarkMood();
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subTextColor = isDark ? Colors.blueGrey[400] : Colors.blueGrey[500];
    final cardColor = isDark
        ? const Color(0xFF0F172A).withOpacity(0.5)
        : Colors.white;
    final borderColor = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.black.withOpacity(0.05);

    // If Editing Profile, show that view instead
    if (_isEditingProfile) {
      return _buildEditProfileView(
        isDark,
        textColor,
        subTextColor!,
        cardColor,
        borderColor,
      );
    }

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent, // Handle bg in parent or Stack
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              "Settings",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 24),

            // Custom Tab Bar
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  _buildTabButton("General", _activeTab == 'general', isDark),
                  _buildTabButton("Liked", _activeTab == 'liked', isDark),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tab Content
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _activeTab == 'general'
                  ? _buildGeneralTab(
                      isDark,
                      textColor,
                      subTextColor!,
                      cardColor,
                      borderColor,
                    )
                  : _buildLikedTab(
                      isDark,
                      textColor,
                      subTextColor!,
                      cardColor,
                      borderColor,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // --- TABS CONTENT ---

  Widget _buildGeneralTab(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
  ) {
    return Column(
      key: const ValueKey('general'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Profile Card
        GestureDetector(
          onTap: () => setState(() => _isEditingProfile = true),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: isDark
                  ? const LinearGradient(
                      colors: [Color(0xFF312E81), Color(0xFF0F172A)],
                    ) // Indigo to Slate
                  : const LinearGradient(colors: [Colors.white, Colors.white]),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(8),
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(24),
              ),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF10B981),
                          width: 2,
                        ),
                        image: const DecorationImage(
                          image: NetworkImage(
                            'https://i.pravatar.cc/150?img=11',
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "User Name",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          Text(
                            "Member since Jan 2024",
                            style: TextStyle(fontSize: 12, color: subTextColor),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: subTextColor,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildMiniStat(
                        Icons.local_fire_department_rounded,
                        "12 Days Streak",
                        Colors.orange,
                        isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMiniStat(
                        Icons.star_rounded,
                        "1.2k Hasanat",
                        Colors.amber,
                        isDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),

        // Preferences Section
        _buildSectionTitle("PREFERENCES", subTextColor),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              _buildSwitchRow(
                "Dark Mode",
                isDark,
                (v) => widget.toggleTheme(),
                isDark,
                textColor,
              ),
              _buildDivider(isDark),
              _buildSwitchRow(
                "Auto Play Audio",
                _autoPlay,
                (v) => setState(() => _autoPlay = v),
                isDark,
                textColor,
              ),
              _buildDivider(isDark),
              _buildSwitchRow(
                "Show Translation",
                _showTrans,
                (v) => setState(() => _showTrans = v),
                isDark,
                textColor,
              ),
              _buildDivider(isDark),
              // Font Size
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Font Size",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? Colors.blueGrey[200]
                            : Colors.blueGrey[800],
                      ),
                    ),
                    Row(
                      children: ['small', 'medium', 'large'].map((s) {
                        bool isSelected = widget.fontSize == s;
                        return GestureDetector(
                          onTap: () => widget.onFontSizeChanged(s),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF10B981)
                                  : (isDark
                                        ? Colors.white.withOpacity(0.05)
                                        : Colors.grey[200]),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              s.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : subTextColor,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Notifications Section
        _buildSectionTitle("NOTIFICATIONS", subTextColor),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              _buildSwitchRow(
                "Prayer Times",
                _notifPrayer,
                (v) => setState(() => _notifPrayer = v),
                isDark,
                textColor,
              ),
              _buildDivider(isDark),
              _buildSwitchRow(
                "Reading Reminders",
                _notifReading,
                (v) => setState(() => _notifReading = v),
                isDark,
                textColor,
              ),
              _buildDivider(isDark),
              _buildSwitchRow(
                "Daily Challenges",
                _notifDaily,
                (v) => setState(() => _notifDaily = v),
                isDark,
                textColor,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Quick Actions Grid
        _buildSectionTitle("QUICK ACTIONS", subTextColor),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.2,
          children: [
            _buildQuickActionBtn(
              "Liked Ayahs",
              Icons.favorite_rounded,
              [Colors.pinkAccent, Colors.pink],
              () => setState(() => _activeTab = 'liked'),
            ),
            _buildQuickActionBtn(
              "Feedback",
              Icons.chat_bubble_rounded,
              [Colors.blue, Colors.lightBlue],
              () => _showFeedbackDialog(context, isDark),
            ),
            _buildQuickActionBtn("Rate App", Icons.star_rounded, [
              Colors.amber,
              Colors.orange,
            ], () => _showRateDialog(context, isDark)),
            _buildQuickActionBtn(
              "Privacy Policy",
              Icons.shield_rounded,
              [Colors.teal, Colors.tealAccent],
              () => _showPrivacyDialog(context, isDark),
            ),
            _buildQuickActionBtn("About", Icons.info_rounded, [
              Colors.indigo,
              Colors.purple,
            ], () => _showAboutDialog(context, isDark)),
            _buildQuickActionBtn(
              "Sign Out",
              Icons.logout_rounded,
              [Colors.blueGrey, Colors.grey],
              () => _showSignOutDialog(context, isDark),
              isDestructive: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLikedTab(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
  ) {
    if (_likedAyahs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Column(
            children: [
              Icon(
                Icons.favorite_border_rounded,
                size: 48,
                color: subTextColor,
              ),
              const SizedBox(height: 16),
              Text(
                "No Liked Ayahs",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              Text(
                "Ayahs you like will appear here.",
                style: TextStyle(fontSize: 12, color: subTextColor),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      key: const ValueKey('liked'),
      children: _likedAyahs.map((ayah) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "${ayah['surah']} • ${ayah['ayah']}",
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _likedAyahs.removeWhere(
                          (element) => element['id'] == ayah['id'],
                        );
                      });
                    },
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: subTextColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                ayah['text'],
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  height: 1.8,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 16),
              if (ayah['expanded']) ...[
                Divider(color: borderColor),
                const SizedBox(height: 8),
                Text(
                  ayah['trans'],
                  style: TextStyle(
                    fontSize: 14,
                    color: subTextColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              GestureDetector(
                onTap: () {
                  setState(() {
                    final index = _likedAyahs.indexOf(ayah);
                    _likedAyahs[index]['expanded'] =
                        !_likedAyahs[index]['expanded'];
                  });
                },
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ayah['expanded']
                            ? "Hide Translation"
                            : "Show Translation",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: subTextColor,
                        ),
                      ),
                      Icon(
                        ayah['expanded']
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: subTextColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // --- EDIT PROFILE VIEW ---

  Widget _buildEditProfileView(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
  ) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _isEditingProfile = false),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: borderColor),
                      ),
                      child: Icon(Icons.arrow_back, color: textColor),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    "Edit Profile",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Avatar Edit
              Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF10B981),
                        width: 3,
                      ),
                      image: const DecorationImage(
                        image: NetworkImage('https://i.pravatar.cc/150?img=11'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Fields
              _buildTextField(
                "Name",
                "User Name",
                isDark,
                borderColor,
                textColor,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                "Email",
                "user@example.com",
                isDark,
                borderColor,
                textColor,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                "Bio",
                "Seeking peace.",
                isDark,
                borderColor,
                textColor,
              ),
              const SizedBox(height: 32),

              // Stats Row in Edit
              Row(
                children: [
                  Expanded(
                    child: _buildEditStat(
                      Icons.star_rounded,
                      "1.2k",
                      "Hasanat",
                      Colors.amber,
                      isDark,
                      cardColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildEditStat(
                      Icons.local_fire_department_rounded,
                      "12",
                      "Streak",
                      Colors.orange,
                      isDark,
                      cardColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildEditStat(
                      Icons.menu_book_rounded,
                      "145",
                      "Surahs",
                      Colors.blue,
                      isDark,
                      cardColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          setState(() => _isEditingProfile = false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: borderColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Cancel",
                        style: TextStyle(color: subTextColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          setState(() => _isEditingProfile = false),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF10B981),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Save",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET BUILDERS & HELPERS ---

  Widget _buildTabButton(String label, bool isActive, bool isDark) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = label.toLowerCase()),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? (isDark ? const Color(0xFF10B981) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                    ),
                  ]
                : [],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isActive
                  ? (isDark ? Colors.white : const Color(0xFF10B981))
                  : (isDark ? Colors.blueGrey[400] : Colors.blueGrey[600]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String label, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditStat(
    IconData icon,
    String val,
    String label,
    Color color,
    bool isDark,
    Color bgColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            val,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white54 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          color: color,
        ),
      ),
    );
  }

  Widget _buildSwitchRow(
    String label,
    bool value,
    Function(bool) onChanged,
    bool isDark,
    Color textColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.blueGrey[200] : Colors.blueGrey[800],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF10B981),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      color: isDark ? Colors.white10 : Colors.grey.shade200,
    );
  }

  Widget _buildQuickActionBtn(
    String label,
    IconData icon,
    List<Color> gradient,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDestructive
              ? null
              : (Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.white),
          gradient: isDestructive
              ? const LinearGradient(colors: [Colors.black54, Colors.black87])
              : null, // Dark gradient for signout
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white10
                : Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isDestructive) // Icon background for non-destructive
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: gradient),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: Colors.white),
              )
            else
              Icon(icon, size: 20, color: Colors.redAccent),

            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDestructive
                    ? Colors.redAccent
                    : (Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    String initialValue,
    bool isDark,
    Color borderColor,
    Color textColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white54 : Colors.black54,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: initialValue,
          style: TextStyle(color: textColor),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF10B981)),
            ),
          ),
        ),
      ],
    );
  }

  // --- DIALOGS ---

  void _showFeedbackDialog(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _buildBottomSheetContainer(
        ctx,
        isDark,
        "Send Feedback",
        Column(
          children: [
            Row(
              children: [
                _buildChip(
                  "Bug Report",
                  Icons.bug_report_rounded,
                  true,
                  isDark,
                ),
                const SizedBox(width: 8),
                _buildChip("Feature", Icons.lightbulb_outline, false, isDark),
                const SizedBox(width: 8),
                _buildChip("Other", Icons.chat_bubble_outline, false, isDark),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Tell us more...",
                hintStyle: TextStyle(
                  color: isDark ? Colors.white30 : Colors.black38,
                ),
                filled: true,
                fillColor: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: _btnStyle(),
                child: const Text("Submit Feedback"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRateDialog(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _buildBottomSheetContainer(
        ctx,
        isDark,
        "Rate App",
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (index) => Icon(
                  Icons.star_rounded,
                  size: 40,
                  color: index < 4
                      ? Colors.amber
                      : (isDark ? Colors.white24 : Colors.black12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              maxLines: 2,
              decoration: InputDecoration(
                hintText: "Leave a comment (optional)",
                hintStyle: TextStyle(
                  color: isDark ? Colors.white30 : Colors.black38,
                ),
                filled: true,
                fillColor: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: _btnStyle(),
                child: const Text("Submit Review"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF10B981), width: 2),
                  image: const DecorationImage(
                    image: NetworkImage('https://i.pravatar.cc/150?img=68'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Ahmed Ali",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const Text(
                "LEAD DEVELOPER",
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Color(0xFF10B981),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Passionate about building digital experiences that connect hearts to the Quran.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.blueGrey[200] : Colors.blueGrey[600],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _socialIcon(Icons.code, isDark),
                  const SizedBox(width: 24),
                  _socialIcon(Icons.alternate_email, isDark),
                  const SizedBox(width: 24),
                  _socialIcon(Icons.mail_outline, isDark),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                "v1.0.0 • Made with ❤️",
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        title: Text(
          "Privacy Policy",
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
        ),
        content: Text(
          "We do not collect personal usage data. Your progress is stored locally on your device.",
          style: TextStyle(
            color: isDark ? Colors.blueGrey[200] : Colors.black87,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        title: Text(
          "Sign Out",
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
        ),
        content: Text(
          "Are you sure you want to sign out?",
          style: TextStyle(
            color: isDark ? Colors.blueGrey[200] : Colors.black87,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Sign Out", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Helper Widgets for Dialogs
  Widget _buildBottomSheetContainer(
    BuildContext context,
    bool isDark,
    String title,
    Widget content,
  ) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.close,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }

  Widget _buildChip(String label, IconData icon, bool isActive, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF10B981)
              : (isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100]),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isActive
                  ? Colors.white
                  : (isDark ? Colors.white70 : Colors.black54),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isActive
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _socialIcon(IconData icon, bool isDark) {
    return Icon(
      icon,
      color: isDark ? Colors.blueGrey[200] : Colors.blueGrey[600],
      size: 24,
    );
  }

  ButtonStyle _btnStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF10B981),
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
