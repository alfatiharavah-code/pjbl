import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';

class AddEditProjectScreen extends ConsumerStatefulWidget {
  final PortfolioProject? project;

  const AddEditProjectScreen({super.key, this.project});

  @override
  ConsumerState<AddEditProjectScreen> createState() => _AddEditProjectScreenState();
}

class _AddEditProjectScreenState extends ConsumerState<AddEditProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _techStackController = TextEditingController();
  final _githubController = TextEditingController();
  final _projectUrlController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.project != null) {
      _titleController.text = widget.project!.title;
      _descriptionController.text = widget.project!.description;
      _techStackController.text = widget.project!.techStack.join(', ');
      _githubController.text = widget.project!.githubUrl ?? '';
      _projectUrlController.text = widget.project!.projectUrl ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _techStackController.dispose();
    _githubController.dispose();
    _projectUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveProject() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(appDatabaseProvider).currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    final techList = _techStackController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final newProject = PortfolioProject(
      id: widget.project?.id ?? 'proj_${const Uuid().v4().substring(0, 8)}',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      techStack: techList,
      githubUrl: _githubController.text.trim().isEmpty ? null : _githubController.text.trim(),
      projectUrl: _projectUrlController.text.trim().isEmpty ? null : _projectUrlController.text.trim(),
    );

    final updatedProjects = List<PortfolioProject>.from(user.portfolio);
    if (widget.project != null) {
      final idx = updatedProjects.indexWhere((p) => p.id == widget.project!.id);
      if (idx != -1) updatedProjects[idx] = newProject;
    } else {
      updatedProjects.insert(0, newProject);
    }

    await ref.read(appDatabaseProvider).updateUserProfile(user.copyWith(portfolio: updatedProjects));

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Proyek portofolio berhasil disimpan!'), backgroundColor: AppColors.success),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.project != null;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Proyek Portofolio' : 'Tambah Proyek Portofolio'),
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
                label: 'Nama Proyek / Aplikasi',
                hint: 'Contoh: EduSmart - Mobile Learning App',
                validator: (val) => val == null || val.trim().isEmpty ? 'Nama proyek wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _descriptionController,
                label: 'Deskripsi Proyek & Peran Anda',
                hint: 'Jelaskan fitur utama, peran Anda, dan hasil yang dicapai...',
                maxLines: 4,
                validator: (val) => val == null || val.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _techStackController,
                label: 'Tech Stack (pisahkan dengan koma)',
                hint: 'Contoh: Flutter, Firebase, Riverpod, Figma',
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _githubController,
                label: 'Tautan GitHub Repository (Opsional)',
                hint: 'https://github.com/username/project',
                prefixIcon: Icons.code,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _projectUrlController,
                label: 'Tautan Demo / Live App (Opsional)',
                hint: 'https://play.google.com/... atau URL web',
                prefixIcon: Icons.link,
              ),
              const SizedBox(height: 28),

              CustomButton(
                text: 'Simpan Proyek Portofolio',
                isLoading: _isLoading,
                onPressed: _saveProject,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
