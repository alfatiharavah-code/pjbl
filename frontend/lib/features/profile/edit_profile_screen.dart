import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  final UserModel user;

  const EditProfileScreen({super.key, required this.user});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _bioController;
  late TextEditingController _githubController;
  late TextEditingController _linkedinController;
  late TextEditingController _personalSiteController;
  late bool _isLookingForTeam;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _bioController = TextEditingController(text: widget.user.bio);
    _githubController = TextEditingController(text: widget.user.github ?? '');
    _linkedinController = TextEditingController(text: widget.user.linkedin ?? '');
    _personalSiteController = TextEditingController(text: widget.user.personalSite ?? '');
    _isLookingForTeam = widget.user.isLookingForTeam;
  }

  @override
  void dispose() {
    _bioController.dispose();
    _githubController.dispose();
    _linkedinController.dispose();
    _personalSiteController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final updated = widget.user.copyWith(
      bio: _bioController.text.trim(),
      github: _githubController.text.trim().isEmpty ? null : _githubController.text.trim(),
      linkedin: _linkedinController.text.trim().isEmpty ? null : _linkedinController.text.trim(),
      personalSite: _personalSiteController.text.trim().isEmpty ? null : _personalSiteController.text.trim(),
      isLookingForTeam: _isLookingForTeam,
    );

    try {
      await ref.read(profileServiceProvider).updateProfile(updated);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      return;
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil diperbarui'), backgroundColor: AppColors.success),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Edit profil'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Looking for Team Toggle
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person_search, color: AppColors.primary),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Status Ketersediaan Tim', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Text('Tampilkan profil Anda saat mahasiswa lain mencari tim', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isLookingForTeam,
                      activeColor: AppColors.primary,
                      onChanged: (val) => setState(() => _isLookingForTeam = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              CustomTextField(
                controller: _bioController,
                label: 'Bio / Deskripsi Diri',
                hint: 'Ceritakan minat teknologi, motivasi lomba, atau keahlianmu',
                maxLines: 4,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _githubController,
                label: 'Tautan GitHub',
                hint: 'https://github.com/username',
                prefixIcon: Icons.code,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _linkedinController,
                label: 'Tautan LinkedIn',
                hint: 'https://linkedin.com/in/username',
                prefixIcon: Icons.link,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _personalSiteController,
                label: 'Website / Portofolio Web (Opsional)',
                hint: 'https://portfolio-kamu.com',
                prefixIcon: Icons.language,
              ),
              const SizedBox(height: 28),

              CustomButton(
                text: 'Simpan Perubahan',
                isLoading: _isLoading,
                onPressed: _saveProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
