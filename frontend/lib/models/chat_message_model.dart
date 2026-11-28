class ChatMessageModel {
  final String messageId;
  final String chatId; // equal to teamId
  final String senderId;
  final String senderName;
  final String? senderAvatar;
  final String message;
  final DateTime createdAt;

  ChatMessageModel({
    required this.messageId,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    this.senderAvatar,
    required this.message,
    required this.createdAt,
  });

  factory ChatMessageModel.fromApiJson(Map<String, dynamic> json) {
    final user = json['user'] is Map ? Map<String, dynamic>.from(json['user']) : const <String, dynamic>{};

    return ChatMessageModel(
      messageId: json['id']?.toString() ?? '',
      chatId: json['team_id']?.toString() ?? '',
      senderId: json['user_id']?.toString() ?? '',
      senderName: user['name']?.toString() ?? 'Anggota',
      senderAvatar: user['avatar_url']?.toString(),
      message: json['message']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
    );
  }
}
