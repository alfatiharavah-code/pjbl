import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';

class InviteStudentDialog extends ConsumerStatefulWidget {
  final UserModel student;

  const InviteStudentDialog({super.key, required this.student});

  @override
  ConsumerState<InviteStudentDialog> createState() => _InviteStudentDialogState();
}

class _InviteStudentDialogState extends ConsumerState<InviteStudentDialog> {
  final _messageController = TextEditingController();
  String? _selectedTeamId;
  String _selectedRole = AppConstants.availableRoles.first;
  bool _isLoading = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitInvitation() async {
    if (_selectedTeamId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih tim Anda terlebih dahulu.')),
      );
      return;
    }

    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tuliskan pesan ajakan bergabung.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(appDatabaseProvider).sendTeamInvitation(
        teamId: _selectedTeamId!,
        receiverId: widget.student.uid,
        roleOffered: _selectedRole,
        message: _messageController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Undangan resmi berhasil dikirimkan ke ${widget.student.nama}!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(appDatabaseProvider).currentUser;
    final myOwnedTeams = ref.watch(allTeamsProvider).value
        ?.where((t) => t.isOwner(user?.uid ?? ''))
        .toList() ?? [];

    if (myOwnedTeams.isEmpty) {
      return AlertDialog(
        title: const Text('Belum Memiliki Tim'),
        content: const Text(
          'Anda harus membuat tim lomba terlebih dahulu sebelum dapat mengundang rekan mahasiswa TRPL.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      );
    }

    _selectedTeamId ??= myOwnedTeams.first.teamId;

    return AlertDialog(
      title: Text('Undang ${widget.student.nama}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pilih Tim Anda:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedTeamId,
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
              items: myOwnedTeams.map((t) {
                return DropdownMenuItem(
                  value: t.teamId,
                  child: Text(t.namaTim, style: const TextStyle(fontSize: 13)),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedTeamId = val),
            ),
            const SizedBox(height: 12),

            const Text('Tawarkan Role:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedRole,
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
              items: AppConstants.availableRoles.map((r) {
                return DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 13)));
              }).toList(),
              onChanged: (val) => setState(() => _selectedRole = val!),
            ),
            const SizedBox(height: 12),

            CustomTextField(
              controller: _messageController,
              label: 'Pesan Ajakan Bergabung',
              hint: 'Ceritakan ide tim Anda dan alasan mengapa keahliannya sangat cocok...',
              maxLines: 4,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(
          onPressed: _isLoading ? null : _submitInvitation,
          child: _isLoading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Kirim Undangan'),
        ),
      ],
    );
  }
}
