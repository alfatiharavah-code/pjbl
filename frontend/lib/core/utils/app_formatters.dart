import 'package:intl/intl.dart';

class AppFormatters {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy', 'id_ID');
  static final DateFormat _timeFormat = DateFormat('HH:mm', 'id_ID');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

  static String formatDate(DateTime? date) {
    if (date == null) return '-';
    try {
      return _dateFormat.format(date);
    } catch (_) {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  static String formatTime(DateTime? date) {
    if (date == null) return '-';
    try {
      return _timeFormat.format(date);
    } catch (_) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
  }

  static String formatDateTime(DateTime? date) {
    if (date == null) return '-';
    try {
      return _dateTimeFormat.format(date);
    } catch (_) {
      return '${formatDate(date)} ${formatTime(date)}';
    }
  }

  static String timeAgo(DateTime? date) {
    if (date == null) return '-';
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Baru saja';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} mnt lalu';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} jam lalu';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari lalu';
    } else {
      return formatDate(date);
    }
  }

  static String daysRemaining(DateTime? deadline) {
    if (deadline == null) return '';
    final now = DateTime.now();
    final diff = deadline.difference(now);
    if (diff.isNegative) {
      return 'Berakhir';
    }
    if (diff.inDays == 0) {
      return 'Hari ini';
    }
    return '${diff.inDays} hari lagi';
  }

  /// A deadline only turns red when it is close enough to act on.
  static bool isDeadlineUrgent(DateTime? deadline) {
    if (deadline == null) return false;
    final days = deadline.difference(DateTime.now()).inDays;
    return days >= 0 && days <= 7;
  }
}
