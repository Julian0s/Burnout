import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../data/models/message.dart';
import '../../providers/app_providers.dart';
import '../../widgets/chat/message_bubble.dart';
import '../../widgets/chat/chat_input.dart';
import '../../widgets/dynamic/breathing_widget.dart';
import '../../widgets/dynamic/mood_tracker_widget.dart';
import '../../widgets/dynamic/task_checklist_widget.dart';
import '../../widgets/shared/emergency_dialog.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    await ref.read(chatMessagesProvider.notifier).sendMessage(text);
    _scrollToBottom();
  }

  Widget _buildWidgetForMessage(Message message) {
    switch (message.widgetType) {
      case WidgetType.breathing:
        return BreathingWidget(
          params: message.widgetData,
          onComplete: () {
            ref.read(userStateProvider.notifier).incrementExercisesCompleted();
          },
        );
      case WidgetType.moodTracker:
        return MoodTrackerWidget(
          onSubmit: (level) {
            // Mood already saved in widget
          },
        );
      case WidgetType.taskChecklist:
        return TaskChecklistWidget(
          params: message.widgetData,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  void _showEmergencyDialog() {
    showDialog(
      context: context,
      builder: (context) => const EmergencyDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final messages = ref.watch(chatMessagesProvider);

    // Scroll to bottom when new messages arrive
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    // Check for emergency messages
    ref.listen<List<Message>>(chatMessagesProvider, (previous, next) {
      if (next.isNotEmpty) {
        final lastMessage = next.last;
        if (lastMessage.sender == MessageSender.system &&
            lastMessage.content.toLowerCase().contains('difficult')) {
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              _showEmergencyDialog();
            }
          });
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // Show menu
              showModalBottomSheet(
                context: context,
                builder: (context) => _buildMenuSheet(context, l10n),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: CircularProgressIndicator(),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      return Column(
                        children: [
                          MessageBubble(message: message),
                          if (message.widgetType != null &&
                              message.widgetType != WidgetType.none)
                            _buildWidgetForMessage(message),
                        ],
                      );
                    },
                  ),
          ),
          ChatInput(
            controller: _textController,
            onSend: _sendMessage,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSheet(BuildContext context, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.emergency, color: Colors.red),
            title: Text(l10n.emergencyTitle),
            onTap: () {
              Navigator.pop(context);
              _showEmergencyDialog();
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l10n.settingsClearData),
            onTap: () async {
              Navigator.pop(context);
              await ref.read(chatMessagesProvider.notifier).clearConversation();
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.settingsAbout),
            onTap: () {
              Navigator.pop(context);
              _showAboutDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Burnout Support'),
        content: const Text(
          'An AI-powered companion to help you manage stress and prevent burnout.\n\nVersion 1.0.0\n\nThis app uses Google Gemini AI to provide empathetic conversations and evidence-based wellness guidance.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
