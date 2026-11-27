import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/student_model.dart';
import '../../providers/app_providers.dart';
import '../auth/login_screen.dart';
import '../dashboard/main_navigation_screen.dart';
import 'add_edit_competition_screen.dart';
import 'admin_statistics_screen.dart';
import 'broadcast_announcement_dialog.dart';
import 'manage_competitions_screen.dart';
import 'manage_students_screen.dart';
import 'manage_users_screen.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  final int initialTab;
  const AdminDashboardScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  void _showAddStudentQuickDialog() {
    final npmCtrl = TextEditingController();
    final namaCtrl = TextEditingController();
    final angkatanCtrl = TextEditingController(text: '2023');
    final kelasCtrl = TextEditingController(text: 'TRPL-A');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Mahasiswa TRPL Cepat'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(controller: npmCtrl, label: 'NPM', hint: 'Contoh: 2315061099'),
              const SizedBox(height: 12),
              CustomTextField(controller: namaCtrl, label: 'Nama Lengkap', hint: 'Nama mahasiswa'),
              const SizedBox(height: 12),
              CustomTextField(controller: angkatanCtrl, label: 'Angkatan', hint: '2023'),
              const SizedBox(height: 12),
              CustomTextField(controller: kelasCtrl, label: 'Kelas', hint: 'TRPL-A'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (npmCtrl.text.trim().isEmpty || namaCtrl.text.trim().isEmpty) return;
              final student = StudentModel(
                npm: npmCtrl.text.trim(),
                nama: namaCtrl.text.trim(),
                angkatan: angkatanCtrl.text.trim(),
                kelas: kelasCtrl.text.trim(),
                status: 'active',
              );
              await ref.read(appDatabaseProvider).addStudent(student);
              if (mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Mahasiswa ${student.nama} (${student.npm}) berhasil ditambahkan!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(allStudentsProvider);
    final usersAsync = ref.watch(allUsersProvider);
    final compsAsync = ref.watch(allCompetitionsProvider);
    final teamsAsync = ref.watch(allTeamsProvider);

    final allStudents = studentsAsync.value ?? ref.watch(appDatabaseProvider).allStudents;
    final allUsers = usersAsync.value ?? ref.watch(appDatabaseProvider).allUsers;
    final allCompetitions = compsAsync.value ?? ref.watch(appDatabaseProvider).allCompetitions;
    final allTeams = teamsAsync.value ?? ref.watch(appDatabaseProvider).allTeams;

    final unverifiedUsers = allUsers.where((u) => !u.isVerified && !u.isAdmin).toList();

    final tabs = [
      _buildOverviewTab(allStudents.length, allUsers.length, allCompetitions.length, allTeams.length, unverifiedUsers, allCompetitions),
      const ManageStudentsScreen(isTab: true),
      const ManageCompetitionsScreen(isTab: true),
      const ManageUsersScreen(isTab: true),
      const AdminStatisticsScreen(isTab: true),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabTapped,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE2E8F0),
          elevation: 0,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primary),
              label: 'Ringkasan',
            ),
            const NavigationDestination(
              icon: Icon(Icons.school_outlined),
              selectedIcon: Icon(Icons.school_rounded, color: AppColors.primary),
              label: 'Mahasiswa',
            ),
            const NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined),
              selectedIcon: Icon(Icons.emoji_events_rounded, color: AppColors.primary),
              label: 'Lomba',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: unverifiedUsers.isNotEmpty,
                label: Text('${unverifiedUsers.length}'),
                backgroundColor: AppColors.warning,
                child: const Icon(Icons.manage_accounts_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: unverifiedUsers.isNotEmpty,
                label: Text('${unverifiedUsers.length}'),
                backgroundColor: AppColors.warning,
                child: const Icon(Icons.manage_accounts_rounded, color: AppColors.primary),
              ),
              label: 'Pengguna',
            ),
            const NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded, color: AppColors.primary),
              label: 'Statistik',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(
    int totalStudents,
    int totalUsers,
    int totalCompetitions,
    int totalTeams,
    List unverifiedUsers,
    List allCompetitions,
  ) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Portal Administrator TRPL'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.campaign_outlined, color: AppColors.primary),
            tooltip: 'Kirim Broadcast',
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => const BroadcastAnnouncementDialog(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.danger),
            tooltip: 'Keluar',
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Konfirmasi Keluar Admin'),
                  content: const Text('Apakah Anda yakin ingin keluar dari akun administrator?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ref.read(appDatabaseProvider).logout();
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                          (route) => false,
                        );
                      },
                      child: const Text('Keluar', style: TextStyle(color: AppColors.danger)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 1. Welcome Admin Hero Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.admin_panel_settings, color: Colors.amber, size: 28),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat Datang, Admin TRPL',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Koordinator Kompetisi & Database Mahasiswa',
                            style: TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(status: 'Role: Admin', fontSize: 10),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.shield_outlined, color: Colors.greenAccent, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Sistem terisolasi Cloud Firestore: Mahasiswa tidak dapat mengubah role akun.',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2. Aksi Cepat Admin
          const Text('Aksi Cepat Administrator', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.person_add_alt_1_outlined,
                  label: '+ Mahasiswa',
                  color: AppColors.primary,
                  onTap: _showAddStudentQuickDialog,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.emoji_events_outlined,
                  label: '+ Lomba',
                  color: Colors.amber.shade800,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddEditCompetitionScreen()),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.campaign_outlined,
                  label: 'Broadcast',
                  color: AppColors.danger,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => const BroadcastAnnouncementDialog(),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.visibility_outlined,
                  label: 'Mode Mhs',
                  color: const Color(0xFF0D9488),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 3. Ringkasan Statistik Sistem (4 Metrics)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Statistik Sistem TRPL', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              GestureDetector(
                onTap: () => setState(() => _currentIndex = 4),
                child: const Text('Buka Analitik >', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              InkWell(
                onTap: () => setState(() => _currentIndex = 1),
                child: _buildStatCard('Master Mahasiswa', '$totalStudents Mhs', Icons.school_outlined, AppColors.secondary, 'Kelola Database >'),
              ),
              InkWell(
                onTap: () => setState(() => _currentIndex = 3),
                child: _buildStatCard('Akun Terdaftar', '$totalUsers Akun', Icons.people_alt_outlined, AppColors.primary, 'Verifikasi Akun >'),
              ),
              InkWell(
                onTap: () => setState(() => _currentIndex = 2),
                child: _buildStatCard('Kompetisi Lomba', '$totalCompetitions Lomba', Icons.emoji_events_outlined, Colors.amber.shade700, 'Kelola Lomba >'),
              ),
              InkWell(
                onTap: () => setState(() => _currentIndex = 4),
                child: _buildStatCard('Total Tim Lomba', '$totalTeams Tim', Icons.hub_outlined, AppColors.accent, 'Lihat Statistik >'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 4. Mahasiswa Menunggu Verifikasi
          if (unverifiedUsers.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      'Perlu Verifikasi (${unverifiedUsers.length})',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => setState(() => _currentIndex = 3),
                  child: const Text('Lihat Semua >', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: unverifiedUsers.length > 3 ? 3 : unverifiedUsers.length,
              itemBuilder: (context, idx) {
                final u = unverifiedUsers[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: AppAvatar(name: u.nama, imageUrl: u.fotoProfil, radius: 20),
                    title: Text(u.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('NPM: ${u.npm} • ${u.kelas}', style: const TextStyle(fontSize: 11)),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                      ),
                      onPressed: () async {
                        await ref.read(appDatabaseProvider).toggleUserVerification(u.uid);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Akun ${u.nama} berhasil diverifikasi!'), backgroundColor: AppColors.success),
                          );
                        }
                      },
                      child: const Text('Verifikasi', style: TextStyle(fontSize: 11, color: Colors.white)),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],

          // 5. Informasi Kompetisi Terakhir
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Kompetisi Terbaru', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              GestureDetector(
                onTap: () => setState(() => _currentIndex = 2),
                child: const Text('Kelola Semua >', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...allCompetitions.take(3).map((comp) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.emoji_events, color: Colors.amber.shade800, size: 24),
                ),
                title: Text(comp.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: Text('${comp.penyelenggara} • ${comp.tingkat}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                trailing: StatusBadge(status: comp.status, fontSize: 10),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String count, IconData icon, Color color, String actionText) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 22),
              Text(count, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(actionText, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
