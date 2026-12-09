import '../core/constants/app_constants.dart';

class NotificationModel {
  final String notificationId;
  final String receiverId;
  final String title;
  final String body;
  final String type; // see AppConstants.notif*
  final String? relatedId; // teamId or competitionId
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.notificationId,
    required this.receiverId,
    required this.title,
    required this.body,
    required this.type,
    this.relatedId,
    this.isRead = false,
    required this.createdAt,
  });

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      notificationId: notificationId,
      receiverId: receiverId,
      title: title,
      body: body,
      type: type,
      relatedId: relatedId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  /// Laravel notification types mapped to the app's notification constants.
  static const Map<String, String> _typeMap = {
    'team_request': AppConstants.notifJoinRequest,
    'team_invitation': AppConstants.notifTeamInvite,
    'invitation_accepted': AppConstants.notifInviteAccepted,
    'invitation_rejected': AppConstants.notifInviteRejected,
    'broadcast': AppConstants.notifAdminAnnouncement,
    'announcement': AppConstants.notifAdminAnnouncement,
    'certificate_verified': AppConstants.notifCertificateVerified,
    'certificate_rejected': AppConstants.notifCertificateRejected,
  };

  factory NotificationModel.fromApiJson(Map<String, dynamic> json) {
    final rawType = json['type']?.toString() ?? 'announcement';
    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data']) : const <String, dynamic>{};

    return NotificationModel(
      notificationId: json['id']?.toString() ?? '',
      receiverId: json['user_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      type: _typeMap[rawType] ?? rawType,
      relatedId: (data['team_id'] ?? data['competition_id'] ?? data['certificate_id'])?.toString(),
      isRead: json['is_read'] == true || json['is_read'] == 1,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
