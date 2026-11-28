import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/competition_model.dart';
import '../../models/team_model.dart';
import '../../providers/app_providers.dart';
import 'team_detail_screen.dart';

class CreateTeamScreen extends ConsumerStatefulWidget {
  final CompetitionModel? preselectedCompetition;
  final TeamModel? teamToEdit;

  const CreateTeamScreen({super.key, this.preselectedCompetition, this.teamToEdit});

  @override
  ConsumerState<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends ConsumerState<CreateTeamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaTimController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _tujuanTimController = TextEditingController();
  final _ideKonsepController = TextEditingController();
  final _customCategoryController = TextEditingController();

  /// Dropdown value for "Lain-lain", which reveals a free-text category field.
  static const _otherCategory = '__lainnya__';
  bool _categoryResolved = false;
  
  String? _selectedCompetitionId;
  String _namaLomba = '';
  String _selectedCategory = 'Software Development';
  int _maxMembers = 3;
  DateTime _deadline = DateTime.now().add(const Duration(days: 20));
  
  final List<String> _selectedSkills = [];
  final List<String> _selectedRoles = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.teamToEdit != null) {
      final t = widget.teamToEdit!;
      _namaTimController.text = t.namaTim;
      _deskripsiController.text = t.deskripsi;
      _tujuanTimController.text = t.tujuanTim;
      _ideKonsepController.text = t.ideKonsep;
      _selectedCompetitionId = t.competitionId.isEmpty ? null : t.competitionId;
      _namaLomba = t.namaLomba;
      _selectedCategory = t.kategori;
      _maxMembers = t.maxMembers;
      _deadline = t.deadline;
      _selectedSkills.addAll(t.skillsNeeded);
      _selectedRoles.addAll(t.rolesNeeded);
    } else if (widget.preselectedCompetition != null) {
      final c = widget.preselectedCompetition!;
      _selectedCompetitionId = c.competitionId;
      _namaLomba = c.nama;
      _selectedCategory = c.kategori;
      _deadline = c.deadline;
    }
  }

  @override
  void dispose() {
    _namaTimController.dispose();
    _deskripsiController.dispose();
    _tujuanTimController.dispose();
    _ideKonsepController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  void _toggleSkill(String skill) {
    setState(() {
      if (_selectedSkills.contains(skill)) {
        _selectedSkills.remove(skill);
      } else {
        _selectedSkills.add(skill);
      }
    });
  }

  void _toggleRole(String role) {
    setState(() {
      if (_selectedRoles.contains(role)) {
        _selectedRoles.remove(role);
      } else {
        _selectedRoles.add(role);
      }
    });
  }

  Future<void> _submitTeam() async {
    if (!_formKey.currentState!.validate()) return;
    if (_namaLomba.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih atau masukkan nama lomba yang ingin diikuti.')),
      );
      return;
    }
    if (_selectedRoles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih minimal 1 role anggota yang dibutuhkan.')),
      );
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      final isEdit = widget.teamToEdit != null;

      final team = TeamModel(
        teamId: isEdit ? widget.teamToEdit!.teamId : '',
        namaTim: _namaTimController.text.trim(),
        competitionId: _selectedCompetitionId ?? '',
        namaLomba: _namaLomba.trim(),
        ownerId: isEdit ? widget.teamToEdit!.ownerId : user.uid,
        ownerName: isEdit ? widget.teamToEdit!.ownerName : user.nama,
        ownerAvatar: isEdit ? widget.teamToEdit!.ownerAvatar : user.fotoProfil,
        deskripsi: _deskripsiController.text.trim(),
        kategori: _effectiveCategory,
        tujuanTim: _tujuanTimController.text.trim(),
        ideKonsep: _ideKonsepController.text.trim(),
        skillsNeeded: _selectedSkills,
        rolesNeeded: _selectedRoles,
        maxMembers: _maxMembers,
        memberIds: isEdit ? widget.teamToEdit!.memberIds : [user.uid],
        status: isEdit ? widget.teamToEdit!.status : AppConstants.teamStatusSearching,
        deadline: _deadline,
        createdAt: isEdit ? widget.teamToEdit!.createdAt : DateTime.now(),
      );

      final service = ref.read(teamServiceProvider);
      final saved = isEdit ? await service.update(team) : await service.create(team);
      refreshTeamData(ref);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEdit ? 'Tim berhasil diperbarui!' : 'Tim lomba berhasil dibuat!'),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => TeamDetailScreen(team: saved)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String get _effectiveCategory =>
      _selectedCategory == _otherCategory ? _customCategoryController.text.trim() : _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final comps = ref.watch(allCompetitionsProvider).value ?? const <CompetitionModel>[];
    final categoriesAsync = ref.watch(categoriesProvider);
    final categoryOptions = categoriesAsync.value ?? const <String>[];
    // A category that is not in the official list (typed earlier, or renamed
    // by admins) opens in "Lain-lain" with its text prefilled.
    if (!_categoryResolved && categoriesAsync.hasValue) {
      _categoryResolved = true;
      if (_selectedCategory.isNotEmpty &&
          _selectedCategory != _otherCategory &&
          !categoryOptions.contains(_selectedCategory)) {
        _customCategoryController.text = _selectedCategory;
        _selectedCategory = _otherCategory;
      }
    }
    final dropdownValue = _selectedCategory == _otherCategory || categoryOptions.contains(_selectedCategory)
        ? _selectedCategory
        : null;
    final isEdit = widget.teamToEdit != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit tim' : 'Buat tim'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                controller: _namaTimController,
                label: 'Nama Tim Lomba',
                hint: 'Contoh: CyberTRPL, DevForge, AlphaTeam',
                validator: (val) => val == null || val.trim().isEmpty ? 'Nama tim wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // Competition selection
              const Text('Lomba yang diikuti', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                isExpanded: true,
                value: comps.any((c) => c.competitionId == _selectedCompetitionId) ? _selectedCompetitionId : null,
                hint: Text(_namaLomba.isNotEmpty ? _namaLomba : 'Pilih dari daftar lomba resmi', overflow: TextOverflow.ellipsis),
                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                items: comps.map((c) => DropdownMenuItem(
                  value: c.competitionId,
                  child: Text(c.nama, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                )).toList(),
                onChanged: (compId) {
                  setState(() {
                    _selectedCompetitionId = compId;
                    final comp = comps.firstWhere((c) => c.competitionId == compId);
                    _namaLomba = comp.nama;
                    _selectedCategory = comp.kategori;
                    _deadline = comp.deadline;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Category dropdown
              const Text('Kategori lomba', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                isExpanded: true,
                value: dropdownValue,
                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                hint: const Text('Pilih kategori'),
                items: [
                  for (final cat in categoryOptions)
                    DropdownMenuItem(value: cat, child: Text(cat, style: const TextStyle(fontSize: 14))),
                  const DropdownMenuItem(
                    value: _otherCategory,
                    child: Text('Lain-lain', style: TextStyle(fontSize: 14)),
                  ),
                ],
                validator: (val) => val == null ? 'Pilih kategori lomba' : null,
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),
              if (_selectedCategory == _otherCategory) ...[
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _customCategoryController,
                  hint: 'Tulis kategori lomba',
                  validator: (val) {
                    final text = val?.trim() ?? '';
                    if (text.isEmpty) return 'Tulis nama kategorinya';
                    if (text.length > 100) return 'Maksimal 100 karakter';
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 16),

              CustomTextField(
                controller: _deskripsiController,
                label: 'Deskripsi Tim & Rekrutmen',
                hint: 'Jelaskan tim Anda, siapa yang dicari, dan komitmen waktu',
                maxLines: 3,
                validator: (val) => val == null || val.trim().isEmpty ? 'Deskripsi tim wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _tujuanTimController,
                label: 'Tujuan Tim',
                hint: 'Contoh: Lolos babak final, publikasi paper, menjuarai kompetisi',
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _ideKonsepController,
                label: 'Ide / Konsep Proyek Lomba',
                hint: 'Rangkuman singkat ide produk atau tema inovasi yang akan diajukan',
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Max Members
              const Text('Jumlah anggota maksimal', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final n in [2, 3, 4, 5])
                    ChoiceChip(
                      label: Text('$n orang'),
                      selected: _maxMembers == n,
                      onSelected: (_) => setState(() => _maxMembers = n),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // ROLES NEEDED
              const Text('Role Anggota yang Dibutuhkan', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 6),
              const Text('Pilih role spesifik yang dibutuhkan tim Anda:', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.availableRoles.map((role) {
                  final isSelected = _selectedRoles.contains(role);
                  return FilterChip(
                    selected: isSelected,
                    label: Text(role),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                    onSelected: (_) => _toggleRole(role),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // SKILLS NEEDED
              const Text('Skill yang Dibutuhkan', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 6),
              const Text('Pilih skill teknis untuk memudahkan rekomendasi mahasiswa:', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: AppConstants.availableSkills.take(16).map((skill) {
                  final isSelected = _selectedSkills.contains(skill);
                  return FilterChip(
                    selected: isSelected,
                    label: Text(skill),
                    selectedColor: AppColors.secondary,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                    onSelected: (_) => _toggleSkill(skill),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              CustomButton(
                text: isEdit ? 'Simpan Perubahan Tim' : 'Publikasikan Tim Lomba',
                isLoading: _isLoading,
                onPressed: _submitTeam,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
