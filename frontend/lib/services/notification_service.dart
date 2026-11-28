import '../core/api/api_client.dart';
import '../core/api/api_parsing.dart';
import '../models/chat_message_model.dart';
import '../models/notification_model.dart';

class NotificationService {
  NotificationService({required this.api});

  final ApiClient api;

  Future<List<NotificationModel>> fetchAll() async {
    final response = await api.get('/notifications');
    return parseDataList(response, NotificationModel.fromApiJson);
  }

  Future<void> markAsRead(String id) async {
    await api.patch('/notifications/$id/read');
  }

  Future<void> markAllAsRead() async {
    await api.post('/notifications/read-all');
  }
}

/// Team group chat.
class ChatService {
  ChatService({required this.api});

  final ApiClient api;

  Future<List<ChatMessageModel>> fetchMessages(String teamId) async {
    final response = await api.get('/teams/$teamId/messages');
    return parseDataList(response, ChatMessageModel.fromApiJson);
  }

  Future<ChatMessageModel> send(String teamId, String message) async {
    final response = await api.post('/teams/$teamId/messages', body: {'message': message});
    return parseDataItem(response, ChatMessageModel.fromApiJson);
  }
}
