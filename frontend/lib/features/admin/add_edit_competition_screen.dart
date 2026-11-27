import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/competition_model.dart';
import '../../providers/app_providers.dart';

class AddEditCompetitionScreen extends ConsumerStatefulWidget {
  final CompetitionModel? competition;

  const AddEditCompetitionScreen({super.key, this.competition});

  @override
  ConsumerState<AddEditCompetitionScreen> createState() => _AddEditCompetitionScreenState();
}

class _AddEditCompetitionScreenState extends ConsumerState<AddEditCompetitionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _penyelenggaraController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _hadiahController = TextEditingController();
  final _persyaratanController = TextEditingController();
  final _linkController = TextEditingController();

  String _selectedCategory = 'Software Development';
  String _selectedTingkat = 'Nasional';
  String _selectedStatus = AppConstants.compStatusOpen;
  DateTime _tanggalMulai = DateTime.now();
  DateTime _deadline = DateTime.now().add(const Duration(days: 30));
  DateTime _tanggalPelaksanaan = DateTime.now().add(const Duration(days: 45));
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.competition != null) {
      final c = widget.competition!;
      _namaController.text = c.nama;
      _penyelenggaraController.text = c.penyelenggara;
      _deskripsiController.text = c.deskripsi;
      _hadiahController.text = c.hadiah;
      _persyaratanController.text = c.persyaratan;
      _linkController.text = c.linkPendaftaran;
      _selectedCategory = c.kategori;
      _selectedTingkat = c.tingkat;
      _selectedStatus = c.status;
      _tanggalMulai = c.tanggalMulai;
      _deadline = c.deadline;
      _tanggalPelaksanaan = c.tanggalPelaksanaan;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _penyelenggaraController.dispose();
    _deskripsiController.dispose();
    _hadiahController.dispose();
    _persyaratanController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _saveCompetition() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final isEdit = widget.competition != null;
    final model = CompetitionModel(
      competitionId: isEdit ? widget.competition!.competitionId : 'comp_${const Uuid().v4().substring(0, 8)}',
      nama: _namaController.text.trim(),
      penyelenggara: _penyelenggaraController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
      kategori: _selectedCategory,
      tingkat: _selectedTingkat,
      tanggalMulai: _tanggalMulai,
      deadline: _deadline,
      tanggalPelaksanaan: _tanggalPelaksanaan,
      hadiah: _hadiahController.text.trim(),
      persyaratan: _persyaratanController.text.trim(),
      linkPendaftaran: _linkController.text.trim(),
      status: _selectedStatus,
      createdBy: 'admin_trpl',
      createdAt: isEdit ? widget.competition!.createdAt : DateTime.now(),
    );

    final db = ref.read(appDatabaseProvider);
    if (isEdit) {
      await db.updateCompetition(model);
    } else {
      await db.addCompetition(model);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isEdit ? 'Kompetisi diperbarui!' : 'Kompetisi resmi berhasil dipublikasikan!'), backgroundColor: AppColors.success),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.competition != null;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Kompetisi Lomba' : 'Tambah Kompetisi Resmi'),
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
                controller: _namaController,
                label: 'Nama Kompetisi / Lomba',
                hint: 'Contoh: GEMASTIK XVIII 2026',
                validator: (val) => val == null || val.trim().isEmpty ? 'Nama kompetisi wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _penyelenggaraController,
                label: 'Penyelenggara',
                hint: 'Contoh: Kemendikbudristek / UI / IPB',
                validator: (val) => val == null || val.trim().isEmpty ? 'Penyelenggara wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Kategori', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _selectedCategory,
                          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
                          items: AppConstants.competitionCategories.where((c) => c != 'Semua').map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12)))).toList(),
                          onChanged: (val) => setState(() => _selectedCategory = val!),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tingkat', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _selectedTingkat,
                          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
                          items: AppConstants.competitionLevels.map((l) => DropdownMenuItem(value: l, child: Text(l, style: const TextStyle(fontSize: 12)))).toList(),
                          onChanged: (val) => setState(() => _selectedTingkat = val!),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const Text('Status Pendaftaran', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                items: AppConstants.competitionStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) => setState(() => _selectedStatus = val!),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _deskripsiController,
                label: 'Deskripsi Lengkap Kompetisi',
                hint: 'Jelaskan cakupan lomba, divisi, dan tujuan kompetisi...',
                maxLines: 4,
                validator: (val) => val == null || val.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _hadiahController,
                label: 'Hadiah & Total Penghargaan',
                hint: 'Total Hadiah Rp 50.000.000 + Medali Emas',
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _persyaratanController,
                label: 'Persyaratan & Ketentuan Tim',
                hint: 'Mahasiswa aktif TRPL, tim 3 orang, proposal...',
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _linkController,
                label: 'Tautan Pendaftaran Resmi',
                hint: 'https://...',
                prefixIcon: Icons.link,
              ),
              const SizedBox(height: 28),

              CustomButton(
                text: isEdit ? 'Simpan Perubahan Lomba' : 'Publikasikan Lomba',
                isLoading: _isLoading,
                onPressed: _saveCompetition,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
