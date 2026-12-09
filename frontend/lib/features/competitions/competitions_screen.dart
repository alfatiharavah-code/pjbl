import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/competition_model.dart';
import '../../providers/app_providers.dart';
import 'competition_detail_screen.dart';
import 'bookmarked_competitions_screen.dart';

class CompetitionsScreen extends ConsumerStatefulWidget {
  final VoidCallback? onBack;
  const CompetitionsScreen({super.key, this.onBack});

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
    final categories = ['Semua', ...(ref.watch(categoriesProvider).value ?? const <String>[])];
    final user = ref.watch(currentUserProvider);

    final allComps = compsAsync.value ?? const <CompetitionModel>[];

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
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: widget.onBack != null
            ? IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: widget.onBack)
            : null,
        title: const Text('Lomba', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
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
        ],
      ),
      body: Column(
        children: [
          // Search & Filter header
          Container(
            color: Colors.transparent,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Cari nama lomba atau penyelenggara',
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
                    children: categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          selected: isSelected,
                          label: Text(cat),
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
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
            child: compsAsync.isLoading && !compsAsync.hasValue
                ? const Center(child: CircularProgressIndicator())
                : compsAsync.hasError && !compsAsync.hasValue
                    ? EmptyStateWidget(
                        icon: Icons.cloud_off_rounded,
                        title: 'Gagal Memuat Lomba',
                        message: compsAsync.error.toString(),
                      )
                    : filteredComps.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.emoji_events_outlined,
                            title: 'Tidak ada lomba',
                            message: 'Coba ubah kata kunci atau filter kategori',
                          )
                        : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredComps.length,
                    itemBuilder: (context, index) {
                      final comp = filteredComps[index];
                      final isBookmarked = user?.bookmarkedCompetitionIds.contains(comp.competitionId) ?? false;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        clipBehavior: Clip.antiAlias,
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
                                    Expanded(
                                      child: Text(
                                        '${comp.tingkat} · ${comp.kategori}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                                      ),
                                    ),
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                      icon: Icon(
                                        isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                        color: isBookmarked ? AppColors.primary : AppColors.textMuted,
                                        size: 22,
                                      ),
                                      onPressed: () async {
                                        try {
                                          await ref
                                              .read(competitionServiceProvider)
                                              .toggleBookmark(comp.competitionId);
                                          ref.invalidate(bookmarkedCompetitionsProvider);
                                        } catch (e) {
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(e.toString())),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  comp.nama,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  comp.penyelenggara,
                                  style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  comp.deskripsi,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(child: StatusBadge(status: comp.status)),
                                    Text(
                                      '${AppFormatters.formatDate(comp.deadline)} · ${AppFormatters.daysRemaining(comp.deadline)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppFormatters.isDeadlineUrgent(comp.deadline) ? AppColors.danger : AppColors.textMuted,
                                      ),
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
