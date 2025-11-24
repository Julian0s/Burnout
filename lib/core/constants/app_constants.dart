class AppConstants {
  // Emergency hotlines
  static const Map<String, String> emergencyHotlines = {
    'USA': '988',
    'Brazil': '188',
    'UK': '116 123',
    'International': 'findahelpline.com',
  };

  // Breathing exercise defaults
  static const int defaultInhaleDuration = 4;
  static const int defaultHoldDuration = 4;
  static const int defaultExhaleDuration = 6;
  static const int defaultBreathingRounds = 3;

  // Chat
  static const int maxMessageLength = 500;
  static const int typingIndicatorDelay = 1000; // milliseconds

  // Mood tracking
  static const int minMoodLevel = 1;
  static const int maxMoodLevel = 10;

  // Animations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 400);
  static const Duration longAnimationDuration = Duration(milliseconds: 800);
}
