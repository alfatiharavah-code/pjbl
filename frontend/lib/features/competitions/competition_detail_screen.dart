import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/competition_model.dart';
import '../../providers/app_providers.dart';
import '../teams/create_team_screen.dart';
import '../admin/add_edit_competition_screen.dart';

class CompetitionDetailScreen extends ConsumerWidget {
  final CompetitionModel competition;

  const CompetitionDetailScreen({super.key, required this.competition});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.value ?? ref.watch(appDatabaseProvider).currentUser;
    final isBookmarked = user?.bookmarkedCompetitionIds.contains(competition.competitionId) ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Kompetisi'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(
              isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isBookmarked ? AppColors.primary : AppColors.textPrimary,
            ),
            tooltip: 'Simpan Lomba',
            onPressed: () {
              ref.read(appDatabaseProvider).toggleBookmarkCompetition(competition.competitionId);
            },
          ),
          if (user?.isAdmin == true)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Lomba',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddEditCompetitionScreen(competition: competition)),
                );
              },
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
                StatusBadge(status: competition.status),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Tingkat ${competition.tingkat}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Competition Title
            Text(
              competition.nama,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Penyelenggara: ${competition.penyelenggara}',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),

            // Important Dates Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  _buildDateRow(Icons.calendar_today_outlined, 'Pendaftaran Dibuka', AppFormatters.formatDate(competition.tanggalMulai)),
                  const Divider(height: 18),
                  _buildDateRow(Icons.timer_outlined, 'Batas Pendaftaran', AppFormatters.formatDate(competition.deadline), isHighlight: true),
                  const Divider(height: 18),
                  _buildDateRow(Icons.event_available_outlined, 'Pelaksanaan Lomba', AppFormatters.formatDate(competition.tanggalPelaksanaan)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Description
            const Text('Deskripsi Kompetisi', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(
              competition.deskripsi,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 20),

            // Hadiah / Penghargaan
            if (competition.hadiah.isNotEmpty) ...[
              const Text('Hadiah & Penghargaan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7).withOpacity(0.4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.workspace_premium, color: Colors.amber, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        competition.hadiah,
                        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w500, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Persyaratan
            if (competition.persyaratan.isNotEmpty) ...[
              const Text('Persyaratan Peserta', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(
                  competition.persyaratan,
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Action Buttons
            CustomButton(
              text: 'Buat Tim Berdasarkan Lomba Ini',
              icon: Icons.group_add_rounded,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateTeamScreen(preselectedCompetition: competition),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            if (competition.linkPendaftaran.isNotEmpty)
              CustomButton(
                text: 'Kunjungi Website Resmi Lomba',
                isOutlined: true,
                icon: Icons.open_in_new_rounded,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Membuka tautan: ${competition.linkPendaftaran}')),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRow(IconData icon, String label, String value, {bool isHighlight = false}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: isHighlight ? AppColors.danger : AppColors.textSecondary),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isHighlight ? AppColors.danger : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
