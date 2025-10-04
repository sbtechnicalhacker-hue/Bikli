import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../constants/app_constants.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/custom_button.dart';
import '../../providers/auth_provider.dart';
import '../../providers/quiz_provider.dart';

/// Profile screen with user statistics and account management
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
      ),
      body: currentUserAsync.when(
        data: (user) {
          if (user == null) {
            return const Center(child: Text('User not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // User info card
                _buildUserInfoCard(context, user.name, user.email),
                const SizedBox(height: 24),

                // Statistics section
                _buildStatisticsSection(context, ref, user.id),
                const SizedBox(height: 24),

                // Progress chart
                _buildProgressChart(context, ref, user.id),
                const SizedBox(height: 24),

                // Recent quizzes
                _buildRecentQuizzes(context, ref, user.id),
                const SizedBox(height: 24),

                // Logout button
                CustomButton(
                  text: 'Logout',
                  onPressed: () => _handleLogout(context, ref),
                  backgroundColor: Colors.red,
                  icon: Icons.logout,
                ),
              ],
            ),
          );
        },
        loading: () => const LoadingWidget(message: 'Loading profile...'),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildUserInfoCard(BuildContext context, String name, String email) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.largeRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Theme.of(context).primaryColor,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'U',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              email,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsSection(BuildContext context, WidgetRef ref, String userId) {
    final quizResultsAsync = ref.watch(quizResultsProvider(userId));

    return quizResultsAsync.when(
      data: (results) {
        final totalQuizzes = results.length;
        final averageScore = results.isEmpty
            ? 0.0
            : results.map((r) => r.percentageScore).reduce((a, b) => a + b) / totalQuizzes;
        
        // Calculate best category
        final categoryScores = <String, List<double>>{};
        for (var result in results) {
          categoryScores.putIfAbsent(result.category, () => []);
          categoryScores[result.category]!.add(result.percentageScore);
        }
        
        String bestCategory = 'None';
        double bestScore = 0.0;
        categoryScores.forEach((category, scores) {
          final avg = scores.reduce((a, b) => a + b) / scores.length;
          if (avg > bestScore) {
            bestScore = avg;
            bestCategory = category;
          }
        });

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Statistics',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      context,
                      Icons.quiz,
                      'Total Quizzes',
                      '$totalQuizzes',
                    ),
                    _buildStatItem(
                      context,
                      Icons.star,
                      'Average Score',
                      '${averageScore.toStringAsFixed(1)}%',
                    ),
                    _buildStatItem(
                      context,
                      Icons.emoji_events,
                      'Best Category',
                      bestCategory,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const LoadingWidget(),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildStatItem(BuildContext context, IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 32, color: Theme.of(context).primaryColor),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildProgressChart(BuildContext context, WidgetRef ref, String userId) {
    final statisticsAsync = ref.watch(quizStatisticsProvider(userId));

    return statisticsAsync.when(
      data: (stats) {
        if (stats.isEmpty) {
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.show_chart, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text(
                    'No quiz history yet',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progress Over Time',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(show: false),
                      titlesData: FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: stats
                              .asMap()
                              .entries
                              .map((e) => FlSpot(
                                    e.key.toDouble(),
                                    e.value['score'],
                                  ))
                              .toList(),
                          isCurved: true,
                          color: Theme.of(context).primaryColor,
                          barWidth: 3,
                          dotData: FlDotData(show: true),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const LoadingWidget(),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildRecentQuizzes(BuildContext context, WidgetRef ref, String userId) {
    final quizResultsAsync = ref.watch(quizResultsProvider(userId));

    return quizResultsAsync.when(
      data: (results) {
        if (results.isEmpty) {
          return const SizedBox();
        }

        final recentResults = results.take(5).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Quizzes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...recentResults.map((result) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getScoreColor(result.percentageScore),
                      child: Text(
                        '${result.percentageScore.toInt()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    title: Text(result.topic),
                    subtitle: Text(
                      '${result.category} • ${DateFormat('MMM dd, yyyy').format(result.timestamp)}',
                    ),
                    trailing: Text(
                      '${result.score}/${result.totalQuestions}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                )),
          ],
        );
      },
      loading: () => const LoadingWidget(),
      error: (_, __) => const SizedBox(),
    );
  }

  Color _getScoreColor(double percentage) {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 60) return Colors.orange;
    return Colors.red;
  }

  void _handleLogout(BuildContext context, WidgetRef ref) {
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
