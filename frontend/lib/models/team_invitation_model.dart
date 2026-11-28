import 'team_model.dart';

class TeamInvitationModel {
  final String invitationId;
  final String teamId;
  final String teamName;
  final String senderId;
  final String senderName;
  final String? senderAvatar;
  final String receiverId;
  final String roleOffered;
  final String message;
  final String status; // pending, accepted, rejected, cancelled
  final DateTime createdAt;
  final TeamModel? team;

  TeamInvitationModel({
    required this.invitationId,
    required this.teamId,
    required this.teamName,
    required this.senderId,
    required this.senderName,
    this.senderAvatar,
    required this.receiverId,
    this.roleOffered = '',
    required this.message,
    this.status = 'pending',
    required this.createdAt,
    this.team,
  });

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';

  factory TeamInvitationModel.fromApiJson(Map<String, dynamic> json) {
    final team = json['team'] is Map ? TeamModel.fromApiJson(Map<String, dynamic>.from(json['team'])) : null;
    final inviter = json['inviter'] is Map ? Map<String, dynamic>.from(json['inviter']) : const <String, dynamic>{};

    return TeamInvitationModel(
      invitationId: json['id']?.toString() ?? '',
      teamId: json['team_id']?.toString() ?? '',
      teamName: team?.namaTim ?? '',
      senderId: json['invited_by']?.toString() ?? '',
      senderName: inviter['name']?.toString() ?? team?.ownerName ?? '',
      senderAvatar: inviter['avatar_url']?.toString(),
      receiverId: json['user_id']?.toString() ?? '',
      roleOffered: json['role_offered']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      team: team,
    );
  }
}
