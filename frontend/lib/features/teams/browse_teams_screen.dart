import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/member_slots.dart';
import '../../core/widgets/skill_chip.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/team_model.dart';
import '../../providers/app_providers.dart';
import 'team_detail_screen.dart';
import 'create_team_screen.dart';
import '../recruitment/join_request_dialog.dart';

class BrowseTeamsScreen extends ConsumerStatefulWidget {
  final VoidCallback? onBack;
  const BrowseTeamsScreen({super.key, this.onBack});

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
    final categories = ['Semua', ...(ref.watch(categoriesProvider).value ?? const <String>[])];
    final user = ref.watch(currentUserProvider);

    final allTeams = teamsAsync.value ?? const <TeamModel>[];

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
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        leading: widget.onBack != null
            ? IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: widget.onBack)
            : null,
        title: const Text('Cari tim', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.add_rounded, color: AppColors.textPrimary, size: 20),
                tooltip: 'Buat tim baru',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CreateTeamScreen()),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Header
          Container(
            color: Colors.transparent,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Cari tim, lomba, atau skill yang dicari',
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
                      _FilterSelect(
                        value: _selectedCategory,
                        allLabel: 'Semua kategori',
                        options: categories,
                        onChanged: (val) => setState(() => _selectedCategory = val),
                      ),
                      const SizedBox(width: 8),
                      _FilterSelect(
                        value: _selectedRole,
                        allLabel: 'Semua role',
                        options: ['Semua', ...AppConstants.availableRoles],
                        onChanged: (val) => setState(() => _selectedRole = val),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Teams List
          Expanded(
            child: teamsAsync.isLoading && !teamsAsync.hasValue
                ? const Center(child: CircularProgressIndicator())
                : teamsAsync.hasError && !teamsAsync.hasValue
                ? EmptyStateWidget(
                    icon: Icons.cloud_off_rounded,
                    title: 'Gagal memuat tim',
                    message: teamsAsync.error.toString(),
                    buttonText: 'Coba lagi',
                    onButtonPressed: () => ref.invalidate(allTeamsProvider),
                  )
                : filteredTeams.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.group_off_outlined,
                    title: 'Tidak Ada Tim Sesuai Filter',
                    message: 'Coba ubah kata kunci pencarian atau sesuaikan filter role dan kategori.',
                  )
                : RefreshIndicator(
                    onRefresh: () => ref.refresh(allTeamsProvider.future),
                    child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredTeams.length,
                    itemBuilder: (context, index) {
                      final team = filteredTeams[index];
                      final isMember = team.isMember(user?.uid ?? '');

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => TeamDetailScreen(team: team)),
                          ),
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
                                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            team.namaLomba,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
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
                                    style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
                                  ),
                                ],
                                if (team.rolesNeeded.isNotEmpty || team.skillsNeeded.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final r in team.rolesNeeded) SkillChip(label: r, highlighted: true),
                                      for (final s in team.skillsNeeded.take(4)) SkillChip(label: s),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(child: StatusBadge(status: isMember ? 'Anggota' : team.status)),
                                    if (!isMember && team.isRecruiting)
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          minimumSize: const Size(0, 36),
                                          padding: const EdgeInsets.symmetric(horizontal: 16),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                        ),
                                        onPressed: () => showDialog(
                                          context: context,
                                          builder: (_) => JoinRequestDialog(team: team),
                                        ),
                                        child: const Text('Ajukan gabung'),
                                      )
                                    else
                                      const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Compact neutral dropdown used for list filters.
class _FilterSelect extends StatelessWidget {
  final String value;
  final String allLabel;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _FilterSelect({required this.value, required this.allLabel, required this.options, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final active = value != 'Semua';

    return Container(
      height: 36,
      padding: const EdgeInsets.only(left: 12, right: 4),
      decoration: BoxDecoration(
        color: active ? AppColors.primarySurface : AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: active ? AppColors.primary.withValues(alpha: 0.3) : AppColors.divider),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          icon: const Icon(Icons.expand_more_rounded, size: 18, color: AppColors.textMuted),
          style: TextStyle(fontSize: 13, color: active ? AppColors.primary : AppColors.textSecondary, fontWeight: FontWeight.w500),
          borderRadius: BorderRadius.circular(12),
          items: [
            for (final o in options)
              DropdownMenuItem(value: o, child: Text(o == 'Semua' ? allLabel : o)),
          ],
          onChanged: (val) => onChanged(val ?? 'Semua'),
        ),
      ),
    );
  }
}
