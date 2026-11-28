import 'user_model.dart';

class TeamRequestModel {
  final String requestId;
  final String teamId;
  final String teamName;
  final String userId;
  final String userName;
  final String? userAvatar;
  final String userNpm;
  final String userAngkatan;
  final String userRole; // Role applied for, e.g. Frontend Developer
  final String ownerId;
  final String message; // Alasan ingin bergabung
  final String status; // pending, accepted, rejected
  final DateTime createdAt;
  final DateTime? updatedAt;
  final UserModel? applicant;

  TeamRequestModel({
    required this.requestId,
    required this.teamId,
    required this.teamName,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.userNpm,
    required this.userAngkatan,
    this.userRole = '',
    required this.ownerId,
    required this.message,
    this.status = 'pending',
    required this.createdAt,
    this.updatedAt,
    this.applicant,
  });

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';

  factory TeamRequestModel.fromApiJson(Map<String, dynamic> json) {
    final user = json['user'] is Map ? UserModel.fromApiJson(Map<String, dynamic>.from(json['user'])) : null;
    final team = json['team'] is Map ? Map<String, dynamic>.from(json['team']) : const <String, dynamic>{};

    return TeamRequestModel(
      requestId: json['id']?.toString() ?? '',
      teamId: json['team_id']?.toString() ?? '',
      teamName: team['name']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      userName: user?.nama ?? '',
      userAvatar: user?.fotoProfil,
      userNpm: user?.npm ?? '',
      userAngkatan: user?.angkatan ?? '',
      userRole: json['role_applied']?.toString() ?? '',
      ownerId: team['leader_id']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),
      applicant: user,
    );
  }
}
