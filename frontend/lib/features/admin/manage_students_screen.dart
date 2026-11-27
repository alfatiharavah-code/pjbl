import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/student_model.dart';
import '../../providers/app_providers.dart';

class ManageStudentsScreen extends ConsumerStatefulWidget {
  final bool isTab;
  const ManageStudentsScreen({super.key, this.isTab = false});

  @override
  ConsumerState<ManageStudentsScreen> createState() => _ManageStudentsScreenState();
}

class _ManageStudentsScreenState extends ConsumerState<ManageStudentsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditDialog([StudentModel? student]) {
    final isEdit = student != null;
    final npmCtrl = TextEditingController(text: student?.npm ?? '');
    final namaCtrl = TextEditingController(text: student?.nama ?? '');
    final angkatanCtrl = TextEditingController(text: student?.angkatan ?? '2023');
    final kelasCtrl = TextEditingController(text: student?.kelas ?? 'TRPL-A');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'Edit Data Mahasiswa' : 'Tambah Mahasiswa TRPL'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: npmCtrl,
                label: 'NPM',
                hint: 'Contoh: 2315061050',
                enabled: !isEdit,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: namaCtrl,
                label: 'Nama Lengkap',
                hint: 'Nama lengkap mahasiswa',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: angkatanCtrl,
                label: 'Angkatan',
                hint: 'Contoh: 2023',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: kelasCtrl,
                label: 'Kelas',
                hint: 'Contoh: TRPL-A / TRPL-B',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (npmCtrl.text.trim().isEmpty || namaCtrl.text.trim().isEmpty) return;

              final model = StudentModel(
                npm: npmCtrl.text.trim(),
                nama: namaCtrl.text.trim(),
                angkatan: angkatanCtrl.text.trim(),
                kelas: kelasCtrl.text.trim(),
                status: student?.status ?? 'active',
                registeredUid: student?.registeredUid,
              );

              final db = ref.read(appDatabaseProvider);
              if (isEdit) {
                await db.updateStudent(model);
              } else {
                await db.addStudent(model);
              }

              if (mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _importBulkSample() async {
    final sampleData = [
      StudentModel(npm: '2315061030', nama: 'Rafi Al Ghifari', angkatan: '2023', kelas: 'TRPL-A'),
      StudentModel(npm: '2315061031', nama: 'Nabila Syakieb', angkatan: '2023', kelas: 'TRPL-B'),
      StudentModel(npm: '2415061040', nama: 'Bagas Wicaksono', angkatan: '2024', kelas: 'TRPL-A'),
    ];

    final count = await ref.read(appDatabaseProvider).importStudents(sampleData);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Berhasil mengimpor $count data mahasiswa TRPL baru!'), backgroundColor: AppColors.success),
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(allStudentsProvider);
    final students = (studentsAsync.value ?? ref.watch(appDatabaseProvider).allStudents).where((s) {
      return _searchQuery.isEmpty ||
          s.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.npm.contains(_searchQuery);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Master Data Mahasiswa TRPL'),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: !widget.isTab,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload_outlined),
            tooltip: 'Import Data Batch Mahasiswa',
            onPressed: _importBulkSample,
          ),
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_outlined),
            tooltip: 'Tambah Mahasiswa',
            onPressed: () => _showAddEditDialog(),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: const InputDecoration(
                hintText: 'Cari berdasarkan NPM atau nama mahasiswa...',
                prefixIcon: Icon(Icons.search, size: 20),
                contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: students.length,
              itemBuilder: (context, index) {
                final s = students[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(s.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text('NPM: ${s.npm} • Angkatan ${s.angkatan} (${s.kelas})', style: const TextStyle(fontSize: 12)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: s.isRegistered ? AppColors.successLight : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            s.isRegistered ? 'Terverifikasi' : 'Belum Daftar',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: s.isRegistered ? AppColors.success : AppColors.textMuted,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: () => _showAddEditDialog(s),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                          onPressed: () {
                            ref.read(appDatabaseProvider).deleteStudent(s.npm);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
