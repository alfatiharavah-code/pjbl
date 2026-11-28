import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Quiet neutral tag for skills and roles.
class SkillChip extends StatelessWidget {
  final String label;
  final bool highlighted;

  const SkillChip({super.key, required this.label, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primarySurface : AppColors.raised,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: highlighted ? AppColors.primary : AppColors.textSecondary,
          fontWeight: highlighted ? FontWeight.w500 : FontWeight.w400,
        ),
      ),
    );
  }
}
