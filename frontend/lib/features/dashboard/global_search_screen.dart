import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/competition_model.dart';
import '../../models/team_model.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';
import '../competitions/competition_detail_screen.dart';
import '../teams/team_detail_screen.dart';
import '../students/student_detail_screen.dart';

class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compsAsync = ref.watch(allCompetitionsProvider);
    final teamsAsync = ref.watch(allTeamsProvider);
    final usersAsync = ref.watch(allUsersProvider);

    final comps = compsAsync.value ?? ref.watch(appDatabaseProvider).allCompetitions;
    final teams = teamsAsync.value ?? ref.watch(appDatabaseProvider).allTeams;
    final users = usersAsync.value ?? ref.watch(appDatabaseProvider).allUsers;

    final q = _query.trim().toLowerCase();

    // Filter results
    final filteredComps = q.isEmpty
        ? comps
        : comps.where((c) =>
            c.nama.toLowerCase().contains(q) ||
            c.penyelenggara.toLowerCase().contains(q) ||
            c.kategori.toLowerCase().contains(q)).toList();

    final filteredTeams = q.isEmpty
        ? teams
        : teams.where((t) =>
            t.namaTim.toLowerCase().contains(q) ||
            t.namaLomba.toLowerCase().contains(q) ||
            t.skillsNeeded.any((s) => s.toLowerCase().contains(q)) ||
            t.rolesNeeded.any((r) => r.toLowerCase().contains(q))).toList();

    final filteredStudents = q.isEmpty
        ? users.where((u) => !u.isAdmin).toList()
        : users.where((u) =>
            !u.isAdmin &&
            (u.nama.toLowerCase().contains(q) ||
             u.npm.toLowerCase().contains(q) ||
             u.skills.any((s) => s.name.toLowerCase().contains(q)))).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: Colors.white,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: CustomTextField(
            controller: _searchController,
            hint: 'Cari tim, lomba, skill, mahasiswa TRPL...',
            prefixIcon: Icons.search,
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
            onChanged: (val) => setState(() => _query = val),
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'Semua (${filteredComps.length + filteredTeams.length + filteredStudents.length})'),
            Tab(text: 'Tim (${filteredTeams.length})'),
            Tab(text: 'Lomba (${filteredComps.length})'),
            Tab(text: 'Mahasiswa (${filteredStudents.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // All tab
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (filteredTeams.isNotEmpty) ...[
                const Text('TIM LOMBA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
                const SizedBox(height: 8),
                ...filteredTeams.take(3).map((t) => _buildTeamTile(context, t)),
                const SizedBox(height: 16),
              ],
              if (filteredComps.isNotEmpty) ...[
                const Text('INFORMASI LOMBA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
                const SizedBox(height: 8),
                ...filteredComps.take(3).map((c) => _buildCompTile(context, c)),
                const SizedBox(height: 16),
              ],
              if (filteredStudents.isNotEmpty) ...[
                const Text('MAHASISWA TRPL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
                const SizedBox(height: 8),
                ...filteredStudents.take(3).map((s) => _buildStudentTile(context, s)),
              ],
            ],
          ),

          // Teams Tab
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredTeams.length,
            itemBuilder: (context, i) => _buildTeamTile(context, filteredTeams[i]),
          ),

          // Competitions Tab
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredComps.length,
            itemBuilder: (context, i) => _buildCompTile(context, filteredComps[i]),
          ),

          // Students Tab
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredStudents.length,
            itemBuilder: (context, i) => _buildStudentTile(context, filteredStudents[i]),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamTile(BuildContext context, TeamModel team) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => TeamDetailScreen(team: team)),
          );
        },
        title: Text(team.namaTim, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(team.namaLomba, maxLines: 1, style: const TextStyle(fontSize: 12, color: AppColors.primary)),
            const SizedBox(height: 4),
            Text('Skill dicari: ${team.skillsNeeded.join(', ')}', maxLines: 1, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
        trailing: StatusBadge(status: team.status, fontSize: 10),
      ),
    );
  }

  Widget _buildCompTile(BuildContext context, CompetitionModel comp) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CompetitionDetailScreen(competition: comp)),
          );
        },
        title: Text(comp.nama, maxLines: 1, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text('${comp.penyelenggara} • ${comp.tingkat}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
      ),
    );
  }

  Widget _buildStudentTile(BuildContext context, UserModel student) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => StudentDetailScreen(student: student)),
          );
        },
        leading: CircleAvatar(
          backgroundColor: AppColors.primarySurface,
          child: Text(student.nama.substring(0, 1), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        ),
        title: Text(student.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text('TRPL ${student.angkatan} • ${student.skills.map((s) => s.name).join(', ')}', maxLines: 1, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
      ),
    );
  }
}
