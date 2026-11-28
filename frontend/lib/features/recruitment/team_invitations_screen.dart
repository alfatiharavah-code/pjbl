import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/team_invitation_model.dart';
import '../../providers/app_providers.dart';
import '../teams/team_detail_screen.dart';

class TeamInvitationsScreen extends ConsumerWidget {
  const TeamInvitationsScreen({super.key});

  Future<void> _respond(BuildContext context, WidgetRef ref, TeamInvitationModel inv, bool accept) async {
    try {
      final message = await ref.read(recruitmentServiceProvider).respondToInvitation(inv.invitationId, accept: accept);
      refreshTeamData(ref);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: accept ? AppColors.success : null),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invitationsAsync = ref.watch(myInvitationsProvider);
    final invitations = invitationsAsync.value ?? const <TeamInvitationModel>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Undangan masuk'),
        backgroundColor: Colors.white,
      ),
      body: invitationsAsync.isLoading && !invitationsAsync.hasValue
          ? const Center(child: CircularProgressIndicator())
          : invitationsAsync.hasError && !invitationsAsync.hasValue
          ? EmptyStateWidget(
              icon: Icons.cloud_off_rounded,
              title: 'Gagal Memuat Undangan',
              message: invitationsAsync.error.toString(),
              buttonText: 'Coba Lagi',
              onButtonPressed: () => ref.invalidate(myInvitationsProvider),
            )
          : invitations.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.mark_email_unread_outlined,
              title: 'Tidak Ada Undangan Masuk',
              message: 'Ketua tim lomba akan mengirimkan undangan ke sini ketika mereka membutuhkan keahlian Anda.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: invitations.length,
              itemBuilder: (context, index) {
                final inv = invitations[index];
                final team = inv.team;

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    inv.teamName,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                                  ),
                                  Text(
                                    'Pengundang: ${inv.senderName}',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            StatusBadge(status: inv.status),
                          ],
                        ),
                        const SizedBox(height: 10),

                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Ditawari Role: ${inv.roleOffered}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
                          ),
                        ),
                        const SizedBox(height: 8),

                        Text(
                          '"${inv.message}"',
                          style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 10),

                        Text(
                          'Diterima: ${AppFormatters.timeAgo(inv.createdAt)}',
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 10),

                        Row(
                          children: [
                            if (team != null)
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => TeamDetailScreen(team: team)),
                                  );
                                },
                                child: const Text('Detail Tim', style: TextStyle(fontSize: 12)),
                              ),
                            const Spacer(),

                            if (inv.isPending) ...[
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.danger,
                                  side: const BorderSide(color: AppColors.danger),
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () => _respond(context, ref, inv, false),
                                child: const Text('Tolak'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.success,
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () => _respond(context, ref, inv, true),
                                child: const Text('Terima & Gabung'),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
