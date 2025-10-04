import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../config/app_router.dart';
import '../../config/app_theme.dart';
import '../../models/quiz_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/profile_stat_card.dart';
import '../../widgets/achievement_badge.dart';
import '../../widgets/category_progress_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final isDarkTheme = ref.watch(isDarkThemeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(
              isDarkTheme ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              switch (value) {
                case 'logout':
                  await ref.read(authNotifierProvider.notifier).signOut();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: currentUser.when(
        data: (user) => user != null 
            ? _buildProfileContent(context, ref, user)
            : const Center(child: Text('User not found')),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(currentUserProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, WidgetRef ref, dynamic user) {
    return CustomScrollView(
      slivers: [
        // Profile Header
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryColor.withOpacity(0.1),
                  AppTheme.secondaryColor.withOpacity(0.1),
                ],
              ),
            ),
            child: Column(
              children: [
                // Profile Avatar
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppTheme.primaryColor,
                  child: user.profileImageUrl != null
                      ? ClipOval(
                          child: Image.network(
                            user.profileImageUrl!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Text(
                          user.name?.substring(0, 1).toUpperCase() ?? 'U',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                )
                    .animate()
                    .scale(duration: 600.ms, curve: Curves.elasticOut),
                
                const SizedBox(height: 16),
                
                // User Name
                Text(
                  user.name ?? 'User',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),
                
                const SizedBox(height: 8),
                
                // User Email
                Text(
                  user.email ?? '',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),
                
                const SizedBox(height: 16),
                
                // Member Since
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Member since ${_formatDate(user.createdAt)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),
              ],
            ),
          ),
        ),

        // Statistics Section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Statistics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            )
                .animate()
                .fadeIn(delay: 500.ms, duration: 600.ms)
                .slideX(begin: -0.3, end: 0),
          ),
        ),

        // Stats Cards
        SliverToBoxAdapter(
          child: Consumer(
            builder: (context, ref, child) {
              final userStats = ref.watch(userStatisticsProvider(user.id));
              
              return userStats.when(
                data: (stats) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: ProfileStatCard(
                              title: 'Quizzes Taken',
                              value: '${stats['totalQuizzes']}',
                              icon: Icons.quiz,
                              color: AppTheme.primaryColor,
                            )
                                .animate()
                                .fadeIn(delay: 600.ms, duration: 600.ms)
                                .slideY(begin: 0.3, end: 0),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ProfileStatCard(
                              title: 'Average Score',
                              value: '${(stats['averageScore'] as double).toInt()}%',
                              icon: Icons.trending_up,
                              color: AppTheme.successColor,
                            )
                                .animate()
                                .fadeIn(delay: 700.ms, duration: 600.ms)
                                .slideY(begin: 0.3, end: 0),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ProfileStatCard(
                              title: 'Best Category',
                              value: _formatCategoryName(stats['bestCategory']),
                              icon: Icons.star,
                              color: AppTheme.warningColor,
                            )
                                .animate()
                                .fadeIn(delay: 800.ms, duration: 600.ms)
                                .slideY(begin: 0.3, end: 0),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ProfileStatCard(
                              title: 'Time Spent',
                              value: _formatDuration(stats['totalTimeSpent']),
                              icon: Icons.access_time,
                              color: AppTheme.primaryColor,
                            )
                                .animate()
                                .fadeIn(delay: 900.ms, duration: 600.ms)
                                .slideY(begin: 0.3, end: 0),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                loading: () => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Error loading statistics: $error'),
                ),
              );
            },
          ),
        ),

        // Achievements Section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Achievements',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            )
                .animate()
                .fadeIn(delay: 1000.ms, duration: 600.ms)
                .slideX(begin: -0.3, end: 0),
          ),
        ),

        // Achievement Badges
        SliverToBoxAdapter(
          child: SizedBox(
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: _buildAchievements(user)
                  .asMap()
                  .entries
                  .map((entry) => Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: entry.value
                            .animate()
                            .fadeIn(delay: (1100 + entry.key * 100).ms, duration: 600.ms)
                            .slideX(begin: 0.3, end: 0),
                      ))
                  .toList(),
            ),
          ),
        ),

        // Category Progress Section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Category Progress',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            )
                .animate()
                .fadeIn(delay: 1300.ms, duration: 600.ms)
                .slideX(begin: -0.3, end: 0),
          ),
        ),

        // Category Progress Cards
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final category = QuizCategory.values[index];
              final progress = user.categoryProgress?[category.name] ?? 0.0;
              
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: CategoryProgressCard(
                  category: category,
                  progress: progress,
                )
                    .animate()
                    .fadeIn(delay: (1400 + index * 100).ms, duration: 600.ms)
                    .slideX(begin: 0.3, end: 0),
              );
            },
            childCount: QuizCategory.values.length,
          ),
        ),

        // Settings Section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Settings',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            )
                .animate()
                .fadeIn(delay: 1800.ms, duration: 600.ms)
                .slideX(begin: -0.3, end: 0),
          ),
        ),

        // Settings Options
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.palette),
                    title: const Text('Theme'),
                    subtitle: Text(
                      ref.watch(themeModeProvider).name.toUpperCase(),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      ref.read(themeModeProvider.notifier).toggleTheme();
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications),
                    title: const Text('Notifications'),
                    subtitle: const Text('Manage notification preferences'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // TODO: Implement notifications settings
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.help),
                    title: const Text('Help & Support'),
                    subtitle: const Text('Get help and contact support'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // TODO: Implement help screen
                    },
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: 1900.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0),
          ),
        ),

        // Bottom spacing
        const SliverToBoxAdapter(
          child: SizedBox(height: 32),
        ),
      ],
    );
  }

  List<Widget> _buildAchievements(dynamic user) {
    final achievements = <Widget>[];
    
    // First Quiz Achievement
    if ((user.totalQuizzesTaken ?? 0) >= 1) {
      achievements.add(
        const AchievementBadge(
          title: 'First Steps',
          description: 'Complete your first quiz',
          icon: Icons.play_arrow,
          color: AppTheme.primaryColor,
          isUnlocked: true,
        ),
      );
    }
    
    // Quiz Master Achievement
    if ((user.totalQuizzesTaken ?? 0) >= 10) {
      achievements.add(
        const AchievementBadge(
          title: 'Quiz Master',
          description: 'Complete 10 quizzes',
          icon: Icons.school,
          color: AppTheme.successColor,
          isUnlocked: true,
        ),
      );
    }
    
    // Perfect Score Achievement
    if ((user.averageScore ?? 0) >= 90) {
      achievements.add(
        const AchievementBadge(
          title: 'Perfectionist',
          description: 'Maintain 90% average',
          icon: Icons.star,
          color: AppTheme.warningColor,
          isUnlocked: true,
        ),
      );
    }
    
    // Add locked achievements if needed
    if (achievements.length < 3) {
      achievements.add(
        const AchievementBadge(
          title: 'Speed Demon',
          description: 'Complete quiz in under 5 minutes',
          icon: Icons.speed,
          color: Colors.grey,
          isUnlocked: false,
        ),
      );
    }
    
    return achievements;
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _formatCategoryName(String categoryName) {
    if (categoryName == 'None') return 'None';
    
    // Convert from camelCase to display name
    final category = QuizCategory.values
        .where((cat) => cat.name == categoryName)
        .isNotEmpty
        ? QuizCategory.values.where((cat) => cat.name == categoryName).first
        : null;
    
    return category?.displayName ?? categoryName;
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
}