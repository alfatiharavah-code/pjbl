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
import '../../core/widgets/certificate_widgets.dart';
import 'settings_screen.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends ConsumerWidget {
  final VoidCallback? onBack;
  const ProfileScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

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
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        leading: onBack != null
            ? IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: onBack)
            : null,
        title: const Text('Profil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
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
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.divider),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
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
                          fontWeight: FontWeight.w600,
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
                    '${user.npm} · Angkatan ${user.angkatan} · ${user.kelas}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 10),

                  StatusBadge(status: user.isLookingForTeam ? 'Mencari tim lomba' : 'Tidak sedang mencari tim'),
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
                          label: const Text('Edit profil'),

                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => EditProfileScreen(user: user)),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // SKILLS SECTION
            _buildSection(
              title: 'Skill',
              count: user.skills.length,
              actionIcon: Icons.add_rounded,
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ManageSkillsScreen(user: user)),
                );
              },
              content: user.skills.isEmpty
                  ? const Text('Belum menambahkan skill', style: TextStyle(color: AppColors.textMuted, fontSize: 14))
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: user.skills.map((s) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.raised,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: s.name, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
                                TextSpan(text: '  ${s.level}', style: const TextStyle(color: AppColors.textMuted)),
                              ],
                            ),
                            style: const TextStyle(fontSize: 13),
                          ),
                        );
                      }).toList(),
                    ),
            ),

            // PORTFOLIO PROJECTS SECTION
            _buildSection(
              title: 'Portofolio',
              count: user.portfolio.length,
              actionIcon: Icons.add_rounded,
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddEditProjectScreen()),
                );
              },
              content: user.portfolio.isEmpty
                  ? const Text('Belum ada portofolio proyek yang ditambahkan', style: TextStyle(color: AppColors.textMuted, fontSize: 12))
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
                              Text(proj.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(proj.description, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 4,
                                children: proj.techStack.map((t) => Chip(
                                  label: Text(t, style: const TextStyle(fontSize: 11)),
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
              title: 'Sertifikat',
              count: user.certificates.length,
              actionIcon: Icons.add_rounded,
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddEditCertificateScreen()),
                );
              },
              content: user.certificates.isEmpty
                  ? const Text('Belum ada sertifikat yang diunggah', style: TextStyle(color: AppColors.textMuted, fontSize: 12))
                  : Column(
                      children: user.certificates.map((cert) {
                        return InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AddEditCertificateScreen(certificate: cert)),
                          ),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: cert.isRejected ? AppColors.danger.withValues(alpha: 0.4) : AppColors.divider),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  cert.isPdf ? Icons.picture_as_pdf_outlined : Icons.workspace_premium,
                                  color: AppColors.primary,
                                  size: 28,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(cert.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                      Text('${cert.issuer} · ${cert.issueDate.year}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                      const SizedBox(height: 4),
                                      CertificateStatusBadge(certificate: cert),
                                      if (cert.isRejected && cert.rejectionReason != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          'Alasan: ${cert.rejectionReason}',
                                          style: const TextStyle(fontSize: 11, color: AppColors.danger),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (cert.hasFile)
                                  IconButton(
                                    tooltip: 'Lihat file',
                                    icon: const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.textSecondary),
                                    onPressed: () => openCertificateFile(context, cert),
                                  )
                                else
                                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                              ],
                            ),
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
    int? count,
    IconData? actionIcon,
    VoidCallback? onAction,
    required Widget content,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: title),
                    if (count != null)
                      TextSpan(text: '  $count', style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w400)),
                  ],
                ),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
              if (actionIcon != null && onAction != null)
                IconButton(
                  icon: Icon(actionIcon, size: 22, color: AppColors.textSecondary),
                  tooltip: 'Tambah',
                  onPressed: onAction,
                )
              else
                const SizedBox(height: 48),
            ],
          ),
          Padding(padding: const EdgeInsets.only(right: 8), child: content),
        ],
      ),
    );
  }

  Widget _buildLinkTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 12, color: AppColors.primary)),
      ],
    );
  }
}
