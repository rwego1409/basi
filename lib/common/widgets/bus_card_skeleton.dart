import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class BusCardSkeleton extends StatelessWidget {
  const BusCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer.zone(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Container(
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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bus header with icon, name, company, and price
              Row(
                children: [
                  // Icon placeholder
                  Bone.circle(size: 60),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone.text(words: 2),
                        const SizedBox(height: 4),
                        Bone.text(words: 2),
                        const SizedBox(height: 8),
                        Bone.text(words: 3),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Bone.text(words: 1),
                      const SizedBox(height: 8),
                      Bone.square(size: 40),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: const Color(0xFFE5E7EB), height: 1),
              const SizedBox(height: 12),
              
              // Trip info section
              Bone.text(words: 4),
              const SizedBox(height: 8),
              Bone.text(words: 4),
              const SizedBox(height: 12),
              
              // Bottom info row
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone.text(words: 2),
                        const SizedBox(height: 4),
                        Bone.text(words: 2),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone.text(words: 2),
                        const SizedBox(height: 4),
                        Bone.text(words: 2),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(width: 60, child: Bone.button()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
