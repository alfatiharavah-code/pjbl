class StudentModel {
  final String npm;
  final String nama;
  final String angkatan;
  final String kelas;
  final String status; // 'active', 'graduated', 'inactive'
  final String? registeredUid; // UID of user when registered & verified

  StudentModel({
    required this.npm,
    required this.nama,
    required this.angkatan,
    required this.kelas,
    this.status = 'active',
    this.registeredUid,
  });

  bool get isRegistered => registeredUid != null && registeredUid!.isNotEmpty;

  StudentModel copyWith({
    String? npm,
    String? nama,
    String? angkatan,
    String? kelas,
    String? status,
    String? registeredUid,
  }) {
    return StudentModel(
      npm: npm ?? this.npm,
      nama: nama ?? this.nama,
      angkatan: angkatan ?? this.angkatan,
      kelas: kelas ?? this.kelas,
      status: status ?? this.status,
      registeredUid: registeredUid ?? this.registeredUid,
    );
  }

  Map<String, dynamic> toMap() => {
    'npm': npm,
    'nama': nama,
    'angkatan': angkatan,
    'kelas': kelas,
    'status': status,
    'registeredUid': registeredUid,
  };

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      npm: map['npm'] ?? '',
      nama: map['nama'] ?? '',
      angkatan: map['angkatan'] ?? '',
      kelas: map['kelas'] ?? '',
      status: map['status'] ?? 'active',
      registeredUid: map['registeredUid'],
    );
  }
}
