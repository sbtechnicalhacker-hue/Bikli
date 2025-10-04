import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/auth_providers.dart';
import 'views/auth/login_view.dart';
import 'views/auth/signup_view.dart';
import 'views/auth/reset_password_view.dart';
import 'views/dashboard/dashboard_view.dart';
import 'views/generation/quiz_generation_view.dart';
import 'views/play/quiz_play_view.dart';
import 'views/results/results_view.dart';
import 'views/profile/profile_view.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/dashboard',
    debugLogDiagnostics: false,
    refreshListenable: GoRouterRefreshStream(
      // Always listen to the underlying Firebase auth changes
      ref.read(firebaseAuthProvider).authStateChanges(),
    ),
    redirect: (context, state) {
      final isLoggedIn = ref.read(firebaseAuthProvider).currentUser != null;
      final loggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/signup' || state.matchedLocation == '/reset';
      if (!isLoggedIn && !loggingIn) return '/login';
      if (isLoggedIn && loggingIn) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (c, s) => const LoginView()),
      GoRoute(path: '/signup', builder: (c, s) => const SignupView()),
      GoRoute(path: '/reset', builder: (c, s) => const ResetPasswordView()),
      GoRoute(path: '/dashboard', builder: (c, s) => const DashboardView()),
      GoRoute(path: '/generate', builder: (c, s) => const QuizGenerationView()),
      GoRoute(path: '/play', builder: (c, s) => const QuizPlayView()),
      GoRoute(path: '/results', builder: (c, s) => const ResultsView()),
      GoRoute(path: '/profile', builder: (c, s) => const ProfileView()),
    ],
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
