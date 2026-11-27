class ChatMessageModel {
  final String messageId;
  final String chatId; // Usually equal to teamId
  final String senderId;
  final String senderName;
  final String? senderAvatar;
  final String senderRole;
  final String message;
  final DateTime createdAt;

  ChatMessageModel({
    required this.messageId,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    this.senderAvatar,
    this.senderRole = '',
    required this.message,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'messageId': messageId,
    'chatId': chatId,
    'senderId': senderId,
    'senderName': senderName,
    'senderAvatar': senderAvatar,
    'senderRole': senderRole,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
  };

  factory ChatMessageModel.fromMap(Map<String, dynamic> map) {
    return ChatMessageModel(
      messageId: map['messageId'] ?? '',
      chatId: map['chatId'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      senderAvatar: map['senderAvatar'],
      senderRole: map['senderRole'] ?? '',
      message: map['message'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
