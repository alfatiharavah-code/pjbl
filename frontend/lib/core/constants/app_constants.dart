class AppConstants {
  static const String appName = 'Skill Link';
  static const String appTagline = 'Platform Kolaborasi & Tim Lomba Mahasiswa TRPL';
  static const String appVersion = '1.0.0';

  // Role
  static const String roleUser = 'user';
  static const String roleAdmin = 'admin';

  // TRPL Predefined Skills
  static const List<String> availableSkills = [
    'Flutter',
    'Dart',
    'Java',
    'PHP',
    'Laravel',
    'JavaScript',
    'React',
    'React Native',
    'Vue.js',
    'Node.js',
    'Python',
    'UI/UX Design',
    'Figma',
    'Firebase',
    'SQL',
    'PostgreSQL',
    'MongoDB',
    'Machine Learning',
    'Artificial Intelligence',
    'Data Science',
    'IoT',
    'Arduino',
    'Networking',
    'Cyber Security',
    'Docker',
    'Cloud Computing',
    'Git & GitHub',
    'Project Management',
    'Business Analyst',
    'Technical Writer',
  ];

  // Skill Levels
  static const List<String> skillLevels = ['Beginner', 'Intermediate', 'Advanced'];

  // TRPL Team Roles
  static const List<String> availableRoles = [
    'UI/UX Designer',
    'Frontend Developer',
    'Backend Developer',
    'Mobile Developer',
    'Fullstack Developer',
    'AI/Machine Learning',
    'Data Analyst',
    'IoT Developer',
    'Cyber Security',
    'Business/Presenter',
    'Dokumentasi',
    'Team Leader',
  ];

  // Team Statuses
  static const String teamStatusSearching = 'Mencari anggota';
  static const String teamStatusAlmostFull = 'Anggota hampir lengkap';
  static const String teamStatusFull = 'Tim lengkap';
  static const String teamStatusClosed = 'Tidak menerima anggota lagi';
  static const String teamStatusFinished = 'Lomba selesai';

  static const List<String> teamStatuses = [
    teamStatusSearching,
    teamStatusAlmostFull,
    teamStatusFull,
    teamStatusClosed,
    teamStatusFinished,
  ];

  // Competition Categories
  static const List<String> competitionCategories = [
    'Semua',
    'Software Development',
    'UI/UX Design',
    'Mobile Apps',
    'Web Development',
    'Data Science / AI',
    'Cyber Security (CTF)',
    'IoT & Hardware',
    'Competitive Programming',
    'Business Plan & Pitching',
    'Karya Ilmiah / Paper',
  ];

  // Competition Levels
  static const List<String> competitionLevels = [
    'Kampus',
    'Regional',
    'Nasional',
    'Internasional',
  ];

  // Competition Statuses
  static const String compStatusUpcoming = 'Akan datang';
  static const String compStatusOpen = 'Pendaftaran dibuka';
  static const String compStatusEndingSoon = 'Pendaftaran segera ditutup';
  static const String compStatusClosed = 'Pendaftaran ditutup';
  static const String compStatusOngoing = 'Sedang berlangsung';
  static const String compStatusFinished = 'Selesai';

  static const List<String> competitionStatuses = [
    compStatusUpcoming,
    compStatusOpen,
    compStatusEndingSoon,
    compStatusClosed,
    compStatusOngoing,
    compStatusFinished,
  ];

  // Request & Invitation Statuses
  static const String statusPending = 'pending';
  static const String statusAccepted = 'accepted';
  static const String statusRejected = 'rejected';
  static const String statusCancelled = 'cancelled';

  // Notification Types
  static const String notifTeamInvite = 'team_invite';
  static const String notifJoinRequest = 'join_request';
  static const String notifRequestAccepted = 'request_accepted';
  static const String notifRequestRejected = 'request_rejected';
  static const String notifInviteAccepted = 'invite_accepted';
  static const String notifInviteRejected = 'invite_rejected';
  static const String notifNewCompetition = 'new_competition';
  static const String notifCompDeadline = 'comp_deadline';
  static const String notifTeamUpdated = 'team_updated';
  static const String notifAdminAnnouncement = 'admin_announcement';
  static const String notifCertificateVerified = 'certificate_verified';
  static const String notifCertificateRejected = 'certificate_rejected';
}
