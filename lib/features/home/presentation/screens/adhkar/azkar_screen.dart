// import 'dart:developer';

// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:furqan/core/entities/azkar_section_entity.dart';
// import 'package:furqan/core/themes/theme_system.dart';
// import 'package:furqan/features/home/presentation/screens/adhkar/cubit/adhkar_cubit.dart';
// import 'package:furqan/features/home/presentation/screens/adhkar/widgets/azkar_list_view.dart';
// import 'package:furqan/features/home/presentation/screens/adhkar/widgets/dhikr_list_tile.dart';
// import 'package:gap/gap.dart';
// import 'package:get/get.dart' hide Trans;

// class AzkarScreen extends StatefulWidget {
//   const AzkarScreen({super.key});

//   @override
//   State<AzkarScreen> createState() => _AzkarScreenState();
// }

// class _AzkarScreenState extends State<AzkarScreen> {
//   AzkarSectionEntity? morningAzkar;
//   AzkarSectionEntity? eveningAzkar;
//   AzkarSectionEntity? postPratAzkar;
//   @override
//   void initState() {
//     super.initState();
//     context.read<AdhkarCubit>().init();
//     getAzkar("azkar_massa");
//     getAzkar("azkar_sabah");
//     getAzkar("PostPrayer_azkar");
//   }

//   Future<void> getAzkar(String category) async {
//     final result = await context.read<AdhkarCubit>().getSectionAdhkar(category);
//     setState(() {
//       if (category == "azkar_sabah") {
//         morningAzkar = result;
//         log(morningAzkar.toString());
//       } else if (category == "azkar_massa") {
//         eveningAzkar = result;
//         log(eveningAzkar.toString());
//       } else if (category == "PostPrayer_azkar") {
//         postPratAzkar = result;
//         log(postPratAzkar.toString());
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: BlocBuilder<AdhkarCubit, AdhkarState>(
//           builder: (context, state) {
//             if (state is AdhkarLoading) {
//               return const Center(child: CircularProgressIndicator());
//             }
//             if (state is AdhkarCategoriesLoaded) {
//               return Column(
//                 children: [
//                   // Header (fixed)
//                   Padding(
//                     padding: const EdgeInsets.all(16),
//                     child: Row(
//                       children: [
//                         IconButton(
//                           onPressed: () => Navigator.pop(context),
//                           icon: const Icon(Icons.arrow_back),
//                           padding: EdgeInsets.zero,
//                           alignment: Alignment.center,
//                         ),
//                         const Gap(12),

//                         /// Title + subtitle
//                         Expanded(
//                           child: Row(
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(12),
//                                 decoration: BoxDecoration(
//                                   gradient: const LinearGradient(
//                                     colors: [
//                                       Color(0xFF059669),
//                                       Color(0xFF0D9488),
//                                     ],
//                                   ),
//                                   borderRadius: BorderRadius.circular(16),
//                                 ),
//                                 child: const Icon(
//                                   Icons.menu_book_rounded,
//                                   color: Colors.white,
//                                   size: 24,
//                                 ),
//                               ),
//                               const Gap(16),

//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       "adhkar_title".tr(),
//                                       style: Theme.of(context)
//                                           .textTheme
//                                           .headlineSmall
//                                           ?.copyWith(
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                     ),
//                                     const Gap(4),
//                                     Text(
//                                       "adhkar_subtitle".tr(),
//                                       style: Theme.of(
//                                         context,
//                                       ).textTheme.bodyMedium,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   // Scrollable list
//                   Expanded(
//                     child: SingleChildScrollView(
//                       padding: const EdgeInsets.symmetric(horizontal: 8),
//                       child: Column(
//                         children: [
//                           /// Morning
//                           DhikrListTile(
//                             onTap: () {
//                               Navigator.of(context).push(
//                                 GetPageRoute(
//                                   page: () => AzkarListView(
//                                     titleTranslation: "adhkar_morning_subtitle"
//                                         .tr(),
//                                     title: "adhkar_morning_title".tr(),
//                                     azkarSectionEntity: morningAzkar,
//                                     icon:
//                                         'assets/svgs/sunrise-up-svgrepo-com.svg',
//                                   ),
//                                 ),
//                               );
//                             },
//                             title: "adhkar_morning_title".tr(),
//                             gradient: QuranAppTheme.morningAzkar,
//                             count: morningAzkar?.content.length ?? 0,
//                             icon: 'assets/svgs/sunrise-up-svgrepo-com.svg',
//                           ),
//                           const Gap(20),

//                           /// Evening
//                           DhikrListTile(
//                             onTap: () {
//                               Navigator.of(context).push(
//                                 GetPageRoute(
//                                   page: () => AzkarListView(
//                                     titleTranslation: "adhkar_evening_subtitle"
//                                         .tr(),
//                                     title: "adhkar_evening_title".tr(),
//                                     azkarSectionEntity: eveningAzkar,
//                                     icon: 'assets/svgs/moon-svgrepo-com.svg',
//                                   ),
//                                 ),
//                               );
//                             },
//                             title: "adhkar_evening_title".tr(),
//                             gradient: QuranAppTheme.nightAzkar,
//                             count: eveningAzkar?.content.length ?? 0,
//                             icon: 'assets/svgs/moon-svgrepo-com.svg',
//                           ),
//                           const Gap(20),

//                           /// After prayer
//                           DhikrListTile(
//                             onTap: () {
//                               Navigator.of(context).push(
//                                 GetPageRoute(
//                                   page: () => AzkarListView(
//                                     titleTranslation:
//                                         "adhkar_after_prayer_subtitle".tr(),
//                                     title: "adhkar_after_prayer_title".tr(),
//                                     azkarSectionEntity: postPratAzkar,
//                                     icon:
//                                         'assets/svgs/prayer-beads-svgrepo-com.svg',
//                                   ),
//                                 ),
//                               );
//                             },
//                             title: "adhkar_after_prayer_title".tr(),
//                             gradient: QuranAppTheme.afterPrayerAzkar,
//                             count: postPratAzkar?.content.length ?? 0,
//                             icon: 'assets/svgs/prayer-beads-svgrepo-com.svg',
//                           ),
//                           const Gap(24),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             }
//             if (state is AdhkarLoading) {
//               return const Center(child: CircularProgressIndicator());
//             }
//             if (state is AdhkarError) {
//               return Center(child: Text(state.message));
//             }
//             return const SizedBox();
//           },
//         ),
//       ),
//     );
//   }
// }
