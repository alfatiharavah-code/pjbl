import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_badge.dart';
import '../../providers/app_providers.dart';
import 'competition_detail_screen.dart';
import 'bookmarked_competitions_screen.dart';
import '../admin/add_edit_competition_screen.dart';

class CompetitionsScreen extends ConsumerStatefulWidget {
  const CompetitionsScreen({super.key});

  @override
  ConsumerState<CompetitionsScreen> createState() => _CompetitionsScreenState();
}

class _CompetitionsScreenState extends ConsumerState<CompetitionsScreen> {
  String _selectedCategory = 'Semua';
  String _selectedLevel = 'Semua';
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compsAsync = ref.watch(allCompetitionsProvider);
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.value ?? ref.watch(appDatabaseProvider).currentUser;

    final allComps = compsAsync.value ?? ref.watch(appDatabaseProvider).allCompetitions;

    final filteredComps = allComps.where((comp) {
      final matchesCat = _selectedCategory == 'Semua' || comp.kategori == _selectedCategory;
      final matchesLevel = _selectedLevel == 'Semua' || comp.tingkat == _selectedLevel;
      final matchesQuery = _searchQuery.isEmpty ||
          comp.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          comp.penyelenggara.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          comp.kategori.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCat && matchesLevel && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Informasi Kompetisi & Lomba'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline_rounded),
            tooltip: 'Lomba Disimpan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BookmarkedCompetitionsScreen()),
              );
            },
          ),
          if (user?.isAdmin == true)
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
              tooltip: 'Tambah Lomba (Admin)',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddEditCompetitionScreen()),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Cari nama lomba atau penyelenggara...',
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
                // Category Pills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: AppConstants.competitionCategories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          selected: isSelected,
                          label: Text(cat),
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                          backgroundColor: Colors.white,
                          selectedColor: AppColors.primary,
                          side: BorderSide(
                            color: isSelected ? AppColors.primary : AppColors.divider,
                          ),
                          onSelected: (selected) {
                            setState(() => _selectedCategory = cat);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Competitions List
          Expanded(
            child: filteredComps.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.emoji_events_outlined,
                    title: 'Tidak Ada Lomba Ditemukan',
                    message: 'Coba sesuaikan kata kunci atau filter kategori yang dipilih.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredComps.length,
                    itemBuilder: (context, index) {
                      final comp = filteredComps[index];
                      final isBookmarked = user?.bookmarkedCompetitionIds.contains(comp.competitionId) ?? false;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => CompetitionDetailScreen(competition: comp)),
                            );
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.primarySurface,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        comp.tingkat,
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        comp.kategori,
                                        style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                      icon: Icon(
                                        isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                        color: isBookmarked ? AppColors.primary : AppColors.textMuted,
                                        size: 22,
                                      ),
                                      onPressed: () {
                                        ref.read(appDatabaseProvider).toggleBookmarkCompetition(comp.competitionId);
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  comp.nama,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  comp.penyelenggara,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  comp.deskripsi,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                                ),
                                const SizedBox(height: 12),
                                const Divider(height: 1),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    StatusBadge(status: comp.status, fontSize: 10),
                                    const Spacer(),
                                    const Icon(Icons.timer_outlined, size: 14, color: AppColors.danger),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Deadline: ${AppFormatters.formatDate(comp.deadline)}',
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.danger),
                                    ),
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
        ],
      ),
    );
  }
}
