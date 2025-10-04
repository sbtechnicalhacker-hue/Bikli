import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_providers.dart';
import '../../services/achievement_service.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/common_widgets.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(firebaseAuthProvider).currentUser;

    return ResponsiveScaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const Center(child: Text('Not logged in'))
          : _ProfileStats(user: user),
    );
  }
}

class _ProfileStats extends StatefulWidget {
  final User user;
  const _ProfileStats({required this.user});

  @override
  State<_ProfileStats> createState() => _ProfileStatsState();
}

class _ProfileStatsState extends State<_ProfileStats> {
  int totalQuizzes = 0;
  double averageScore = 0;
  String bestCategory = '-';
  List<FlSpot> progress = const [];
  final TextEditingController _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = FirebaseFirestore.instance;
    final qs = await db
        .collection('quiz_results')
        .where('userID', isEqualTo: widget.user.uid)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .get();

    final docs = qs.docs;
    totalQuizzes = docs.length;
    if (docs.isNotEmpty) {
      final scores = docs.map((d) => (d['score'] as num).toDouble());
      averageScore = scores.reduce((a, b) => a + b) / scores.length;

      final categoryCounts = <String, int>{};
      for (final d in docs) {
        final c = d['category'] as String? ?? 'unknown';
        categoryCounts[c] = (categoryCounts[c] ?? 0) + 1;
      }
      bestCategory = categoryCounts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;

      progress = [
        for (int i = 0; i < docs.length; i++) FlSpot(i.toDouble(), (docs[i]['score'] as num).toDouble())
      ];
    }

    if (mounted) setState(() {});
  }

  Future<void> _updateName() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    await FirebaseFirestore.instance.collection('users').doc(widget.user.uid).set({'name': name}, SetOptions(merge: true));
    await widget.user.updateDisplayName(name);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name updated')));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.user.email ?? '', style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: 8),
                      TextField(controller: _name, decoration: const InputDecoration(labelText: 'Display name', border: OutlineInputBorder())),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _updateName, child: const Text('Save')),
                const SizedBox(width: 8),
                OutlinedButton(onPressed: () => Navigator.of(context).pushNamed('/reset'), child: const Text('Reset password')),
              ],
            ),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                _StatTile(title: 'Total quizzes', value: '$totalQuizzes'),
                _StatTile(title: 'Average score', value: averageScore.toStringAsFixed(1)),
                _StatTile(title: 'Best category', value: bestCategory),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Achievements', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: AchievementService().streamUserAchievements(widget.user.uid),
                  builder: (context, snapshot) {
                    final items = snapshot.data ?? const <Map<String, dynamic>>[];
                    if (items.isEmpty) return const Text('No achievements yet');
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in items)
                          BadgeChip(label: a['name'] as String? ?? 'Achievement', emoji: a['icon'] as String?),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: true, border: Border.all(color: Theme.of(context).dividerColor)),
                  lineBarsData: [
                    LineChartBarData(
                      spots: progress,
                      isCurved: true,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String title;
  final String value;
  const _StatTile({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}
