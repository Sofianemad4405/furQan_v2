import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class AvatarUpload extends StatelessWidget {
  const AvatarUpload({
    super.key,
    required this.imageUrl,
    required this.onImageSelected,
    this.userName,
  });

  final String? imageUrl;
  final VoidCallback onImageSelected;
  final String? userName;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;
    final bool isLocalFile =
        hasImage &&
        (imageUrl!.startsWith('/') || imageUrl!.startsWith('file://'));
    final isArabic = context.locale.languageCode == 'ar';

    return GestureDetector(
      onTap: onImageSelected,
      child: Stack(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: hasImage ? null : FurqanColors.emeraldBright,
              border: Border.all(color: FurqanColors.emeraldBright, width: 3),
              image: hasImage
                  ? DecorationImage(
                      image: isLocalFile
                          ? FileImage(
                                  File(imageUrl!.replaceFirst('file://', '')),
                                )
                                as ImageProvider
                          : NetworkImage(imageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: !hasImage
                ? Center(
                    child: Text(
                      (userName != null && userName!.isNotEmpty)
                          ? userName!.substring(0, 1).toUpperCase()
                          : 'U',
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        fontFamily: isArabic ? FurqanType.arabicFamily : null,
                        color: Colors.white,
                      ),
                    ),
                  )
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(FurqanSpace.sm),
              decoration: const BoxDecoration(
                color: FurqanColors.emeraldBright,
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
    );
  }
}
