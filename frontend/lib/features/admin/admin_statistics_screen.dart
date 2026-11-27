import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_providers.dart';

class AdminStatisticsScreen extends ConsumerWidget {
  final bool isTab;
  const AdminStatisticsScreen({super.key, this.isTab = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final students = ref.watch(appDatabaseProvider).allStudents;
    final users = ref.watch(appDatabaseProvider).allUsers;
    final competitions = ref.watch(appDatabaseProvider).allCompetitions;
    final teams = ref.watch(appDatabaseProvider).allTeams;

    // Computed Stats
    final verifiedStudentsCount = users.where((u) => u.isVerified && !u.isAdmin).length;
    final totalMasterStudents = students.length;
    final registrationRate = totalMasterStudents > 0
        ? ((verifiedStudentsCount / totalMasterStudents) * 100).toStringAsFixed(1)
        : '0';

    // Students by angkatan
    final angkatanMap = <String, int>{};
    for (var s in students) {
      angkatanMap[s.angkatan] = (angkatanMap[s.angkatan] ?? 0) + 1;
    }

    // Competitions by level
    final levelMap = <String, int>{};
    for (var c in competitions) {
      levelMap[c.tingkat] = (levelMap[c.tingkat] ?? 0) + 1;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Statistik & Analisis TRPL'),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: !isTab,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Registration Progress Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tingkat Adopsi Mahasiswa TRPL',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  '$verifiedStudentsCount dari $totalMasterStudents Mahasiswa Master TRPL telah memiliki akun ($registrationRate%).',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: totalMasterStudents > 0 ? (verifiedStudentsCount / totalMasterStudents) : 0,
                    minHeight: 10,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Overview Metric Cards
          const Text('Metrik Utama Sistem', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Akun Pengguna',
                  value: '${users.length}',
                  subtitle: '$verifiedStudentsCount Mahasiswa, ${users.where((u) => u.isAdmin).length} Admin',
                  color: AppColors.primary,
                  icon: Icons.people_alt_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  title: 'Master TRPL',
                  value: '$totalMasterStudents',
                  subtitle: 'Mahasiswa resmi terdata',
                  color: AppColors.secondary,
                  icon: Icons.school_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Kompetisi Lomba',
                  value: '${competitions.length}',
                  subtitle: '${competitions.where((c) => c.status == 'Pendaftaran dibuka').length} pendaftaran buka',
                  color: Colors.amber.shade700,
                  icon: Icons.emoji_events_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  title: 'Tim Lomba',
                  value: '${teams.length}',
                  subtitle: '${teams.where((t) => t.status == 'Mencari anggota').length} mencari anggota',
                  color: AppColors.accent,
                  icon: Icons.hub_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Mahasiswa per Angkatan Breakdown
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.bar_chart, color: AppColors.primary, size: 20),
                    SizedBox(width: 8),
                    Text('Data Mahasiswa TRPL per Angkatan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 14),
                ...angkatanMap.entries.map((e) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Angkatan ${e.key}', style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('${e.value} Mahasiswa', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Lomba per Tingkat Breakdown
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.pie_chart_outline, color: Colors.amber, size: 20),
                    SizedBox(width: 8),
                    Text('Distribusi Lomba per Tingkat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 14),
                ...levelMap.entries.map((e) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tingkat ${e.key}', style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber.shade200),
                          ),
                          child: Text('${e.value} Kompetisi', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber.shade800)),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const Spacer(),
              Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
