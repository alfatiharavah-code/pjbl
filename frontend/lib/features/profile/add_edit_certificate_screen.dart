import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/certificate_widgets.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';

class AddEditCertificateScreen extends ConsumerStatefulWidget {
  final CertificateItem? certificate;

  const AddEditCertificateScreen({super.key, this.certificate});

  @override
  ConsumerState<AddEditCertificateScreen> createState() =>
      _AddEditCertificateScreenState();
}

class _AddEditCertificateScreenState
    extends ConsumerState<AddEditCertificateScreen> {
  static const _allowedExtensions = ['jpg', 'jpeg', 'png', 'webp', 'pdf'];
  static const _maxFileBytes = 5 * 1024 * 1024; // must match the backend limit

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _issuerController = TextEditingController();
  final _credentialUrlController = TextEditingController();
  DateTime _issueDate = DateTime.now();
  bool _isLoading = false;
  bool _isDeleting = false;

  /// Newly picked file, not uploaded yet.
  UploadFile? _pickedFile;

  /// The user removed the file that is already stored on the server.
  bool _removeExistingFile = false;

  bool get _isEdit => widget.certificate != null;

  bool get _hasExistingFile =>
      (widget.certificate?.hasFile ?? false) && !_removeExistingFile;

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

  Future<void> _pickFile() async {
    final PlatformFile? file;
    try {
      file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: _allowedExtensions,
      );
    } catch (e) {
      _showMessage('Gagal membuka pemilih file: $e');
      return;
    }
    if (file == null) return; // cancelled

    final extension = file.name.split('.').last.toLowerCase();
    if (!_allowedExtensions.contains(extension)) {
      _showMessage('File harus berupa gambar (JPG, PNG, WebP) atau PDF.');
      return;
    }

    final bytes = await file.readAsBytes();
    if (bytes.length > _maxFileBytes) {
      _showMessage('Ukuran file maksimal 5 MB.');
      return;
    }

    setState(
      () => _pickedFile = UploadFile(
        field: 'file',
        bytes: bytes,
        filename: file!.name,
      ),
    );
  }

  void _showMessage(String message, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  Future<void> _saveCertificate() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isLoading = true);

    final newCert = CertificateItem(
      id: widget.certificate?.id ?? '',
      title: _titleController.text.trim(),
      issuer: _issuerController.text.trim(),
      issueDate: _issueDate,
      credentialUrl: _credentialUrlController.text.trim().isEmpty
          ? null
          : _credentialUrlController.text.trim(),
    );

    try {
      await ref
          .read(profileServiceProvider)
          .saveCertificate(
            newCert,
            file: _pickedFile,
            removeFile: _pickedFile == null && _removeExistingFile,
          );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage(e.toString());
      return;
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    _showMessage(
      _isEdit
          ? 'Sertifikat diperbarui, menunggu verifikasi admin'
          : 'Sertifikat dikirim, menunggu verifikasi admin',
      color: AppColors.success,
    );
    Navigator.pop(context);
  }

  Future<void> _deleteCertificate() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus sertifikat?'),
        content: Text(
          '"${widget.certificate!.title}" akan dihapus beserta filenya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      await ref
          .read(profileServiceProvider)
          .deleteCertificate(widget.certificate!.id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      _showMessage(e.toString());
      return;
    }
    if (!mounted) return;
    _showMessage('Sertifikat dihapus');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cert = widget.certificate;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Sertifikat' : 'Tambah Sertifikat'),
        backgroundColor: Colors.white,
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Hapus sertifikat',
              onPressed: _isDeleting || _isLoading ? null : _deleteCertificate,
              icon: _isDeleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline, color: AppColors.danger),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (cert != null) ...[
                _buildReviewBanner(cert),
                const SizedBox(height: 20),
              ],

              CustomTextField(
                controller: _titleController,
                label: 'Nama Sertifikat / Pelatihan',
                hint: 'Contoh: Belajar Fundamental Aplikasi Flutter',
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Nama sertifikat wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _issuerController,
                label: 'Penerbit / Organisasi',
                hint: 'Contoh: Dicoding, Google, Coursera, BNSP',
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Penerbit wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),

              const Text(
                'Tanggal Penerbitan',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${_issueDate.day}/${_issueDate.month}/${_issueDate.year}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'File Sertifikat',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 2),
              const Text(
                'Gambar (JPG, PNG, WebP) atau PDF, maksimal 5 MB. Admin akan memeriksa file ini.',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              _buildFilePicker(cert),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _credentialUrlController,
                label: 'Tautan Kredensial / Verifikasi Sertifikat',
                hint: 'https://',
                prefixIcon: Icons.verified_outlined,
              ),
              const SizedBox(height: 28),

              CustomButton(
                text: _isEdit
                    ? 'Simpan & Kirim Ulang'
                    : 'Kirim untuk Verifikasi',
                isLoading: _isLoading,
                onPressed: _isDeleting ? null : _saveCertificate,
              ),
              if (_isEdit) ...[
                const SizedBox(height: 8),
                const Text(
                  'Setiap perubahan akan dikirim ulang ke admin untuk diverifikasi.',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewBanner(CertificateItem cert) {
    final (Color bg, String message) = switch (cert.status) {
      CertificateItem.statusVerified => (
        AppColors.successLight,
        'Sertifikat ini sudah diverifikasi admin TRPL.',
      ),
      CertificateItem.statusRejected => (
        AppColors.dangerLight,
        'Ditolak admin${cert.rejectionReason != null ? ': ${cert.rejectionReason}' : '.'} Perbaiki lalu kirim ulang.',
      ),
      _ => (AppColors.warningLight, 'Sedang menunggu pemeriksaan admin.'),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CertificateStatusBadge(certificate: cert),
          const SizedBox(height: 6),
          Text(
            message,
            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildFilePicker(CertificateItem? cert) {
    // A newly picked file takes priority over the stored one.
    if (_pickedFile != null) {
      final isPdf = _pickedFile!.filename.toLowerCase().endsWith('.pdf');
      return _fileTile(
        icon: isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
        title: _pickedFile!.filename,
        subtitle:
            '${(_pickedFile!.bytes.length / 1024).toStringAsFixed(0)} KB · siap diunggah',
        trailing: IconButton(
          tooltip: 'Batalkan',
          icon: const Icon(Icons.close, size: 20),
          onPressed: () => setState(() => _pickedFile = null),
        ),
      );
    }

    if (_hasExistingFile) {
      return Column(
        children: [
          _fileTile(
            icon: cert!.isPdf
                ? Icons.picture_as_pdf_outlined
                : Icons.image_outlined,
            title: cert.isPdf ? 'File PDF terunggah' : 'Gambar terunggah',
            subtitle: 'Ketuk untuk melihat',
            onTap: () => openCertificateFile(context, cert),
            trailing: IconButton(
              tooltip: 'Hapus file',
              icon: const Icon(
                Icons.delete_outline,
                size: 20,
                color: AppColors.danger,
              ),
              onPressed: () => setState(() => _removeExistingFile = true),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _pickFile,
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: const Text('Ganti file'),
            ),
          ),
        ],
      );
    }

    return InkWell(
      onTap: _pickFile,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primaryLight.withValues(alpha: 0.5),
          ),
        ),
        child: const Column(
          children: [
            Icon(Icons.upload_file_rounded, color: AppColors.primary, size: 30),
            SizedBox(height: 6),
            Text(
              'Pilih gambar atau PDF',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fileTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
