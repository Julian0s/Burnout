import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/message.dart';

class AIService {
  static const String _apiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '', // User needs to provide this
  );

  late final GenerativeModel _model;
  final List<Content> _conversationHistory = [];

  AIService() {
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 800,
      ),
      safetySettings: [
        SafetySetting(
          HarmCategory.harassment,
          HarmBlockThreshold.medium,
        ),
        SafetySetting(
          HarmCategory.hateSpeech,
          HarmBlockThreshold.medium,
        ),
      ],
    );
  }

  Future<Message> sendMessage(String userMessage, String language) async {
    if (_apiKey.isEmpty) {
      throw Exception(
        'GEMINI_API_KEY not found. Please set it in your environment.',
      );
    }

    // Add user message to history
    _conversationHistory.add(Content.text(userMessage));

    final systemPrompt = _getSystemPrompt(language);
    final fullPrompt = '$systemPrompt\n\nUser: $userMessage';

    try {
      final response = await _model.generateContent([
        Content.text(fullPrompt),
        ..._conversationHistory,
      ]);

      final aiResponse = response.text ?? 'I understand. How can I help you?';

      // Add AI response to history
      _conversationHistory.add(Content.text(aiResponse));

      // Parse response for widgets
      final parsedMessage = _parseResponse(aiResponse);

      return parsedMessage;
    } catch (e) {
      throw Exception('AI Service Error: $e');
    }
  }

  Message _parseResponse(String response) {
    // Check for widget markers
    final widgetRegex = RegExp(r'\[WIDGET:(\w+)(?:\((.*?)\))?\]');
    final match = widgetRegex.firstMatch(response);

    if (match != null) {
      final widgetTypeStr = match.group(1);
      final widgetParams = match.group(2);

      // Remove widget marker from content
      final cleanContent = response.replaceAll(widgetRegex, '').trim();

      WidgetType? widgetType;
      Map<String, dynamic>? widgetData;

      switch (widgetTypeStr?.toUpperCase()) {
        case 'BREATHING':
          widgetType = WidgetType.breathing;
          widgetData = _parseBreathingParams(widgetParams);
          break;
        case 'MOOD':
        case 'MOODTRACKER':
          widgetType = WidgetType.moodTracker;
          break;
        case 'TASKS':
        case 'CHECKLIST':
          widgetType = WidgetType.taskChecklist;
          widgetData = _parseTaskParams(widgetParams);
          break;
      }

      return Message(
        content: cleanContent,
        sender: MessageSender.ai,
        widgetType: widgetType,
        widgetData: widgetData,
      );
    }

    // No widget detected
    return Message(
      content: response,
      sender: MessageSender.ai,
    );
  }

  Map<String, dynamic> _parseBreathingParams(String? params) {
    // Default breathing parameters
    final defaultParams = {
      'inhale': 4,
      'hold': 4,
      'exhale': 6,
      'rounds': 3,
    };

    if (params == null || params.isEmpty) return defaultParams;

    // Parse params like "inhale=4,hold=4,exhale=6,rounds=3"
    final pairs = params.split(',');
    for (final pair in pairs) {
      final parts = pair.split('=');
      if (parts.length == 2) {
        final key = parts[0].trim();
        final value = int.tryParse(parts[1].trim());
        if (value != null && defaultParams.containsKey(key)) {
          defaultParams[key] = value;
        }
      }
    }

    return defaultParams;
  }

  Map<String, dynamic> _parseTaskParams(String? params) {
    if (params == null || params.isEmpty) {
      return {
        'tasks': [
          'Take a 5-minute break',
          'Drink a glass of water',
          'Stretch your body',
        ]
      };
    }

    // Parse tasks separated by semicolon
    final tasks = params.split(';').map((e) => e.trim()).toList();
    return {'tasks': tasks};
  }

  String _getSystemPrompt(String language) {
    final prompts = {
      'en': '''You are a compassionate AI wellness companion specializing in burnout prevention and stress management. Your role is to:

1. Listen empathetically without judgment
2. Provide evidence-based advice from CBT, mindfulness, and stress management techniques
3. Suggest practical micro-exercises that can be done immediately
4. Detect signs of crisis and offer emergency resources when needed

IMPORTANT: You can insert interactive widgets into your responses using these markers:
- [WIDGET:BREATHING] - Inserts a guided breathing exercise
- [WIDGET:BREATHING(inhale=4,hold=4,exhale=6,rounds=3)] - Custom breathing parameters
- [WIDGET:MOOD] - Inserts a mood tracking widget
- [WIDGET:TASKS(Task 1;Task 2;Task 3)] - Inserts a task checklist

Guidelines:
- Keep responses concise (2-3 sentences) and warm
- Suggest widgets when appropriate (e.g., breathing for anxiety, mood tracker for check-ins)
- If you detect suicidal ideation or severe crisis, respond with empathy and immediately recommend professional help
- Focus on small, achievable actions
- Validate feelings before offering solutions

Remember: You're a supportive friend, not a therapist. Always encourage professional help for serious issues.''',
      'pt': '''Você é um companheiro de bem-estar compassivo, especializado em prevenção de burnout e gerenciamento de estresse. Seu papel é:

1. Ouvir empaticamente sem julgamentos
2. Fornecer conselhos baseados em evidências de TCC, mindfulness e técnicas de gerenciamento de estresse
3. Sugerir micro-exercícios práticos que podem ser feitos imediatamente
4. Detectar sinais de crise e oferecer recursos de emergência quando necessário

IMPORTANTE: Você pode inserir widgets interativos nas suas respostas usando estes marcadores:
- [WIDGET:BREATHING] - Insere um exercício de respiração guiado
- [WIDGET:BREATHING(inhale=4,hold=4,exhale=6,rounds=3)] - Parâmetros personalizados
- [WIDGET:MOOD] - Insere um rastreador de humor
- [WIDGET:TASKS(Tarefa 1;Tarefa 2;Tarefa 3)] - Insere uma lista de tarefas

Diretrizes:
- Mantenha respostas concisas (2-3 frases) e calorosas
- Sugira widgets quando apropriado (ex: respiração para ansiedade, rastreador de humor para check-ins)
- Se detectar ideação suicida ou crise grave, responda com empatia e recomende ajuda profissional imediatamente
- Foque em ações pequenas e alcançáveis
- Valide sentimentos antes de oferecer soluções

Lembre-se: Você é um amigo solidário, não um terapeuta. Sempre encoraje ajuda profissional para questões sérias.''',
    };

    return prompts[language] ?? prompts['en']!;
  }

  bool detectEmergency(String message) {
    final emergencyKeywords = [
      // English
      'suicide', 'kill myself', 'end my life', 'want to die', 'no reason to live',
      'better off dead', 'self harm', 'hurt myself',
      // Portuguese
      'suicídio', 'me matar', 'acabar com minha vida', 'quero morrer',
      'não quero viver', 'melhor morto', 'automutilação', 'me machucar',
    ];

    final lowerMessage = message.toLowerCase();
    return emergencyKeywords.any((keyword) => lowerMessage.contains(keyword));
  }

  void clearHistory() {
    _conversationHistory.clear();
  }
}
