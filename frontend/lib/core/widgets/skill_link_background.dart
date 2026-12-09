import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Signature Skill Link full-screen blue-to-cream gradient backdrop.
class SkillLinkBackground extends StatelessWidget {
  final Widget child;

  const SkillLinkBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.pageGradient,
      ),
      child: child,
    );
  }
}
