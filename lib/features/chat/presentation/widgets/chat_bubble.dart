import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final DateTime timestamp;
  final String? imageUrl;
  final String? audioUrl;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isUser,
    required this.timestamp,
    this.imageUrl,
    this.audioUrl,
  });

  // Parse message to extract parts (text and Quran verses)
  List<MessagePart> _parseMessage(String text) {
    final List<MessagePart> parts = [];
    final regex = RegExp(r'<quran>(.*?)</quran>', dotAll: true);
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      // Add regular text before this Quran verse
      if (match.start > lastEnd) {
        final regularText = text.substring(lastEnd, match.start).trim();
        if (regularText.isNotEmpty) {
          parts.add(MessagePart(content: regularText, isQuran: false));
        }
      }

      // Add the Quran verse
      final quranText = match.group(1)?.trim() ?? '';
      if (quranText.isNotEmpty) {
        parts.add(MessagePart(content: quranText, isQuran: true));
      }

      lastEnd = match.end;
    }

    // Add remaining regular text
    if (lastEnd < text.length) {
      final regularText = text.substring(lastEnd).trim();
      if (regularText.isNotEmpty) {
        parts.add(MessagePart(content: regularText, isQuran: false));
      }
    }

    // If no parts were found, treat the whole message as regular text
    if (parts.isEmpty && text.isNotEmpty) {
      parts.add(MessagePart(content: text, isQuran: false));
    }

    return parts;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final messageParts = _parseMessage(message);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85,
        ),
        decoration: BoxDecoration(
          color: isUser ? theme.primaryColor : Colors.grey[200],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(16),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: isUser
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.end,
            children: [
              // Image if present
              if (imageUrl != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image),
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // Audio if present
              if (audioUrl != null) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        color: isUser ? Colors.white : Colors.black87,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'chat_audio_message'.tr(),
                        style: TextStyle(
                          color: isUser ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // Message content with embedded Quran containers
              ...messageParts.asMap().entries.map((entry) {
                final index = entry.key;
                final part = entry.value;

                if (part.isQuran) {
                  // Quran verse in beautiful container
                  return Padding(
                    padding: EdgeInsets.only(
                      top: index == 0 ? 0 : 8,
                      bottom: index == messageParts.length - 1 ? 0 : 8,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF0D7377).withValues(alpha: 0.15),
                            const Color(0xFF14FFEC).withValues(alpha: 0.1),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF0D7377).withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          // Decorative top icon
                          const Icon(
                            Iconsax.book_1,
                            color: Color(0xFF0D7377),
                            size: 20,
                          ),
                          const SizedBox(height: 12),
                          // Quran text
                          SelectableText(
                            part.content,
                            textAlign: TextAlign.center,
                            textDirection: ui.TextDirection.rtl,
                            style: const TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 22,
                              height: 2.0,
                              color: Color(0xFF0D7377),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Decorative bottom line
                          Container(
                            width: 60,
                            height: 2,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF0D7377).withValues(alpha: 0.3),
                                  const Color(0xFF14FFEC).withValues(alpha: 0.5),
                                  const Color(0xFF0D7377).withValues(alpha: 0.3),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  // Regular text
                  return Padding(
                    padding: EdgeInsets.only(
                      top: index == 0 ? 0 : 4,
                      bottom: index == messageParts.length - 1 ? 0 : 4,
                    ),
                    child: SelectableText(
                      part.content,
                      textDirection: isUser
                          ? getDirection(part.content) // Auto-detect for user
                          : ui.TextDirection.rtl, // Always RTL for bot
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black87,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  );
                }
              }),

              const SizedBox(height: 4),

              // Timestamp
              Align(
                alignment: isUser
                    ? Alignment.bottomRight
                    : Alignment.bottomLeft,
                child: SelectableText(
                  DateFormat('hh:mm a').format(timestamp),
                  style: TextStyle(
                    color: isUser ? Colors.white70 : Colors.black54,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Helper class to represent a part of the message
class MessagePart {
  final String content;
  final bool isQuran;

  MessagePart({required this.content, required this.isQuran});
}

// Auto-detect text direction based on first character
ui.TextDirection getDirection(String text) {
  if (text.trim().isEmpty) return ui.TextDirection.ltr;

  // Arabic Unicode range (includes Arabic letters and characters)
  final arabicRegex = RegExp(r'[\u0600-\u06FF]');

  // Check if the first character is Arabic
  final trimmedText = text.trim();
  if (trimmedText.isNotEmpty && arabicRegex.hasMatch(trimmedText[0])) {
    return ui.TextDirection.rtl;
  }

  return ui.TextDirection.ltr;
}
