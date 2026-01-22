                // Main Card
                // Container(
                //   margin: const EdgeInsets.symmetric(horizontal: 24),
                //   height: MediaQuery.of(context).size.height * 0.55,
                //   decoration: BoxDecoration(
                //     color: isDark
                //         ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                //         : Colors.white.withValues(alpha: 0.8),
                //     borderRadius: BorderRadius.circular(32),
                //     border: Border.all(
                //       color: isDark
                //           ? Colors.white.withValues(alpha: 0.1)
                //           : Colors.white,
                //     ),
                //     boxShadow: [
                //       BoxShadow(
                //         color: Colors.black.withValues(alpha: 0.1),
                //         blurRadius: 20,
                //         offset: const Offset(0, 10),
                //       ),
                //     ],
                //   ),
                //   child: ClipRRect(
                //     borderRadius: BorderRadius.circular(32),
                //     child: BackdropFilter(
                //       filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                //       child: Padding(
                //         padding: const EdgeInsets.all(24),
                //         child: Column(
                //           children: [
                //             // Header
                //             Row(
                //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //               children: [
                //                 Icon(
                //                   Icons.share_outlined,
                //                   color: isDark
                //                       ? Colors.white54
                //                       : Colors.black45,
                //                 ),
                //                 Row(
                //                   children: [
                //                     Text(
                //                       widget.surah.surahName,
                //                       style: TextStyle(
                //                         fontWeight: FontWeight.bold,
                //                         color: isDark
                //                             ? Colors.white
                //                             : Colors.black,
                //                       ),
                //                     ),
                //                     const SizedBox(width: 8),
                //                     Container(
                //                       padding: const EdgeInsets.symmetric(
                //                         horizontal: 8,
                //                         vertical: 2,
                //                       ),
                //                       decoration: BoxDecoration(
                //                         color: const Color(0xFF059669),
                //                         borderRadius: BorderRadius.circular(8),
                //                       ),
                //                       child: Text(
                //                         "$_currentAyah",
                //                         style: const TextStyle(
                //                           color: Colors.white,
                //                           fontSize: 10,
                //                           fontWeight: FontWeight.bold,
                //                         ),
                //                       ),
                //                     ),
                //                   ],
                //                 ),
                //                 GestureDetector(
                //                   onTap: () =>
                //                       setState(() => _isLiked = !_isLiked),
                //                   child: Icon(
                //                     _isLiked
                //                         ? Icons.favorite
                //                         : Icons.favorite_border,
                //                     color: _isLiked
                //                         ? Colors.red
                //                         : (isDark
                //                               ? Colors.white54
                //                               : Colors.black45),
                //                   ),
                //                 ),
                //               ],
                //             ),
                //             const Spacer(),
                //             // Text
                //             const Text(
                //               "بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ",
                //               textAlign: TextAlign.center,
                //               textDirection: TextDirection.rtl,
                //               style: TextStyle(
                //                 fontFamily: 'Amiri',
                //                 fontSize: 32,
                //                 height: 1.8,
                //                 fontWeight: FontWeight.bold,
                //               ),
                //             ),
                //             const Spacer(),
                //             // Controls
                //             Row(
                //               mainAxisAlignment: MainAxisAlignment.center,
                //               children: [
                //                 _reciterAvatar(recitersImgs[0]),
                //                 const SizedBox(width: 20),
                //                 GestureDetector(
                //                   onTap: () =>
                //                       setState(() => _isPlaying = !_isPlaying),
                //                   child: Container(
                //                     width: 56,
                //                     height: 56,
                //                     decoration: BoxDecoration(
                //                       color: const Color(0xFF059669),
                //                       shape: BoxShape.circle,
                //                       boxShadow: [
                //                         BoxShadow(
                //                           color: const Color(
                //                             0xFF059669,
                //                           ).withValues(alpha: 0.4),
                //                           blurRadius: 10,
                //                         ),
                //                       ],
                //                     ),
                //                     child: Icon(
                //                       _isPlaying
                //                           ? Icons.pause_rounded
                //                           : Icons.play_arrow_rounded,
                //                       color: Colors.white,
                //                       size: 32,
                //                     ),
                //                   ),
                //                 ),
                //                 const SizedBox(width: 20),
                //                 Icon(
                //                   Icons.translate_rounded,
                //                   color: isDark
                //                       ? Colors.white54
                //                       : Colors.black45,
                //                 ),
                //               ],
                //             ),
                //             const SizedBox(height: 16),
                //             Divider(
                //               color: isDark ? Colors.white10 : Colors.black12,
                //             ),
                //             const SizedBox(height: 16),
                //             Text(
                //               "In the name of Allah, the Entirely Merciful, the Especially Merciful.",
                //               textAlign: TextAlign.center,
                //               style: TextStyle(
                //                 fontSize: 14,
                //                 color: isDark
                //                     ? Colors.blueGrey[200]
                //                     : Colors.blueGrey[600],
                //               ),
                //             ),
                //           ],
                //         ),
                //       ),
                //     ),
                //   ),
                // ),