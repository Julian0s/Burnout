import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/message.dart';
import '../../data/models/user_state.dart';
import '../../data/services/ai_service.dart';
import '../../data/services/storage_service.dart';
import '../../data/repositories/chat_repository.dart';

// AI Service Provider
final aiServiceProvider = Provider<AIService>((ref) => AIService());

// Chat Repository Provider
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return ChatRepository(aiService);
});

// User State Provider
final userStateProvider = StateNotifierProvider<UserStateNotifier, UserState>(
  (ref) => UserStateNotifier(),
);

class UserStateNotifier extends StateNotifier<UserState> {
  UserStateNotifier() : super(StorageService.getUserState());

  Future<void> completeOnboarding() async {
    final newState = state.copyWith(hasCompletedOnboarding: true);
    state = newState;
    await StorageService.saveUserState(newState);
  }

  Future<void> updateLanguage(String languageCode) async {
    final newState = state.copyWith(preferredLanguage: languageCode);
    state = newState;
    await StorageService.saveUserState(newState);
  }

  Future<void> updateThemeMode(String themeMode) async {
    final newState = state.copyWith(themeMode: themeMode);
    state = newState;
    await StorageService.saveUserState(newState);
  }

  Future<void> incrementExercisesCompleted() async {
    final newState = state.copyWith(
      totalExercisesCompleted: state.totalExercisesCompleted + 1,
    );
    state = newState;
    await StorageService.saveUserState(newState);
  }

  Future<void> updateLastActive() async {
    final newState = state.copyWith(lastActiveAt: DateTime.now());
    state = newState;
    await StorageService.saveUserState(newState);
  }
}

// Chat Messages Provider
final chatMessagesProvider =
    StateNotifierProvider<ChatMessagesNotifier, List<Message>>(
  (ref) => ChatMessagesNotifier(ref),
);

class ChatMessagesNotifier extends StateNotifier<List<Message>> {
  final Ref ref;
  bool _isLoading = false;

  ChatMessagesNotifier(this.ref) : super([]) {
    _loadMessages();
  }

  void _loadMessages() {
    state = StorageService.getAllMessages();
    if (state.isEmpty) {
      // Add welcome message
      _addWelcomeMessage();
    }
  }

  Future<void> _addWelcomeMessage() async {
    final userState = ref.read(userStateProvider);
    final welcomeMessage = Message(
      content: userState.preferredLanguage == 'pt'
          ? 'Olá! Sou seu companheiro de bem-estar. Como você está se sentindo hoje?'
          : 'Hi! I\'m your wellness companion. How are you feeling today?',
      sender: MessageSender.ai,
    );
    await StorageService.saveMessage(welcomeMessage);
    state = [...state, welcomeMessage];
  }

  Future<void> sendMessage(String content) async {
    if (_isLoading || content.trim().isEmpty) return;

    _isLoading = true;

    try {
      // Add user message immediately
      final userMessage = Message(
        content: content,
        sender: MessageSender.user,
      );
      await StorageService.saveMessage(userMessage);
      state = [...state, userMessage];

      // Check for emergency
      final chatRepo = ref.read(chatRepositoryProvider);
      if (chatRepo.detectEmergency(content)) {
        final emergencyMessage = Message(
          content: ref.read(userStateProvider).preferredLanguage == 'pt'
              ? 'Percebi que você pode estar passando por um momento difícil. Gostaria de ver recursos de ajuda profissional?'
              : 'I notice you might be going through a difficult time. Would you like to see professional help resources?',
          sender: MessageSender.system,
        );
        await StorageService.saveMessage(emergencyMessage);
        state = [...state, emergencyMessage];
        _isLoading = false;
        return;
      }

      // Get AI response
      final language = ref.read(userStateProvider).preferredLanguage;
      final aiResponse = await chatRepo.sendMessage(content, language);

      state = [...state, aiResponse];

      // Update last active
      await ref.read(userStateProvider.notifier).updateLastActive();
    } catch (e) {
      // Error handling
      final errorMessage = Message(
        content: 'Sorry, I encountered an error. Please try again.',
        sender: MessageSender.system,
      );
      state = [...state, errorMessage];
    } finally {
      _isLoading = false;
    }
  }

  Future<void> clearConversation() async {
    await StorageService.clearMessages();
    state = [];
    await _addWelcomeMessage();
  }

  bool get isLoading => _isLoading;
}

// Theme Mode Provider
final themeModeProvider = StateProvider<ThemeMode>((ref) {
  final userState = ref.watch(userStateProvider);
  switch (userState.themeMode) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
});

// Locale Provider
final localeProvider = StateProvider<Locale>((ref) {
  final userState = ref.watch(userStateProvider);
  return Locale(userState.preferredLanguage);
});
