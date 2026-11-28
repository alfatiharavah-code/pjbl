class CompetitionModel {
  final String competitionId;
  final String nama;
  final String penyelenggara;
  final String deskripsi;
  final String kategori;
  final String tingkat; // Kampus, Regional, Nasional, Internasional
  final DateTime tanggalMulai;
  final DateTime deadline;
  final DateTime tanggalPelaksanaan;
  final String hadiah;
  final String persyaratan;
  final String linkPendaftaran;
  final String? posterUrl;
  final String status; // Akan datang, Pendaftaran dibuka, Pendaftaran segera ditutup, Pendaftaran ditutup, Sedang berlangsung, Selesai
  final String createdBy;
  final DateTime createdAt;
  final int views;
  final bool isFeatured;

  CompetitionModel({
    required this.competitionId,
    required this.nama,
    required this.penyelenggara,
    required this.deskripsi,
    required this.kategori,
    required this.tingkat,
    required this.tanggalMulai,
    required this.deadline,
    required this.tanggalPelaksanaan,
    required this.hadiah,
    required this.persyaratan,
    required this.linkPendaftaran,
    this.posterUrl,
    required this.status,
    required this.createdBy,
    required this.createdAt,
    this.views = 0,
    this.isFeatured = false,
  });

  bool get isExpired => DateTime.now().isAfter(deadline);

  CompetitionModel copyWith({
    String? competitionId,
    String? nama,
    String? penyelenggara,
    String? deskripsi,
    String? kategori,
    String? tingkat,
    DateTime? tanggalMulai,
    DateTime? deadline,
    DateTime? tanggalPelaksanaan,
    String? hadiah,
    String? persyaratan,
    String? linkPendaftaran,
    String? posterUrl,
    String? status,
    String? createdBy,
    DateTime? createdAt,
    int? views,
    bool? isFeatured,
  }) {
    return CompetitionModel(
      competitionId: competitionId ?? this.competitionId,
      nama: nama ?? this.nama,
      penyelenggara: penyelenggara ?? this.penyelenggara,
      deskripsi: deskripsi ?? this.deskripsi,
      kategori: kategori ?? this.kategori,
      tingkat: tingkat ?? this.tingkat,
      tanggalMulai: tanggalMulai ?? this.tanggalMulai,
      deadline: deadline ?? this.deadline,
      tanggalPelaksanaan: tanggalPelaksanaan ?? this.tanggalPelaksanaan,
      hadiah: hadiah ?? this.hadiah,
      persyaratan: persyaratan ?? this.persyaratan,
      linkPendaftaran: linkPendaftaran ?? this.linkPendaftaran,
      posterUrl: posterUrl ?? this.posterUrl,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      views: views ?? this.views,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }

  Map<String, dynamic> toMap() => {
    'competitionId': competitionId,
    'nama': nama,
    'penyelenggara': penyelenggara,
    'deskripsi': deskripsi,
    'kategori': kategori,
    'tingkat': tingkat,
    'tanggalMulai': tanggalMulai.toIso8601String(),
    'deadline': deadline.toIso8601String(),
    'tanggalPelaksanaan': tanggalPelaksanaan.toIso8601String(),
    'hadiah': hadiah,
    'persyaratan': persyaratan,
    'linkPendaftaran': linkPendaftaran,
    'posterUrl': posterUrl,
    'status': status,
    'createdBy': createdBy,
    'createdAt': createdAt.toIso8601String(),
    'views': views,
    'isFeatured': isFeatured,
  };

  factory CompetitionModel.fromMap(Map<String, dynamic> map) {
    return CompetitionModel(
      competitionId: map['competitionId'] ?? '',
      nama: map['nama'] ?? '',
      penyelenggara: map['penyelenggara'] ?? '',
      deskripsi: map['deskripsi'] ?? '',
      kategori: map['kategori'] ?? '',
      tingkat: map['tingkat'] ?? 'Nasional',
      tanggalMulai: map['tanggalMulai'] != null
          ? DateTime.tryParse(map['tanggalMulai']) ?? DateTime.now()
          : DateTime.now(),
      deadline: map['deadline'] != null
          ? DateTime.tryParse(map['deadline']) ?? DateTime.now().add(const Duration(days: 30))
          : DateTime.now().add(const Duration(days: 30)),
      tanggalPelaksanaan: map['tanggalPelaksanaan'] != null
          ? DateTime.tryParse(map['tanggalPelaksanaan']) ?? DateTime.now().add(const Duration(days: 45))
          : DateTime.now().add(const Duration(days: 45)),
      hadiah: map['hadiah'] ?? '',
      persyaratan: map['persyaratan'] ?? '',
      linkPendaftaran: map['linkPendaftaran'] ?? '',
      posterUrl: map['posterUrl'],
      status: map['status'] ?? 'Pendaftaran dibuka',
      createdBy: map['createdBy'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      views: map['views'] ?? 0,
      isFeatured: map['isFeatured'] ?? false,
    );
  }

  /// Maps a competition object returned by the Laravel API.
  factory CompetitionModel.fromApiJson(Map<String, dynamic> json) {
    DateTime? parse(dynamic value) => value == null ? null : DateTime.tryParse(value.toString());

    return CompetitionModel(
      competitionId: json['id']?.toString() ?? '',
      nama: json['title']?.toString() ?? '',
      penyelenggara: json['organizer']?.toString() ?? '',
      deskripsi: json['description']?.toString() ?? '',
      kategori: json['category']?.toString() ?? '',
      tingkat: json['level']?.toString() ?? 'Nasional',
      tanggalMulai: parse(json['start_date']) ?? DateTime.now(),
      deadline: parse(json['deadline']) ?? DateTime.now().add(const Duration(days: 30)),
      tanggalPelaksanaan: parse(json['event_date']) ?? DateTime.now().add(const Duration(days: 45)),
      hadiah: json['prize']?.toString() ?? '',
      persyaratan: json['requirements']?.toString() ?? '',
      linkPendaftaran: json['registration_url']?.toString() ?? '',
      posterUrl: json['poster_url']?.toString(),
      status: json['status']?.toString() ?? 'Pendaftaran dibuka',
      createdBy: json['created_by']?.toString() ?? '',
      createdAt: parse(json['created_at']) ?? DateTime.now(),
    );
  }

  /// Payload accepted by the Laravel competition endpoints.
  Map<String, dynamic> toApiPayload() {
    String dateOnly(DateTime date) => date.toIso8601String().split('T').first;

    return {
      'title': nama,
      'organizer': penyelenggara,
      'description': deskripsi,
      'category': kategori,
      'level': tingkat,
      'start_date': dateOnly(tanggalMulai),
      'deadline': dateOnly(deadline),
      'event_date': dateOnly(tanggalPelaksanaan),
      'prize': hadiah,
      'requirements': persyaratan,
      'registration_url': linkPendaftaran,
      'poster_url': posterUrl,
      'status': status,
    };
  }
}
