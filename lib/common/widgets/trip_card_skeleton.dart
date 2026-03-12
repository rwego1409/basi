import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class TripCardSkeleton extends StatelessWidget {
  const TripCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer.zone(
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // From → To route with timeline
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Bone.text(words: 2),
                      const SizedBox(height: 8),
                      Bone.text(words: 1),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Bone.circle(size: 40),
                    const SizedBox(height: 8),
                    Bone.text(words: 1),
                  ],
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Bone.text(words: 2),
                      const SizedBox(height: 8),
                      Bone.text(words: 1),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: const Color(0xFFE5E7EB), height: 1),
            const SizedBox(height: 16),
            
            // Trip details (distance, duration, buses, price)
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Bone.text(words: 1),
                      const SizedBox(height: 8),
                      Bone.text(words: 1),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Bone.text(words: 1),
                      const SizedBox(height: 8),
                      Bone.text(words: 1),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Bone.text(words: 1),
                      const SizedBox(height: 8),
                      Bone.text(words: 1),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Book button
            Bone.button(width: double.infinity),
          ],
        ),
      ),
    );
  }
}
