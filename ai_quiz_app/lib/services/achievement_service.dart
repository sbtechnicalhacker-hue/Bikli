import 'package:cloud_firestore/cloud_firestore.dart';

class AchievementService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> checkAndAward({required String userId, required int score, required int total}) async {
    final percent = (score / total) * 100.0;
    final List<Map<String, dynamic>> toAward = [];

    if (percent >= 100) {
      toAward.add({'id': 'perfect', 'name': 'Perfect!', 'description': 'Scored 100%', 'icon': '🌟'});
    }
    if (percent >= 80) {
      toAward.add({'id': 'eighty_plus', 'name': 'High Achiever', 'description': '80%+', 'icon': '🏅'});
    }
    if (total >= 20) {
      toAward.add({'id': 'marathon', 'name': 'Marathon', 'description': '20+ questions', 'icon': '🏆'});
    }

    if (toAward.isEmpty) return;

    final batch = _db.batch();
    final col = _db.collection('users').doc(userId).collection('achievements');
    for (final a in toAward) {
      batch.set(col.doc(a['id'] as String), {
        'name': a['name'],
        'description': a['description'],
        'icon': a['icon'],
        'achievedAt': DateTime.now(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  Stream<List<Map<String, dynamic>>> streamUserAchievements(String userId) {
    return _db.collection('users').doc(userId).collection('achievements').orderBy('achievedAt', descending: true).snapshots().map(
      (snap) => [for (final d in snap.docs) {...d.data(), 'id': d.id}],
    );
  }
}
