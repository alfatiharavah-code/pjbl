import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_badge.dart';
import '../../providers/app_providers.dart';
import 'team_detail_screen.dart';
import 'create_team_screen.dart';
import '../recruitment/join_request_dialog.dart';

class BrowseTeamsScreen extends ConsumerStatefulWidget {
  const BrowseTeamsScreen({super.key});

  @override
  ConsumerState<BrowseTeamsScreen> createState() => _BrowseTeamsScreenState();
}

class _BrowseTeamsScreenState extends ConsumerState<BrowseTeamsScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  String _selectedRole = 'Semua';
  String _selectedStatus = 'Semua';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teamsAsync = ref.watch(allTeamsProvider);
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.value ?? ref.watch(appDatabaseProvider).currentUser;

    final allTeams = teamsAsync.value ?? ref.watch(appDatabaseProvider).allTeams;

    final filteredTeams = allTeams.where((team) {
      final matchesQuery = _searchQuery.isEmpty ||
          team.namaTim.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          team.namaLomba.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          team.skillsNeeded.any((s) => s.toLowerCase().contains(_searchQuery.toLowerCase()));

      final matchesCat = _selectedCategory == 'Semua' || team.kategori == _selectedCategory;
      final matchesRole = _selectedRole == 'Semua' || team.rolesNeeded.contains(_selectedRole);
      final matchesStatus = _selectedStatus == 'Semua' || team.status == _selectedStatus;

      return matchesQuery && matchesCat && matchesRole && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cari Tim Lomba'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
            tooltip: 'Buat Tim Baru',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateTeamScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Cari tim, lomba, atau skill yang dicari...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Category Filter
                      DropdownButton<String>(
                        value: _selectedCategory,
                        underline: const SizedBox(),
                        style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                        items: AppConstants.competitionCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (val) => setState(() => _selectedCategory = val!),
                      ),
                      const SizedBox(width: 12),
                      // Role Filter
                      DropdownButton<String>(
                        value: _selectedRole,
                        underline: const SizedBox(),
                        style: const TextStyle(fontSize: 12, color: AppColors.secondary, fontWeight: FontWeight.bold),
                        items: ['Semua', ...AppConstants.availableRoles].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                        onChanged: (val) => setState(() => _selectedRole = val!),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Teams List
          Expanded(
            child: filteredTeams.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.group_off_outlined,
                    title: 'Tidak Ada Tim Sesuai Filter',
                    message: 'Coba ubah kata kunci pencarian atau sesuaikan filter role dan kategori.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredTeams.length,
                    itemBuilder: (context, index) {
                      final team = filteredTeams[index];
                      final isMember = team.isMember(user?.uid ?? '');

                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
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
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          team.namaLomba,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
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
                                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                              ),
                              const SizedBox(height: 12),

                              // Roles Needed
                              if (team.rolesNeeded.isNotEmpty) ...[
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: team.rolesNeeded.map((r) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySurface,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Butuh: $r',
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                                    ),
                                  )).toList(),
                                ),
                                const SizedBox(height: 8),
                              ],

                              // Skills tags
                              Wrap(
                                spacing: 4,
                                children: team.skillsNeeded.take(4).map((s) => Chip(
                                  label: Text(s, style: const TextStyle(fontSize: 10)),
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                )).toList(),
                              ),
                              const SizedBox(height: 14),
                              const Divider(height: 1),
                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  const Icon(Icons.people_outline, size: 16, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${team.currentMembersCount}/${team.maxMembers} Anggota',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                  ),
                                  const Spacer(),
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => TeamDetailScreen(team: team)),
                                      );
                                    },
                                    child: const Text('Lihat Detail', style: TextStyle(fontSize: 12)),
                                  ),
                                  if (!isMember && !team.isFull) ...[
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (_) => JoinRequestDialog(team: team),
                                        );
                                      },
                                      child: const Text('Gabung Tim', style: TextStyle(fontSize: 12)),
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
          ),
        ],
      ),
    );
  }
}
