class TeamModel {
  final String teamId;
  final String namaTim;
  final String competitionId;
  final String namaLomba;
  final String ownerId;
  final String ownerName;
  final String? ownerAvatar;
  final String deskripsi;
  final String kategori;
  final String tujuanTim;
  final String ideKonsep;
  final List<String> skillsNeeded;
  final List<String> rolesNeeded;
  final int maxMembers;
  final List<String> memberIds; // includes owner
  final String status; // Mencari anggota, Anggota hampir lengkap, Tim lengkap, Tidak menerima anggota lagi, Lomba selesai
  final DateTime deadline;
  final String? logoUrl;
  final DateTime createdAt;

  TeamModel({
    required this.teamId,
    required this.namaTim,
    required this.competitionId,
    required this.namaLomba,
    required this.ownerId,
    required this.ownerName,
    this.ownerAvatar,
    required this.deskripsi,
    required this.kategori,
    this.tujuanTim = '',
    this.ideKonsep = '',
    this.skillsNeeded = const [],
    this.rolesNeeded = const [],
    required this.maxMembers,
    required this.memberIds,
    required this.status,
    required this.deadline,
    this.logoUrl,
    required this.createdAt,
  });

  bool isOwner(String uid) => ownerId == uid;
  bool isMember(String uid) => memberIds.contains(uid);
  int get currentMembersCount => memberIds.length;
  int get neededMembersCount => (maxMembers - currentMembersCount).clamp(0, maxMembers);
  bool get isFull => memberIds.length >= maxMembers;

  TeamModel copyWith({
    String? teamId,
    String? namaTim,
    String? competitionId,
    String? namaLomba,
    String? ownerId,
    String? ownerName,
    String? ownerAvatar,
    String? deskripsi,
    String? kategori,
    String? tujuanTim,
    String? ideKonsep,
    List<String>? skillsNeeded,
    List<String>? rolesNeeded,
    int? maxMembers,
    List<String>? memberIds,
    String? status,
    DateTime? deadline,
    String? logoUrl,
    DateTime? createdAt,
  }) {
    return TeamModel(
      teamId: teamId ?? this.teamId,
      namaTim: namaTim ?? this.namaTim,
      competitionId: competitionId ?? this.competitionId,
      namaLomba: namaLomba ?? this.namaLomba,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      ownerAvatar: ownerAvatar ?? this.ownerAvatar,
      deskripsi: deskripsi ?? this.deskripsi,
      kategori: kategori ?? this.kategori,
      tujuanTim: tujuanTim ?? this.tujuanTim,
      ideKonsep: ideKonsep ?? this.ideKonsep,
      skillsNeeded: skillsNeeded ?? this.skillsNeeded,
      rolesNeeded: rolesNeeded ?? this.rolesNeeded,
      maxMembers: maxMembers ?? this.maxMembers,
      memberIds: memberIds ?? this.memberIds,
      status: status ?? this.status,
      deadline: deadline ?? this.deadline,
      logoUrl: logoUrl ?? this.logoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'teamId': teamId,
    'namaTim': namaTim,
    'competitionId': competitionId,
    'namaLomba': namaLomba,
    'ownerId': ownerId,
    'ownerName': ownerName,
    'ownerAvatar': ownerAvatar,
    'deskripsi': deskripsi,
    'kategori': kategori,
    'tujuanTim': tujuanTim,
    'ideKonsep': ideKonsep,
    'skillsNeeded': skillsNeeded,
    'rolesNeeded': rolesNeeded,
    'maxMembers': maxMembers,
    'memberIds': memberIds,
    'status': status,
    'deadline': deadline.toIso8601String(),
    'logoUrl': logoUrl,
    'createdAt': createdAt.toIso8601String(),
  };

  factory TeamModel.fromMap(Map<String, dynamic> map) {
    return TeamModel(
      teamId: map['teamId'] ?? '',
      namaTim: map['namaTim'] ?? '',
      competitionId: map['competitionId'] ?? '',
      namaLomba: map['namaLomba'] ?? '',
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? '',
      ownerAvatar: map['ownerAvatar'],
      deskripsi: map['deskripsi'] ?? '',
      kategori: map['kategori'] ?? '',
      tujuanTim: map['tujuanTim'] ?? '',
      ideKonsep: map['ideKonsep'] ?? '',
      skillsNeeded: List<String>.from(map['skillsNeeded'] ?? []),
      rolesNeeded: List<String>.from(map['rolesNeeded'] ?? []),
      maxMembers: map['maxMembers'] ?? 3,
      memberIds: List<String>.from(map['memberIds'] ?? []),
      status: map['status'] ?? 'Mencari anggota',
      deadline: map['deadline'] != null
          ? DateTime.tryParse(map['deadline']) ?? DateTime.now().add(const Duration(days: 20))
          : DateTime.now().add(const Duration(days: 20)),
      logoUrl: map['logoUrl'],
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
