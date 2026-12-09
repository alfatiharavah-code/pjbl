import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/skill_link_background.dart';
import '../../models/notification_model.dart';
import '../../providers/app_providers.dart';
import '../competitions/competition_detail_screen.dart';
import '../teams/team_detail_screen.dart';
import '../recruitment/team_invitations_screen.dart';
import '../profile/add_edit_certificate_screen.dart';
import '../recruitment/team_requests_screen.dart';

class NotificationsScreen extends ConsumerWidget {
  final VoidCallback? onBack;
  const NotificationsScreen({super.key, this.onBack});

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
      case AppConstants.notifCertificateVerified:
        return Icons.verified_outlined;
      case AppConstants.notifCertificateRejected:
        return Icons.workspace_premium_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case AppConstants.notifRequestAccepted:
      case AppConstants.notifInviteAccepted:
      case AppConstants.notifCertificateVerified:
        return AppColors.success;
      case AppConstants.notifRequestRejected:
      case AppConstants.notifInviteRejected:
      case AppConstants.notifCertificateRejected:
        return AppColors.danger;
      case AppConstants.notifTeamInvite:
      case AppConstants.notifJoinRequest:
        return AppColors.primary;
      default:
        return AppColors.textMuted;
    }
  }

  Future<void> _handleNotificationClick(BuildContext context, WidgetRef ref, NotificationModel notif) async {
    if (!notif.isRead) {
      ref.read(notificationServiceProvider).markAsRead(notif.notificationId).then(
            (_) => ref.invalidate(allNotificationsProvider),
            onError: (_) {},
          );
    }

    final relatedId = notif.relatedId;

    if (notif.type == AppConstants.notifTeamInvite) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const TeamInvitationsScreen()));
      return;
    }

    if (relatedId == null) return;

    if (notif.type == AppConstants.notifCertificateVerified || notif.type == AppConstants.notifCertificateRejected) {
      await _openCertificate(context, ref, relatedId);
      return;
    }

    try {
      if (notif.type == AppConstants.notifNewCompetition || notif.type == AppConstants.notifCompDeadline) {
        final comp = await ref.read(competitionServiceProvider).fetchOne(relatedId);
        if (!context.mounted) return;
        Navigator.push(context, MaterialPageRoute(builder: (_) => CompetitionDetailScreen(competition: comp)));
        return;
      }

      final team = await ref.read(teamServiceProvider).fetchOne(relatedId);
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => notif.type == AppConstants.notifJoinRequest
              ? TeamRequestsScreen(team: team)
              : TeamDetailScreen(team: team),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data terkait notifikasi ini sudah tidak tersedia.')),
      );
    }
  }

  /// Reloads the profile (to get the new review status) and opens the certificate.
  Future<void> _openCertificate(BuildContext context, WidgetRef ref, String certificateId) async {
    try {
      final me = await ref.read(profileServiceProvider).refreshMe();
      if (!context.mounted) return;
      final cert = me.certificates.where((c) => c.id == certificateId).firstOrNull;
      if (cert == null) throw StateError('missing');
      Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditCertificateScreen(certificate: cert)));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sertifikat ini sudah tidak tersedia.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifsAsync = ref.watch(allNotificationsProvider);
    final userNotifs = notifsAsync.value ?? const <NotificationModel>[];

    return SkillLinkBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: onBack != null
            ? IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: onBack)
            : null,
        title: const Text('Notifikasi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        actions: [
          if (userNotifs.any((n) => !n.isRead))
            TextButton(
              onPressed: () async {
                await ref.read(notificationServiceProvider).markAllAsRead();
                ref.invalidate(allNotificationsProvider);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Tandai Semua Dibaca', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: notifsAsync.isLoading && !notifsAsync.hasValue
          ? const Center(child: CircularProgressIndicator())
          : notifsAsync.hasError && !notifsAsync.hasValue
          ? EmptyStateWidget(
              icon: Icons.cloud_off_rounded,
              title: 'Gagal Memuat Notifikasi',
              message: notifsAsync.error.toString(),
              buttonText: 'Coba Lagi',
              onButtonPressed: () => ref.invalidate(allNotificationsProvider),
            )
          : userNotifs.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.notifications_none_rounded,
              title: 'Belum Ada Notifikasi',
              message: 'Pemberitahuan terkait lomba, tim, undangan, dan pengumuman TRPL akan muncul di sini.',
            )
          : RefreshIndicator(
              onRefresh: () => ref.refresh(allNotificationsProvider.future),
              child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: userNotifs.length,
              itemBuilder: (context, index) {
                final notif = userNotifs[index];
                final iconColor = _getColorForType(notif.type);

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: notif.isRead ? Colors.white : AppColors.primarySurface.withValues(alpha: 0.5),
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
                              color: iconColor.withValues(alpha: 0.12),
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
                                          fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.w600,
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
                                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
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
            ),
      ),
    );
  }
}
