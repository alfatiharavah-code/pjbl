import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../models/notification_model.dart';
import '../../providers/app_providers.dart';
import '../competitions/competition_detail_screen.dart';
import '../teams/team_detail_screen.dart';
import '../recruitment/team_invitations_screen.dart';
import '../recruitment/team_requests_screen.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _getIconForType(String type) {
    switch (type) {
      case AppConstants.notifTeamInvite:
        return Icons.mail_outline_rounded;
      case AppConstants.notifJoinRequest:
        return Icons.person_add_alt_1_outlined;
      case AppConstants.notifRequestAccepted:
      case AppConstants.notifInviteAccepted:
        return Icons.check_circle_outline_rounded;
      case AppConstants.notifRequestRejected:
      case AppConstants.notifInviteRejected:
        return Icons.cancel_outlined;
      case AppConstants.notifNewCompetition:
        return Icons.emoji_events_outlined;
      case AppConstants.notifCompDeadline:
        return Icons.timer_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case AppConstants.notifRequestAccepted:
      case AppConstants.notifInviteAccepted:
        return AppColors.success;
      case AppConstants.notifRequestRejected:
      case AppConstants.notifInviteRejected:
        return AppColors.danger;
      case AppConstants.notifTeamInvite:
      case AppConstants.notifJoinRequest:
        return AppColors.primary;
      case AppConstants.notifNewCompetition:
        return Colors.amber.shade700;
      default:
        return AppColors.secondary;
    }
  }

  void _handleNotificationClick(BuildContext context, WidgetRef ref, NotificationModel notif) {
    ref.read(appDatabaseProvider).markNotificationAsRead(notif.notificationId);

    final db = ref.read(appDatabaseProvider);

    if (notif.relatedId != null) {
      if (notif.type == AppConstants.notifNewCompetition || notif.type == AppConstants.notifCompDeadline) {
        final comp = db.allCompetitions.cast<dynamic>().firstWhere(
          (c) => c.competitionId == notif.relatedId,
          orElse: () => null,
        );
        if (comp != null) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => CompetitionDetailScreen(competition: comp)));
          return;
        }
      }

      final team = db.allTeams.cast<dynamic>().firstWhere(
        (t) => t.teamId == notif.relatedId,
        orElse: () => null,
      );
      if (team != null) {
        if (notif.type == AppConstants.notifJoinRequest) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => TeamRequestsScreen(team: team)));
        } else {
          Navigator.push(context, MaterialPageRoute(builder: (_) => TeamDetailScreen(team: team)));
        }
        return;
      }
    }

    if (notif.type == AppConstants.notifTeamInvite) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const TeamInvitationsScreen()));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appDatabaseProvider).currentUser;
    final notifsAsync = ref.watch(allNotificationsProvider);
    final allNotifs = notifsAsync.value ?? ref.watch(appDatabaseProvider).allNotifications;
    final userNotifs = allNotifs.where((n) => n.receiverId == user?.uid).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifikasi'),
        backgroundColor: Colors.white,
        actions: [
          if (userNotifs.any((n) => !n.isRead))
            TextButton(
              onPressed: () {
                if (user != null) {
                  ref.read(appDatabaseProvider).markAllNotificationsAsRead(user.uid);
                }
              },
              child: const Text('Tandai Semua Dibaca', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: userNotifs.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.notifications_none_rounded,
              title: 'Belum Ada Notifikasi',
              message: 'Pemberitahuan terkait lomba, tim, undangan, dan pengumuman TRPL akan muncul di sini.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: userNotifs.length,
              itemBuilder: (context, index) {
                final notif = userNotifs[index];
                final iconColor = _getColorForType(notif.type);

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: notif.isRead ? Colors.white : AppColors.primarySurface.withOpacity(0.5),
                  child: InkWell(
                    onTap: () => _handleNotificationClick(context, ref, notif),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: iconColor.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(_getIconForType(notif.type), color: iconColor, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notif.title,
                                        style: TextStyle(
                                          fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.bold,
                                          fontSize: 13,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (!notif.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  notif.body,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  AppFormatters.timeAgo(notif.createdAt),
                                  style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
