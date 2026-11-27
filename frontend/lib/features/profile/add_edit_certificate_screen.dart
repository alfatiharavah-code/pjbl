import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';

class AddEditCertificateScreen extends ConsumerStatefulWidget {
  final CertificateItem? certificate;

  const AddEditCertificateScreen({super.key, this.certificate});

  @override
  ConsumerState<AddEditCertificateScreen> createState() => _AddEditCertificateScreenState();
}

class _AddEditCertificateScreenState extends ConsumerState<AddEditCertificateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _issuerController = TextEditingController();
  final _credentialUrlController = TextEditingController();
  DateTime _issueDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.certificate != null) {
      _titleController.text = widget.certificate!.title;
      _issuerController.text = widget.certificate!.issuer;
      _credentialUrlController.text = widget.certificate!.credentialUrl ?? '';
      _issueDate = widget.certificate!.issueDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _issuerController.dispose();
    _credentialUrlController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _issueDate,
      firstDate: DateTime(2018),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _issueDate = picked);
    }
  }

  Future<void> _saveCertificate() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(appDatabaseProvider).currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    final newCert = CertificateItem(
      id: widget.certificate?.id ?? 'cert_${const Uuid().v4().substring(0, 8)}',
      title: _titleController.text.trim(),
      issuer: _issuerController.text.trim(),
      issueDate: _issueDate,
      credentialUrl: _credentialUrlController.text.trim().isEmpty ? null : _credentialUrlController.text.trim(),
    );

    final updatedCerts = List<CertificateItem>.from(user.certificates);
    if (widget.certificate != null) {
      final idx = updatedCerts.indexWhere((c) => c.id == widget.certificate!.id);
      if (idx != -1) updatedCerts[idx] = newCert;
    } else {
      updatedCerts.insert(0, newCert);
    }

    await ref.read(appDatabaseProvider).updateUserProfile(user.copyWith(certificates: updatedCerts));

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sertifikat berhasil ditambahkan!'), backgroundColor: AppColors.success),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Tambah Sertifikat Keahlian'),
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
                controller: _titleController,
                label: 'Nama Sertifikat / Pelatihan',
                hint: 'Contoh: Belajar Fundamental Aplikasi Flutter',
                validator: (val) => val == null || val.trim().isEmpty ? 'Nama sertifikat wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _issuerController,
                label: 'Penerbit / Organisasi',
                hint: 'Contoh: Dicoding, Google, Coursera, BNSP',
                validator: (val) => val == null || val.trim().isEmpty ? 'Penerbit wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              const Text('Tanggal Penerbitan', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              InkWell(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: 10),
                      Text('${_issueDate.day}/${_issueDate.month}/${_issueDate.year}', style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _credentialUrlController,
                label: 'Tautan Kredensial / Verifikasi Sertifikat',
                hint: 'https://...',
                prefixIcon: Icons.verified_outlined,
              ),
              const SizedBox(height: 28),

              CustomButton(
                text: 'Simpan Sertifikat',
                isLoading: _isLoading,
                onPressed: _saveCertificate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
