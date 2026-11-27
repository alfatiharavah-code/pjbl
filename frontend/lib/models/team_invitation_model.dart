class TeamInvitationModel {
  final String invitationId;
  final String teamId;
  final String teamName;
  final String senderId;
  final String senderName;
  final String? senderAvatar;
  final String receiverId;
  final String receiverName;
  final String? receiverAvatar;
  final String roleOffered;
  final String message;
  final String status; // pending, accepted, rejected, cancelled
  final DateTime createdAt;

  TeamInvitationModel({
    required this.invitationId,
    required this.teamId,
    required this.teamName,
    required this.senderId,
    required this.senderName,
    this.senderAvatar,
    required this.receiverId,
    required this.receiverName,
    this.receiverAvatar,
    this.roleOffered = '',
    required this.message,
    this.status = 'pending',
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';

  TeamInvitationModel copyWith({
    String? invitationId,
    String? teamId,
    String? teamName,
    String? senderId,
    String? senderName,
    String? senderAvatar,
    String? receiverId,
    String? receiverName,
    String? receiverAvatar,
    String? roleOffered,
    String? message,
    String? status,
    DateTime? createdAt,
  }) {
    return TeamInvitationModel(
      invitationId: invitationId ?? this.invitationId,
      teamId: teamId ?? this.teamId,
      teamName: teamName ?? this.teamName,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderAvatar: senderAvatar ?? this.senderAvatar,
      receiverId: receiverId ?? this.receiverId,
      receiverName: receiverName ?? this.receiverName,
      receiverAvatar: receiverAvatar ?? this.receiverAvatar,
      roleOffered: roleOffered ?? this.roleOffered,
      message: message ?? this.message,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'invitationId': invitationId,
    'teamId': teamId,
    'teamName': teamName,
    'senderId': senderId,
    'senderName': senderName,
    'senderAvatar': senderAvatar,
    'receiverId': receiverId,
    'receiverName': receiverName,
    'receiverAvatar': receiverAvatar,
    'roleOffered': roleOffered,
    'message': message,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
  };

  factory TeamInvitationModel.fromMap(Map<String, dynamic> map) {
    return TeamInvitationModel(
      invitationId: map['invitationId'] ?? '',
      teamId: map['teamId'] ?? '',
      teamName: map['teamName'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      senderAvatar: map['senderAvatar'],
      receiverId: map['receiverId'] ?? '',
      receiverName: map['receiverName'] ?? '',
      receiverAvatar: map['receiverAvatar'],
      roleOffered: map['roleOffered'] ?? '',
      message: map['message'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
