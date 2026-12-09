import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/member_slots.dart';
import '../../core/widgets/skill_chip.dart';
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
import '../recruitment/join_request_dialog.dart';
import 'global_search_screen.dart';

class DashboardScreen extends ConsumerWidget {
  final Function(int) onNavigateTab;

  const DashboardScreen({super.key, required this.onNavigateTab});

  static const double _gutter = 20;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final competitionsAsync = ref.watch(allCompetitionsProvider);
    final teamsAsync = ref.watch(allTeamsProvider);
    final usersAsync = ref.watch(allUsersProvider);
    final unreadNotifs = ref.watch(unreadNotificationsCountProvider);

    final competitions = competitionsAsync.value ?? const <CompetitionModel>[];
    final teams = teamsAsync.value ?? const <TeamModel>[];
    final recruitingTeams = teams.where((t) => t.isRecruiting && !t.isMember(user?.uid ?? '')).toList();
    final otherStudents = (usersAsync.value ?? const <UserModel>[]).where((u) => u.uid != user?.uid).toList();

    // Recommendation: recruiting teams that need one of the user's skills
    final userSkillNames = (user?.skills.map((s) => s.name.toLowerCase()).toList()) ?? const <String>[];
    final recommendedTeams = recruitingTeams
        .where((t) => t.skillsNeeded.any((skill) => userSkillNames.contains(skill.toLowerCase())))
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            refreshAllData(ref);
            await ref.read(allCompetitionsProvider.future).catchError((_) => const <CompetitionModel>[]);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              _buildHeader(context, user, unreadNotifs),
              _buildSearchField(context),
              _buildQuickActions(context),

              _buildSectionTitle(title: 'Lomba terbaru', actionText: 'Semua lomba', onAction: () => onNavigateTab(2)),
              _buildCompetitionsCarousel(context, competitions),

              if (recommendedTeams.isNotEmpty) ...[
                _buildSectionTitle(title: 'Cocok dengan skill kamu', subtitle: 'Tim yang mencari skill di profilmu'),
                _buildTeamsList(context, recommendedTeams),
              ],

              _buildSectionTitle(title: 'Tim mencari anggota', actionText: 'Cari tim', onAction: () => onNavigateTab(1)),
              _buildTeamsList(context, recruitingTeams),

              _buildSectionTitle(
                title: 'Mahasiswa TRPL',
                actionText: 'Lihat semua',
                onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchStudentsScreen())),
              ),
              _buildStudentsHorizontal(context, otherStudents),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserModel? user, int unreadNotifs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 16, _gutter, 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: AppAvatar(name: user?.nama ?? 'Mahasiswa', imageUrl: user?.fotoProfil, radius: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user?.nama ?? 'Mahasiswa',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                    if (user?.isVerified == true) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified_rounded, color: Colors.white, size: 16),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'TRPL ${user?.angkatan ?? '-'} · ${user?.kelas ?? '-'}',
                  style: TextStyle(fontSize: 12.5, color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              tooltip: 'Notifikasi',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
              icon: Badge(
                isLabelVisible: unreadNotifs > 0,
                label: Text('$unreadNotifs'),
                backgroundColor: AppColors.danger,
                child: const Icon(Icons.notifications_none_rounded, size: 22, color: AppColors.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _gutter),
      child: Material(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.divider),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GlobalSearchScreen())),
          child: const SizedBox(
            height: 50,
            child: Row(
              children: [
                SizedBox(width: 16),
                Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
                SizedBox(width: 12),
                Text('Cari lomba, tim, atau mahasiswa...', style: TextStyle(color: AppColors.textMuted, fontSize: 13.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = <(String, IconData, Color, Color, VoidCallback)>[
      ('Buat tim', Icons.group_add_outlined, AppColors.primarySurface, AppColors.primary, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateTeamScreen()))),
      ('Cari tim', Icons.travel_explore_rounded, const Color(0xFFEDE5FB), const Color(0xFF7C3AED), () => onNavigateTab(1)),
      ('Mahasiswa', Icons.person_search_outlined, AppColors.successLight, AppColors.success, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchStudentsScreen()))),
      ('Tim saya', Icons.groups_2_outlined, AppColors.warningLight, AppColors.warning, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyTeamsScreen()))),
      ('Lomba', Icons.emoji_events_outlined, const Color(0xFFE0F2FE), const Color(0xFF0284C7), () => onNavigateTab(2)),
      ('Profil', Icons.person_outline_rounded, const Color(0xFFF3F4F6), const Color(0xFF374151), () => onNavigateTab(4)),
    ];

    Widget buildTile((String, IconData, Color, Color, VoidCallback) item) {
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: item.$5,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: item.$3,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(item.$2, size: 20, color: item.$4),
                ),
                const SizedBox(height: 8),
                Text(
                  item.$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 16, _gutter, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(children: [buildTile(actions[0]), buildTile(actions[1]), buildTile(actions[2])]),
            const SizedBox(height: 10),
            Row(children: [buildTile(actions[3]), buildTile(actions[4]), buildTile(actions[5])]),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle({required String title, String? subtitle, String? actionText, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 28, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                ],
              ],
            ),
          ),
          if (actionText != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                visualDensity: VisualDensity.compact,
                textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              child: Text(actionText),
            ),
        ],
      ),
    );
  }

  Widget _emptyLine(String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: _gutter, vertical: 8),
        child: Text(text, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
      );

  Widget _buildCompetitionsCarousel(BuildContext context, List<CompetitionModel> competitions) {
    if (competitions.isEmpty) return _emptyLine('Belum ada informasi lomba');

    return SizedBox(
      height: 176,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _gutter),
        itemCount: competitions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final comp = competitions[index];
          final urgent = AppFormatters.isDeadlineUrgent(comp.deadline);

          return SizedBox(
            width: 272,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CompetitionDetailScreen(competition: comp)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primarySurface,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              comp.tingkat,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(child: StatusBadge(status: comp.status)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        comp.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.3),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        comp.penyelenggara,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                      ),
                      const Spacer(),
                      const Divider(height: 12),
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded, size: 14, color: urgent ? AppColors.danger : AppColors.textMuted),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Deadline: ${AppFormatters.daysRemaining(comp.deadline)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: urgent ? AppColors.danger : AppColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppFormatters.formatDate(comp.deadline),
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTeamsList(BuildContext context, List<TeamModel> teams) {
    if (teams.isEmpty) return _emptyLine('Belum ada tim yang mencari anggota');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _gutter),
      child: Column(
        children: [
          for (final team in teams.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TeamSummaryCard(team: team),
            ),
        ],
      ),
    );
  }

  Widget _buildStudentsHorizontal(BuildContext context, List<UserModel> students) {
    if (students.isEmpty) return _emptyLine('Belum ada mahasiswa lain terdaftar');

    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _gutter),
        itemCount: students.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final s = students[index];
          return SizedBox(
            width: 148,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StudentDetailScreen(student: s))),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppAvatar(name: s.nama, imageUrl: s.fotoProfil, radius: 22),
                      const SizedBox(height: 8),
                      Text(
                        s.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      Text(
                        s.skills.isNotEmpty ? s.skills.first.name : 'TRPL ${s.angkatan}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Compact team card shared by the dashboard lists.
class TeamSummaryCard extends StatelessWidget {
  final TeamModel team;

  const TeamSummaryCard({super.key, required this.team});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeamDetailScreen(team: team))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          team.namaTim,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          team.namaLomba,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: MemberSlots(filled: team.currentMembersCount, max: team.maxMembers),
                  ),
                ],
              ),
              if (team.deskripsi.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  team.deskripsi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary, height: 1.4),
                ),
              ],
              if (team.rolesNeeded.isNotEmpty || team.skillsNeeded.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final r in team.rolesNeeded.take(2)) SkillChip(label: r, highlighted: true),
                    for (final s in team.skillsNeeded.take(4)) SkillChip(label: s),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: StatusBadge(status: team.status)),
                  if (team.isRecruiting)
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => JoinRequestDialog(team: team),
                      ),
                      child: const Text('Ajukan gabung'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
