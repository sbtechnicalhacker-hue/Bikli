import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_constants.dart';
import '../../widgets/category_card.dart';
import '../../widgets/loading_widget.dart';
import '../../providers/auth_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/theme_provider.dart';

/// Main dashboard screen showing quiz categories
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserAsync = ref.watch(currentUserProvider);
    final isDarkMode = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Dashboard'),
        centerTitle: true,
        actions: [
          // Theme toggle
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              ref.read(themeProvider.notifier).toggleTheme();
            },
          ),
          // Profile button
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
          // Logout button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              _showLogoutDialog(context, ref);
            },
          ),
        ],
      ),
      body: currentUserAsync.when(
        data: (user) {
          if (user == null) {
            return const Center(
              child: Text('User not found'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(currentUserProvider);
              ref.invalidate(userProgressProvider);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome section
                  Text(
                    'Welcome back,',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    user.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose a category to start learning',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                  const SizedBox(height: 24),

                  // Categories grid
                  _buildCategoriesGrid(context, ref, user.id),
                ],
              ),
            ),
          );
        },
        loading: () => const LoadingWidget(message: 'Loading dashboard...'),
        error: (error, _) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  Widget _buildCategoriesGrid(BuildContext context, WidgetRef ref, String userId) {
    final userProgressAsync = ref.watch(userProgressProvider(userId));

    return userProgressAsync.when(
      data: (progressData) {
        final categories = progressData['categories'] as Map<String, dynamic>? ?? {};

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemCount: AppConstants.quizCategories.length,
          itemBuilder: (context, index) {
            final category = AppConstants.quizCategories[index];
            final progress = (categories[category['name']] ?? 0.0) / 100.0;

            return CategoryCard(
              name: category['name'],
              icon: category['icon'],
              color: category['color'],
              progress: progress,
              availableQuizzes: 10, // Mock data
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/quiz-generator',
                  arguments: category['name'],
                );
              },
            );
          },
        );
      },
      loading: () => const LoadingWidget(),
      error: (error, _) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.85,
        ),
        itemCount: AppConstants.quizCategories.length,
        itemBuilder: (context, index) {
          final category = AppConstants.quizCategories[index];

          return CategoryCard(
            name: category['name'],
            icon: category['icon'],
            color: category['color'],
            progress: 0.0,
            availableQuizzes: 10,
            onTap: () {
              Navigator.pushNamed(
                context,
                '/quiz-generator',
                arguments: category['name'],
              );
            },
          );
        },
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
