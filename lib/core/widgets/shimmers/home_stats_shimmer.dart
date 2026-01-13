import 'package:flutter/material.dart';
import 'package:furqan/core/widgets/shimmers/shimmer_container.dart';

class HomeStatsShimmer extends StatelessWidget {
  const HomeStatsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildShimmerCard()),
        const SizedBox(width: 12),
        Expanded(child: _buildShimmerCard()),
        const SizedBox(width: 12),
        Expanded(child: _buildShimmerCard()),
      ],
    );
  }

  Widget _buildShimmerCard() {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ShimmerContainer(height: 24, width: 24, borderRadius: 8),
          SizedBox(height: 8),
          ShimmerContainer(height: 12, width: 60, borderRadius: 4),
          SizedBox(height: 4),
          ShimmerContainer(height: 20, width: 40, borderRadius: 4),
        ],
      ),
    );
  }
}
