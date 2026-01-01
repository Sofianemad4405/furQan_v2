import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah.dart';
import 'package:furqan/core/dumb/reading/domain/entities/verse.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// A beautifully designed Islamic verse card that can be shared as an image
class ShareableVerseCard extends StatelessWidget {
  final Verse verse;
  final Surah surah;
  final int
  displayVerseNumber; // The verse number to display (1-indexed for user)
  final bool isBasmala;
  final GlobalKey repaintBoundaryKey;

  const ShareableVerseCard({
    super.key,
    required this.verse,
    required this.surah,
    required this.displayVerseNumber,
    required this.repaintBoundaryKey,
    this.isBasmala = false,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: repaintBoundaryKey,
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F3D3E), // Deep teal
              Color(0xFF1A5F5E), // Medium teal
              Color(0xFF2D8B8A), // Light teal
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F3D3E).withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top decorative border
            _buildDecorativeBorder(),
            const SizedBox(height: 24),

            // Surah name and verse number header
            _buildHeader(),
            const SizedBox(height: 20),

            // Main verse text (Arabic)
            _buildVerseText(),
            const SizedBox(height: 20),

            // Translation
            _buildTranslation(),
            const SizedBox(height: 24),

            // Bottom decorative border
            _buildDecorativeBorder(),
            const SizedBox(height: 16),

            // App branding
            _buildBranding(),
          ],
        ),
      ),
    );
  }

  Widget _buildDecorativeBorder() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFFD4AF37).withOpacity(0.8), // Gold
                  const Color(0xFFD4AF37), // Gold
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Islamic star pattern
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFD4AF37), width: 2),
          ),
          child: const Icon(
            Icons.auto_awesome,
            color: Color(0xFFD4AF37),
            size: 16,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFD4AF37), // Gold
                  const Color(0xFFD4AF37).withOpacity(0.8), // Gold
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFD4AF37).withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Surah name
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                surah.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'سورة ${surah.name}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                  fontFamily: 'Amiri',
                ),
              ),
            ],
          ),
          // Verse number badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFD4AF37), Color(0xFFB8860B)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isBasmala
                  ? 'بسملة'
                  : 'آية ${_toArabicNumber(displayVerseNumber)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFamily: 'Amiri',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerseText() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      child: Text(
        verse.text,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontFamily: 'Amiri',
          height: 1.8,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTranslation() {
    if (verse.translation.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.translate,
                color: Colors.white.withOpacity(0.6),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'Translation',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            verse.translation,
            textAlign: TextAlign.left,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              height: 1.6,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranding() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.auto_stories_rounded,
          color: Colors.white.withOpacity(0.5),
          size: 16,
        ),
        const SizedBox(width: 8),
        Text(
          'Shared via FurQan',
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _toArabicNumber(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((digit) {
      final index = int.tryParse(digit);
      return index != null ? arabicDigits[index] : digit;
    }).join();
  }
}

/// Utility class to capture and share verse cards
class VerseShareUtils {
  /// Captures the widget and shares it as an image
  static Future<void> shareVerse({
    required GlobalKey repaintBoundaryKey,
    required Surah surah,
    required int verseNumber,
    required bool isBasmala,
  }) async {
    try {
      // Get the render object
      final boundary =
          repaintBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception('Could not capture verse card');
      }

      // Capture the image
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        throw Exception('Could not convert image to bytes');
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      // Save to temp directory
      final tempDir = await getTemporaryDirectory();
      final fileName =
          'verse_${surah.index}_${verseNumber}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(pngBytes);

      // Create share text
      final shareText = isBasmala
          ? 'Basmala from Surah ${surah.name}'
          : 'Verse $verseNumber from Surah ${surah.name}';

      // Share the image using SharePlus
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: shareText,
          subject: 'Quran Verse - FurQan App',
        ),
      );
    } catch (e) {
      rethrow;
    }
  }
}
