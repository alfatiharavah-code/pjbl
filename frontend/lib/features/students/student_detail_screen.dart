import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/user_model.dart';
import 'invite_student_dialog.dart';
import '../../core/widgets/certificate_widgets.dart';

class StudentDetailScreen extends ConsumerWidget {
  final UserModel student;

  const StudentDetailScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(student.nama),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 30),
        child: Column(
          children: [
            // Header
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              child: Column(
                children: [
                  AppAvatar(name: student.nama, imageUrl: student.fotoProfil, radius: 40),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(student.nama, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      if (student.isVerified) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.verified, color: AppColors.primary, size: 18),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${student.npm} · TRPL ${student.angkatan} (${student.kelas})',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),

                  if (student.bio.isNotEmpty)
                    Text(
                      student.bio,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                    ),
                  const SizedBox(height: 16),

                  CustomButton(
                    text: 'Undang ke Tim Lomba Saya',
                    icon: Icons.person_add_rounded,
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => InviteStudentDialog(student: student),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // SKILLS SECTION
            _buildCard(
              title: 'Skill & Keahlian Teknis (${student.skills.length})',
              child: student.skills.isEmpty
                  ? const Text('Belum mencantumkan skill.', style: TextStyle(color: AppColors.textMuted))
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: student.skills.map((s) {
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
                              Text(s.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                              const SizedBox(width: 6),
                              StatusBadge(status: s.level, fontSize: 11),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),

            // ACHIEVEMENTS SECTION
            if (student.achievements.isNotEmpty)
              _buildCard(
                title: 'Prestasi & Riwayat Lomba (${student.achievements.length})',
                child: Column(
                  children: student.achievements.map((ach) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.emoji_events, color: AppColors.warning, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(ach, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

            // PORTFOLIO PROJECTS
            _buildCard(
              title: 'Portofolio Proyek (${student.portfolio.length})',
              child: student.portfolio.isEmpty
                  ? const Text('Belum ada proyek yang ditampilkan.', style: TextStyle(color: AppColors.textMuted))
                  : Column(
                      children: student.portfolio.map((p) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(p.description, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 4,
                                children: p.techStack.map((t) => Chip(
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

            // CERTIFICATES
            _buildCard(
              title: 'Sertifikat Kompetensi (${student.certificates.length})',
              child: student.certificates.isEmpty
                  ? const Text('Belum ada sertifikat terlampir.', style: TextStyle(color: AppColors.textMuted))
                  : Column(
                      children: student.certificates.map((c) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          onTap: c.hasFile ? () => openCertificateFile(context, c) : null,
                          leading: Icon(
                            c.isPdf ? Icons.picture_as_pdf_outlined : Icons.workspace_premium,
                            color: AppColors.primary,
                            size: 28,
                          ),
                          title: Text(c.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${c.issuer} · ${c.issueDate.year}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              const SizedBox(height: 4),
                              CertificateStatusBadge(certificate: c),
                            ],
                          ),
                          trailing: c.hasFile
                              ? const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.textSecondary)
                              : null,
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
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
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
