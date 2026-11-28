import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

/// Status as a small colored dot followed by plain text.
///
/// The dot carries the meaning (green open/accepted, amber pending,
/// red closed/rejected); the text stays in the secondary text color so a
/// list full of statuses still reads calmly.
class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;
  final EdgeInsets padding;

  const StatusBadge({
    super.key,
    required this.status,
    this.fontSize = 12,
    this.padding = EdgeInsets.zero,
  });

  static const Map<String, String> _labels = {
    'pending': 'Menunggu',
    'accepted': 'Diterima',
    'rejected': 'Ditolak',
    'cancelled': 'Dibatalkan',
    'active': 'Aktif',
  };

  @override
  Widget build(BuildContext context) {
    final dot = _dotColor(status.toLowerCase());

    return Padding(
      padding: padding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot != null) ...[
            Container(width: 6, height: 6, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              _labels[status.toLowerCase()] ?? status,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textSecondary, fontSize: fontSize < 12 ? 12 : fontSize),
            ),
          ),
        ],
      ),
    );
  }

  Color? _dotColor(String lower) {
    if (lower == AppConstants.statusAccepted ||
        lower == 'diterima' ||
        lower == 'aktif' ||
        lower == 'active' ||
        lower == 'anggota' ||
        lower == AppConstants.teamStatusSearching.toLowerCase() ||
        lower == AppConstants.compStatusOpen.toLowerCase()) {
      return const Color(0xFF22A355);
    }

    if (lower == AppConstants.statusRejected ||
        lower == 'ditolak' ||
        lower == AppConstants.compStatusClosed.toLowerCase() ||
        lower == AppConstants.teamStatusClosed.toLowerCase()) {
      return AppColors.danger;
    }

    if (lower == AppConstants.statusPending ||
        lower == 'menunggu' ||
        lower == AppConstants.teamStatusAlmostFull.toLowerCase() ||
        lower == AppConstants.compStatusEndingSoon.toLowerCase()) {
      return const Color(0xFFE59A0B);
    }

    if (lower == AppConstants.teamStatusFull.toLowerCase() ||
        lower == AppConstants.compStatusUpcoming.toLowerCase() ||
        lower == AppConstants.compStatusOngoing.toLowerCase()) {
      return AppColors.primary;
    }

    // Skill levels and anything else: plain text, no dot.
    if (lower == 'advanced' || lower == 'intermediate' || lower == 'beginner') return null;

    return const Color(0xFF9AA3B2);
  }
}
