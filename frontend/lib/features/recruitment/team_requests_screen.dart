import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/team_model.dart';
import '../../models/team_request_model.dart';
import '../../providers/app_providers.dart';
import '../students/student_detail_screen.dart';

class TeamRequestsScreen extends ConsumerWidget {
  final TeamModel team;

  const TeamRequestsScreen({super.key, required this.team});

  Future<void> _respond(BuildContext context, WidgetRef ref, TeamRequestModel req, bool accept) async {
    try {
      final message = await ref.read(recruitmentServiceProvider).respondToRequest(req.requestId, accept: accept);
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
    final requestsAsync = ref.watch(teamRequestsProvider(team.teamId));
    final teamRequests = requestsAsync.value ?? const <TeamRequestModel>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Permintaan bergabung'),
        backgroundColor: Colors.white,
      ),
      body: requestsAsync.isLoading && !requestsAsync.hasValue
          ? const Center(child: CircularProgressIndicator())
          : requestsAsync.hasError && !requestsAsync.hasValue
          ? EmptyStateWidget(
              icon: Icons.cloud_off_rounded,
              title: 'Gagal Memuat Permintaan',
              message: requestsAsync.error.toString(),
              buttonText: 'Coba Lagi',
              onButtonPressed: () => ref.invalidate(teamRequestsProvider(team.teamId)),
            )
          : teamRequests.isEmpty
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
                final studentUser = req.applicant;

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
                                  Text(req.userName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                  Text('${req.userNpm} · TRPL ${req.userAngkatan}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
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
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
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
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 10),

                        Row(
                          children: [
                            if (studentUser != null)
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
                                onPressed: () => _respond(context, ref, req, false),
                                child: const Text('Tolak'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.success,
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () => _respond(context, ref, req, true),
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
