import 'user_model.dart';

DateTime? _parseDate(dynamic value) => value == null ? null : DateTime.tryParse(value.toString());

/// A member of a team together with the role they hold.
class TeamMember {
  final UserModel user;
  final String role;

  const TeamMember({required this.user, required this.role});

  String get uid => user.uid;

  factory TeamMember.fromApiJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    return TeamMember(
      user: rawUser is Map
          ? UserModel.fromApiJson(Map<String, dynamic>.from(rawUser))
          : UserModel.placeholder(json['user_id']?.toString() ?? ''),
      role: json['role']?.toString() ?? 'Anggota',
    );
  }
}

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
  final List<TeamMember> members;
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
    this.members = const [],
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

  /// Whether the team still accepts join requests.
  bool get isRecruiting =>
      !isFull &&
      status != 'Tim lengkap' &&
      status != 'Tidak menerima anggota lagi' &&
      status != 'Lomba selesai';

  String roleOf(String uid) {
    for (final m in members) {
      if (m.uid == uid) return m.role;
    }
    return 'Anggota';
  }

  TeamModel copyWith({
    String? namaTim,
    String? competitionId,
    String? namaLomba,
    String? deskripsi,
    String? kategori,
    String? tujuanTim,
    String? ideKonsep,
    List<String>? skillsNeeded,
    List<String>? rolesNeeded,
    int? maxMembers,
    String? status,
    DateTime? deadline,
  }) {
    return TeamModel(
      teamId: teamId,
      namaTim: namaTim ?? this.namaTim,
      competitionId: competitionId ?? this.competitionId,
      namaLomba: namaLomba ?? this.namaLomba,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerAvatar: ownerAvatar,
      deskripsi: deskripsi ?? this.deskripsi,
      kategori: kategori ?? this.kategori,
      tujuanTim: tujuanTim ?? this.tujuanTim,
      ideKonsep: ideKonsep ?? this.ideKonsep,
      skillsNeeded: skillsNeeded ?? this.skillsNeeded,
      rolesNeeded: rolesNeeded ?? this.rolesNeeded,
      maxMembers: maxMembers ?? this.maxMembers,
      memberIds: memberIds,
      members: members,
      status: status ?? this.status,
      deadline: deadline ?? this.deadline,
      logoUrl: logoUrl,
      createdAt: createdAt,
    );
  }

  /// Maps a team object returned by the Laravel API.
  factory TeamModel.fromApiJson(Map<String, dynamic> json) {
    final competition = json['competition'] is Map ? Map<String, dynamic>.from(json['competition']) : null;
    final leader = json['leader'] is Map ? Map<String, dynamic>.from(json['leader']) : null;
    final members = (json['members'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((m) => TeamMember.fromApiJson(Map<String, dynamic>.from(m)))
        .toList();

    final createdAt = _parseDate(json['created_at']) ?? DateTime.now();

    return TeamModel(
      teamId: json['id']?.toString() ?? '',
      namaTim: json['name']?.toString() ?? '',
      competitionId: json['competition_id']?.toString() ?? '',
      namaLomba: json['competition_name']?.toString() ?? competition?['title']?.toString() ?? 'Lomba mandiri',
      ownerId: json['leader_id']?.toString() ?? '',
      ownerName: leader?['name']?.toString() ?? '',
      ownerAvatar: leader?['avatar_url']?.toString(),
      deskripsi: json['description']?.toString() ?? '',
      kategori: json['category']?.toString() ?? competition?['category']?.toString() ?? 'Umum',
      tujuanTim: json['target_goal']?.toString() ?? '',
      ideKonsep: json['project_concept']?.toString() ?? '',
      skillsNeeded: List<String>.from((json['skills_needed'] as List?)?.map((e) => e.toString()) ?? const []),
      rolesNeeded: List<String>.from((json['roles_needed'] as List?)?.map((e) => e.toString()) ?? const []),
      maxMembers: int.tryParse(json['max_members']?.toString() ?? '') ?? 3,
      memberIds: members.map((m) => m.uid).toList(),
      members: members,
      status: json['status']?.toString() ?? 'Mencari anggota',
      deadline: _parseDate(json['registration_deadline']) ??
          _parseDate(competition?['deadline']) ??
          createdAt.add(const Duration(days: 30)),
      logoUrl: json['logo_url']?.toString(),
      createdAt: createdAt,
    );
  }

  /// Payload accepted by `POST /teams` and `PUT /teams/{id}`.
  Map<String, dynamic> toApiPayload() {
    final compId = int.tryParse(competitionId);
    return {
      'name': namaTim,
      'competition_id': compId,
      'competition_name': namaLomba,
      'category': kategori,
      'description': deskripsi,
      'target_goal': tujuanTim,
      'project_concept': ideKonsep,
      'max_members': maxMembers,
      'roles_needed': rolesNeeded,
      'skills_needed': skillsNeeded,
      'registration_deadline': deadline.toIso8601String().split('T').first,
      'status': status,
    };
  }
}
