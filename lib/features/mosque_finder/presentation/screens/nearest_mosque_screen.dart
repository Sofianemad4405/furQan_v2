import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/mosque_finder/domain/entities/mosque.dart';
import 'package:furqan/features/mosque_finder/presentation/cubit/mosque_cubit.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:furqan/core/bgs/bgs.dart';

class NearestMosqueScreen extends StatelessWidget {
  const NearestMosqueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<MosqueCubit>()..findMosques(),
      child: Stack(
        children: [
          const AnimatedBackground(),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text(
                'mosque_finder_title'.tr(),
                style: const TextStyle(fontFamily: "IBM Plex Sans Arabic"),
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
                          fontFamily: "IBM Plex Sans Arabic",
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
                        const SizedBox(height: 16),
                        Text('searching_mosques'.tr()),
                      ],
                    ),
                  );
                } else if (state is MosqueError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(state.message.tr(), textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              context.read<MosqueCubit>().findMosques();
                            },
                            child: Text('retry'.tr()),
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
                            Icons.mosque_outlined,
                            size: 48,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          Text('no_mosques_found'.tr()),
                          const SizedBox(height: 16),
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
                    padding: const EdgeInsets.all(8),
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
          child: Icon(Icons.mosque, color: Colors.white),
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
