import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:geolocator/geolocator.dart';
import 'package:furqan/features/mosque_finder/domain/entities/mosque.dart';
import 'package:furqan/features/mosque_finder/presentation/cubit/mosque_cubit.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:furqan/core/bgs/bgs.dart';

class NearestMosqueScreen extends StatelessWidget {
  const NearestMosqueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => context.read<MosqueCubit Function()>()()..findMosques(),
      child: Stack(
        children: [
          const AnimatedBackground(),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text(
                'mosque_finder_title'.tr(),
                style: const TextStyle(fontFamily: FurqanType.arabicFamily),
              ),
              backgroundColor: Colors.transparent,
            ),
            body: BlocBuilder<MosqueCubit, MosqueState>(
              builder: (context, state) {
                if (state is MosqueInitial) {
                  return Center(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.read<MosqueCubit>().findMosques();
                      },
                      icon: const Icon(Icons.location_on),
                      label: Text(
                        'find_nearest_mosque'.tr(),
                        style: const TextStyle(
                          fontFamily: FurqanType.arabicFamily,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  );
                } else if (state is MosqueLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: FurqanSpace.lg),
                        Text('searching_mosques'.tr()),
                      ],
                    ),
                  );
                } else if (state is MosqueError) {
                  final isDark =
                      Theme.of(context).brightness == Brightness.dark;
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.red.withValues(alpha: 0.1)
                                  : Colors.red.withValues(alpha: 0.05),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              state.isPermissionError
                                  ? Icons.location_off_rounded
                                  : Icons.error_outline_rounded,
                              color: isDark ? Colors.red[300] : Colors.red[400],
                              size: 56,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            state.message.tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              fontFamily: FurqanType.arabicFamily,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: FurqanSpace.xl),
                          if (state.isPermissionError)
                            ElevatedButton.icon(
                              onPressed: () => Geolocator.openAppSettings(),
                              icon: const Icon(Icons.settings_rounded),
                              label: Text('mosque_open_settings'.tr()),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(FurqanRadius.md),
                                ),
                              ),
                            ),
                          const SizedBox(height: FurqanSpace.md),
                          OutlinedButton.icon(
                            onPressed: () {
                              context.read<MosqueCubit>().findMosques();
                            },
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text('retry'.tr()),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(FurqanRadius.md),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else if (state is MosqueLoaded) {
                  if (state.mosques.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            FlutterIslamicIcons.mosque,
                            size: 48,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: FurqanSpace.lg),
                          Text(
                            'no_mosques_found'.tr(),
                            style: TextStyle(
                              fontFamily: FurqanType.arabicFamily,
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.white70
                                  : Colors.black54,
                            ),
                          ),
                          const SizedBox(height: FurqanSpace.lg),
                          ElevatedButton(
                            onPressed: () {
                              context.read<MosqueCubit>().findMosques();
                            },
                            child: Text('search_again'.tr()),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: state.mosques.length,
                    padding: const EdgeInsets.all(FurqanSpace.sm),
                    itemBuilder: (context, index) {
                      final mosque = state.mosques[index];
                      return _MosqueItem(mosque: mosque);
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MosqueItem extends StatelessWidget {
  final Mosque mosque;

  const _MosqueItem({required this.mosque});

  Future<void> _openMap() async {
    final googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${mosque.lat},${mosque.lon}',
    );
    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      // Fallback or error handling
      debugPrint('Could not launch $googleMapsUrl');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.teal,
          child: Icon(FlutterIslamicIcons.mosque, color: Colors.white),
        ),
        title: Text(
          mosque.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'mosque_distance'.tr(
            namedArgs: {'distance': mosque.distance.toStringAsFixed(0)},
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.directions, color: Colors.blue),
          onPressed: _openMap,
          tooltip: 'get_directions'.tr(),
        ),
        onTap: _openMap,
      ),
    );
  }
}
