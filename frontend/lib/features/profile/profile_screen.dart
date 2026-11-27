import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/status_badge.dart';
import '../../providers/app_providers.dart';
import 'edit_profile_screen.dart';
import 'manage_skills_screen.dart';
import 'add_edit_project_screen.dart';
import 'add_edit_certificate_screen.dart';
import 'settings_screen.dart';
import '../auth/login_screen.dart';
import '../admin/admin_dashboard_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.value ?? ref.watch(appDatabaseProvider).currentUser;

    if (user == null) {
      return Scaffold(
        body: Center(
          child: CustomButton(
            text: 'Masuk ke Akun',
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profil & Portofolio'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 30),
        child: Column(
          children: [
            // Header Profile Card
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  AppAvatar(
                    name: user.nama,
                    imageUrl: user.fotoProfil,
                    radius: 40,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        user.nama,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (user.isVerified) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.verified, color: AppColors.primary, size: 18),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${user.npm} • Angkatan ${user.angkatan} (${user.kelas})',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),

                  // Open for Team status pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: user.isLookingForTeam ? AppColors.successLight : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: user.isLookingForTeam ? AppColors.success : AppColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          user.isLookingForTeam ? Icons.check_circle : Icons.remove_circle_outline,
                          size: 14,
                          color: user.isLookingForTeam ? AppColors.success : AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          user.isLookingForTeam ? 'Mencari Tim Lomba' : 'Sedang Tidak Mencari Tim',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: user.isLookingForTeam ? AppColors.success : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (user.bio.isNotEmpty) ...[
                    Text(
                      user.bio,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Action Button
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Edit Profil'),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => EditProfileScreen(user: user)),
                            );
                          },
                        ),
                      ),
                      if (user.isAdmin) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.admin_panel_settings, size: 16),
                            label: const Text('Admin Panel'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F172A),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // SKILLS SECTION
            _buildSection(
              title: 'Keahlian & Skill (${user.skills.length})',
              actionIcon: Icons.add_circle_outline,
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ManageSkillsScreen(user: user)),
                );
              },
              content: user.skills.isEmpty
                  ? const Text('Belum menambahkan skill.', style: TextStyle(color: AppColors.textMuted, fontSize: 12))
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: user.skills.map((s) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(s.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                              const SizedBox(width: 6),
                              StatusBadge(status: s.level, fontSize: 9, padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),

            // PORTFOLIO PROJECTS SECTION
            _buildSection(
              title: 'Portofolio & Proyek (${user.portfolio.length})',
              actionIcon: Icons.add_circle_outline,
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddEditProjectScreen()),
                );
              },
              content: user.portfolio.isEmpty
                  ? const Text('Belum ada portofolio proyek yang ditambahkan.', style: TextStyle(color: AppColors.textMuted, fontSize: 12))
                  : Column(
                      children: user.portfolio.map((proj) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(proj.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(proj.description, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 4,
                                children: proj.techStack.map((t) => Chip(
                                  label: Text(t, style: const TextStyle(fontSize: 10)),
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                )).toList(),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),

            // CERTIFICATES SECTION
            _buildSection(
              title: 'Sertifikat Kompetensi (${user.certificates.length})',
              actionIcon: Icons.add_circle_outline,
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddEditCertificateScreen()),
                );
              },
              content: user.certificates.isEmpty
                  ? const Text('Belum ada sertifikat yang diunggah.', style: TextStyle(color: AppColors.textMuted, fontSize: 12))
                  : Column(
                      children: user.certificates.map((cert) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.workspace_premium, color: AppColors.primary, size: 28),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(cert.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                    Text('${cert.issuer} • ${cert.issueDate.year}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),

            // SOCIAL LINKS
            _buildSection(
              title: 'Tautan & Media Sosial',
              content: Column(
                children: [
                  _buildLinkTile(Icons.code, 'GitHub', user.github ?? 'Belum ditambahkan'),
                  const Divider(height: 12),
                  _buildLinkTile(Icons.work_outline, 'LinkedIn', user.linkedin ?? 'Belum ditambahkan'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    IconData? actionIcon,
    VoidCallback? onAction,
    required Widget content,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              if (actionIcon != null && onAction != null)
                IconButton(
                  icon: Icon(actionIcon, size: 20, color: AppColors.primary),
                  onPressed: onAction,
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  Widget _buildLinkTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 12, color: AppColors.primary)),
      ],
    );
  }
}
