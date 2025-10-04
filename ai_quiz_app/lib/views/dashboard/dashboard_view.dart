import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_providers.dart';
import '../../theme/theme.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/common_widgets.dart';

class DashboardView extends ConsumerWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(firebaseAuthProvider).currentUser;

    final categories = [
      _Category('Mathematics', Icons.calculate, 'Mathematics'),
      _Category('Science', Icons.science, 'Science'),
      _Category('History', Icons.history_edu, 'History'),
      _Category('Geography', Icons.public, 'Geography'),
      _Category('General Knowledge', Icons.psychology, 'General Knowledge'),
      _Category('Custom Category', Icons.edit, 'Custom Category'),
    ];

    return ResponsiveScaffold(
      appBar: AppBar(
        title: const Text('AI Quiz Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            icon: const Icon(Icons.brightness_6),
          ),
          PopupMenuButton<String>(
            icon: const CircleAvatar(child: Icon(Icons.person)),
            onSelected: (value) async {
              if (value == 'logout') {
                await ref.read(authServiceProvider).signOut();
                if (context.mounted) context.go('/login');
              } else if (value == 'profile') {
                if (context.mounted) context.go('/profile');
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(value: 'profile', child: Text(user?.email ?? 'Profile')),
              const PopupMenuItem<String>(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, _) {
          final progress = ref.watch(userProgressProvider).maybeWhen(data: (m) => m, orElse: () => const <String, double>{});
          return GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width > 800 ? 3 : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              for (final c in categories)
                _CategoryCard(
                  category: c,
                  progress: (progress[c.key] ?? 0.0) / 100.0,
                  onTap: () => context.go('/generate'),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/generate'),
        icon: const Icon(Icons.add),
        label: const Text('New Quiz'),
      ),
    );
  }
}

class _Category {
  final String name;
  final IconData icon;
  final String key;
  const _Category(this.name, this.icon, this.key);
}

class _CategoryCard extends StatelessWidget {
  final _Category category;
  final double progress;
  final VoidCallback onTap;
  const _CategoryCard({required this.category, required this.onTap, this.progress = 0.0});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(category.icon, size: 48),
              const SizedBox(height: 12),
              Text(category.name, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: progress.clamp(0.0, 1.0)),
              const SizedBox(height: 8),
              const Text('Quizzes available: 10'),
            ],
          ),
        ),
      ),
    );
  }
}
