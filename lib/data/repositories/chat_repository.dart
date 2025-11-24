import '../models/message.dart';
import '../services/ai_service.dart';
import '../services/storage_service.dart';

class ChatRepository {
  final AIService _aiService;

  ChatRepository(this._aiService);

  Future<Message> sendMessage(String content, String language) async {
    // Save user message
    final userMessage = Message(
      content: content,
      sender: MessageSender.user,
    );
    await StorageService.saveMessage(userMessage);

    // Get AI response
    final aiResponse = await _aiService.sendMessage(content, language);
    await StorageService.saveMessage(aiResponse);

    return aiResponse;
  }

  List<Message> getConversationHistory() {
    return StorageService.getAllMessages();
  }

  Future<void> clearConversation() async {
    await StorageService.clearMessages();
    _aiService.clearHistory();
  }

  bool detectEmergency(String message) {
    return _aiService.detectEmergency(message);
  }
}
