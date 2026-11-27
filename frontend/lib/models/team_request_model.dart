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
  });

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';

  TeamRequestModel copyWith({
    String? requestId,
    String? teamId,
    String? teamName,
    String? userId,
    String? userName,
    String? userAvatar,
    String? userNpm,
    String? userAngkatan,
    String? userRole,
    String? ownerId,
    String? message,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TeamRequestModel(
      requestId: requestId ?? this.requestId,
      teamId: teamId ?? this.teamId,
      teamName: teamName ?? this.teamName,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      userNpm: userNpm ?? this.userNpm,
      userAngkatan: userAngkatan ?? this.userAngkatan,
      userRole: userRole ?? this.userRole,
      ownerId: ownerId ?? this.ownerId,
      message: message ?? this.message,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'requestId': requestId,
    'teamId': teamId,
    'teamName': teamName,
    'userId': userId,
    'userName': userName,
    'userAvatar': userAvatar,
    'userNpm': userNpm,
    'userAngkatan': userAngkatan,
    'userRole': userRole,
    'ownerId': ownerId,
    'message': message,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory TeamRequestModel.fromMap(Map<String, dynamic> map) {
    return TeamRequestModel(
      requestId: map['requestId'] ?? '',
      teamId: map['teamId'] ?? '',
      teamName: map['teamName'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userAvatar: map['userAvatar'],
      userNpm: map['userNpm'] ?? '',
      userAngkatan: map['userAngkatan'] ?? '',
      userRole: map['userRole'] ?? '',
      ownerId: map['ownerId'] ?? '',
      message: map['message'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'])
          : null,
    );
  }
}
