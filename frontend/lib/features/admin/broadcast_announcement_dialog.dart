import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../providers/app_providers.dart';

class BroadcastAnnouncementDialog extends ConsumerStatefulWidget {
  const BroadcastAnnouncementDialog({super.key});

  @override
  ConsumerState<BroadcastAnnouncementDialog> createState() => _BroadcastAnnouncementDialogState();
}

class _BroadcastAnnouncementDialogState extends ConsumerState<BroadcastAnnouncementDialog> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _sendBroadcast() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul dan isi pengumuman wajib diisi.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final db = ref.read(appDatabaseProvider);
    final users = db.allUsers;

    for (var u in users) {
      db.addNotification(
        receiverId: u.uid,
        title: '[PENGUMUMAN TRPL] $title',
        body: body,
        type: AppConstants.notifAdminAnnouncement,
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pengumuman resmi disiarkan ke ${users.length} mahasiswa TRPL!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.campaign, color: AppColors.danger),
          SizedBox(width: 8),
          Text('Broadcast Pengumuman'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pesan ini akan dikirimkan serentak sebagai notifikasi ke seluruh akun mahasiswa TRPL terdaftar.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _titleController,
              label: 'Judul Pengumuman',
              hint: 'Contoh: Sosialisasi Proposal GEMASTIK XVII',
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _bodyController,
              label: 'Isi Pengumuman',
              hint: 'Tuliskan detail informasi, jadwal sosialisasi, atau instruksi prodi...',
              maxLines: 4,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: _isLoading ? null : _sendBroadcast,
          child: _isLoading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Siarkan Sekarang'),
        ),
      ],
    );
  }
}
