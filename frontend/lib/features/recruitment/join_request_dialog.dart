import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/team_model.dart';
import '../../providers/app_providers.dart';

class JoinRequestDialog extends ConsumerStatefulWidget {
  final TeamModel team;

  const JoinRequestDialog({super.key, required this.team});

  @override
  ConsumerState<JoinRequestDialog> createState() => _JoinRequestDialogState();
}

class _JoinRequestDialogState extends ConsumerState<JoinRequestDialog> {
  final _messageController = TextEditingController();
  late String _selectedRole;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.team.rolesNeeded.isNotEmpty
        ? widget.team.rolesNeeded.first
        : 'Frontend Developer';
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tuliskan alasan atau motivasi Anda bergabung.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(recruitmentServiceProvider).sendJoinRequest(
        teamId: widget.team.teamId,
        message: _messageController.text.trim(),
        role: _selectedRole,
      );
      refreshTeamData(ref);

      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permintaan berhasil dikirimkan kepada Ketua Tim'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Gabung ${widget.team.namaTim}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih role yang ingin Anda isi:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedRole,
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
              items: (widget.team.rolesNeeded.isNotEmpty ? widget.team.rolesNeeded : ['Anggota Tim'])
                  .map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 13))))
                  .toList(),
              onChanged: (val) => setState(() => _selectedRole = val!),
            ),
            const SizedBox(height: 14),

            CustomTextField(
              controller: _messageController,
              label: 'Alasan & Pengalaman Anda',
              hint: 'Ceritakan skill, portofolio singkat, atau komitmen Anda untuk lomba ini',
              maxLines: 4,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submitRequest,
          child: _isLoading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Kirim Pengajuan'),
        ),
      ],
    );
  }
}
