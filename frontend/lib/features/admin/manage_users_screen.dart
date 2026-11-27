import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_badge.dart';
import '../../providers/app_providers.dart';

class ManageUsersScreen extends ConsumerStatefulWidget {
  final bool isTab;
  const ManageUsersScreen({super.key, this.isTab = false});

  @override
  ConsumerState<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends ConsumerState<ManageUsersScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'Semua'; // 'Semua', 'Terverifikasi', 'Belum Verifikasi', 'Mahasiswa', 'Admin'

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);
    final allUsers = usersAsync.value ?? ref.watch(appDatabaseProvider).allUsers;

    final filteredUsers = allUsers.where((u) {
      final matchesSearch = _searchQuery.isEmpty ||
          u.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          u.npm.contains(_searchQuery) ||
          u.email.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesFilter = switch (_selectedFilter) {
        'Terverifikasi' => u.isVerified,
        'Belum Verifikasi' => !u.isVerified,
        'Mahasiswa' => !u.isAdmin,
        'Admin' => u.isAdmin,
        _ => true,
      };

      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manajemen Pengguna TRPL'),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: !widget.isTab,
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
                    hintText: 'Cari nama, NPM, atau email akun...',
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
                    children: ['Semua', 'Terverifikasi', 'Belum Verifikasi', 'Mahasiswa', 'Admin'].map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                          onSelected: (_) => setState(() => _selectedFilter = filter),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // User Accounts List
          Expanded(
            child: filteredUsers.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.person_off_outlined,
                    title: 'Tidak Ada Akun Ditemukan',
                    message: 'Coba sesuaikan kata kunci pencarian atau filter yang dipilih.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  AppAvatar(name: user.nama, imageUrl: user.fotoProfil, radius: 24),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                user.nama,
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                              ),
                                            ),
                                            if (user.isAdmin)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.amber.shade100,
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: Colors.amber.shade400),
                                                ),
                                                child: const Text('ADMIN', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.amber)),
                                              )
                                            else
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primarySurface,
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: const Text('MAHASISWA', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'NPM: ${user.npm} • TRPL ${user.angkatan} (${user.kelas})',
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                        Text(
                                          user.email,
                                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Divider(height: 1),
                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  StatusBadge(
                                    status: user.isVerified ? 'Terverifikasi' : 'Belum Verifikasi',
                                    fontSize: 10,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Daftar: ${AppFormatters.formatDate(user.createdAt)}',
                                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                                  ),
                                  const Spacer(),

                                  // Action: Toggle Verifikasi Mahasiswa
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      side: BorderSide(
                                        color: user.isVerified ? AppColors.danger : AppColors.success,
                                      ),
                                    ),
                                    onPressed: () {
                                      ref.read(appDatabaseProvider).toggleUserVerification(user.uid);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            user.isVerified
                                                ? 'Verifikasi mahasiswa ${user.nama} dicabut.'
                                                : 'Mahasiswa ${user.nama} berhasil diverifikasi!',
                                          ),
                                          backgroundColor: user.isVerified ? AppColors.danger : AppColors.success,
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      user.isVerified ? 'Cabut Verif' : 'Verifikasi',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: user.isVerified ? AppColors.danger : AppColors.success,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),

                                  // Action: Delete user account
                                  if (!user.isAdmin)
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                                      tooltip: 'Hapus Akun Pengguna',
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text('Hapus Akun Pengguna?'),
                                            content: Text('Hapus akun ${user.nama} (${user.npm})? Mahasiswa dapat mendaftar ulang jika data di master mahasiswa TRPL masih aktif.'),
                                            actions: [
                                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(ctx);
                                                  ref.read(appDatabaseProvider).deleteUser(user.uid);
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text('Akun pengguna berhasil dihapus.')),
                                                  );
                                                },
                                                child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
                                              ),
                                            ],
                                          ),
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
