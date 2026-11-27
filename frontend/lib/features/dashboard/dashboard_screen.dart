import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/competition_model.dart';
import '../../models/team_model.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';
import '../competitions/competition_detail_screen.dart';
import '../teams/team_detail_screen.dart';
import '../teams/create_team_screen.dart';
import '../teams/my_teams_screen.dart';
import '../students/search_students_screen.dart';
import '../students/student_detail_screen.dart';
import '../notifications/notifications_screen.dart';
import 'global_search_screen.dart';
import '../admin/admin_dashboard_screen.dart';

class DashboardScreen extends ConsumerWidget {
  final Function(int) onNavigateTab;

  const DashboardScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.value ?? ref.watch(appDatabaseProvider).currentUser;
    final competitionsAsync = ref.watch(allCompetitionsProvider);
    final teamsAsync = ref.watch(allTeamsProvider);
    final usersAsync = ref.watch(allUsersProvider);
    final unreadNotifs = ref.watch(unreadNotificationsCountProvider);

    final competitions = competitionsAsync.value ?? ref.watch(appDatabaseProvider).allCompetitions;
    final teams = teamsAsync.value ?? ref.watch(appDatabaseProvider).allTeams;
    final otherStudents = (usersAsync.value ?? ref.watch(appDatabaseProvider).allUsers)
        .where((u) => u.uid != user?.uid && !u.isAdmin)
        .toList();

    // Recommendation logic: Teams that need any of the current user's skills
    final userSkillNames = (user?.skills.map((s) => s.name.toLowerCase()).toList()) ?? [];
    final recommendedTeams = teams.where((t) {
      if (t.isMember(user?.uid ?? '')) return false;
      return t.skillsNeeded.any((reqSkill) => userSkillNames.contains(reqSkill.toLowerCase()));
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Re-fetch triggers
            await Future.delayed(const Duration(milliseconds: 300));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Header with User Greeting & Notification
                _buildHeader(context, user, unreadNotifs),

                // 2. Search Bar Trigger (Global Search)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const GlobalSearchScreen()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.divider),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search_rounded, color: AppColors.textMuted, size: 22),
                          SizedBox(width: 10),
                          Text(
                            'Cari lomba, tim, skill, atau mahasiswa...',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 3. Quick Action Buttons
                _buildQuickActions(context, user),

                // Admin Banner if user is Admin
                if (user?.isAdmin == true)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.admin_panel_settings, color: Colors.amber, size: 24),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Panel Admin TRPL Aktif',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  Text(
                                    'Kelola mahasiswa TRPL, tambah lomba baru, & broadcast',
                                    style: TextStyle(color: Colors.white70, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ),

                // 4. Featured Competitions
                _buildSectionTitle(
                  title: 'Informasi Lomba Terbaru',
                  actionText: 'Lihat Semua',
                  onAction: () => onNavigateTab(2),
                ),
                _buildCompetitionsCarousel(context, competitions),

                // 5. Teams Looking for Members
                _buildSectionTitle(
                  title: 'Tim Mencari Anggota',
                  actionText: 'Cari Tim',
                  onAction: () => onNavigateTab(1),
                ),
                _buildTeamsList(context, teams),

                // 6. Recommended Teams Based on User's Skills
                if (recommendedTeams.isNotEmpty) ...[
                  _buildSectionTitle(
                    title: 'Rekomendasi Sesuai Skill Kamu',
                    subtitle: 'Berdasarkan keahlian di portofolio Anda',
                  ),
                  _buildTeamsList(context, recommendedTeams),
                ],

                // 7. Recommended Students by Skill
                _buildSectionTitle(
                  title: 'Mahasiswa TRPL Berbakat',
                  actionText: 'Eksplorasi',
                  onAction: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SearchStudentsScreen()),
                    );
                  },
                ),
                _buildStudentsHorizontal(context, otherStudents),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserModel? user, int unreadNotifs) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          AppAvatar(
            name: user?.nama ?? 'User TRPL',
            imageUrl: user?.fotoProfil,
            radius: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Halo, ${user?.nama.split(' ').first ?? 'Mahasiswa'} 👋',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (user?.isVerified == true)
                      const Icon(Icons.verified, color: AppColors.primary, size: 16),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  user?.isAdmin == true
                      ? 'Administrator Kemahasiswaan TRPL'
                      : 'TRPL ${user?.angkatan ?? '2023'} • Kelas ${user?.kelas ?? 'TRPL-A'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
            icon: Badge(
              isLabelVisible: unreadNotifs > 0,
              label: Text('$unreadNotifs'),
              backgroundColor: AppColors.danger,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.divider),
                ),
                child: const Icon(Icons.notifications_outlined, size: 20, color: AppColors.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, UserModel? user) {
    final actions = [
      {
        'title': 'Buat Tim',
        'subtitle': 'Buka rekrutmen',
        'icon': Icons.group_add_rounded,
        'color': AppColors.primary,
        'bgColor': AppColors.primarySurface,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateTeamScreen()),
          );
        },
      },
      {
        'title': 'Cari Tim',
        'subtitle': 'Gabung tim',
        'icon': Icons.search_rounded,
        'color': const Color(0xFF0D9488),
        'bgColor': const Color(0xFFF0FDFA),
        'onTap': () => onNavigateTab(1),
      },
      {
        'title': 'Cari Mahasiswa',
        'subtitle': 'Filter skill',
        'icon': Icons.person_search_rounded,
        'color': const Color(0xFF7C3AED),
        'bgColor': const Color(0xFFF5F3FF),
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SearchStudentsScreen()),
          );
        },
      },
      {
        'title': 'Tim Saya',
        'subtitle': 'Kelola tim',
        'icon': Icons.hub_rounded,
        'color': const Color(0xFFD97706),
        'bgColor': const Color(0xFFFFFBEB),
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MyTeamsScreen()),
          );
        },
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: actions.map((item) {
          return Expanded(
            child: InkWell(
              onTap: item['onTap'] as VoidCallback,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: item['bgColor'] as Color,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        color: item['color'] as Color,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item['title'] as String,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSectionTitle({
    required String title,
    String? subtitle,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
          if (actionText != null && onAction != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCompetitionsCarousel(BuildContext context, List<CompetitionModel> competitions) {
    if (competitions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text('Belum ada data kompetisi lomba.', style: TextStyle(color: AppColors.textMuted)),
      );
    }

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: competitions.length,
        itemBuilder: (context, index) {
          final comp = competitions[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CompetitionDetailScreen(competition: comp)),
              );
            },
            child: Container(
              width: 280,
              margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          comp.tingkat,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: StatusBadge(status: comp.status, fontSize: 10),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    comp.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    comp.penyelenggara,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  const Divider(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 14, color: AppColors.danger),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Deadline: ${AppFormatters.daysRemaining(comp.deadline)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.textMuted),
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

  Widget _buildTeamsList(BuildContext context, List<TeamModel> teams) {
    if (teams.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Text('Belum ada tim yang mencari anggota.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: teams.take(3).length,
      itemBuilder: (context, index) {
        final team = teams[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TeamDetailScreen(team: team)),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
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
                            team.namaTim,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            team.namaLomba,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(status: team.status),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  team.deskripsi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 12),

                // Skills Needed Tags
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: team.skillsNeeded.take(3).map((s) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        s,
                        style: const TextStyle(fontSize: 10, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    const Icon(Icons.people_outline, size: 16, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      '${team.currentMembersCount}/${team.maxMembers} Anggota',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    ),
                    const Spacer(),
                    Text(
                      'Ketua: ${team.ownerName}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStudentsHorizontal(BuildContext context, List<UserModel> students) {
    if (students.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text('Belum ada mahasiswa lain terdaftar.', style: TextStyle(color: AppColors.textMuted)),
      );
    }

    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: students.length,
        itemBuilder: (context, index) {
          final s = students[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => StudentDetailScreen(student: s)),
              );
            },
            child: Container(
              width: 170,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppAvatar(name: s.nama, imageUrl: s.fotoProfil, radius: 22),
                  const SizedBox(height: 8),
                  Text(
                    s.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  Text(
                    'TRPL ${s.angkatan}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 6),
                  if (s.skills.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        s.skills.first.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w600),
                      ),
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
