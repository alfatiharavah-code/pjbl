import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';

class ManageSkillsScreen extends ConsumerStatefulWidget {
  final UserModel user;

  const ManageSkillsScreen({super.key, required this.user});

  @override
  ConsumerState<ManageSkillsScreen> createState() => _ManageSkillsScreenState();
}

class _ManageSkillsScreenState extends ConsumerState<ManageSkillsScreen> {
  late List<SkillItem> _skills;
  String _selectedSkill = AppConstants.availableSkills.first;
  String _selectedLevel = 'Intermediate';

  @override
  void initState() {
    super.initState();
    _skills = List.from(widget.user.skills);
  }

  void _addSkill() {
    if (_skills.any((s) => s.name.toLowerCase() == _selectedSkill.toLowerCase())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Skill ini sudah ditambahkan.')),
      );
      return;
    }

    setState(() {
      _skills.add(SkillItem(name: _selectedSkill, level: _selectedLevel));
    });
  }

  void _removeSkill(int index) {
    setState(() {
      _skills.removeAt(index);
    });
  }

  bool _isSaving = false;

  Future<void> _saveAllSkills() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      await ref.read(profileServiceProvider).syncSkills(_skills);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Daftar skill berhasil disimpan'), backgroundColor: AppColors.success),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kelola skill'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Add Skill Form Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tambah Skill Baru', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 12),
                  const Text('Pilih Skill / Teknologi TRPL', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedSkill,
                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                    items: AppConstants.availableSkills.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (val) => setState(() => _selectedSkill = val!),
                  ),
                  const SizedBox(height: 12),
                  const Text('Level Kemampuan', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedLevel,
                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                    items: AppConstants.skillLevels.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
                    onChanged: (val) => setState(() => _selectedLevel = val!),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'Tambahkan ke Profil',
                    icon: Icons.add,
                    onPressed: _addSkill,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Current Skills List
            Text('Skill Anda (${_skills.length})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            const SizedBox(height: 10),

            if (_skills.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada skill yang dipilih.', style: TextStyle(color: AppColors.textMuted)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _skills.length,
                itemBuilder: (context, index) {
                  final s = _skills[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StatusBadge(status: s.level),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                            onPressed: () => _removeSkill(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 28),

            CustomButton(
              text: 'Simpan Semua Skill',
              onPressed: _saveAllSkills,
            ),
          ],
        ),
      ),
    );
  }
}
