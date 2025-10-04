import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/signup_screen.dart';
import '../views/auth/forgot_password_screen.dart';
import '../views/dashboard/dashboard_screen.dart';
import '../views/quiz/quiz_generation_screen.dart';
import '../views/quiz/quiz_play_screen.dart';
import '../views/quiz/quiz_results_screen.dart';
import '../views/profile/profile_screen.dart';
import '../views/splash/splash_screen.dart';

// Route names
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String dashboard = '/dashboard';
  static const String quizGeneration = '/quiz-generation';
  static const String quizPlay = '/quiz-play';
  static const String quizResults = '/quiz-results';
  static const String profile = '/profile';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final isAuthRoute = [
        AppRoutes.login,
        AppRoutes.signup,
        AppRoutes.forgotPassword,
      ].contains(state.fullPath);

      final isProtectedRoute = [
        AppRoutes.dashboard,
        AppRoutes.quizGeneration,
        AppRoutes.quizPlay,
        AppRoutes.quizResults,
        AppRoutes.profile,
      ].contains(state.fullPath);

      // If user is not authenticated and trying to access protected route
      if (!isAuthenticated && isProtectedRoute) {
        return AppRoutes.login;
      }

      // If user is authenticated and on auth route, redirect to dashboard
      if (isAuthenticated && isAuthRoute) {
        return AppRoutes.dashboard;
      }

      // No redirect needed
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.quizGeneration,
        name: 'quizGeneration',
        builder: (context, state) => const QuizGenerationScreen(),
      ),
      GoRoute(
        path: AppRoutes.quizPlay,
        name: 'quizPlay',
        builder: (context, state) {
          final quizId = state.uri.queryParameters['quizId'];
          return QuizPlayScreen(quizId: quizId);
        },
      ),
      GoRoute(
        path: AppRoutes.quizResults,
        name: 'quizResults',
        builder: (context, state) {
          final resultId = state.uri.queryParameters['resultId'];
          return QuizResultsScreen(resultId: resultId);
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Page Not Found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'The page you are looking for does not exist.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.dashboard),
              child: const Text('Go to Dashboard'),
            ),
          ],
        ),
      ),
    ),
  );
});