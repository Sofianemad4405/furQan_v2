import 'package:flutter/material.dart';

void showPrivacyDialog(BuildContext context, bool isDark) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: Color(0xFF10B981),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  "Privacy Policy",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection(
                    isDark,
                    "📱 Data Collection",
                    "FurQan is designed with your privacy as a priority. We collect minimal data necessary to provide you with a personalized Quran reading experience:\n\n• Reading progress and bookmarks\n• Liked ayahs and preferences\n• App settings (theme, font size, etc.)\n• Authentication information (if signed in)",
                  ),
                  _buildSection(
                    isDark,
                    "🔒 Data Storage",
                    "Your data is stored securely:\n\n• Local data is stored on your device\n• Cloud data (if signed in) is stored securely using Supabase with industry-standard encryption\n• We do not share your personal information with third parties",
                  ),
                  _buildSection(
                    isDark,
                    "🌐 Analytics",
                    "We may collect anonymous usage analytics to improve the app. This data:\n\n• Does not identify you personally\n• Helps us understand which features are most used\n• Allows us to fix bugs and improve performance",
                  ),
                  _buildSection(
                    isDark,
                    "📍 Location",
                    "We request location access only for:\n\n• Calculating accurate prayer times for your area\n• This data is not stored or transmitted to our servers",
                  ),
                  _buildSection(
                    isDark,
                    "👤 Your Rights",
                    "You have the right to:\n\n• Access your personal data\n• Delete your account and associated data\n• Export your reading progress\n• Opt out of analytics collection\n\nContact us at sofianemad4405@gmail.com for any privacy-related requests.",
                  ),
                  _buildSection(isDark, "📅 Last Updated", "January 2, 2026"),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          // Close button
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "I Understand",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildSection(bool isDark, String title, String content) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: isDark ? Colors.blueGrey[300] : Colors.black54,
          ),
        ),
      ],
    ),
  );
}
