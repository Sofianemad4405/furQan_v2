import 'package:flutter/material.dart';
import 'package:furqan/core/widgets/shimmers/shimmer_container.dart';
import 'package:gap/gap.dart';

class ReadingSurahShimmer extends StatelessWidget {
  const ReadingSurahShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            height: 90,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: ShimmerContainer(height: 90)),
                Gap(10),
                Expanded(child: ShimmerContainer(height: 90)),
                Gap(10),
                Expanded(child: ShimmerContainer(height: 90)),
              ],
            ),
          ),
          const Gap(30),

          // Bismillah
          const Center(
            child: ShimmerContainer(height: 40, width: 200, borderRadius: 8),
          ),
          const Gap(30),

          // Verses
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            separatorBuilder: (context, index) => const Gap(20),
            itemBuilder: (context, index) {
              return const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Verse header (number/actions)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ShimmerContainer(height: 30, width: 40, borderRadius: 15),
                      Row(
                        children: [
                          ShimmerContainer(
                            height: 30,
                            width: 30,
                            borderRadius: 15,
                          ),
                          Gap(10),
                          ShimmerContainer(
                            height: 30,
                            width: 30,
                            borderRadius: 15,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Gap(10),
                  // Arabic Text
                  ShimmerContainer(
                    height: 40,
                    width: double.infinity,
                    borderRadius: 8,
                  ),
                  Gap(8),
                  ShimmerContainer(height: 40, width: 250, borderRadius: 8),
                  Gap(16),
                  // Translation
                  ShimmerContainer(
                    height: 16,
                    width: double.infinity,
                    borderRadius: 4,
                  ),
                  Gap(4),
                  ShimmerContainer(height: 16, width: 200, borderRadius: 4),
                ],
              );
            },
          ),
          const Gap(50),
        ],
      ),
    );
  }
}
