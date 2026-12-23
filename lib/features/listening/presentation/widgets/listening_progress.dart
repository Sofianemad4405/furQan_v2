import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/services/audio_cubit.dart';

class ListeningProgress extends StatefulWidget {
  const ListeningProgress({super.key});
  @override
  State<ListeningProgress> createState() => _ListeningProgressState();
}

class _ListeningProgressState extends State<ListeningProgress> {
  double? _drag;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (seconds, duration) = context.select(
      (AudioCubit cubit) => (
        cubit.state.position.inSeconds,
        cubit.state.duration?.inSeconds ?? 0,
      ),
    );
    final limit = duration > 0 ? duration.toDouble() : 1.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              formatListeningTime(
                context,
                Duration(seconds: (_drag ?? seconds).toInt()),
              ),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: FurqanType.caption,
                color: Colors.grey,
              ),
            ),
            Text(
              formatListeningTime(context, Duration(seconds: duration)),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: FurqanType.caption,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        const SizedBox(height: FurqanSpace.sm),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            activeTrackColor: FurqanColors.emerald,
            inactiveTrackColor: isDark ? Colors.white10 : Colors.black12,
            thumbColor: FurqanColors.emerald,
            overlayColor: FurqanColors.emerald.withValues(alpha: 0.2),
          ),
          child: Slider(
            value: (_drag ?? seconds.toDouble()).clamp(0.0, limit),
            min: 0,
            max: limit,
            onChanged: (value) => setState(() => _drag = value),
            onChangeEnd: (value) {
              setState(() => _drag = null);
              context.read<AudioCubit>().seek(Duration(seconds: value.toInt()));
            },
          ),
        ),
      ],
    );
  }
}

String formatListeningTime(BuildContext context, Duration d) {
  final isArabic = context.locale.languageCode == 'ar';
  final m = d.inMinutes.toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  final time = "$m:$s";
  return isArabic ? toArabicDigits(time) : time;
}
