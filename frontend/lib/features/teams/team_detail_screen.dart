import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/member_slots.dart';
import '../../core/widgets/skill_chip.dart';
import '../../core/widgets/skill_link_background.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/team_model.dart';
import '../../providers/app_providers.dart';
import '../chat/team_chat_screen.dart';
import '../recruitment/join_request_dialog.dart';
import '../recruitment/team_requests_screen.dart';
import '../students/search_students_screen.dart';
import 'create_team_screen.dart';

class TeamDetailScreen extends ConsumerWidget {
  final TeamModel team;

  const TeamDetailScreen({super.key, required this.team});

  Future<void> _runAction(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
    String successMessage,
  ) async {
    try {
      await action();
      refreshTeamData(ref);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _confirmAndDelete(BuildContext context, WidgetRef ref, TeamModel team) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus tim?'),
        content: Text('Tim ${team.namaTim} beserta chat dan riwayat rekrutmennya akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(teamServiceProvider).delete(team.teamId);
      refreshTeamData(ref);
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tim ${team.namaTim} dihapus.')));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Fresh data from the API; fall back to the team passed in while loading.
    final currentTeam = ref.watch(teamDetailProvider(team.teamId)).value ?? team;

    final user = ref.watch(currentUserProvider);

    final isOwner = currentTeam.isOwner(user?.uid ?? '');
    final isMember = currentTeam.isMember(user?.uid ?? '');

    final members = currentTeam.members.map((m) => m.user).toList();

    return SkillLinkBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Detail tim', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
        actions: [
          if (isOwner)
            PopupMenuButton<String>(
              onSelected: (val) {
                if (val == 'edit') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CreateTeamScreen(teamToEdit: currentTeam)),
                  );
                } else if (val == 'requests') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TeamRequestsScreen(team: currentTeam)),
                  );
                } else if (val == 'close') {
                  _runAction(
                    context,
                    ref,
                    () => ref.read(teamServiceProvider).updateStatus(currentTeam.teamId, AppConstants.teamStatusClosed),
                    'Perekrutan tim ditutup.',
                  );
                } else if (val == 'open') {
                  _runAction(
                    context,
                    ref,
                    () => ref.read(teamServiceProvider).updateStatus(currentTeam.teamId, AppConstants.teamStatusSearching),
                    'Perekrutan tim dibuka kembali.',
                  );
                } else if (val == 'delete') {
                  _confirmAndDelete(context, ref, currentTeam);
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(value: 'requests', child: Text('Permintaan bergabung')),
                const PopupMenuItem(value: 'edit', child: Text('Edit informasi tim')),
                if (currentTeam.status == AppConstants.teamStatusClosed)
                  const PopupMenuItem(value: 'open', child: Text('Buka kembali perekrutan'))
                else
                  const PopupMenuItem(value: 'close', child: Text('Tutup perekrutan')),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Hapus tim', style: TextStyle(color: AppColors.danger)),
                ),
              ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currentTeam.namaTim,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.2),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${currentTeam.namaLomba} · ${currentTeam.kategori}',
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: AppColors.primary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      StatusBadge(status: currentTeam.status),
                      const SizedBox(width: 16),
                      MemberSlots(filled: currentTeam.currentMembersCount, max: currentTeam.maxMembers),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Chat access for approved members
            if (isMember) ...[
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primary),
                  title: const Text('Chat tim'),
                  subtitle: const Text('Diskusi dan koordinasi lomba bersama anggota'),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TeamChatScreen(team: currentTeam)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Leader shortcut
            if (isOwner) ...[
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: const Icon(Icons.inbox_outlined, color: AppColors.textSecondary),
                  title: const Text('Permintaan bergabung'),
                  subtitle: const Text('Kamu ketua tim ini'),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TeamRequestsScreen(team: currentTeam)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),

            // Team Description
            const Text('Tentang tim', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(currentTeam.deskripsi, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
            const SizedBox(height: 18),

            // Concept / Goals
            if (currentTeam.tujuanTim.isNotEmpty) ...[
              const Text('Target', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              Text(currentTeam.tujuanTim, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
            ],

            if (currentTeam.ideKonsep.isNotEmpty) ...[
              const Text('Konsep proyek', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              Text(currentTeam.ideKonsep, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
            ],

            // Roles Needed
            const Text('Role dibutuhkan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final r in currentTeam.rolesNeeded) SkillChip(label: r, highlighted: true)],
            ),
            const SizedBox(height: 16),

            // Skills Needed
            const Text('Skill dicari', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final skill in currentTeam.skillsNeeded) SkillChip(label: skill)],
            ),
            const SizedBox(height: 24),

            // Members Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Anggota',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                if (isOwner && !currentTeam.isFull)
                  TextButton.icon(
                    icon: const Icon(Icons.person_add, size: 16),
                    label: const Text('Undang'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SearchStudentsScreen()),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: members.length,
              itemBuilder: (context, index) {
                final m = members[index];
                final isTeamLeader = m.uid == currentTeam.ownerId;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: AppAvatar(name: m.nama, imageUrl: m.fotoProfil, radius: 20),
                    title: Text(m.nama, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    subtitle: Text('${m.npm} · TRPL ${m.angkatan}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isTeamLeader)
                          const Text('Ketua Tim', style: TextStyle(fontSize: 12, color: AppColors.textMuted))
                        else if (isOwner)
                          IconButton(
                            icon: const Icon(Icons.person_remove_outlined, color: AppColors.danger, size: 18),
                            tooltip: 'Hapus Anggota',
                            onPressed: () => _runAction(
                              context,
                              ref,
                              () => ref.read(teamServiceProvider).removeMember(currentTeam.teamId, m.uid),
                              '${m.nama} dikeluarkan dari tim.',
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Leave team (members other than the leader)
            if (isMember && !isOwner)
              OutlinedButton.icon(
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Keluar dari tim'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: () => _runAction(
                  context,
                  ref,
                  () => ref.read(teamServiceProvider).leave(currentTeam.teamId),
                  'Anda telah keluar dari tim ${currentTeam.namaTim}.',
                ),
              ),

            // Join Team CTA (for non-members)
            if (!isMember && currentTeam.isRecruiting)
              CustomButton(
                width: double.infinity,
                text: 'Ajukan bergabung',
                icon: Icons.person_add_alt_1_rounded,
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => JoinRequestDialog(team: currentTeam),
                  );
                },
              ),
          ],
        ),
      ),
      ),
    );
  }
}
