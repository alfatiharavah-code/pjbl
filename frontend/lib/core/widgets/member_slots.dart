import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Signature detail: a team's capacity as member slots, filled ● and open ○.
///
/// Used everywhere a team's member count appears (same as the admin portal).
class MemberSlots extends StatelessWidget {
  final int filled;
  final int max;
  final bool showLabel;

  const MemberSlots({super.key, required this.filled, required this.max, this.showLabel = true});

  @override
  Widget build(BuildContext context) {
    final taken = filled.clamp(0, max);

    return Semantics(
      label: '$taken dari $max slot anggota terisi',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < max; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < taken ? AppColors.textSecondary : Colors.transparent,
                border: i < taken ? null : Border.all(color: const Color(0xFFA3ABB9), width: 1.2),
              ),
            ),
          ],
          if (showLabel) ...[
            const SizedBox(width: 8),
            Text(
              '$taken/$max',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
