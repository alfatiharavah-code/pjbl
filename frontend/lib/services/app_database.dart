import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/student_model.dart';
import '../models/competition_model.dart';
import '../models/team_model.dart';
import '../models/team_request_model.dart';
import '../models/team_invitation_model.dart';
import '../models/notification_model.dart';
import '../models/chat_message_model.dart';
import '../core/constants/app_constants.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._internal();
  AppDatabase._internal() {
    _initializeSeedData();
  }

  final _uuid = const Uuid();

  // In-memory reactive state stores
  UserModel? _currentUser;
  final List<StudentModel> _students = [];
  final List<UserModel> _users = [];
  final List<CompetitionModel> _competitions = [];
  final List<TeamModel> _teams = [];
  final List<TeamRequestModel> _teamRequests = [];
  final List<TeamInvitationModel> _teamInvitations = [];
  final List<NotificationModel> _notifications = [];
  final List<ChatMessageModel> _chatMessages = [];

  // Stream Controllers for real-time reactivity
  final _currentUserController = StreamController<UserModel?>.broadcast();
  final _studentsController = StreamController<List<StudentModel>>.broadcast();
  final _usersController = StreamController<List<UserModel>>.broadcast();
  final _competitionsController = StreamController<List<CompetitionModel>>.broadcast();
  final _teamsController = StreamController<List<TeamModel>>.broadcast();
  final _requestsController = StreamController<List<TeamRequestModel>>.broadcast();
  final _invitationsController = StreamController<List<TeamInvitationModel>>.broadcast();
  final _notificationsController = StreamController<List<NotificationModel>>.broadcast();
  final _chatController = StreamController<List<ChatMessageModel>>.broadcast();

  // Getters & Streams
  UserModel? get currentUser => _currentUser;
  Stream<UserModel?> get currentUserStream => _currentUserController.stream;
  Stream<List<StudentModel>> get studentsStream => _studentsController.stream;
  Stream<List<UserModel>> get usersStream => _usersController.stream;
  Stream<List<CompetitionModel>> get competitionsStream => _competitionsController.stream;
  Stream<List<TeamModel>> get teamsStream => _teamsController.stream;
  Stream<List<TeamRequestModel>> get requestsStream => _requestsController.stream;
  Stream<List<TeamInvitationModel>> get invitationsStream => _invitationsController.stream;
  Stream<List<NotificationModel>> get notificationsStream => _notificationsController.stream;
  Stream<List<ChatMessageModel>> get chatStream => _chatController.stream;

  List<StudentModel> get allStudents => List.unmodifiable(_students);
  List<UserModel> get allUsers => List.unmodifiable(_users);
  List<CompetitionModel> get allCompetitions => List.unmodifiable(_competitions);
  List<TeamModel> get allTeams => List.unmodifiable(_teams);
  List<TeamRequestModel> get allRequests => List.unmodifiable(_teamRequests);
  List<TeamInvitationModel> get allInvitations => List.unmodifiable(_teamInvitations);
  List<NotificationModel> get allNotifications => List.unmodifiable(_notifications);

  void _notifyAll() {
    _currentUserController.add(_currentUser);
    _studentsController.add(List.unmodifiable(_students));
    _usersController.add(List.unmodifiable(_users));
    _competitionsController.add(List.unmodifiable(_competitions));
    _teamsController.add(List.unmodifiable(_teams));
    _requestsController.add(List.unmodifiable(_teamRequests));
    _invitationsController.add(List.unmodifiable(_teamInvitations));
    _notificationsController.add(List.unmodifiable(_notifications));
    _chatController.add(List.unmodifiable(_chatMessages));
  }

  // -------------------------------------------------------------
  // AUTHENTICATION & STUDENT VERIFICATION
  // -------------------------------------------------------------
  Future<UserModel> login(String emailOrNpm, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final query = emailOrNpm.trim().toLowerCase();

    // Check user in database
    final user = _users.firstWhere(
      (u) => (u.email.toLowerCase() == query || u.npm.toLowerCase() == query),
      orElse: () => throw Exception('Email atau NPM tidak ditemukan.'),
    );

    // Password validation (In mock: any password with >= 6 chars or matches demo)
    if (password.length < 6) {
      throw Exception('Kata sandi minimal 6 karakter.');
    }

    _currentUser = user;
    _currentUserController.add(_currentUser);
    return user;
  }

  Future<UserModel> register({
    required String npm,
    required String nama,
    required String email,
    required String password,
    required String angkatan,
    required String kelas,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final trimmedNpm = npm.trim();
    final trimmedEmail = email.trim().toLowerCase();

    // 1. Verifikasi NPM harus terdaftar dalam database mahasiswa TRPL
    final studentIndex = _students.indexWhere((s) => s.npm == trimmedNpm);
    if (studentIndex == -1) {
      throw Exception(
        'NPM $trimmedNpm TIDAK TERDAFTAR dalam database resmi mahasiswa TRPL. Hubungi Admin TRPL untuk verifikasi identitas Anda.',
      );
    }

    // 2. Satu NPM hanya boleh digunakan untuk satu akun
    final existingUserByNpm = _users.any((u) => u.npm == trimmedNpm);
    if (existingUserByNpm) {
      throw Exception('NPM $trimmedNpm sudah terdaftar pada akun lain. Silakan login atau hubungi admin.');
    }

    // 3. Cek Email unik
    final existingUserByEmail = _users.any((u) => u.email.toLowerCase() == trimmedEmail);
    if (existingUserByEmail) {
      throw Exception('Email $trimmedEmail sudah terdaftar. Silakan gunakan email lain atau login.');
    }

    final newUid = 'usr_${_uuid.v4().substring(0, 8)}';
    final newUser = UserModel(
      uid: newUid,
      npm: trimmedNpm,
      nama: nama.trim(),
      email: trimmedEmail,
      angkatan: angkatan.trim(),
      kelas: kelas.trim(),
      role: AppConstants.roleUser,
      isVerified: true, // Otomatis terverifikasi karena NPM cocok dengan database TRPL
      createdAt: DateTime.now(),
      skills: [
        SkillItem(name: 'Flutter', level: 'Intermediate'),
        SkillItem(name: 'Dart', level: 'Intermediate'),
      ],
      bio: 'Mahasiswa TRPL Angkatan $angkatan, Kelas $kelas.',
    );

    _users.add(newUser);

    // Update status in master students table
    _students[studentIndex] = _students[studentIndex].copyWith(
      registeredUid: newUid,
      status: 'active',
    );

    _currentUser = newUser;
    _notifyAll();

    // Create welcome notification
    addNotification(
      receiverId: newUid,
      title: 'Selamat Datang di Skull Link!',
      body: 'Akun Anda berhasil diverifikasi sebagai mahasiswa resmi TRPL. Mulai jelajahi lomba dan bangun tim impian Anda!',
      type: AppConstants.notifAdminAnnouncement,
    );

    return newUser;
  }

  void logout() {
    _currentUser = null;
    _currentUserController.add(null);
  }

  Future<void> updateUserProfile(UserModel updatedUser) async {
    final idx = _users.indexWhere((u) => u.uid == updatedUser.uid);
    if (idx != -1) {
      _users[idx] = updatedUser;
      if (_currentUser?.uid == updatedUser.uid) {
        _currentUser = updatedUser;
        _currentUserController.add(_currentUser);
      }
      _usersController.add(List.unmodifiable(_users));
    }
  }

  Future<void> toggleUserVerification(String uid) async {
    final idx = _users.indexWhere((u) => u.uid == uid);
    if (idx != -1) {
      final user = _users[idx];
      final updated = user.copyWith(isVerified: !user.isVerified);
      _users[idx] = updated;
      if (_currentUser?.uid == uid) {
        _currentUser = updated;
        _currentUserController.add(_currentUser);
      }
      _usersController.add(List.unmodifiable(_users));
    }
  }

  Future<void> deleteUser(String uid) async {
    final userIdx = _users.indexWhere((u) => u.uid == uid);
    if (userIdx != -1) {
      final npm = _users[userIdx].npm;
      final studentIdx = _students.indexWhere((s) => s.npm == npm);
      if (studentIdx != -1) {
        _students[studentIdx] = _students[studentIdx].copyWith(registeredUid: '');
        _studentsController.add(List.unmodifiable(_students));
      }
      _users.removeAt(userIdx);
      _usersController.add(List.unmodifiable(_users));
    }
  }

  // -------------------------------------------------------------
  // COMPETITIONS MANAGEMENT (ADMIN & USER)
  // -------------------------------------------------------------
  Future<void> addCompetition(CompetitionModel comp) async {
    _competitions.insert(0, comp);
    _competitionsController.add(List.unmodifiable(_competitions));

    // Broadcast notification to all verified users
    for (var u in _users) {
      addNotification(
        receiverId: u.uid,
        title: 'Lomba Baru: ${comp.nama}',
        body: 'Diselenggarakan oleh ${comp.penyelenggara}. Deadline pendaftaran: ${comp.deadline.day}/${comp.deadline.month}/${comp.deadline.year}.',
        type: AppConstants.notifNewCompetition,
        relatedId: comp.competitionId,
      );
    }
  }

  Future<void> updateCompetition(CompetitionModel comp) async {
    final idx = _competitions.indexWhere((c) => c.competitionId == comp.competitionId);
    if (idx != -1) {
      _competitions[idx] = comp;
      _competitionsController.add(List.unmodifiable(_competitions));
    }
  }

  Future<void> deleteCompetition(String competitionId) async {
    _competitions.removeWhere((c) => c.competitionId == competitionId);
    _competitionsController.add(List.unmodifiable(_competitions));
  }

  void toggleBookmarkCompetition(String competitionId) {
    if (_currentUser == null) return;
    final bookmarks = List<String>.from(_currentUser!.bookmarkedCompetitionIds);
    if (bookmarks.contains(competitionId)) {
      bookmarks.remove(competitionId);
    } else {
      bookmarks.add(competitionId);
    }
    updateUserProfile(_currentUser!.copyWith(bookmarkedCompetitionIds: bookmarks));
  }

  // -------------------------------------------------------------
  // TEAMS MANAGEMENT
  // -------------------------------------------------------------
  Future<TeamModel> createTeam(TeamModel team) async {
    _teams.insert(0, team);
    _teamsController.add(List.unmodifiable(_teams));

    // Welcome message in team chat
    sendChatMessage(
      chatId: team.teamId,
      senderId: team.ownerId,
      senderName: team.ownerName,
      senderAvatar: team.ownerAvatar,
      senderRole: 'Team Leader',
      message: 'Halo semua! Ruang diskusi tim "${team.namaTim}" telah dibuat. Selamat berkolaborasi untuk lomba ${team.namaLomba}!',
    );

    return team;
  }

  Future<void> updateTeam(TeamModel updatedTeam) async {
    final idx = _teams.indexWhere((t) => t.teamId == updatedTeam.teamId);
    if (idx != -1) {
      _teams[idx] = updatedTeam;
      _teamsController.add(List.unmodifiable(_teams));

      // Notify members about team changes
      for (var memberId in updatedTeam.memberIds) {
        if (memberId != _currentUser?.uid) {
          addNotification(
            receiverId: memberId,
            title: 'Pembaruan Tim ${updatedTeam.namaTim}',
            body: 'Ketua tim memperbarui informasi atau status tim.',
            type: AppConstants.notifTeamUpdated,
            relatedId: updatedTeam.teamId,
          );
        }
      }
    }
  }

  Future<void> deleteTeam(String teamId) async {
    _teams.removeWhere((t) => t.teamId == teamId);
    _teamRequests.removeWhere((r) => r.teamId == teamId);
    _teamInvitations.removeWhere((i) => i.teamId == teamId);
    _chatMessages.removeWhere((c) => c.chatId == teamId);
    _notifyAll();
  }

  Future<void> removeTeamMember(String teamId, String memberUid) async {
    final idx = _teams.indexWhere((t) => t.teamId == teamId);
    if (idx != -1) {
      final team = _teams[idx];
      final newMembers = List<String>.from(team.memberIds)..remove(memberUid);
      String newStatus = team.status;
      if (newMembers.length < team.maxMembers && team.status == AppConstants.teamStatusFull) {
        newStatus = AppConstants.teamStatusSearching;
      }
      _teams[idx] = team.copyWith(memberIds: newMembers, status: newStatus);
      _teamsController.add(List.unmodifiable(_teams));

      addNotification(
        receiverId: memberUid,
        title: 'Status Keanggotaan Tim',
        body: 'Anda telah dikeluarkan dari tim ${team.namaTim}.',
        type: AppConstants.notifTeamUpdated,
        relatedId: teamId,
      );
    }
  }

  // -------------------------------------------------------------
  // JOIN REQUESTS FLOW (Mahasiswa -> Ketua Tim)
  // -------------------------------------------------------------
  Future<void> sendJoinRequest({
    required String teamId,
    required String message,
    required String userRole,
  }) async {
    if (_currentUser == null) throw Exception('Silakan login terlebih dahulu.');

    final team = _teams.firstWhere(
      (t) => t.teamId == teamId,
      orElse: () => throw Exception('Tim tidak ditemukan.'),
    );

    if (team.isMember(_currentUser!.uid)) {
      throw Exception('Anda sudah menjadi anggota tim ini.');
    }

    if (team.isFull) {
      throw Exception('Tim ini sudah penuh.');
    }

    // Check if already requested
    final existing = _teamRequests.any(
      (r) => r.teamId == teamId && r.userId == _currentUser!.uid && r.isPending,
    );
    if (existing) {
      throw Exception('Anda sudah mengajukan permintaan untuk bergabung ke tim ini.');
    }

    final request = TeamRequestModel(
      requestId: 'req_${_uuid.v4().substring(0, 8)}',
      teamId: teamId,
      teamName: team.namaTim,
      userId: _currentUser!.uid,
      userName: _currentUser!.nama,
      userAvatar: _currentUser!.fotoProfil,
      userNpm: _currentUser!.npm,
      userAngkatan: _currentUser!.angkatan,
      userRole: userRole,
      ownerId: team.ownerId,
      message: message,
      status: AppConstants.statusPending,
      createdAt: DateTime.now(),
    );

    _teamRequests.insert(0, request);
    _requestsController.add(List.unmodifiable(_teamRequests));

    // Send notification to team leader
    addNotification(
      receiverId: team.ownerId,
      title: 'Permintaan Bergabung Tim!',
      body: '${_currentUser!.nama} mengajukan diri untuk bergabung ke tim ${team.namaTim} sebagai $userRole.',
      type: AppConstants.notifJoinRequest,
      relatedId: teamId,
    );
  }

  Future<void> respondJoinRequest(String requestId, bool accept) async {
    final idx = _teamRequests.indexWhere((r) => r.requestId == requestId);
    if (idx == -1) return;

    final request = _teamRequests[idx];
    final newStatus = accept ? AppConstants.statusAccepted : AppConstants.statusRejected;

    _teamRequests[idx] = request.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );

    if (accept) {
      // Add member to team
      final teamIdx = _teams.indexWhere((t) => t.teamId == request.teamId);
      if (teamIdx != -1) {
        final team = _teams[teamIdx];
        if (!team.memberIds.contains(request.userId)) {
          final updatedMembers = [...team.memberIds, request.userId];
          String newTeamStatus = team.status;
          if (updatedMembers.length >= team.maxMembers) {
            newTeamStatus = AppConstants.teamStatusFull;
          } else if (updatedMembers.length == team.maxMembers - 1) {
            newTeamStatus = AppConstants.teamStatusAlmostFull;
          }

          _teams[teamIdx] = team.copyWith(
            memberIds: updatedMembers,
            status: newTeamStatus,
          );
          _teamsController.add(List.unmodifiable(_teams));
        }
      }

      // Send accepted notification to applicant
      addNotification(
        receiverId: request.userId,
        title: 'Permintaan Diterima!',
        body: 'Selamat! Permintaan Anda untuk bergabung dengan tim ${request.teamName} telah DITERIMA oleh ketua tim.',
        type: AppConstants.notifRequestAccepted,
        relatedId: request.teamId,
      );

      // System chat announcement
      sendChatMessage(
        chatId: request.teamId,
        senderId: 'system',
        senderName: 'Sistem Skull Link',
        senderRole: 'Info',
        message: 'Mahasiswa ${request.userName} resmi bergabung dengan tim!',
      );
    } else {
      // Send rejected notification to applicant
      addNotification(
        receiverId: request.userId,
        title: 'Permintaan Belum Diterima',
        body: 'Maaf, permintaan Anda untuk bergabung dengan tim ${request.teamName} belum dapat disetujui saat ini.',
        type: AppConstants.notifRequestRejected,
        relatedId: request.teamId,
      );
    }

    _requestsController.add(List.unmodifiable(_teamRequests));
  }

  // -------------------------------------------------------------
  // TEAM INVITATIONS FLOW (Ketua Tim -> Mahasiswa)
  // -------------------------------------------------------------
  Future<void> sendTeamInvitation({
    required String teamId,
    required String receiverId,
    required String roleOffered,
    required String message,
  }) async {
    if (_currentUser == null) throw Exception('Silakan login terlebih dahulu.');

    final team = _teams.firstWhere(
      (t) => t.teamId == teamId,
      orElse: () => throw Exception('Tim tidak ditemukan.'),
    );

    final receiver = _users.firstWhere(
      (u) => u.uid == receiverId,
      orElse: () => throw Exception('Mahasiswa tidak ditemukan.'),
    );

    if (team.isMember(receiverId)) {
      throw Exception('Mahasiswa sudah ada dalam tim ini.');
    }

    // Check existing pending invitation
    final existing = _teamInvitations.any(
      (i) => i.teamId == teamId && i.receiverId == receiverId && i.isPending,
    );
    if (existing) {
      throw Exception('Undangan sudah dikirimkan kepada mahasiswa ini.');
    }

    final invitation = TeamInvitationModel(
      invitationId: 'inv_${_uuid.v4().substring(0, 8)}',
      teamId: teamId,
      teamName: team.namaTim,
      senderId: _currentUser!.uid,
      senderName: _currentUser!.nama,
      senderAvatar: _currentUser!.fotoProfil,
      receiverId: receiverId,
      receiverName: receiver.nama,
      receiverAvatar: receiver.fotoProfil,
      roleOffered: roleOffered,
      message: message,
      status: AppConstants.statusPending,
      createdAt: DateTime.now(),
    );

    _teamInvitations.insert(0, invitation);
    _invitationsController.add(List.unmodifiable(_teamInvitations));

    // Notify receiver
    addNotification(
      receiverId: receiverId,
      title: 'Undangan Bergabung Tim Baru!',
      body: '${_currentUser!.nama} mengundang Anda bergabung dengan tim "${team.namaTim}" sebagai $roleOffered.',
      type: AppConstants.notifTeamInvite,
      relatedId: teamId,
    );
  }

  Future<void> respondTeamInvitation(String invitationId, bool accept) async {
    final idx = _teamInvitations.indexWhere((i) => i.invitationId == invitationId);
    if (idx == -1) return;

    final invitation = _teamInvitations[idx];
    final newStatus = accept ? AppConstants.statusAccepted : AppConstants.statusRejected;

    _teamInvitations[idx] = invitation.copyWith(status: newStatus);

    if (accept) {
      // Add member to team
      final teamIdx = _teams.indexWhere((t) => t.teamId == invitation.teamId);
      if (teamIdx != -1) {
        final team = _teams[teamIdx];
        if (!team.memberIds.contains(invitation.receiverId)) {
          final updatedMembers = [...team.memberIds, invitation.receiverId];
          String newTeamStatus = team.status;
          if (updatedMembers.length >= team.maxMembers) {
            newTeamStatus = AppConstants.teamStatusFull;
          }

          _teams[teamIdx] = team.copyWith(
            memberIds: updatedMembers,
            status: newTeamStatus,
          );
          _teamsController.add(List.unmodifiable(_teams));
        }
      }

      // Notify team leader
      addNotification(
        receiverId: invitation.senderId,
        title: 'Undangan Diterima!',
        body: '${invitation.receiverName} menerima undangan Anda dan telah resmi bergabung ke tim ${invitation.teamName}.',
        type: AppConstants.notifInviteAccepted,
        relatedId: invitation.teamId,
      );

      // Chat message
      sendChatMessage(
        chatId: invitation.teamId,
        senderId: 'system',
        senderName: 'Sistem Skull Link',
        senderRole: 'Info',
        message: 'Mahasiswa ${invitation.receiverName} menerima undangan dan bergabung ke dalam tim!',
      );
    } else {
      // Notify team leader
      addNotification(
        receiverId: invitation.senderId,
        title: 'Undangan Ditolak',
        body: '${invitation.receiverName} menolak undangan untuk bergabung ke tim ${invitation.teamName}.',
        type: AppConstants.notifInviteRejected,
        relatedId: invitation.teamId,
      );
    }

    _invitationsController.add(List.unmodifiable(_teamInvitations));
  }

  // -------------------------------------------------------------
  // REAL-TIME TEAM CHAT
  // -------------------------------------------------------------
  Future<void> sendChatMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    String? senderAvatar,
    String senderRole = '',
    required String message,
  }) async {
    final chatMsg = ChatMessageModel(
      messageId: 'msg_${_uuid.v4().substring(0, 8)}',
      chatId: chatId,
      senderId: senderId,
      senderName: senderName,
      senderAvatar: senderAvatar,
      senderRole: senderRole,
      message: message.trim(),
      createdAt: DateTime.now(),
    );

    _chatMessages.add(chatMsg);
    _chatController.add(List.unmodifiable(_chatMessages));
  }

  List<ChatMessageModel> getMessagesForTeam(String teamId) {
    return _chatMessages.where((c) => c.chatId == teamId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  // -------------------------------------------------------------
  // NOTIFICATIONS
  // -------------------------------------------------------------
  void addNotification({
    required String receiverId,
    required String title,
    required String body,
    required String type,
    String? relatedId,
  }) {
    final notif = NotificationModel(
      notificationId: 'notif_${_uuid.v4().substring(0, 8)}',
      receiverId: receiverId,
      title: title,
      body: body,
      type: type,
      relatedId: relatedId,
      isRead: false,
      createdAt: DateTime.now(),
    );

    _notifications.insert(0, notif);
    _notificationsController.add(List.unmodifiable(_notifications));
  }

  void markNotificationAsRead(String notificationId) {
    final idx = _notifications.indexWhere((n) => n.notificationId == notificationId);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      _notificationsController.add(List.unmodifiable(_notifications));
    }
  }

  void markAllNotificationsAsRead(String userId) {
    for (int i = 0; i < _notifications.length; i++) {
      if (_notifications[i].receiverId == userId) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    _notificationsController.add(List.unmodifiable(_notifications));
  }

  // -------------------------------------------------------------
  // ADMIN STUDENT MANAGEMENT
  // -------------------------------------------------------------
  Future<void> addStudent(StudentModel student) async {
    if (_students.any((s) => s.npm == student.npm)) {
      throw Exception('NPM ${student.npm} sudah ada dalam database mahasiswa.');
    }
    _students.insert(0, student);
    _studentsController.add(List.unmodifiable(_students));
  }

  Future<void> updateStudent(StudentModel student) async {
    final idx = _students.indexWhere((s) => s.npm == student.npm);
    if (idx != -1) {
      _students[idx] = student;
      _studentsController.add(List.unmodifiable(_students));
    }
  }

  Future<void> deleteStudent(String npm) async {
    _students.removeWhere((s) => s.npm == npm);
    _studentsController.add(List.unmodifiable(_students));
  }

  Future<int> importStudents(List<StudentModel> newStudents) async {
    int count = 0;
    for (var s in newStudents) {
      if (!_students.any((existing) => existing.npm == s.npm)) {
        _students.add(s);
        count++;
      }
    }
    _studentsController.add(List.unmodifiable(_students));
    return count;
  }

  // -------------------------------------------------------------
  // SEED INITIAL DATA
  // -------------------------------------------------------------
  void _initializeSeedData() {
    // 1. Initial TRPL Official Students Database
    _students.addAll([
      StudentModel(npm: '2215061001', nama: 'Budi Santoso', angkatan: '2022', kelas: 'TRPL-A', status: 'active', registeredUid: 'usr_budi'),
      StudentModel(npm: '2215061002', nama: 'Siti Aminah', angkatan: '2022', kelas: 'TRPL-A', status: 'active', registeredUid: 'usr_siti'),
      StudentModel(npm: '2215061003', nama: 'Fajar Nugraha', angkatan: '2022', kelas: 'TRPL-B', status: 'active', registeredUid: 'usr_fajar'),
      StudentModel(npm: '2215061004', nama: 'Rian Pratama', angkatan: '2022', kelas: 'TRPL-B', status: 'active', registeredUid: 'usr_rian'),
      StudentModel(npm: '2315061010', nama: 'Anisa Rahmawati', angkatan: '2023', kelas: 'TRPL-A', status: 'active', registeredUid: 'usr_anisa'),
      StudentModel(npm: '2315061011', nama: 'Dimas Kurniawan', angkatan: '2023', kelas: 'TRPL-A', status: 'active'),
      StudentModel(npm: '2315061012', nama: 'Zahra Putri', angkatan: '2023', kelas: 'TRPL-B', status: 'active'),
      StudentModel(npm: '2415061020', nama: 'Kevin Sanjaya', angkatan: '2024', kelas: 'TRPL-A', status: 'active'),
      StudentModel(npm: '2415061021', nama: 'Ahmad Faisal', angkatan: '2024', kelas: 'TRPL-B', status: 'active'),
      StudentModel(npm: '2115061099', nama: 'Admin TRPL', angkatan: '2021', kelas: 'Staff', status: 'active', registeredUid: 'usr_admin'),
    ]);

    // 2. Initial Users
    final adminUser = UserModel(
      uid: 'usr_admin',
      npm: '2115061099',
      nama: 'Administrator TRPL',
      email: 'admin@trpl.ac.id',
      angkatan: '2021',
      kelas: 'Koordinator Lomba',
      bio: 'Administrator resmi kemahasiswaan & kompetisi TRPL.',
      role: AppConstants.roleAdmin,
      isVerified: true,
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
    );

    final budiUser = UserModel(
      uid: 'usr_budi',
      npm: '2215061001',
      nama: 'Budi Santoso',
      email: 'budi.santoso@mhs.trpl.ac.id',
      angkatan: '2022',
      kelas: 'TRPL-A',
      bio: 'Fullstack Mobile Developer berfokus pada Flutter & Go. Senang berkompetisi di Gemastik dan Hackathon.',
      role: AppConstants.roleUser,
      isVerified: true,
      skills: [
        SkillItem(name: 'Flutter', level: 'Advanced'),
        SkillItem(name: 'Dart', level: 'Advanced'),
        SkillItem(name: 'Firebase', level: 'Intermediate'),
        SkillItem(name: 'UI/UX Design', level: 'Intermediate'),
        SkillItem(name: 'Figma', level: 'Intermediate'),
      ],
      achievements: [
        'Juara 2 Gemastik Software Development 2023',
        'Juara 1 Hackathon Nasional IT Today IPB 2024',
      ],
      portfolio: [
        PortfolioProject(
          id: 'proj_1',
          title: 'AgriSmart - IoT Agriculture Mobile App',
          description: 'Aplikasi monitoring kelembaban tanah dan otomasi penyiraman kebun menggunakan Flutter dan ESP32.',
          techStack: ['Flutter', 'Firebase', 'IoT', 'MQTT'],
          githubUrl: 'https://github.com/budisantoso/agrismart',
        ),
      ],
      certificates: [
        CertificateItem(
          id: 'cert_1',
          title: 'Dicoding Associate Flutter Developer',
          issuer: 'Dicoding Indonesia',
          issueDate: DateTime(2023, 11, 15),
          credentialUrl: 'https://dicoding.com/certificates/12345',
        ),
      ],
      github: 'https://github.com/budisantoso',
      linkedin: 'https://linkedin.com/in/budisantoso',
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    );

    final sitiUser = UserModel(
      uid: 'usr_siti',
      npm: '2215061002',
      nama: 'Siti Aminah',
      email: 'siti.aminah@mhs.trpl.ac.id',
      angkatan: '2022',
      kelas: 'TRPL-A',
      bio: 'Product Designer & UI/UX Specialist. Berpengalaman merancang 10+ user flows dan design system modern.',
      role: AppConstants.roleUser,
      isVerified: true,
      skills: [
        SkillItem(name: 'UI/UX Design', level: 'Advanced'),
        SkillItem(name: 'Figma', level: 'Advanced'),
        SkillItem(name: 'Business Analyst', level: 'Intermediate'),
        SkillItem(name: 'React', level: 'Beginner'),
      ],
      achievements: [
        'Finalis UI/UX Design Competition Techfest 2024',
      ],
      portfolio: [
        PortfolioProject(
          id: 'proj_2',
          title: 'EduTRPL - Learning Experience Redesign',
          description: 'Redesain platform pembelajaran TRPL dengan peningkatan usability metrics hingga 38%.',
          techStack: ['Figma', 'UI/UX Design', 'Design System'],
          projectUrl: 'https://figma.com/@sitiaminah',
        ),
      ],
      github: 'https://github.com/sitiaminah',
      linkedin: 'https://linkedin.com/in/sitiaminah',
      createdAt: DateTime.now().subtract(const Duration(days: 50)),
    );

    final fajarUser = UserModel(
      uid: 'usr_fajar',
      npm: '2215061003',
      nama: 'Fajar Nugraha',
      email: 'fajar.nugraha@mhs.trpl.ac.id',
      angkatan: '2022',
      kelas: 'TRPL-B',
      bio: 'Backend & Cloud Enthusiast. Menguasai arsitektur microservices, Docker, Go, dan Node.js.',
      role: AppConstants.roleUser,
      isVerified: true,
      skills: [
        SkillItem(name: 'Node.js', level: 'Advanced'),
        SkillItem(name: 'PostgreSQL', level: 'Advanced'),
        SkillItem(name: 'Docker', level: 'Intermediate'),
        SkillItem(name: 'Python', level: 'Intermediate'),
        SkillItem(name: 'Cyber Security', level: 'Beginner'),
      ],
      achievements: [
        'Top 10 KMIPN V Kategori Cipta Inovasi 2023',
      ],
      github: 'https://github.com/fajarnugraha',
      createdAt: DateTime.now().subtract(const Duration(days: 40)),
    );

    final anisaUser = UserModel(
      uid: 'usr_anisa',
      npm: '2315061010',
      nama: 'Anisa Rahmawati',
      email: 'anisa.rahma@mhs.trpl.ac.id',
      angkatan: '2023',
      kelas: 'TRPL-A',
      bio: 'AI & Data Science Student. Antusias pada Computer Vision, LLM prompt engineering, dan predictive analytics.',
      role: AppConstants.roleUser,
      isVerified: true,
      skills: [
        SkillItem(name: 'Python', level: 'Advanced'),
        SkillItem(name: 'Machine Learning', level: 'Intermediate'),
        SkillItem(name: 'Artificial Intelligence', level: 'Intermediate'),
        SkillItem(name: 'SQL', level: 'Intermediate'),
      ],
      achievements: [
        'Juara 3 Data Science Challenge Univ Brawijaya 2024',
      ],
      github: 'https://github.com/anisarahma',
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    );

    _users.addAll([adminUser, budiUser, sitiUser, fajarUser, anisaUser]);
    // Set default active user to Budi so reviewers can experience all user features instantly
    _currentUser = budiUser;

    // 3. Initial Official Competitions (managed by Admin)
    _competitions.addAll([
      CompetitionModel(
        competitionId: 'comp_gemastik_17',
        nama: 'GEMASTIK XVII 2025 - Pengembangan Perangkat Lunak',
        penyelenggara: 'Balai Pengembangan Talenta Indonesia (BPTI) Kemendikbudristek',
        deskripsi: 'Kompetisi nasional bergengsi bidang TIK tingkat perguruan tinggi se-Indonesia. Divisi Pengembangan Perangkat Lunak menuntut inovasi digital yang berdampak nyata bagi bangsa.',
        kategori: 'Software Development',
        tingkat: 'Nasional',
        tanggalMulai: DateTime.now().subtract(const Duration(days: 10)),
        deadline: DateTime.now().add(const Duration(days: 25)),
        tanggalPelaksanaan: DateTime.now().add(const Duration(days: 45)),
        hadiah: 'Total Hadiah Rp 75.000.000 + Medali Emas/Perak/Perunggu Kemendikbudristek',
        persyaratan: 'Mahasiswa aktif D3/D4/S1, tim beranggotakan maksimal 3 orang dari perguruan tinggi yang sama.',
        linkPendaftaran: 'https://gemastik.kemdikbud.go.id',
        status: AppConstants.compStatusOpen,
        createdBy: 'usr_admin',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        views: 342,
        isFeatured: true,
      ),
      CompetitionModel(
        competitionId: 'comp_kmipn_6',
        nama: 'KMIPN VI 2025 - Kompetisi Mahasiswa Informatika Politeknik Nasional',
        penyelenggara: 'Badan Koordinasi Kemahasiswaan Politeknik Se-Indonesia (BAKORMA)',
        deskripsi: 'Ajang bergengsi vokasi nasional untuk mahasiswa teknik informatika & rekayasa perangkat lunak. Kategori Cipta Inovasi dan IoT.',
        kategori: 'IoT & Hardware',
        tingkat: 'Nasional',
        tanggalMulai: DateTime.now().subtract(const Duration(days: 5)),
        deadline: DateTime.now().add(const Duration(days: 18)),
        tanggalPelaksanaan: DateTime.now().add(const Duration(days: 40)),
        hadiah: 'Total Rp 50.000.000 + Piala Bergilir Menteri Pendidikan Vokasi',
        persyaratan: 'Mahasiswa aktif TRPL/Informatika Vokasi, tim 3 orang, proposal karya inovasi.',
        linkPendaftaran: 'https://kmipn.politeknik.or.id',
        status: AppConstants.compStatusOpen,
        createdBy: 'usr_admin',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        views: 280,
        isFeatured: true,
      ),
      CompetitionModel(
        competitionId: 'comp_it_today_2025',
        nama: 'IT Today 2025 - UX Design Competition',
        penyelenggara: 'Departemen Ilmu Komputer IPB University',
        deskripsi: 'Kompetisi perancangan antarmuka dan pengalaman pengguna untuk menyelesaikan problem ketahanan pangan dan digitalisasi UMKM.',
        kategori: 'UI/UX Design',
        tingkat: 'Nasional',
        tanggalMulai: DateTime.now().subtract(const Duration(days: 15)),
        deadline: DateTime.now().add(const Duration(days: 8)),
        tanggalPelaksanaan: DateTime.now().add(const Duration(days: 20)),
        hadiah: 'Juara 1: Rp 10.000.000 | Juara 2: Rp 7.000.000 | Juara 3: Rp 5.000.000',
        persyaratan: 'Mahasiswa aktif, tim 2-3 orang, menyertakan Figma prototype dan case study.',
        linkPendaftaran: 'https://ittoday.id',
        status: AppConstants.compStatusEndingSoon,
        createdBy: 'usr_admin',
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        views: 195,
      ),
      CompetitionModel(
        competitionId: 'comp_hackfest_2025',
        nama: 'Google Solution Challenge 2025',
        penyelenggara: 'Google Developer Student Clubs Global',
        deskripsi: 'Bangun solusi digital menggunakan satu atau lebih teknologi Google untuk membantu menyelesaikan 17 United Nations Sustainable Development Goals (SDGs).',
        kategori: 'Mobile Apps',
        tingkat: 'Internasional',
        tanggalMulai: DateTime.now().subtract(const Duration(days: 20)),
        deadline: DateTime.now().add(const Duration(days: 40)),
        tanggalPelaksanaan: DateTime.now().add(const Duration(days: 60)),
        hadiah: '\$4,000 USD per team member + Mentorship Google Developers',
        persyaratan: 'Tim beranggotakan 2-4 mahasiswa, menggunakan Flutter/Firebase/GCP/TensorFlow.',
        linkPendaftaran: 'https://developers.google.com/community/gdsc-solution-challenge',
        status: AppConstants.compStatusOpen,
        createdBy: 'usr_admin',
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
        views: 520,
        isFeatured: true,
      ),
    ]);

    // 4. Initial Teams Looking for Members
    _teams.addAll([
      TeamModel(
        teamId: 'team_vortex_gemastik',
        namaTim: 'Vortex Dev TRPL',
        competitionId: 'comp_gemastik_17',
        namaLomba: 'GEMASTIK XVII 2025 - Pengembangan Perangkat Lunak',
        ownerId: 'usr_budi',
        ownerName: 'Budi Santoso',
        deskripsi: 'Kami sedang membangun platform AI-assisted smart farming untuk petani lokal berbasis Flutter dan Microservices. Memerlukan 1 desainer UI/UX dan 1 AI engineer.',
        kategori: 'Software Development',
        tujuanTim: 'Meraih medali emas Gemastik XVII dan publikasi prototype teruji.',
        ideKonsep: 'Aplikasi diagnosa penyakit tanaman padi lewat foto daun dengan offline machine learning di Flutter.',
        skillsNeeded: ['UI/UX Design', 'Figma', 'Python', 'Machine Learning'],
        rolesNeeded: ['UI/UX Designer', 'AI/Machine Learning'],
        maxMembers: 3,
        memberIds: ['usr_budi', 'usr_fajar'],
        status: AppConstants.teamStatusSearching,
        deadline: DateTime.now().add(const Duration(days: 20)),
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
      TeamModel(
        teamId: 'team_aurora_design',
        namaTim: 'Aurora Studio',
        competitionId: 'comp_it_today_2025',
        namaLomba: 'IT Today 2025 - UX Design Competition',
        ownerId: 'usr_siti',
        ownerName: 'Siti Aminah',
        deskripsi: 'Tim perancangan pengalaman pengguna untuk studi kasus ketahanan pangan dan logistik petani. Butuh 1 presenter/business analyst untuk deck pitching!',
        kategori: 'UI/UX Design',
        tujuanTim: 'Memenangkan podium juara di IT Today IPB 2025.',
        ideKonsep: 'Platform supply-chain mikro untuk menghubungkan warung makan dengan petani lokal secara real-time.',
        skillsNeeded: ['Business Analyst', 'Figma', 'UI/UX Design'],
        rolesNeeded: ['Business/Presenter'],
        maxMembers: 3,
        memberIds: ['usr_siti'],
        status: AppConstants.teamStatusSearching,
        deadline: DateTime.now().add(const Duration(days: 6)),
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      TeamModel(
        teamId: 'team_polylink_kmipn',
        namaTim: 'TRPL IoT Innovators',
        competitionId: 'comp_kmipn_6',
        namaLomba: 'KMIPN VI 2025 - Kompetisi Mahasiswa Informatika Politeknik Nasional',
        ownerId: 'usr_fajar',
        ownerName: 'Fajar Nugraha',
        deskripsi: 'Proyek smart lab access management dengan RFID dan QR Code dinamis berbasis ESP32 dan Flutter dashboard.',
        kategori: 'IoT & Hardware',
        tujuanTim: 'Membawa pulang piala bergilir KMIPN VI ke jurusan TRPL.',
        ideKonsep: 'Integrasi sistem absensi laboratorium otomatis anti-titip absen dengan deteksi wajah dan bluetooth beacon.',
        skillsNeeded: ['Flutter', 'IoT', 'Arduino', 'PostgreSQL'],
        rolesNeeded: ['Mobile Developer', 'IoT Developer'],
        maxMembers: 3,
        memberIds: ['usr_fajar'],
        status: AppConstants.teamStatusSearching,
        deadline: DateTime.now().add(const Duration(days: 15)),
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ]);

    // 5. Initial Chat Messages
    _chatMessages.addAll([
      ChatMessageModel(
        messageId: 'msg_1',
        chatId: 'team_vortex_gemastik',
        senderId: 'usr_budi',
        senderName: 'Budi Santoso',
        senderRole: 'Team Leader',
        message: 'Halo Fajar! Selamat bergabung di tim Vortex Dev untuk Gemastik!',
        createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 3)),
      ),
      ChatMessageModel(
        messageId: 'msg_2',
        chatId: 'team_vortex_gemastik',
        senderId: 'usr_fajar',
        senderName: 'Fajar Nugraha',
        senderRole: 'Backend Developer',
        message: 'Siap Budi! Aku sudah siapkan skema API backend dan database PostgreSQL-nya.',
        createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 1)),
      ),
      ChatMessageModel(
        messageId: 'msg_3',
        chatId: 'team_vortex_gemastik',
        senderId: 'usr_budi',
        senderName: 'Budi Santoso',
        senderRole: 'Team Leader',
        message: 'Keren! Kita tinggal cari 1 anggota lagi untuk UI/UX dan presentasi.',
        createdAt: DateTime.now().subtract(const Duration(hours: 18)),
      ),
    ]);

    // 6. Initial Requests & Notifications
    _notifications.addAll([
      NotificationModel(
        notificationId: 'notif_init_1',
        receiverId: 'usr_budi',
        title: 'Lomba Baru Terdaftar',
        body: 'Admin TRPL baru saja menambahkan GEMASTIK XVII 2025. Pendaftaran telah dibuka!',
        type: AppConstants.notifNewCompetition,
        relatedId: 'comp_gemastik_17',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      NotificationModel(
        notificationId: 'notif_init_2',
        receiverId: 'usr_budi',
        title: 'Fajar Nugraha Bergabung',
        body: 'Fajar Nugraha resmi menjadi anggota tim Vortex Dev TRPL.',
        type: AppConstants.notifRequestAccepted,
        relatedId: 'team_vortex_gemastik',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ]);
  }
}
