# Burnout Support App 🧘

An AI-powered mobile chat application designed to help people prevent and overcome burnout through empathetic conversations, guided exercises, and progress tracking.

## ✨ Features

- **AI-Powered Chat**: Conversational interface using Google Gemini AI with empathetic, evidence-based responses
- **Dynamic Interactive Widgets**:
  - 🫁 Guided breathing exercises with customizable parameters
  - 📊 Mood tracking with visual feedback
  - ✅ Self-care task checklists
- **Multi-language Support**: English and Portuguese (easily extensible)
- **Privacy-First**: Local storage with optional cloud backup
- **Emergency Protocol**: Automatic detection and crisis resources
- **Beautiful UI**: Calm color palette optimized for mental wellness
- **Dark Mode**: System-aware theme switching

## 🏗️ Architecture

The app follows Clean Architecture principles:

```
lib/
├── core/              # Constants, themes, utilities
├── data/              # Models, services, repositories
├── domain/            # Business logic
└── presentation/      # UI screens, widgets, state management
```

**Tech Stack:**
- Flutter 3.2+
- Riverpod (state management)
- Hive (local database)
- GoRouter (navigation)
- Google Generative AI (Gemini)

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.2.0 or higher
- Dart SDK 3.2.0 or higher
- Android Studio / Xcode (for mobile development)
- Google Gemini API key

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd Burnout
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate code for Hive models**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Set up Gemini API Key**

Create a `.env` file or set the environment variable:

```bash
# Option 1: Command line
flutter run --dart-define=GEMINI_API_KEY=your_api_key_here

# Option 2: Android Studio / VS Code
# Edit run configurations and add:
# --dart-define=GEMINI_API_KEY=your_api_key_here
```

To get a Gemini API key:
1. Visit [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Create a new API key
3. Copy and use it in your environment

### Running the App

```bash
# Development
flutter run

# With API key
flutter run --dart-define=GEMINI_API_KEY=your_key

# Release build
flutter build apk --release --dart-define=GEMINI_API_KEY=your_key
flutter build ios --release --dart-define=GEMINI_API_KEY=your_key
```

## 🧪 Testing

```bash
# Run tests
flutter test

# Test coverage
flutter test --coverage
```

## 🌍 Internationalization

The app supports multiple languages using ARB files:

- `lib/core/l10n/app_en.arb` - English
- `lib/core/l10n/app_pt.arb` - Portuguese

To add a new language:
1. Create `lib/core/l10n/app_XX.arb` (where XX is the language code)
2. Translate all keys from `app_en.arb`
3. Add the locale to `supportedLocales` in `main.dart`

## 🔧 Configuration

### Customizing AI Behavior

Edit `lib/data/services/ai_service.dart` to modify:
- System prompts
- Temperature settings
- Widget parsing logic
- Emergency keyword detection

### Adding New Widgets

1. Create widget in `lib/presentation/widgets/dynamic/`
2. Add enum value to `WidgetType` in `message.dart`
3. Update parser in `ai_service.dart`
4. Add case in `chat_screen.dart`

## 📱 Platform-Specific Setup

### Android

Minimum SDK: 21 (Android 5.0)

Update `android/app/build.gradle`:
```gradle
defaultConfig {
    minSdkVersion 21
    targetSdkVersion 33
}
```

### iOS

Minimum version: iOS 12.0

Update `ios/Podfile`:
```ruby
platform :ios, '12.0'
```

## 🔒 Privacy & Security

- All data stored locally using Hive
- No analytics or tracking
- LGPD/GDPR compliant
- Emergency protocols for crisis detection
- Encourage professional help for serious issues

## 🤝 Contributing

This is an MVP. Future improvements:
- [ ] Cloud backup (Firebase/Supabase)
- [ ] More exercise types (meditation, journaling)
- [ ] Weekly/monthly reports
- [ ] Push notifications for check-ins
- [ ] Offline AI (local LLM)
- [ ] Therapist/counselor referrals

## 📄 License

MIT License - see LICENSE file

## ⚠️ Disclaimer

This app is a wellness tool, not a replacement for professional mental health care. If you're experiencing severe burnout, depression, or suicidal thoughts, please contact a mental health professional or emergency services immediately.

**Emergency Resources:**
- USA: 988 (Suicide & Crisis Lifeline)
- Brazil: 188 (CVV)
- UK: 116 123 (Samaritans)
- International: [findahelpline.com](https://findahelpline.com)

## 📧 Support

For questions or issues, please open an issue on GitHub.

---

Built with ❤️ for mental wellness
