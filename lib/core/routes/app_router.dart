import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/chat/chat_screen.dart';
import '../../presentation/providers/app_providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final userState = ref.watch(userStateProvider);

  return GoRouter(
    initialLocation: userState.hasCompletedOnboarding ? '/chat' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/chat',
        name: 'chat',
        builder: (context, state) => const ChatScreen(),
      ),
    ],
    redirect: (context, state) {
      final hasCompletedOnboarding = userState.hasCompletedOnboarding;
      final isOnboarding = state.matchedLocation == '/onboarding';

      if (!hasCompletedOnboarding && !isOnboarding) {
        return '/onboarding';
      }

      if (hasCompletedOnboarding && isOnboarding) {
        return '/chat';
      }

      return null;
    },
  );
});
