import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/entities/azkar_section_entity.dart';
import 'package:furqan/core/themes/theme_system.dart';
import 'package:furqan/features/home/presentation/screens/adhkar/cubit/adhkar_cubit.dart';
import 'package:furqan/features/home/presentation/screens/adhkar/widgets/azkar_list_view.dart';
import 'package:furqan/features/home/presentation/screens/adhkar/widgets/dhikr_list_tile.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart' hide Trans;

class AzkarScreen extends StatefulWidget {
  const AzkarScreen({super.key});

  @override
  State<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends State<AzkarScreen> {
  AzkarSectionEntity? morningAzkar;
  AzkarSectionEntity? eveningAzkar;
  AzkarSectionEntity? postPratAzkar;
  @override
  void initState() {
    super.initState();
    context.read<AdhkarCubit>().init();
    getAzkar("azkar_massa");
    getAzkar("azkar_sabah");
    getAzkar("PostPrayer_azkar");
  }

  Future<void> getAzkar(String category) async {
    final result = await context.read<AdhkarCubit>().getSectionAdhkar(category);
    setState(() {
      if (category == "azkar_sabah") {
        morningAzkar = result;
      } else if (category == "azkar_massa") {
        eveningAzkar = result;
      } else if (category == "PostPrayer_azkar") {
        postPratAzkar = result;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AdhkarCubit, AdhkarState>(
          builder: (context, state) {
            if (state is AdhkarLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is AdhkarCategoriesLoaded) {
              return Column(
                children: [
                  SizedBox(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.arrow_back),
                          ),
                          const Gap(20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "navigation.adhkar".tr(),
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                              const Gap(5),
                              Text(
                                "adhkar.title".tr(),
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Gap(20),

                  ///Azkar Elsaba7
                  DhikrListTile(
                    onTap: () {
                      Navigator.of(context).push(
                        GetPageRoute(
                          page: () => AzkarListView(
                            titleTranslation: "adhkar.morning".tr(),
                            azkarSectionEntity: morningAzkar,
                            icon: 'assets/svgs/sunrise-up-svgrepo-com.svg',
                          ),
                        ),
                      );
                    },
                    title: "adhkar.morning".tr(),
                    gradient: QuranAppTheme.morningAzkar,
                    count: morningAzkar?.content.length ?? 0,
                    icon: 'assets/svgs/sunrise-up-svgrepo-com.svg',
                  ),

                  const Gap(20),

                  ///Azkar Elmasaa
                  DhikrListTile(
                    onTap: () {
                      Navigator.of(context).push(
                        GetPageRoute(
                          page: () => AzkarListView(
                            titleTranslation: "adhkar.evening".tr(),
                            azkarSectionEntity: eveningAzkar,
                            icon: 'assets/svgs/moon-svgrepo-com.svg',
                          ),
                        ),
                      );
                    },
                    title: "adhkar.evening".tr(),
                    gradient: QuranAppTheme.nightAzkar,
                    count: eveningAzkar?.content.length ?? 0,
                    icon: 'assets/svgs/moon-svgrepo-com.svg',
                  ),
                  const Gap(20),

                  ///Azkar Elmasaa
                  DhikrListTile(
                    onTap: () {
                      Navigator.of(context).push(
                        GetPageRoute(
                          page: () => AzkarListView(
                            titleTranslation: "adhkar.afterPrayer".tr(),
                            azkarSectionEntity: postPratAzkar,
                            icon: 'assets/svgs/prayer-beads-svgrepo-com.svg',
                          ),
                        ),
                      );
                    },
                    title: "adhkar.afterPrayer".tr(),
                    gradient: QuranAppTheme.afterPrayerAzkar,
                    count: postPratAzkar?.content.length ?? 0,
                    icon: 'assets/svgs/prayer-beads-svgrepo-com.svg',
                  ),
                ],
              );
            }
            if (state is AdhkarLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is AdhkarError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
