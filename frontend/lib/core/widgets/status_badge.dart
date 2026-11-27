import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;
  final EdgeInsets padding;

  const StatusBadge({
    super.key,
    required this.status,
    this.fontSize = 11,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor, icon) = _getColorsAndIcon(status);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 1, color: textColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              status,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color, IconData?) _getColorsAndIcon(String st) {
    final lower = st.toLowerCase();

    // Accepted / Open / Searching
    if (lower == AppConstants.statusAccepted ||
        lower == 'accepted' ||
        lower == 'diterima' ||
        lower == AppConstants.teamStatusSearching.toLowerCase() ||
        lower == AppConstants.compStatusOpen.toLowerCase() ||
        lower == 'aktif' ||
        lower == 'active') {
      return (AppColors.successLight, AppColors.success, Icons.check_circle_outline);
    }

    // Rejected / Closed / Full
    if (lower == AppConstants.statusRejected ||
        lower == 'rejected' ||
        lower == 'ditolak' ||
        lower == AppConstants.teamStatusFull.toLowerCase() ||
        lower == AppConstants.compStatusClosed.toLowerCase() ||
        lower == AppConstants.teamStatusClosed.toLowerCase()) {
      return (AppColors.dangerLight, AppColors.danger, Icons.cancel_outlined);
    }

    // Pending / Ending soon / Almost full
    if (lower == AppConstants.statusPending ||
        lower == 'pending' ||
        lower == 'menunggu' ||
        lower == AppConstants.teamStatusAlmostFull.toLowerCase() ||
        lower == AppConstants.compStatusEndingSoon.toLowerCase()) {
      return (AppColors.warningLight, AppColors.warning, Icons.access_time);
    }

    // Skill level / Info / Finished
    if (lower == 'advanced' || lower == 'tinggi') {
      return (const Color(0xFFEDE9FE), AppColors.accent, Icons.stars);
    }
    if (lower == 'intermediate' || lower == 'menengah') {
      return (AppColors.primarySurface, AppColors.primary, Icons.trending_up);
    }
    if (lower == 'beginner' || lower == 'dasar') {
      return (const Color(0xFFF1F5F9), AppColors.textSecondary, Icons.school_outlined);
    }

    return (const Color(0xFFF1F5F9), AppColors.textSecondary, null);
  }
}
