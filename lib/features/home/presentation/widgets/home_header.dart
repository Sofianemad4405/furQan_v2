// import 'dart:developer';

// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:furqan/core/di/get_it_service.dart';
// import 'package:furqan/core/services/prefs.dart';
// import 'package:furqan/core/themes/theme_system.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:furqan/core/dumb/home/presentation/cubit/user_progress_cubit.dart';
// import 'package:gap/gap.dart';

// class HomeHeader extends StatefulWidget {
//   const HomeHeader({super.key});

//   @override
//   State<HomeHeader> createState() => _HomeHeaderState();
// }

// class _HomeHeaderState extends State<HomeHeader> {
//   String? userName;
//   String? userPhoto;
//   String? userEmail;
//   @override
//   void initState() {
//     super.initState();
//     getUserData();
//   }

//   Future<void> getUserData() async {
//     final prefs = sl<Prefs>();
//     final name = prefs.name;
//     final photo = prefs.photo;
//     final email = prefs.email;
//     log("my name $name");

//     setState(() {
//       userName = name;
//       userPhoto = photo;
//       userEmail = email;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<UserProgressCubit, UserProgresState>(
//       builder: (context, state) {
//         if (state is UserProgressLoaded) {
//           // userPhoto = state.userProgress.profileImage;
//           // userName = state.userProgress.userName;
//         }
//         return Row(
//           children: [
//             ///Welcome
//             _buildWelcome(context, userName),

//             const Spacer(),

//             ///Avatar Image
//             (userPhoto == null || userPhoto!.isEmpty)
//                 ? _buildHolderImg(userName, context)
//                 : _buildUserRealImg(userPhoto),
//           ],
//         );
//       },
//     );
//   }
// }

// Widget _buildHolderImg(String? userName, BuildContext context) {
//   return Container(
//     width: 40,
//     height: 40,
//     decoration: const BoxDecoration(
//       color: Color(0xff00B377),
//       shape: BoxShape.circle,
//     ),
//     child: Center(
//       child: Text(
//         (userName != null && userName.isNotEmpty)
//             ? userName.substring(0, 1).toUpperCase()
//             : 'U',
//         style: Theme.of(
//           context,
//         ).textTheme.titleLarge?.copyWith(color: Colors.white),
//       ),
//     ),
//   );
// }

// Widget _buildUserRealImg(String? userPhoto) {
//   return CircleAvatar(radius: 20, backgroundImage: NetworkImage(userPhoto!));
// }

// Widget _buildWelcome(BuildContext context, String? userName) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(
//         "home_welcome_back".tr(namedArgs: {"name": userName ?? "User"}),
//         style: Theme.of(context).textTheme.headlineSmall,
//         maxLines: 5,
//       ),
//       const Gap(10),
//       Text(
//         "home_subtitle".tr(),
//         style: Theme.of(
//           context,
//         ).textTheme.bodyMedium?.copyWith(color: QuranAppTheme.gray200),
//       ),
//     ],
//   );
// }
