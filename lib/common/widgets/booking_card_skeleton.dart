import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class BookingCardSkeleton extends StatelessWidget {
  const BookingCardSkeleton({super.key});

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
            // Booking ID and Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Bone.text(words: 2),
                    const SizedBox(height: 8),
                    Bone.text(words: 3),
                  ],
                ),
                Bone.button(width: 80),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: const Color(0xFFE5E7EB), height: 1),
            const SizedBox(height: 16),
            
            // Route info
            Bone.text(words: 4),
            const SizedBox(height: 12),
            
            // Date and Time
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Bone.text(words: 1),
                      const SizedBox(height: 8),
                      Bone.text(words: 2),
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
                      Bone.text(words: 2),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Passenger count and amount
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
                      Bone.text(words: 2),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Action buttons
            Row(
              children: [
                Expanded(child: Bone.button()),
                const SizedBox(width: 12),
                Expanded(child: Bone.button()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
