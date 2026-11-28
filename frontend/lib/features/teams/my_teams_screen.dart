import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/member_slots.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/team_invitation_model.dart';
import '../../models/team_model.dart';
import '../../models/team_request_model.dart';
import '../../providers/app_providers.dart';
import 'team_detail_screen.dart';
import 'create_team_screen.dart';
import '../chat/team_chat_screen.dart';
import '../recruitment/team_requests_screen.dart';
import '../recruitment/team_invitations_screen.dart';

class MyTeamsScreen extends ConsumerWidget {
  const MyTeamsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final myTeamsAsync = ref.watch(myTeamsProvider);
    final myTeams = myTeamsAsync.value ?? const <TeamModel>[];
    final pendingRequests = ref.watch(pendingRequestsForMyTeamsProvider).value ?? const <TeamRequestModel>[];
    final invitations = ref.watch(myInvitationsProvider).value ?? const <TeamInvitationModel>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tim saya'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
            tooltip: 'Buat Tim',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateTeamScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          refreshTeamData(ref);
          await ref.read(myTeamsProvider.future).catchError((_) => const <TeamModel>[]);
        },
        child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          // Quick shortcuts to Invites & Requests
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TeamInvitationsScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.mail_outline, size: 18, color: AppColors.primary),
                            const Spacer(),
                            if (invitations.any((i) => i.isPending))
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(10)),
                                child: Text('${invitations.where((i) => i.isPending).length}', style: const TextStyle(color: Colors.white, fontSize: 11)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text('Undangan Masuk', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                        Text('${invitations.length} total', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () {
                    if (myTeams.any((t) => t.isOwner(user?.uid ?? ''))) {
                      // Open the team that has pending requests first.
                      final ownedTeams = myTeams.where((t) => t.isOwner(user?.uid ?? '')).toList();
                      final ownedTeam = ownedTeams.firstWhere(
                        (t) => pendingRequests.any((r) => r.teamId == t.teamId),
                        orElse: () => ownedTeams.first,
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => TeamRequestsScreen(team: ownedTeam)),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Anda belum memiliki tim yang diketuai.')),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.person_add_alt_outlined, size: 18, color: AppColors.secondary),
                            const Spacer(),
                            if (pendingRequests.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(10)),
                                child: Text('${pendingRequests.length}', style: const TextStyle(color: Colors.white, fontSize: 11)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text('Permintaan Gabung', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                        Text('${pendingRequests.length} menunggu', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          const Text('Daftar Tim yang Diikuti', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),

          if (myTeamsAsync.isLoading && !myTeamsAsync.hasValue)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (myTeamsAsync.hasError && !myTeamsAsync.hasValue)
            EmptyStateWidget(
              icon: Icons.cloud_off_rounded,
              title: 'Gagal Memuat Tim',
              message: myTeamsAsync.error.toString(),
              buttonText: 'Coba Lagi',
              onButtonPressed: () => ref.invalidate(myTeamsProvider),
            )
          else if (myTeams.isEmpty)
            EmptyStateWidget(
              icon: Icons.hub_outlined,
              title: 'Belum Tergabung dalam Tim',
              message: 'Anda belum membuat tim atau diterima dalam tim lomba mana pun.',
              buttonText: 'Buat Tim Sekarang',
              onButtonPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateTeamScreen()),
                );
              },
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: myTeams.length,
              itemBuilder: (context, index) {
                final team = myTeams[index];
                final isLeader = team.isOwner(user?.uid ?? '');

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(team.namaTim, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                                  Text(team.namaLomba, style: const TextStyle(fontSize: 11, color: AppColors.primary)),
                                ],
                              ),
                            ),
                            if (isLeader)
                              const Text('Ketua', style: TextStyle(fontSize: 12, color: AppColors.textMuted))
                            else
                              const StatusBadge(status: 'Anggota', fontSize: 11),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            MemberSlots(filled: team.currentMembersCount, max: team.maxMembers),
                            const Spacer(),
                            // Chat Button
                            IconButton(
                              icon: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primary),
                              tooltip: 'Buka Chat Tim',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => TeamChatScreen(team: team)),
                                );
                              },
                            ),
                            // Detail Button
                            IconButton(
                              icon: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => TeamDetailScreen(team: team)),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      ),
    );
  }
}
