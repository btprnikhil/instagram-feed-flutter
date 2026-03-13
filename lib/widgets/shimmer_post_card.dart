// lib/widgets/shimmer_post_card.dart

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer skeleton that mirrors the exact layout of a real PostCard.
/// Shown during the initial 1.5-second loading delay.
class ShimmerPostCard extends StatelessWidget {
  const ShimmerPostCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE0E0E0),
      highlightColor:
          isDark ? const Color(0xFF3A3A3A) : const Color(0xFFF5F5F5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                // Avatar
                const _Box(width: 36, height: 36, isCircle: true),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _Box(width: 120, height: 12),
                    SizedBox(height: 5),
                    _Box(width: 80, height: 10),
                  ],
                ),
              ],
            ),
          ),
          // Image
          AspectRatio(
            aspectRatio: 1,
            child: Container(color: Colors.white),
          ),
          // Action row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: const [
                _Box(width: 26, height: 26),
                SizedBox(width: 16),
                _Box(width: 26, height: 26),
                SizedBox(width: 16),
                _Box(width: 26, height: 26),
                Spacer(),
                _Box(width: 26, height: 26),
              ],
            ),
          ),
          // Like count
          const Padding(
            padding: EdgeInsets.only(left: 12),
            child: _Box(width: 80, height: 12),
          ),
          const SizedBox(height: 6),
          // Caption line 1
          const Padding(
            padding: EdgeInsets.only(left: 12),
            child: _Box(width: double.infinity, height: 12),
          ),
          const SizedBox(height: 5),
          // Caption line 2
          const Padding(
            padding: EdgeInsets.only(left: 12, right: 80),
            child: _Box(width: double.infinity, height: 12),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  final double width;
  final double height;
  final bool isCircle;
  const _Box({required this.width, required this.height, this.isCircle = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: isCircle
            ? BorderRadius.circular(height / 2)
            : BorderRadius.circular(4),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      ),
    );
  }
}
