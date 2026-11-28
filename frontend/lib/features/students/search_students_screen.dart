import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';
import 'student_detail_screen.dart';
import 'invite_student_dialog.dart';

class SearchStudentsScreen extends ConsumerStatefulWidget {
  const SearchStudentsScreen({super.key});

  @override
  ConsumerState<SearchStudentsScreen> createState() => _SearchStudentsScreenState();
}

class _SearchStudentsScreenState extends ConsumerState<SearchStudentsScreen> {
  String _searchQuery = '';
  String _selectedSkill = 'Semua';
  String _selectedLevel = 'Semua';
  String _selectedAngkatan = 'Semua';
  bool _onlyLookingForTeam = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);
    final currentUser = ref.watch(currentUserProvider);
    final allUsers = (usersAsync.value ?? const <UserModel>[])
        .where((u) => u.uid != currentUser?.uid)
        .toList();

    final filteredStudents = allUsers.where((student) {
      final matchesQuery = _searchQuery.isEmpty ||
          student.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          student.npm.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          student.skills.any((s) => s.name.toLowerCase().contains(_searchQuery.toLowerCase()));

      final matchesSkill = _selectedSkill == 'Semua' ||
          student.skills.any((s) => s.name.toLowerCase() == _selectedSkill.toLowerCase());

      final matchesLevel = _selectedLevel == 'Semua' ||
          student.skills.any((s) => s.level.toLowerCase() == _selectedLevel.toLowerCase());

      final matchesAngkatan = _selectedAngkatan == 'Semua' || student.angkatan == _selectedAngkatan;

      final matchesAvailability = !_onlyLookingForTeam || student.isLookingForTeam;

      return matchesQuery && matchesSkill && matchesLevel && matchesAngkatan && matchesAvailability;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cari mahasiswa'),
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter & Search bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Cari skill (misal: Flutter, AI, UI/UX) atau nama',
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
                      // Skill dropdown
                      DropdownButton<String>(
                        value: _selectedSkill,
                        underline: const SizedBox(),
                        style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                        items: ['Semua', ...AppConstants.availableSkills.take(15)].map((s) => DropdownMenuItem(value: s, child: Text('Skill: $s'))).toList(),
                        onChanged: (val) => setState(() => _selectedSkill = val!),
                      ),
                      const SizedBox(width: 10),
                      // Level dropdown
                      DropdownButton<String>(
                        value: _selectedLevel,
                        underline: const SizedBox(),
                        style: const TextStyle(fontSize: 12, color: AppColors.secondary, fontWeight: FontWeight.w600),
                        items: ['Semua', ...AppConstants.skillLevels].map((l) => DropdownMenuItem(value: l, child: Text('Level: $l'))).toList(),
                        onChanged: (val) => setState(() => _selectedLevel = val!),
                      ),
                      const SizedBox(width: 10),
                      // Angkatan
                      DropdownButton<String>(
                        value: _selectedAngkatan,
                        underline: const SizedBox(),
                        style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                        items: ['Semua', '2021', '2022', '2023', '2024'].map((a) => DropdownMenuItem(value: a, child: Text('Angkatan $a'))).toList(),
                        onChanged: (val) => setState(() => _selectedAngkatan = val!),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Students List
          Expanded(
            child: filteredStudents.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.person_search_outlined,
                    title: 'Tidak Ada Mahasiswa Ditemukan',
                    message: 'Coba pilih kriteria skill lain atau atur filter pencarian.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredStudents.length,
                    itemBuilder: (context, index) {
                      final student = filteredStudents[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  AppAvatar(name: student.nama, imageUrl: student.fotoProfil, radius: 24),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          student.nama,
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'NPM ${student.npm} · TRPL ${student.angkatan} (${student.kelas})',
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (student.isLookingForTeam)
                                    const StatusBadge(status: 'Cari Tim', fontSize: 11),
                                ],
                              ),
                              const SizedBox(height: 12),

                              if (student.bio.isNotEmpty) ...[
                                Text(
                                  student.bio,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                                ),
                                const SizedBox(height: 12),
                              ],

                              // Skills tags
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: student.skills.map((s) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySurface,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(s.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
                                        const SizedBox(width: 4),
                                        Text('(${s.level})', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 14),
                              const Divider(height: 1),
                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => StudentDetailScreen(student: student)),
                                      );
                                    },
                                    child: const Text('Lihat Portofolio', style: TextStyle(fontSize: 12)),
                                  ),
                                  const Spacer(),
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.send_rounded, size: 14),
                                    label: const Text('Undang ke Tim', style: TextStyle(fontSize: 12)),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (_) => InviteStudentDialog(student: student),
                                      );
                                    },
                                  ),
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
