import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/competition_model.dart';
import '../../providers/app_providers.dart';
import 'competition_detail_screen.dart';

class BookmarkedCompetitionsScreen extends ConsumerWidget {
  const BookmarkedCompetitionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarkedAsync = ref.watch(bookmarkedCompetitionsProvider);
    final bookmarked = bookmarkedAsync.value ?? const <CompetitionModel>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Lomba tersimpan'),
        backgroundColor: Colors.white,
      ),
      body: bookmarkedAsync.isLoading && !bookmarkedAsync.hasValue
          ? const Center(child: CircularProgressIndicator())
          : bookmarked.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.bookmark_border_rounded,
                  title: 'Belum Ada Lomba Disimpan',
                  message: 'Tandai kompetisi yang menarik minatmu dengan menekan ikon bookmark untuk memantaunya kapan saja.',
                )
              : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: bookmarked.length,
              itemBuilder: (context, index) {
                final comp = bookmarked[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CompetitionDetailScreen(competition: comp)),
                      );
                    },
                    title: Text(comp.nama, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('${comp.penyelenggara} · ${comp.tingkat}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(height: 6),
                        StatusBadge(status: comp.status, fontSize: 11),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.bookmark_remove_outlined, color: AppColors.danger),
                      tooltip: 'Hapus dari simpanan',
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
                  ),
                );
              },
            ),
    );
  }
}
