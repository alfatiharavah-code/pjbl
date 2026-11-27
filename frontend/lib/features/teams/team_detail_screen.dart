import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/custom_button.dart';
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch reactive teams to reflect member additions immediately
    final teamsAsync = ref.watch(allTeamsProvider);
    final currentTeam = (teamsAsync.value ?? ref.watch(appDatabaseProvider).allTeams)
        .firstWhere((t) => t.teamId == team.teamId, orElse: () => team);

    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.value ?? ref.watch(appDatabaseProvider).currentUser;
    final allUsers = ref.watch(appDatabaseProvider).allUsers;

    final isOwner = currentTeam.isOwner(user?.uid ?? '');
    final isMember = currentTeam.isMember(user?.uid ?? '');

    final members = allUsers.where((u) => currentTeam.memberIds.contains(u.uid)).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(currentTeam.namaTim),
        backgroundColor: Colors.white,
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
                  ref.read(appDatabaseProvider).updateTeam(
                    currentTeam.copyWith(status: AppConstants.teamStatusClosed),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Perekrutan tim ditutup.')),
                  );
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(value: 'requests', child: Text('Calon Anggota (Permintaan)')),
                const PopupMenuItem(value: 'edit', child: Text('Edit Informasi Tim')),
                const PopupMenuItem(value: 'close', child: Text('Tutup Perekrutan')),
              ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status and Category
            Row(
              children: [
                StatusBadge(status: currentTeam.status),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    currentTeam.kategori,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Team Name & Competition
            Text(
              currentTeam.namaTim,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.emoji_events_outlined, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    currentTeam.namaLomba,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Chat access for approved members
            if (isMember) ...[
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TeamChatScreen(team: currentTeam)),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded, color: Colors.white),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ruang Chat Anggota Tim',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            Text(
                              'Diskusi strategi dan koordinasi lomba bersama tim',
                              style: TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Leader actions banner
            if (isOwner) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined, color: AppColors.success, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('Anda adalah Ketua Tim ini. Kelola anggota dan tinjau permintaan.', style: TextStyle(fontSize: 12, color: Colors.green)),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => TeamRequestsScreen(team: currentTeam)),
                        );
                      },
                      child: const Text('Permintaan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Team Description
            const Text('Deskripsi Tim', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(currentTeam.deskripsi, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
            const SizedBox(height: 18),

            // Concept / Goals
            if (currentTeam.tujuanTim.isNotEmpty) ...[
              const Text('Tujuan Tim', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(currentTeam.tujuanTim, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
            ],

            if (currentTeam.ideKonsep.isNotEmpty) ...[
              const Text('Ide / Konsep Proyek', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(currentTeam.ideKonsep, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
            ],

            // Roles Needed
            const Text('Role yang Dibutuhkan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: currentTeam.rolesNeeded.map((r) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(r, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
              )).toList(),
            ),
            const SizedBox(height: 16),

            // Skills Needed
            const Text('Skill Spesifik yang Dicari', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: currentTeam.skillsNeeded.map((s) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(s, style: const TextStyle(fontSize: 11, color: AppColors.textPrimary)),
              )).toList(),
            ),
            const SizedBox(height: 24),

            // Members Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Anggota Tim (${currentTeam.currentMembersCount}/${currentTeam.maxMembers})',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                if (isOwner && !currentTeam.isFull)
                  TextButton.icon(
                    icon: const Icon(Icons.person_add, size: 16),
                    label: const Text('Undang Mahasiswa'),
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
                    title: Text(m.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('${m.npm} • TRPL ${m.angkatan}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isTeamLeader)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.amber.shade300),
                            ),
                            child: const Text('Ketua Tim', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber)),
                          )
                        else if (isOwner)
                          IconButton(
                            icon: const Icon(Icons.person_remove_outlined, color: AppColors.danger, size: 18),
                            tooltip: 'Hapus Anggota',
                            onPressed: () {
                              ref.read(appDatabaseProvider).removeTeamMember(currentTeam.teamId, m.uid);
                            },
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Join Team CTA (for non-members)
            if (!isMember && !currentTeam.isFull)
              CustomButton(
                text: 'Ajukan Permintaan Bergabung ke Tim',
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
    );
  }
}
