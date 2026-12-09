class SkillItem {
  final String name;
  final String level; // Beginner, Intermediate, Advanced

  SkillItem({
    required this.name,
    this.level = 'Intermediate',
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'level': level,
  };

  factory SkillItem.fromMap(Map<String, dynamic> map) {
    return SkillItem(
      name: map['name'] ?? '',
      level: map['level'] ?? 'Intermediate',
    );
  }
}

class CertificateItem {
  static const String statusPending = 'pending';
  static const String statusVerified = 'verified';
  static const String statusRejected = 'rejected';

  final String id;
  final String title;
  final String issuer;
  final DateTime issueDate;
  final String? credentialUrl;
  final String? fileUrl;
  final String? fileType; // 'image' | 'pdf'
  final String status; // pending | verified | rejected
  final String? rejectionReason;

  CertificateItem({
    required this.id,
    required this.title,
    required this.issuer,
    required this.issueDate,
    this.credentialUrl,
    this.fileUrl,
    this.fileType,
    this.status = statusPending,
    this.rejectionReason,
  });

  bool get isVerified => status == statusVerified;
  bool get isRejected => status == statusRejected;
  bool get isPending => status == statusPending;
  bool get isPdf => fileType == 'pdf';
  bool get hasFile => fileUrl != null && fileUrl!.isNotEmpty;

  String get statusLabel => switch (status) {
        statusVerified => 'Terverifikasi',
        statusRejected => 'Ditolak',
        _ => 'Menunggu verifikasi',
      };

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'issuer': issuer,
    'issueDate': issueDate.toIso8601String(),
    'credentialUrl': credentialUrl,
    'fileUrl': fileUrl,
    'fileType': fileType,
    'status': status,
    'rejectionReason': rejectionReason,
  };

  factory CertificateItem.fromMap(Map<String, dynamic> map) {
    return CertificateItem(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      issuer: map['issuer'] ?? '',
      issueDate: map['issueDate'] != null 
          ? DateTime.tryParse(map['issueDate']) ?? DateTime.now()
          : DateTime.now(),
      credentialUrl: map['credentialUrl'],
      fileUrl: map['fileUrl'],
      fileType: map['fileType'],
      status: map['status'] ?? statusPending,
      rejectionReason: map['rejectionReason'],
    );
  }
}

class PortfolioProject {
  final String id;
  final String title;
  final String description;
  final List<String> techStack;
  final String? projectUrl;
  final String? githubUrl;
  final String? imageUrl;

  PortfolioProject({
    required this.id,
    required this.title,
    required this.description,
    this.techStack = const [],
    this.projectUrl,
    this.githubUrl,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'techStack': techStack,
    'projectUrl': projectUrl,
    'githubUrl': githubUrl,
    'imageUrl': imageUrl,
  };

  factory PortfolioProject.fromMap(Map<String, dynamic> map) {
    return PortfolioProject(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      techStack: List<String>.from(map['techStack'] ?? []),
      projectUrl: map['projectUrl'],
      githubUrl: map['githubUrl'],
      imageUrl: map['imageUrl'],
    );
  }
}

class UserModel {
  final String uid;
  final String npm;
  final String nama;
  final String email;
  final String angkatan;
  final String kelas;
  final String? fotoProfil;
  final String bio;
  final List<SkillItem> skills;
  final List<PortfolioProject> portfolio;
  final List<String> achievements;
  final List<CertificateItem> certificates;
  final String? github;
  final String? linkedin;
  final String? personalSite;
  final String role; // 'user' or 'admin'
  final bool isVerified;
  final bool isLookingForTeam;
  final List<String> bookmarkedCompetitionIds;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.npm,
    required this.nama,
    required this.email,
    required this.angkatan,
    required this.kelas,
    this.fotoProfil,
    this.bio = '',
    this.skills = const [],
    this.portfolio = const [],
    this.achievements = const [],
    this.certificates = const [],
    this.github,
    this.linkedin,
    this.personalSite,
    this.role = 'user',
    this.isVerified = false,
    this.isLookingForTeam = true,
    this.bookmarkedCompetitionIds = const [],
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  UserModel copyWith({
    String? uid,
    String? npm,
    String? nama,
    String? email,
    String? angkatan,
    String? kelas,
    String? fotoProfil,
    String? bio,
    List<SkillItem>? skills,
    List<PortfolioProject>? portfolio,
    List<String>? achievements,
    List<CertificateItem>? certificates,
    String? github,
    String? linkedin,
    String? personalSite,
    String? role,
    bool? isVerified,
    bool? isLookingForTeam,
    List<String>? bookmarkedCompetitionIds,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      npm: npm ?? this.npm,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      angkatan: angkatan ?? this.angkatan,
      kelas: kelas ?? this.kelas,
      fotoProfil: fotoProfil ?? this.fotoProfil,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      portfolio: portfolio ?? this.portfolio,
      achievements: achievements ?? this.achievements,
      certificates: certificates ?? this.certificates,
      github: github ?? this.github,
      linkedin: linkedin ?? this.linkedin,
      personalSite: personalSite ?? this.personalSite,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      isLookingForTeam: isLookingForTeam ?? this.isLookingForTeam,
      bookmarkedCompetitionIds: bookmarkedCompetitionIds ?? this.bookmarkedCompetitionIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'npm': npm,
    'nama': nama,
    'email': email,
    'angkatan': angkatan,
    'kelas': kelas,
    'fotoProfil': fotoProfil,
    'bio': bio,
    'skills': skills.map((s) => s.toMap()).toList(),
    'portfolio': portfolio.map((p) => p.toMap()).toList(),
    'achievements': achievements,
    'certificates': certificates.map((c) => c.toMap()).toList(),
    'github': github,
    'linkedin': linkedin,
    'personalSite': personalSite,
    'role': role,
    'isVerified': isVerified,
    'isLookingForTeam': isLookingForTeam,
    'bookmarkedCompetitionIds': bookmarkedCompetitionIds,
    'createdAt': createdAt.toIso8601String(),
  };

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      npm: map['npm'] ?? '',
      nama: map['nama'] ?? '',
      email: map['email'] ?? '',
      angkatan: map['angkatan'] ?? '',
      kelas: map['kelas'] ?? '',
      fotoProfil: map['fotoProfil'],
      bio: map['bio'] ?? '',
      skills: (map['skills'] as List<dynamic>?)
              ?.map((s) => SkillItem.fromMap(s as Map<String, dynamic>))
              .toList() ??
          [],
      portfolio: (map['portfolio'] as List<dynamic>?)
              ?.map((p) => PortfolioProject.fromMap(p as Map<String, dynamic>))
              .toList() ??
          [],
      achievements: List<String>.from(map['achievements'] ?? []),
      certificates: (map['certificates'] as List<dynamic>?)
              ?.map((c) => CertificateItem.fromMap(c as Map<String, dynamic>))
              .toList() ??
          [],
      github: map['github'],
      linkedin: map['linkedin'],
      personalSite: map['personalSite'],
      role: map['role'] ?? 'user',
      isVerified: map['isVerified'] ?? false,
      isLookingForTeam: map['isLookingForTeam'] ?? true,
      bookmarkedCompetitionIds: List<String>.from(map['bookmarkedCompetitionIds'] ?? []),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  /// Minimal user used when the API only returns an id.
  factory UserModel.placeholder(String uid) => UserModel(
        uid: uid,
        npm: '',
        nama: 'Mahasiswa',
        email: '',
        angkatan: '',
        kelas: '',
        createdAt: DateTime.now(),
      );

  /// Payload accepted by `PUT /profile`.
  Map<String, dynamic> toProfilePayload() => {
        'name': nama,
        'bio': bio,
        'github_url': github,
        'linkedin_url': linkedin,
        'avatar_url': fotoProfil,
        'status_looking_team': isLookingForTeam,
      };

  /// Maps a user object returned by the Laravel API (`/auth/login`, `/auth/me`).
  factory UserModel.fromApiJson(Map<String, dynamic> json) {
    final rawSkills = json['skills'] as List<dynamic>? ?? const [];
    final rawPortfolios = json['portfolios'] as List<dynamic>? ?? const [];
    final rawCertificates = json['certificates'] as List<dynamic>? ?? const [];
    final rawBookmarks = json['bookmarked_competitions'] as List<dynamic>? ?? const [];

    return UserModel(
      uid: json['id']?.toString() ?? '',
      npm: json['npm']?.toString() ?? '',
      nama: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      angkatan: json['angkatan']?.toString() ?? '',
      kelas: json['kelas']?.toString() ?? '',
      fotoProfil: json['avatar_url']?.toString(),
      bio: json['bio']?.toString() ?? '',
      skills: rawSkills
          .whereType<Map>()
          .map((s) => SkillItem.fromMap(Map<String, dynamic>.from(s)))
          .toList(),
      portfolio: rawPortfolios.whereType<Map>().map((p) {
        return PortfolioProject(
          id: p['id']?.toString() ?? '',
          title: p['title']?.toString() ?? '',
          description: p['description']?.toString() ?? '',
          techStack: List<String>.from(p['tech_stack'] ?? const []),
          projectUrl: p['project_url']?.toString(),
          githubUrl: p['github_url']?.toString(),
        );
      }).toList(),
      certificates: rawCertificates.whereType<Map>().map((c) {
        return CertificateItem(
          id: c['id']?.toString() ?? '',
          title: c['title']?.toString() ?? '',
          issuer: c['issuer']?.toString() ?? '',
          issueDate: DateTime.tryParse(c['issue_date']?.toString() ?? '') ?? DateTime.now(),
          credentialUrl: c['credential_url']?.toString(),
          fileUrl: c['file_url']?.toString(),
          fileType: c['file_type']?.toString(),
          status: c['status']?.toString() ?? CertificateItem.statusPending,
          rejectionReason: c['rejection_reason']?.toString(),
        );
      }).toList(),
      github: json['github_url']?.toString(),
      linkedin: json['linkedin_url']?.toString(),
      role: json['role']?.toString() ?? 'user',
      isVerified: json['is_verified'] == true,
      isLookingForTeam: json['status_looking_team'] != false,
      bookmarkedCompetitionIds: rawBookmarks
          .whereType<Map>()
          .map((b) => b['id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
