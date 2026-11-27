import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/team_model.dart';
import '../../providers/app_providers.dart';
import '../students/student_detail_screen.dart';

class TeamRequestsScreen extends ConsumerWidget {
  final TeamModel team;

  const TeamRequestsScreen({super.key, required this.team});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(allRequestsProvider);
    final allRequests = requestsAsync.value ?? ref.watch(appDatabaseProvider).allRequests;
    final teamRequests = allRequests.where((r) => r.teamId == team.teamId).toList();
    final allUsers = ref.watch(appDatabaseProvider).allUsers;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Permintaan Bergabung (${team.namaTim})'),
        backgroundColor: Colors.white,
      ),
      body: teamRequests.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.inbox_outlined,
              title: 'Belum Ada Permintaan',
              message: 'Belum ada mahasiswa yang mengajukan diri untuk bergabung ke tim ini.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: teamRequests.length,
              itemBuilder: (context, index) {
                final req = teamRequests[index];
                final studentUser = allUsers.firstWhere(
                  (u) => u.uid == req.userId,
                  orElse: () => allUsers.first,
                );

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AppAvatar(name: req.userName, imageUrl: req.userAvatar, radius: 22),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(req.userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  Text('${req.userNpm} • TRPL ${req.userAngkatan}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            StatusBadge(status: req.status),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Melamar sebagai: ${req.userRole}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ),
                        const SizedBox(height: 8),

                        Text(
                          '"${req.message}"',
                          style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 10),

                        Text(
                          'Diajukan: ${AppFormatters.timeAgo(req.createdAt)}',
                          style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 10),

                        Row(
                          children: [
                            TextButton.icon(
                              icon: const Icon(Icons.person_search, size: 16),
                              label: const Text('Lihat Profil', style: TextStyle(fontSize: 12)),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => StudentDetailScreen(student: studentUser)),
                                );
                              },
                            ),
                            const Spacer(),

                            if (req.isPending) ...[
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.danger,
                                  side: const BorderSide(color: AppColors.danger),
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () {
                                  ref.read(appDatabaseProvider).respondJoinRequest(req.requestId, false);
                                },
                                child: const Text('Tolak'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.success,
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () {
                                  ref.read(appDatabaseProvider).respondJoinRequest(req.requestId, true);
                                },
                                child: const Text('Terima'),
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
